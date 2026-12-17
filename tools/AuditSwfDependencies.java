import java.io.*;
import java.util.*;
import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.tags.Tag;
import com.jpexs.decompiler.flash.tags.base.CharacterTag;
public class AuditSwfDependencies {
 public static void main(String[] args) throws Exception {
  SWF swf=new SWF(new FileInputStream(args[0]),false);
  Set<Integer> roots=new TreeSet<>();Set<String> names=new TreeSet<>();
  for(Tag tag:swf.getTags())if(!(tag instanceof CharacterTag))tag.getNeededCharacters(roots,names,swf);
  StringBuilder out=new StringBuilder("{\"roots\":"+roots+",\"edges\":{");boolean first=true;
  for(Map.Entry<Integer,CharacterTag> item:new TreeMap<>(swf.getCharacters(false)).entrySet()){
   Set<Integer> needed=new TreeSet<>();Set<String> classNames=new TreeSet<>();item.getValue().getNeededCharacters(needed,classNames,swf);
   for(String name:classNames){CharacterTag found=swf.getCharacterByClass(name);if(found!=null)needed.add(found.getCharacterId());}
   if(!first)out.append(',');first=false;out.append('"').append(item.getKey()).append("\":").append(needed);
  }
  out.append("}}");try(PrintWriter w=new PrintWriter(args[1])){w.println(out);}
 }
}
