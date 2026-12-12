
package vn.lakeside.mvstudio.tests;
import vn.lakeside.mvstudio.core.*;
import vn.lakeside.mvstudio.core.MediaPlan.*;
import java.util.*;
import java.util.Base64;
public final class ExtendedPlannerCli {
  public static void main(String[] args) throws Exception {
    if (!"MULTI".equals(args[0])) throw new IllegalArgumentException("MULTI only");
    int aspect=Integer.parseInt(args[1]);
    String logo=args[2],song=args[3],out=args[4];
    double length=Double.parseDouble(args[5]);
    ArrayList<Clip> clips=new ArrayList<>();
    for(int i=6;i+3<args.length;i+=4){
      Clip c=new Clip(args[i],Double.parseDouble(args[i+1]),Integer.parseInt(args[i+2]),Integer.parseInt(args[i+3]));
      c.speed=1; clips.add(c);
    }
    Job j=FfmpegPlanner.music(new Song(song,13.032),clips,aspect,logo,out,0,length);
    for(String a:j.args)System.out.println(Base64.getEncoder().encodeToString(a.getBytes("UTF-8")));
  }
}
