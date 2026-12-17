import java.io.*;
import java.util.*;
import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.tags.*;
import com.jpexs.decompiler.flash.abc.*;
import com.jpexs.decompiler.flash.abc.avm2.*;
import com.jpexs.decompiler.flash.abc.avm2.instructions.*;
import com.jpexs.decompiler.flash.abc.types.*;
import com.jpexs.decompiler.flash.abc.types.traits.*;

/** Preserve source-owned monochrome through native end-of-action callbacks. */
public class PatchDarkFinalFrame {
 static AVM2Instruction op(int code,int... args){return new AVM2Instruction(0,code,args);}
 static String name(ABC a,int q){return a.constants.getString(a.constants.getMultiname(q).name_index);}
 static int q(ABC a,String n){return a.constants.getPublicQnameId(n,true);}
 static void insert(AVM2Code code,MethodBody body,int at,boolean after,AVM2Instruction... ops){for(int i=ops.length-1;i>=0;i--)code.insertInstruction(at,ops[i],after,body);}
 public static void main(String[] args)throws Exception {
  SWF swf=new SWF(new FileInputStream(args[0]),false);int filters=0,actions=0,advances=0;
  for(String cls:Arrays.asList("colorChange.ColorChanger","_core.role.ActionControl","_core.mcObj.MCObj"))for(ABCContainerTag container:swf.getAbcList()){
   ABC a=container.getABC();int ci=a.findClassByName(cls);if(ci<0)continue;
   int role=0;for(Trait t:a.instance_info.get(ci).instance_traits.traits)if(name(a,t.name_index).equals("roleCon"))role=t.name_index;
   for(Trait t:a.instance_info.get(ci).instance_traits.traits){
    if(!(t instanceof TraitMethodGetterSetter))continue;String method=name(a,t.name_index);
    if(cls.equals("colorChange.ColorChanger")&&!method.equals("onChange")&&!method.equals("onComplete"))continue;
    if(cls.equals("_core.role.ActionControl")&&!method.equals("doAction"))continue;
    if(cls.equals("_core.mcObj.MCObj")&&!method.equals("nextF"))continue;
    MethodBody body=a.findBody(((TraitMethodGetterSetter)t).method_info);AVM2Code code=body.getCode();boolean changed=false;
    int temp=body.max_regs;
    for(int i=code.code.size()-1;i>=0;i--){AVM2Instruction ins=code.code.get(i);int opcode=ins.definition.instructionCode;
     if(cls.equals("colorChange.ColorChanger")&&opcode==0x61&&name(a,ins.operands[0]).equals("filters")){
      // Keep the original target/value operands; transform only the value.
      insert(code,body,i,false,op(0x63,temp),op(0x2a),op(0x60,q(a,"DarkVisual")),op(0x2b),op(0x62,temp),op(0x46,q(a,"keepFilters"),2));
      body.max_regs=Math.max(body.max_regs,temp+1);filters++;changed=true;
     }else if(cls.equals("_core.role.ActionControl")&&opcode==0x48){
      if(role==0)throw new IllegalStateException("Missing roleCon");
      // The return value remains on the stack. A newly installed idle or
      // recovery clip is marked synchronously, not at the next role tick.
      insert(code,body,i,false,op(0x60,q(a,"DarkVisual")),op(0xd0),op(0x66,role),op(0x4f,q(a,"role"),1));
      actions++;changed=true;
     }else if(cls.equals("_core.mcObj.MCObj")&&opcode==0x4f&&name(a,ins.operands[0]).equals("nextFrame")){
      ins.operands=new int[]{q(a,"advance"),1};
      insert(code,body,i,false,op(0x60,q(a,"DarkVisual")),op(0x2b));
      advances++;changed=true;
     }
    }
    if(changed){body.max_stack+=4;body.setCode(code);((Tag)container).setModified(true);System.out.println("Patched "+cls+"."+method);}
   }
  }
  if(filters!=3||actions!=1||advances!=1)throw new IllegalStateException("Unexpected hook counts: "+filters+" / "+actions+" / "+advances);
  try(OutputStream out=new FileOutputStream(args[1])){swf.saveTo(out);}
 }
}
