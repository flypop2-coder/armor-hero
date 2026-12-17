import java.io.*;
import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.tags.*;
import com.jpexs.decompiler.flash.abc.*;
import com.jpexs.decompiler.flash.abc.avm2.*;
import com.jpexs.decompiler.flash.abc.avm2.instructions.*;
import com.jpexs.decompiler.flash.abc.types.*;
import com.jpexs.decompiler.flash.abc.types.traits.*;

/** Preserve native key behavior while fixing stage-local listener readiness. */
public class PatchStageInput {
 static AVM2Instruction op(int code,int... args){return new AVM2Instruction(0,code,args);}
 static String name(ABC a,int q){return a.constants.getString(a.constants.getMultiname(q).name_index);}
 static int q(ABC a,String n){return a.constants.getPublicQnameId(n,true);}
 static void insert(AVM2Code code,MethodBody body,int at,AVM2Instruction... ops){for(int i=ops.length-1;i>=0;i--)code.insertInstruction(at,ops[i],false,body);}
 public static void main(String[] args)throws Exception {
  SWF swf=new SWF(new FileInputStream(args[0]),false);int guards=0,initialized=0,disposed=0;
  for(ABCContainerTag container:swf.getAbcList()){
   ABC a=container.getABC();int ci=a.findClassByName("_core.keyControl.KeyMC");if(ci<0)continue;
   for(Trait t:a.instance_info.get(ci).instance_traits.traits){
    if(!(t instanceof TraitMethodGetterSetter))continue;String n=name(a,t.name_index);
    if(!n.equals("onKeyDown_con")&&!n.equals("init")&&!n.equals("deconstruct"))continue;
    MethodBody body=a.findBody(((TraitMethodGetterSetter)t).method_info);AVM2Code code=body.getCode();
    if(n.equals("onKeyDown_con")){
     for(AVM2Instruction ins:code.code)if(ins.definition.instructionCode==0x46&&name(a,ins.operands[0]).equals("willTrigger")){
      ins.operands[0]=q(a,"hasEventListener");guards++;
     }
    }else if(n.equals("init")){
     // A newly attached KeyMC has no accepted keys until init completes.
     for(int i=code.code.size()-1;i>=0;i--)if(code.code.get(i).definition.instructionCode==0x47){
      insert(code,body,i,op(0xd0),op(0x26),op(0x61,q(a,"armorInputReady")));initialized++;
     }
     insert(code,body,0,op(0xd0),op(0x27),op(0x61,q(a,"armorInputReady")));
    }else{
     insert(code,body,0,op(0xd0),op(0x27),op(0x61,q(a,"armorInputReady")));disposed++;
    }
    body.max_stack+=2;body.setCode(code);((Tag)container).setModified(true);System.out.println("Patched KeyMC."+n);
   }
  }
  if(guards!=1||initialized!=1||disposed!=1)throw new IllegalStateException("Unexpected hook counts: "+guards+" / "+initialized+" / "+disposed);
  try(OutputStream out=new FileOutputStream(args[1])){swf.saveTo(out);}
 }
}
