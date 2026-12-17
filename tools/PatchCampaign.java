import java.io.*;
import java.util.*;
import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.tags.*;
import com.jpexs.decompiler.flash.abc.*;
import com.jpexs.decompiler.flash.abc.avm2.*;
import com.jpexs.decompiler.flash.abc.avm2.instructions.*;
import com.jpexs.decompiler.flash.abc.types.*;
import com.jpexs.decompiler.flash.abc.types.traits.*;

/** Prepend a transition guard, retaining the original method and exception targets. */
public class PatchCampaign {
 static AVM2Instruction op(int code,int... operands){return new AVM2Instruction(0,code,operands);}
 public static void main(String[] args)throws Exception {
  SWF swf=new SWF(new FileInputStream(args[0]),false);int count=0;
  for(ABCContainerTag container:swf.getAbcList()){
   ABC abc=container.getABC();int ci=abc.findClassByName("GameManager");if(ci<0)continue;
   for(Trait trait:abc.class_info.get(ci).static_traits.traits){
    if(!(trait instanceof TraitMethodGetterSetter))continue;
    String name=abc.constants.getString(abc.constants.getMultiname(trait.name_index).name_index);
    if(!name.equals("changeStage")&&!name.equals("gameWin2"))continue;
    MethodBody body=abc.findBody(((TraitMethodGetterSetter)trait).method_info);AVM2Code code=body.getCode();
    List<AVM2Instruction> guard=new ArrayList<>();
    guard.add(op(0x60,abc.constants.getPublicQnameId("DarkCampaign",true)));
    if(name.equals("changeStage")){guard.add(op(0xd1));guard.add(op(0xd2));guard.add(op(0x27));}
    else{int empty=abc.constants.getStringId("",true);guard.add(op(0x2c,empty));guard.add(op(0x2c,empty));guard.add(op(0x26));}
    guard.add(op(0x46,abc.constants.getPublicQnameId("gate",true),3));
    guard.add(op(0x12,1)); // false: skip the one-byte return and execute the original body.
    guard.add(op(0x47));
    // Insert backwards so branch targets from the existing function stay intact.
    for(int i=guard.size()-1;i>=0;i--)code.insertInstruction(0,guard.get(i),false,body);
    body.max_stack=Math.max(body.max_stack,4);body.setCode(code);((Tag)container).setModified(true);count++;
    System.out.println("Guarded GameManager."+name);
   }
  }
  if(count!=2)throw new IllegalStateException("Expected two transition guards: "+count);
  try(OutputStream output=new FileOutputStream(args[1])){swf.saveTo(output);}
 }
}
