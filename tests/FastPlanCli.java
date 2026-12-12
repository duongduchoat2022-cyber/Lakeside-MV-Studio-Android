package vn.lakeside.mvstudio.tests;
import vn.lakeside.mvstudio.core.*;
import vn.lakeside.mvstudio.core.MediaPlan.*;
import java.util.*;
import java.util.Base64;
public class FastPlanCli {
 public static void main(String[]args)throws Exception {
   Job j;
   if("CYCLE2".equals(args[0])){
     Clip c=new Clip(args[1],Double.parseDouble(args[2]),Integer.parseInt(args[3]),Integer.parseInt(args[4]));
     c.speed=Double.parseDouble(args[5]);
     Clip d=new Clip(args[1],Double.parseDouble(args[2]),Integer.parseInt(args[3]),Integer.parseInt(args[4]));
     d.speed=Double.parseDouble(args[5]);
     j=FfmpegPlanner.seamlessCycle(Arrays.asList(c,d),Integer.parseInt(args[6]),args[7],args[8]);
   } else if("CYCLE".equals(args[0])){
     Clip c=new Clip(args[1],Double.parseDouble(args[2]),Integer.parseInt(args[3]),Integer.parseInt(args[4]));
     c.speed=Double.parseDouble(args[5]);
     j=FfmpegPlanner.seamlessCycle(Arrays.asList(c),Integer.parseInt(args[6]),args[7],args[8]);
   } else {
     Song song=new Song(args[1],Double.parseDouble(args[2]));
     double start=args.length>=7?Double.parseDouble(args[6]):0;
     double length=args.length>=8?Double.parseDouble(args[7]):0;
     j=FfmpegPlanner.muxSeamlessCycle(song,Integer.parseInt(args[3]),args[4],args[5],start,length);
   }
   for(String v:j.args)System.out.println(Base64.getEncoder().encodeToString(v.getBytes("UTF-8")));
 }
}
