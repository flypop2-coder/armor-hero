import java.io.*;
import java.util.ArrayList;
import java.util.List;
import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.tags.*;
import com.jpexs.decompiler.flash.abc.ABC;
import com.jpexs.decompiler.flash.abc.avm2.AVM2Code;
import com.jpexs.decompiler.flash.abc.avm2.instructions.AVM2Instruction;
import com.jpexs.decompiler.flash.abc.types.*;
import com.jpexs.decompiler.flash.abc.types.traits.*;

/** Keep the native game and timelines, with targeted hooks for defeat and late scene callbacks. */
public class PatchBattleEnd {
    private static AVM2Instruction op(int opcode, int... operands) {
        return new AVM2Instruction(0, opcode, operands);
    }

    private static MethodBody methodBody(ABC abc, String className, String method) {
        int index = abc.findClassByName(className);
        if (index < 0) return null;
        for (Trait trait : abc.instance_info.get(index).instance_traits.traits) {
            if (!(trait instanceof TraitMethodGetterSetter)) continue;
            int nameIndex = abc.constants.getMultiname(trait.name_index).name_index;
            if (!method.equals(abc.constants.getString(nameIndex))) continue;
            return abc.findBody(((TraitMethodGetterSetter)trait).method_info);
        }
        return null;
    }

    private static int replace(ABCContainerTag tag, String className, String method, boolean emperor) {
        ABC abc = tag.getABC();
        MethodBody body = methodBody(abc, className, method);
        if (body == null) return 0;
        AVM2Code code = new AVM2Code();
        code.code.add(op(0xd0)); // getlocal0
        code.code.add(op(0x30)); // pushscope
        if (emperor) {
            // super.onDie marks the actor dead. Preserve its return value.
            code.code.add(op(0xd0));
            code.code.add(op(0x45, abc.constants.getPublicQnameId("onDie", true), 0));
        }
        code.code.add(op(0x60, abc.constants.getPublicQnameId("ArmorRoot", true)));
        if (emperor) {
            code.code.add(op(0xd0));
            code.code.add(op(0x4f, abc.constants.getPublicQnameId("beginEmperorDefeat", true), 1));
        } else {
            code.code.add(op(0x46, abc.constants.getPublicQnameId("finishDefeat", true), 0));
        }
        code.code.add(op(0x48)); // returnvalue
        body.setCode(code);
        body.max_stack = emperor ? 3 : 1;
        body.max_regs = 1;
        body.max_scope_depth = body.init_scope_depth + 1;
        body.exceptions = new ABCException[0];
        ((Tag)tag).setModified(true);
        return 1;
    }

    private static int guard(ABCContainerTag tag, String className, String method, String... required) {
        ABC abc = tag.getABC();
        MethodBody body = methodBody(abc, className, method);
        if (body == null) return 0;
        List<AVM2Instruction> prefix = new ArrayList<>();
        for (String property : required) {
            prefix.add(op(0xd0));
            prefix.add(op(0x66, abc.constants.getPublicQnameId(property, true)));
            prefix.add(op(0x11, 1)); // if present, skip returnvoid
            prefix.add(op(0x47));
        }
        if (className.equals("GameMain")) {
            // Transitions can briefly leave the old and new scenes on stage together.
            prefix.add(op(0xd0));
            prefix.add(op(0x60, abc.constants.getPublicQnameId("GameMain", true)));
            prefix.add(op(0x66, abc.constants.getPublicQnameId("self", true)));
            prefix.add(op(0x19, 1)); // ifstricteq, skip returnvoid
            prefix.add(op(0x47));
            prefix.add(op(0x60, abc.constants.getPublicQnameId("PageCfg", true)));
            prefix.add(op(0x66, abc.constants.getPublicQnameId("currentPage", true)));
            prefix.add(op(0x60, abc.constants.getPublicQnameId("GameManager", true)));
            prefix.add(op(0x66, abc.constants.getPublicQnameId("container", true)));
            prefix.add(op(0x19, 1));
            prefix.add(op(0x47));
        }
        AVM2Code code = body.getCode();
        for (int i = prefix.size() - 1; i >= 0; i--) code.insertInstruction(0, prefix.get(i), false, body);
        body.max_stack = Math.max(body.max_stack, 2);
        body.setCode(code);
        ((Tag)tag).setModified(true);
        return 1;
    }

    private static int guardEnemyControl(ABCContainerTag tag, String method) {
        ABC abc = tag.getABC();
        MethodBody body = methodBody(abc, "_core.role.RoleControl", method);
        if (body == null) return 0;
        AVM2Code code = body.getCode();
        for (int i = 0; i < code.code.size(); i++) {
            AVM2Instruction instruction = code.code.get(i);
            int opcode = instruction.definition.instructionCode;
            if (opcode != 0x46 && opcode != 0x60) continue;
            String property = abc.constants.getString(abc.constants.getMultiname(instruction.operands[0]).name_index);
            List<AVM2Instruction> extra = new ArrayList<>();
            if (method.equals("toAction_end") && opcode == 0x46 && property.equals("checkAct")) {
                // Keep the original controller as argument one; pass the actor and timeline's next action.
                extra.add(op(0x60, abc.constants.getPublicQnameId("ArmorRoot", true)));
                extra.add(op(0x2b)); // swap
                extra.add(op(0xd0));
                extra.add(op(0xd1));
                instruction.operands = new int[]{abc.constants.getPublicQnameId("nextEnemyAction", true), 3};
            } else if (method.equals("checkCombo1") && opcode == 0x60 && property.equals("AICon")) {
                // Native player combos use their separate comboCon branch.
                i++;
                extra.add(op(0x2a)); // dup
                extra.add(op(0x11, 2)); // if controller exists, skip pop + returnvoid
                extra.add(op(0x29));
                extra.add(op(0x47));
            } else continue;
            for (int j = extra.size() - 1; j >= 0; j--) code.insertInstruction(i, extra.get(j), false, body);
            body.max_stack += 3;
            body.setCode(code);
            ((Tag)tag).setModified(true);
            return 1;
        }
        return 0;
    }

    private static int patchWaveCompletion(ABCContainerTag tag) {
        ABC abc = tag.getABC();
        MethodBody body = methodBody(abc, "GameMain", "removeChar");
        if (body == null) return 0;
        AVM2Code code = body.getCode();
        int roster = abc.constants.getPublicQnameId("enemyArr", false);
        int length = abc.constants.getPublicQnameId("length", false);
        for (int i = 0; i + 3 < code.code.size(); i++) {
            AVM2Instruction load = code.code.get(i), size = code.code.get(i + 1), zero = code.code.get(i + 2);
            if (load.definition.instructionCode != 0x60 || load.operands[0] != roster
                || size.definition.instructionCode != 0x66 || size.operands[0] != length
                || zero.definition.instructionCode != 0x24 || zero.operands[0] != 0
                || code.code.get(i + 3).definition.instructionCode != 0xab) continue;
            // Replace just enemyArr.length == 0; the native defeat, door and
            // next-wave callbacks continue to run in their original order.
            code.replaceInstruction(i, op(0x60, abc.constants.getPublicQnameId("DarkCampaign", true)), body);
            code.replaceInstruction(i + 1, op(0xd1), body); // removed actor
            code.replaceInstruction(i + 2, op(0x46, abc.constants.getPublicQnameId("waveClearedBy", true), 1), body);
            code.removeInstruction(i + 3, body);
            body.setCode(code);
            ((Tag)tag).setModified(true);
            return 1;
        }
        return 0;
    }

    public static void main(String[] args) throws Exception {
        SWF movie;
        try (InputStream input = new FileInputStream(args[0])) {
            movie = new SWF(input, false);
        }
        int deaths = 0, results = 0, guards = 0, enemyControls = 0, waveChecks = 0;
        for (ABCContainerTag tag : movie.getAbcList()) {
            deaths += replace(tag, "roleExt.EM.Role_EM", "onDie", true);
            results += replace(tag, "GameMain", "checkGameOver", false);
            // These two timers can outlive the level or the player's key controller.
            guards += guard(tag, "GameMain", "init3", "stage");
            guards += guard(tag, "_core.keyControl.KeyMC", "init", "stage");
            guards += guard(tag, "_fla.LOGO_11", "frame1", "youyou", "k7k7", "loaderInfo");
            enemyControls += guardEnemyControl(tag, "toAction_end");
            enemyControls += guardEnemyControl(tag, "checkCombo1");
            waveChecks += patchWaveCompletion(tag);
        }
        if (deaths != 1 || results != 1 || guards != 3 || enemyControls != 2 || waveChecks != 1)
            throw new IllegalStateException("Unexpected callback counts: " + deaths + ", " + results + ", " + guards + ", " + enemyControls + ", " + waveChecks);
        try (OutputStream output = new FileOutputStream(args[1])) { movie.saveTo(output); }
    }
}
