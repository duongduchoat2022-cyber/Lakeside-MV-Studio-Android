package vn.lakeside.mvstudio.tests;
import vn.lakeside.mvstudio.core.*;
import vn.lakeside.mvstudio.core.MediaPlan.*;
import java.util.*;
public class FastCycleTests {
 static int pass=0;
 static void ok(boolean x,String why){if(!x)throw new AssertionError(why);pass++;}
 static void fail(Runnable fn){try{fn.run();throw new AssertionError("Expected rejection");}
   catch(IllegalArgumentException good){pass++;}}
 public static void main(String[] args){
  Song s=new Song("/a/1.mp3",160);
  Song s2=new Song("/a/2.mp3",145);
  Clip a=new Clip("/b/1.mp4",10,1280,720);
  Clip b=new Clip("/b/2.mp4",10,1280,720);
  Job cycle=FfmpegPlanner.seamlessCycle(Arrays.asList(a),Aspect.H,"logo.png","loop.mp4");
  ok(cycle.width==1920&&cycle.height==1080,"16:9 dimensions");
  ok(Math.abs(cycle.seconds-19)<1e-6,"0.5x 10s -> 19s seamless cycle");
  ok(cycle.graph.contains("split=3"),"three-way segments");
  ok(cycle.graph.contains("xfade=transition=fade"),"loop seam dissolve");
  ok(cycle.graph.contains("concat=n=2"),"single clip cycle concat");
  ok(cycle.graph.contains("overlay=1724:889"),"static original logo position");
  ok(cycle.args.indexOf("-i")>=0,"has source input");
  ok(cycle.args.contains("-an"),"cycle strips original video sound");
  ok(cycle.args.contains("libx264"),"h264 encoder");
  ok(cycle.args.contains("9.8M"),"video target bitrate");
  Job multi=FfmpegPlanner.seamlessCycle(Arrays.asList(a,b),Aspect.V,"logo.png","loopv.mp4");
  ok(multi.width==1080&&multi.height==1920,"9:16 dimensions");
  ok(Math.abs(multi.seconds-38)<1e-6,"2 clips 0.5x loop cycle");
  ok(multi.graph.contains("concat=n=4"),"two clips seamless cycle");
  ok(multi.graph.contains("[tail0][head1]"),"transition a->b");
  ok(multi.graph.contains("[tail1][head0]"),"transition b->a wrap");
  ok(multi.graph.contains("overlay=946:1766"),"portrait logo position");
  ok(multi.args.stream().filter(x->x.equals("/b/1.mp4")).count()==1,"no repeated input decoder");
  Job mux=FfmpegPlanner.muxSeamlessCycle(s,Aspect.H,"loop.mp4","out.mp4",0,0);
  ok(mux.args.contains("-stream_loop"),"demuxer loop");
  ok(mux.args.contains("copy"),"video stream copy");
  ok(mux.args.contains("/a/1.mp3"),"original MP3 source");
  ok(mux.args.contains("1:a:0"),"audio from MP3 input");
  ok(mux.args.contains("256k"),"AAC 256k target");
  ok(Math.abs(mux.seconds-160)<1e-6,"full song duration");
  Job shortJob=FfmpegPlanner.muxSeamlessCycle(s,Aspect.V,"loopv.mp4","short.mp4",5,20);
  ok(Math.abs(shortJob.seconds-20)<1e-6,"shorts duration");
  fail(()->FfmpegPlanner.seamlessCycle(new ArrayList<>(),Aspect.H,"logo.png","loop.mp4"));
  fail(()->FfmpegPlanner.seamlessCycle(Arrays.asList(a),Aspect.H,"","loop.mp4"));
  Clip tooShort=new Clip("short.mp4",1,1280,720);tooShort.speed=1;
  fail(()->FfmpegPlanner.seamlessCycle(Arrays.asList(tooShort),Aspect.H,"logo.png","loop.mp4"));
  fail(()->FfmpegPlanner.muxSeamlessCycle(s,Aspect.H,"cycle.mp4","out.mp4",999,0));
  Map<String,String> map=new HashMap<>();
  PairingPolicy.fillDefaults(Arrays.asList(s,s2),Arrays.asList(a,b),map);
  ok(a.path.equals(map.get(s.path))&&b.path.equals(map.get(s2.path)),"default 1:1 pairs");
  ok(PairingPolicy.validate(Arrays.asList(s,s2),Arrays.asList(a,b),map)==null,"valid pairs");
  map.put(s2.path,a.path);
  ok(PairingPolicy.validate(Arrays.asList(s,s2),Arrays.asList(a,b),map)!=null,"duplicate MP4 rejected");
  map.put(s2.path,b.path);map.remove(s.path);
  ok(PairingPolicy.validate(Arrays.asList(s,s2),Arrays.asList(a,b),map)!=null,"missing pairing rejected");
  ok(PairingPolicy.validate(Arrays.asList(s,s2),Arrays.asList(a),map)!=null,"size mismatch rejected");
  ok("EXIT_CONFIRM".equals(NavigationPolicy.back("HOME")),"home back confirms exit");
  ok("MUSIC".equals(NavigationPolicy.back("TIMELINE")),"timeline back to music");
  ok("HOME".equals(NavigationPolicy.back("PAIRS")),"pair back to home");
  ok("HOME".equals(NavigationPolicy.back("SETTINGS")),"settings back to home");
  System.out.println("FAST_CYCLE_PAIR_AND_NAV_TESTS_PASSED="+pass);
 }
}
