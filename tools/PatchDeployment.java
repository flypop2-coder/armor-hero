import java.io.*;
import java.util.*;
import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.tags.*;
import com.jpexs.decompiler.flash.abc.*;
import com.jpexs.decompiler.flash.abc.avm2.*;
import com.jpexs.decompiler.flash.abc.avm2.instructions.*;
import com.jpexs.decompiler.flash.abc.types.*;
import com.jpexs.decompiler.flash.abc.types.traits.*;

/** Spawn normalization and source-owned grayscale at native visual factories. */
public class PatchDeployment {
 static AVM2Instruction op(int code,int... args){return new AVM2Instruction(0,code,args);}
 static String name(ABC a,int q){return a.constants.getString(a.constants.getMultiname(q).name_index);}
 static int q(ABC a,String n){return a.constants.getPublicQnameId(n,true);}
 static void insert(AVM2Code code,MethodBody body,int at,boolean after,AVM2Instruction... ops){for(int i=ops.length-1;i>=0;i--)code.insertInstruction(at,ops[i],after,body);}
 public static void main(String[] args)throws Exception {
  SWF swf=new SWF(new FileInputStream(args[0]),false);int methods=0,impacts=0;
  Map<String,String> factories=new LinkedHashMap<>();
  factories.put("_core.effLoader.EffLoader","effect");factories.put("_core.effLoader.EffLoader_core","effect");
  factories.put("_core.effLoader.EffLoaderBG","background");factories.put("_core.skObjCommon.SkObjLoader","projectile");
  List<String> classes=new ArrayList<>(factories.keySet());classes.add("GameMain");classes.add("_core.role.HurtControl");classes.add("shadows.Shadows");
  for(String cls:classes)for(ABCContainerTag container:swf.getAbcList()){
   ABC a=container.getABC();int ci=a.findClassByName(cls);if(ci<0)continue;
   int hurtObj=0;for(Trait t:a.instance_info.get(ci).instance_traits.traits)if(name(a,t.name_index).equals("hurtObj"))hurtObj=t.name_index;
   for(Trait t:a.instance_info.get(ci).instance_traits.traits){
    if(!(t instanceof TraitMethodGetterSetter))continue;String n=name(a,t.name_index);
    String expected=cls.equals("GameMain")?"addEnemy":cls.equals("_core.role.HurtControl")?"showHitFire":cls.equals("shadows.Shadows")?"init":"addObj";
    if(!n.equals(expected))continue;
    MethodBody body=a.findBody(((TraitMethodGetterSetter)t).method_info);AVM2Code code=body.getCode();
    if(cls.equals("GameMain")){
     insert(code,body,0,false,
      op(0x60,q(a,"DarkCampaign")),op(0xd1),op(0xd2),op(0x46,q(a,"enemySpawnX"),2),op(0xd6),
      op(0x60,q(a,"DarkCampaign")),op(0xd1),op(0x62,4),op(0x46,q(a,"enemySpawnDirection"),2),op(0x63,4));
    }else if(cls.equals("shadows.Shadows")){
     // Covers direct native combo/dodge calls as well as timeline callbacks.
     insert(code,body,0,false,op(0x60,q(a,"DarkVisual")),op(0xd0),op(0x4f,q(a,"trail"),1));
    }else if(cls.equals("_core.role.HurtControl")){
     if(hurtObj==0)throw new IllegalStateException("Missing native hurtObj");
     for(int i=code.code.size()-1;i>=0;i--){AVM2Instruction ins=code.code.get(i);
      if(ins.definition.instructionCode==0x46&&name(a,ins.operands[0]).equals("addObj")){
       insert(code,body,i+1,true,op(0x60,q(a,"DarkVisual")),op(0x2b),op(0xd0),op(0x66,hurtObj),op(0x66,q(a,"area")),op(0x46,q(a,"impact"),2));impacts++;
      }
     }
    }else{
     for(int i=code.code.size()-1;i>=0;i--)if(code.code.get(i).definition.instructionCode==0x48)
      insert(code,body,i,false,op(0x60,q(a,"DarkVisual")),op(0x2b),op(0x46,q(a,factories.get(cls)),1));
    }
    body.max_stack+=4;body.setCode(code);((Tag)container).setModified(true);methods++;
    System.out.println("Patched "+cls+"."+n);
   }
  }
  if(methods!=7||impacts!=2)throw new IllegalStateException("Expected 7 methods / 2 impact factories; got "+methods+" / "+impacts);
  try(OutputStream out=new FileOutputStream(args[1])){swf.saveTo(out);}
 }
}
