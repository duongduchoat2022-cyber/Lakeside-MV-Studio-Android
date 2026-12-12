package vn.lakeside.mvstudio.tests;
import vn.lakeside.mvstudio.core.*;
import vn.lakeside.mvstudio.core.MediaPlan.*;
import java.util.*;
import java.util.Base64;
public class PlannerCli {
  public static void main(String[]args) throws Exception {
    // MUSIC video.mp4 source-duration width height speed audio.mp3 audio-duration logo.png output.mp4 aspect start length
    // COLL videoA.mp4 durationA videoB.mp4 durationB titleA.png titleB.png output.mp4 aspect
    Job j;
    if("MAIN".equals(args[0])){
        Job x=FfmpegPlanner.mainExact(args[1],Double.parseDouble(args[2]),
            Double.parseDouble(args[3]),Integer.parseInt(args[4]),args[5]);
        for(String a:x.args)System.out.println(Base64.getEncoder().encodeToString(a.getBytes("UTF-8")));
        return;
    }
    if("FINAL".equals(args[0])){
        Job x=FfmpegPlanner.concatEncode(args[1],Double.parseDouble(args[2]),
            Integer.parseInt(args[3]),args[4]);
        for(String a:x.args)System.out.println(Base64.getEncoder().encodeToString(a.getBytes("UTF-8")));
        return;
    }
    if("TRIM".equals(args[0])){
        for(String x:FfmpegPlanner.trimCopy(args[1],Double.parseDouble(args[2]),
            Double.parseDouble(args[3]),args[4]))
            System.out.println(Base64.getEncoder().encodeToString(x.getBytes("UTF-8")));
        return;
    }
    if("CONCAT".equals(args[0])){
        for(String x:FfmpegPlanner.concatCopy(args[1],args[2]))
            System.out.println(Base64.getEncoder().encodeToString(x.getBytes("UTF-8")));
        return;
    }
    if("NORMALIZE".equals(args[0])){
        Entry e=new Entry(args[1],Double.parseDouble(args[2]),
            Integer.parseInt(args[3]),Integer.parseInt(args[4]));
        e.singer="An Nhiên & Thiên Lạc";e.song="Bài thử";e.poem="Hồ Xuân Hương";
        e.titlePng=args[5];e.showSeconds=2.0;
        j=FfmpegPlanner.normalize(e,e.aspect(),args[6]);
    }else if("TRANS".equals(args[0])){
        j=FfmpegPlanner.transition(args[1],Double.parseDouble(args[2]),
            args[3],Integer.parseInt(args[4]),args[5]);
    }else if("MUSIC".equals(args[0])){
        Clip c=new Clip(args[1],Double.parseDouble(args[2]),Integer.parseInt(args[3]),Integer.parseInt(args[4]));
        c.speed=Double.parseDouble(args[5]);
        Song s=new Song(args[6],Double.parseDouble(args[7]));
        j=FfmpegPlanner.music(s,Arrays.asList(c),
            Integer.parseInt(args[10]),args[8],args[9],
            Double.parseDouble(args[11]),Double.parseDouble(args[12]));
    } else if("COLLN".equals(args[0])){
        int aspect=Integer.parseInt(args[1]);
        int w=Aspect.width(aspect),h=Aspect.height(aspect);
        java.util.ArrayList<Entry> list=new java.util.ArrayList<>();
        for(int i=4;i<args.length;i+=2){
           Entry e=new Entry(args[i],Double.parseDouble(args[i+1]),w,h);
           e.singer="An Nhiên & Thiên Lạc";e.song="Bài số "+list.size();e.poem="Hồ Xuân Hương";
           e.titlePng=args[3];e.showSeconds=2.0;list.add(e);
        }
        j=FfmpegPlanner.collection(list,args[2]);
    } else {
        int aspect=Integer.parseInt(args[8]);
        int w=Aspect.width(aspect),h=Aspect.height(aspect);
        Entry a=new Entry(args[1],Double.parseDouble(args[2]),w,h);
        Entry b=new Entry(args[3],Double.parseDouble(args[4]),w,h);
        a.singer="An Nhiên & Thiên Lạc";a.song="Bài 01";a.poem="Hồ Xuân Hương";
        a.showSeconds=2.0;a.titlePng=args[5];
        b.singer="An Nhiên & Thiên Lạc";b.song="Bài 02";b.poem="Hồ Xuân Hương";
        b.showSeconds=2.0;b.titlePng=args[6];
        j=FfmpegPlanner.collection(Arrays.asList(a,b),args[7]);
    }
    for(String a:j.args)System.out.println(Base64.getEncoder().encodeToString(a.getBytes("UTF-8")));
  }
}
