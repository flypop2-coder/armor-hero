import java.io.*;
import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.tags.DefineSpriteTag;
import com.jpexs.decompiler.flash.types.RECT;

/** Registration bounds used by FFDec's sprite PNG exporter. */
public class ExportSpriteBounds {
 public static void main(String[] args)throws Exception {
  SWF swf=new SWF(new FileInputStream(args[0]),false);
  DefineSpriteTag sprite=(DefineSpriteTag)swf.getCharacter(Integer.parseInt(args[1]));
  RECT r=sprite.getRect();
  System.out.println("{\"xMin\":"+r.Xmin+",\"xMax\":"+r.Xmax+",\"yMin\":"+r.Ymin+",\"yMax\":"+r.Ymax+"}");
 }
}
