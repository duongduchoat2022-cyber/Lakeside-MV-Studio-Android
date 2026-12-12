package vn.lakeside.mvstudio.tests;
import vn.lakeside.mvstudio.core.*;
import vn.lakeside.mvstudio.core.MediaPlan.*;
import java.util.*;
public class CoreTests {
    static int count=0;
    static void ok(boolean pass,String why){ if(!pass)throw new AssertionError(why);count++; }
    static void error(Runnable run,String part){
        try{run.run();throw new AssertionError("Didn't reject: "+part);}
        catch(IllegalArgumentException expected){ok(expected.getMessage().contains(part),expected.getMessage());}
    }
    public static void main(String[]args){
        Song s=new Song("one.mp3",220);
        Clip c=new Clip("one.mp4",10,1280,720);
        c.cropX=0.21;
        Job h=FfmpegPlanner.music(s,Arrays.asList(c),Aspect.H,"logo.png","out.mp4",0,10);
        ok(h.width==1920&&h.height==1080,"16x9 dimensions");
        ok(h.graph.contains("overlay=1724:889"),"logo horizontal position");
        ok(h.graph.contains("crop=1920:1080"),"horizontal fill");
        ok(h.graph.contains("[aout]"),"audio mapped from MP3");
        ok(!h.graph.contains("xfade=transition=fade"),"no unnecessary xfade for one segment");
        ok(!h.args.contains("0:a:0"),"no clip audio");
        Job v=FfmpegPlanner.music(s,Arrays.asList(c),Aspect.V,"logo.png","out.mp4",0,5);
        ok(v.width==1080&&v.height==1920,"vertical dimensions");
        ok(v.graph.contains("overlay=946:1766"),"vertical logo");
        ok(v.graph.contains("crop=1080:1920"),"fixed vertical crop");
        ok(v.graph.contains("crop=1080:1920:0:" )==false,"crop offset not forced to x=0");
        Job shortJob=FfmpegPlanner.music(s,Arrays.asList(c),Aspect.V,"logo.png","short.mp4",75,20);
        ok(shortJob.seconds==20,"short length");
        ok(shortJob.args.contains("75.0000"),"starts at hook time");
        Job multi=FfmpegPlanner.music(s,Arrays.asList(c,c),Aspect.H,"logo.png","multi.mp4",0,25);
        ok(multi.graph.contains("xfade"),"multiple clips has xfade");
        Entry a=new Entry("one.mp4",10,1920,1080),b=new Entry("two.mp4",12,1920,1080);
        a.titlePng="title1.png";a.song="Nhạc số 01";a.showSeconds=10;
        b.titlePng="title2.png";b.singer="An Nhiên";b.showSeconds=8;
        Job coll=FfmpegPlanner.collection(Arrays.asList(a,b),"collection.mp4");
        ok(Math.abs(coll.seconds-21)<0.001,"duration 10+12-1");
        ok(coll.graph.contains("acrossfade=d=1"),"original audio crossfade");
        ok(coll.graph.contains("enable='lt(t,8.0000)'"),"title 8s second song");
        ok(coll.graph.contains("overlay=70:"),"yellow text PNG placement");
        Entry wrong=new Entry("wrong.mp4",12,1080,1920);
        error(()->FfmpegPlanner.collection(Arrays.asList(a,wrong),"o.mp4"),"Không trộn");
        error(()->FfmpegPlanner.collection(Arrays.asList(a),"o.mp4"),"ít nhất");
        c.start=9.5;
        error(()->FfmpegPlanner.music(s,Arrays.asList(c),0,"logo.png","o.mp4",0,5),"quá ngắn");
        ok(HookPicker.bestSecond(new byte[250000],20)>=0,"hook safe on silent audio");
        System.out.println("CORE_TESTS_PASSED="+count);
    }
}
