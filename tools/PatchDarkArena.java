import java.io.*;
import java.util.*;
import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.tags.*;
import com.jpexs.decompiler.flash.abc.*;
import com.jpexs.decompiler.flash.abc.avm2.*;
import com.jpexs.decompiler.flash.abc.avm2.instructions.*;
import com.jpexs.decompiler.flash.abc.types.*;
import com.jpexs.decompiler.flash.abc.types.traits.*;

/** Reject native monster spawns before construction during dark encounters. */
public class PatchDarkArena {
 static AVM2Instruction op(int code,int... operands){return new AVM2Instruction(0,code,operands);}
 public static void main(String[] args)throws Exception {
  SWF swf=new SWF(new FileInputStream(args[0]),false);int count=0;
  String[][] targets={{"GameMain","addEnemy","argument"},{"comp.AddEnemy","doAdd","property"},{"levelObjects.LevelManager","nextPart","wave"}};
  for(String[] target:targets)for(ABCContainerTag container:swf.getAbcList()){
   ABC abc=container.getABC();int ci=abc.findClassByName(target[0]);if(ci<0)continue;
   for(Trait trait:abc.instance_info.get(ci).instance_traits.traits){
    if(!(trait instanceof TraitMethodGetterSetter))continue;
    String name=abc.constants.getString(abc.constants.getMultiname(trait.name_index).name_index);
    if(!name.equals(target[1]))continue;
    MethodBody body=abc.findBody(((TraitMethodGetterSetter)trait).method_info);AVM2Code code=body.getCode();
    List<AVM2Instruction> guard=new ArrayList<>();
    guard.add(op(0x60,abc.constants.getPublicQnameId("DarkCampaign",true)));
    boolean wave=target[2].equals("wave");
    if(!wave){
     if(target[2].equals("argument"))guard.add(op(0xd1));
     else {guard.add(op(0xd0));guard.add(op(0x66,abc.constants.getPublicQnameId("enemy",true)));}
    }
    guard.add(op(0x46,abc.constants.getPublicQnameId(wave?"onlyDark":"blockEnemy",true),wave?0:1));
    guard.add(op(0x12,wave?1:2));
    if(wave)guard.add(op(0x47));else{guard.add(op(0x20));guard.add(op(0x48));}
    for(int i=guard.size()-1;i>=0;i--)code.insertInstruction(0,guard.get(i),false,body);
    body.max_stack=Math.max(body.max_stack,3);body.setCode(code);((Tag)container).setModified(true);count++;
    System.out.println("Guarded "+target[0]+"."+name);
   }
  }
  if(count!=3)throw new IllegalStateException("Expected three native monster guards: "+count);
  try(OutputStream output=new FileOutputStream(args[1])){swf.saveTo(output);}
 }
}
