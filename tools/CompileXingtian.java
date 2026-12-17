import java.io.*;
import java.nio.file.*;
import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.tags.*;
import com.jpexs.decompiler.flash.abc.*;
import com.jpexs.decompiler.flash.abc.avm2.parser.script.*;
import com.jpexs.decompiler.flash.configuration.Configuration;

/** Add only new classes; existing combat bytecode is retained verbatim. */
public class CompileXingtian {
  public static void main(String[] args) throws Exception {
    Configuration.playerLibLocation.set(new File(args[2]).getAbsolutePath());
    SWF.initPlayer();
    SWF swf = new SWF(new FileInputStream(args[0]), false);
    for (int i = 3; i < args.length; i++) {
      String file = args[i];
      DoABC2Tag tag = new DoABC2Tag(swf);
      tag.flags = 1; tag.name = "xingtian/" + new File(file).getName();
      ABC abc = tag.getABC();
      AbcIndexing index = swf.getAbcIndex(); index.selectAbc(abc);
      new ActionScript3Parser(index).addScript(Files.readString(Path.of(file)), file, 0, 0, "ArmorRoot", abc);
      tag.setModified(true);
      int position = 0;
      for (Tag t : swf.getTags()) { if (t instanceof SymbolClassTag) break; position++; }
      swf.addTag(position, tag); index.addAbc(abc);
      System.out.println("Compiled " + new File(file).getName());
    }
    try (OutputStream output = new FileOutputStream(args[1])) { swf.saveTo(output); }
  }
}
