import java.io.*;
import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.tags.*;
import com.jpexs.decompiler.flash.abc.*;
import com.jpexs.decompiler.flash.abc.avm2.*;
import com.jpexs.decompiler.flash.abc.avm2.instructions.*;
import com.jpexs.decompiler.flash.abc.types.*;
import com.jpexs.decompiler.flash.abc.types.traits.*;

/** Replace only the two legacy page factories; preserve all combat bytecode. */
public class PatchStartup {
 private static AVM2Instruction op(int code,int... operands){return new AVM2Instruction(0,code,operands);}
 public static void main(String[] args) throws Exception {
  SWF swf=new SWF(new FileInputStream(args[0]),false);int patched=0;
  for(ABCContainerTag container:swf.getAbcList()){
   ABC abc=container.getABC();int ci=abc.findClassByName("PageCfg");if(ci<0)continue;
   for(Trait trait:abc.class_info.get(ci).static_traits.traits){
    if(!(trait instanceof TraitMethodGetterSetter))continue;
    String name=abc.constants.getString(abc.constants.getMultiname(trait.name_index).name_index);
    if(!name.equals("gotoStartMovie")&&!name.equals("gotoSelectRole"))continue;
    MethodBody body=abc.findBody(((TraitMethodGetterSetter)trait).method_info);
    AVM2Code code=new AVM2Code();
    code.code.add(op(0xd0));code.code.add(op(0x30)); // getlocal0, pushscope
    if(name.equals("gotoStartMovie")){
     code.code.add(op(0x60,abc.constants.getPublicQnameId("PageCfg",true)));
     code.code.add(op(0x4f,abc.constants.getPublicQnameId("gotoMainMenu",true),0));
    }else{
     code.code.add(op(0x60,abc.constants.getPublicQnameId("Main",true)));
     code.code.add(op(0x66,abc.constants.getPublicQnameId("mainMc",true)));
     code.code.add(op(0x4f,abc.constants.getPublicQnameId("showQuickSelector",true),0));
    }
    code.code.add(op(0x47));body.setCode(code);body.max_stack=1;body.max_regs=1;
    body.max_scope_depth=body.init_scope_depth+1;body.exceptions=new ABCException[0];
    ((Tag)container).setModified(true);patched++;System.out.println("Replaced PageCfg."+name);
   }
  }
  if(patched!=2)throw new IllegalStateException("Expected 2 page factories, got "+patched);
  try(OutputStream output=new FileOutputStream(args[1])){swf.saveTo(output);}
 }
}
