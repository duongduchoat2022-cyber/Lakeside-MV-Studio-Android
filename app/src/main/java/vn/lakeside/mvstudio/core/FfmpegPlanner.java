package vn.lakeside.mvstudio.core;

import java.util.*;
import static vn.lakeside.mvstudio.core.MediaPlan.*;

public final class FfmpegPlanner {
    private FfmpegPlanner(){}
    private static final java.util.Locale US=java.util.Locale.US;
    static String n(double x){return String.format(US,"%.4f",x);}
    static void add(List<String> dst, String... args){Collections.addAll(dst,args);}
    static String enc(String output){return output;}
    static void encode(List<String> a, String dest, double length) {
        add(a,"-map","[vout]","-map","[aout]","-t",n(length),
            "-c:v","libx264","-preset","veryfast","-pix_fmt","yuv420p",
            "-r","30","-fps_mode","cfr","-g","30","-keyint_min","30","-sc_threshold","0","-b:v","9.8M","-minrate","9.8M",
            "-maxrate","9.8M","-bufsize","3M","-x264-params",
            "nal-hrd=cbr:filler=1:force-cfr=1","-c:a","aac","-b:a","256k",
            "-ar","48000","-ac","2","-movflags","+faststart","-f","mp4",dest);
    }
    private static class Geo {
        int fw,fh,px,py,zoom;
        Geo(Clip c,int w,int h){
            zoom=c.zoomPercent;
            if(zoom<50||zoom>180)throw new IllegalArgumentException("Zoom phải từ 50 đến 180%");
            double factor=Math.max((double)w/c.width,(double)h/c.height)*zoom/100.;
            fw=2*(int)Math.ceil(c.width*factor/2);fh=2*(int)Math.ceil(c.height*factor/2);
            if(zoom>=100){
                px=(int)Math.round((w-fw)*Math.min(1,Math.max(0,c.cropX)));
                py=(int)Math.round((h-fh)*Math.min(1,Math.max(0,c.cropY)));
            }else{px=(w-fw)/2;py=(h-fh)/2;}
        }
    }
    /**
     * Source audio is discarded completely. For multiple (possibly repeated) segments,
     * the image is slowed, crossfaded and carried until the end of original MP3.
     */
    public static Job music(Song song,List<Clip> chosen,int aspect,String logo,String dest,double start,double length) {
        if(song==null||song.path==null||song.duration<=0)throw new IllegalArgumentException("Thiếu MP3.");
        if(chosen==null||chosen.isEmpty())throw new IllegalArgumentException("Thiếu MP4.");
        if(logo==null||logo.isEmpty())throw new IllegalArgumentException("Thiếu logo PNG đã duyệt.");
        if(start<0||start>=song.duration)throw new IllegalArgumentException("Điểm bắt đầu nhạc không hợp lệ.");
        double wanted=length>0?Math.min(length,song.duration-start):song.duration-start;
        if(wanted<=0)throw new IllegalArgumentException("Độ dài nhạc phải dương.");
        int w=Aspect.width(aspect),h=Aspect.height(aspect);
        List<Clip> segments=new ArrayList<>();
        double t=0;
        while(t<wanted+1.1){
            for(Clip c:chosen){
                if(c.path==null||c.duration<=0||c.width<=0||c.height<=0)
                    throw new IllegalArgumentException("Thiếu metadata MP4.");
                if(c.start<0||c.end>c.duration+0.05||c.end<=c.start||c.speed<0.2||c.speed>2.0)
                    throw new IllegalArgumentException("Đoạn cắt hoặc tốc độ không hợp lệ: "+c.displayName);
                if(c.played()<2.1)throw new IllegalArgumentException("Phân cảnh quá ngắn cho chuyển cảnh 1 giây.");
                segments.add(c.copy());
                t+=c.played()-(segments.size()>1?1:0);
                if(t>=wanted+1.1)break;
                if(segments.size()>=120)throw new IllegalArgumentException("Quá 120 phân cảnh/chu kỳ. Hãy chọn đoạn dài hơn.");
            }
        }
        Job j=new Job();j.width=w;j.height=h;j.seconds=wanted;j.name="MV";
        List<String>a=j.args;add(a,"-hide_banner","-nostdin","-y","-loglevel","error");
        for(Clip c:segments)add(a,"-i",c.path);
        int logoIdx=segments.size(), musicIdx=logoIdx+1;
        add(a,"-loop","1","-i",logo,"-ss",n(start),"-i",song.path);
        List<String>g=new ArrayList<>();
        for(int i=0;i<segments.size();i++){
            Clip c=segments.get(i),unused=null;Geo d=new Geo(c,w,h);
            String pre="["+i+":v]trim=start="+n(c.start)+":duration="+n(c.end-c.start)
                    +",setpts=(PTS-STARTPTS)/"+n(c.speed)+",fps=30,"
                    +"tpad=stop_mode=clone:stop_duration=0.2,trim=duration="+n(c.played())+",setpts=PTS-STARTPTS,";
            if(c.zoomPercent>=100){
                g.add(pre+"scale="+d.fw+":"+d.fh+":flags=lanczos,"+
                    "crop="+w+":"+h+":"+(-d.px)+":"+(-d.py)+":exact=1,"+
                    "setsar=1,format=yuv420p,settb=AVTB,setpts=N/(30*TB),fps=30[v"+i+"]");
            }else{
                g.add(pre+"split=2[fg"+i+"][bgin"+i+"]");
                g.add("[bgin"+i+"]scale="+w+":"+h+":force_original_aspect_ratio=increase,crop="
                    +w+":"+h+",gblur=sigma=12,format=yuv420p[bg"+i+"]");
                g.add("[fg"+i+"]scale="+d.fw+":"+d.fh+",format=yuv420p[fo"+i+"]");
                g.add("[bg"+i+"][fo"+i+"]overlay="+d.px+":"+d.py+
                    ":format=auto,format=yuv420p,setsar=1,settb=AVTB,setpts=N/(30*TB),fps=30[v"+i+"]");
            }
        }
        String last="v0";double elapsed=segments.get(0).played();
        for(int i=1;i<segments.size();i++){
            String next="vx"+i;
            g.add("["+last+"][v"+i+"]xfade=transition=fade:duration=1:offset="+n(elapsed-1)+"["+next+"]");
            last=next;elapsed+=segments.get(i).played()-1;
        }
        // Approved original logo, single overlay for entire output.
        Clip logoClip=chosen.get(0);
        double logoPct=aspect==Aspect.H?logoClip.logoPctH:logoClip.logoPctV;
        int logoSize=(int)Math.round(w*logoPct/100.0);
        logoSize=Math.max(16,Math.min(w/3,logoSize));
        int logoX=aspect==Aspect.H?logoClip.logoXH:logoClip.logoXV;
        int logoY=aspect==Aspect.H?logoClip.logoYH:logoClip.logoYV;
        logoX=Math.max(0,Math.min(w-logoSize,logoX));
        logoY=Math.max(0,Math.min(h-logoSize,logoY));
        g.add("["+logoIdx+":v]scale="+logoSize+":"+logoSize+",format=rgba[logo]");
        g.add("["+last+"][logo]overlay="+logoX+":"+logoY+
            ":shortest=1:format=auto,format=yuv420p[vout]");
        g.add("["+musicIdx+":a:0]aresample=48000,aformat=sample_rates=48000:channel_layouts=stereo,"
            +"atrim=duration="+n(wanted)+",asetpts=PTS-STARTPTS[aout]");
        j.graph=String.join(";\n",g);
        add(a,"-filter_complex",j.graph);
        encode(a,dest,wanted);
        return j;
    }

    /**
     * Optimized MV path: encode ONE seamless visual cycle, then stream-loop/copy it
     * while muxing the untouched-tempo source MP3. Only one video source decoder
     * per selected clip is needed, rather than N decoders per full song.
     *
     * Within a cycle each source contributes clip[1s .. end-1s], followed by a
     * one-second dissolve from its tail into the next clip's first second.
     * The final dissolve reaches the initial frame of clip 0 at t=1s, so the
     * next cycle begins with the same image. This avoids a hard seam.
     */
    public static Job seamlessCycle(List<Clip> chosen,int aspect,String logo,String dest){
        if(chosen==null||chosen.isEmpty())throw new IllegalArgumentException("Thiếu clip nguồn.");
        if(chosen.size()>40)throw new IllegalArgumentException("Tối đa 40 clip trong một chu kỳ.");
        if(logo==null||logo.isEmpty())throw new IllegalArgumentException("Thiếu logo PNG gốc.");
        int w=Aspect.width(aspect),h=Aspect.height(aspect);
        Job j=new Job();j.name="FAST_SEAMLESS_CYCLE";j.width=w;j.height=h;
        List<String>a=j.args,g=new ArrayList<>();
        add(a,"-hide_banner","-nostdin","-y","-loglevel","error");
        double seconds=0;
        for(Clip c:chosen){
            if(c.path==null||c.width<=0||c.height<=0||c.duration<=0)
                throw new IllegalArgumentException("Clip không hợp lệ.");
            if(c.start<0||c.end>c.duration+0.05||c.end<=c.start||c.speed<0.2||c.speed>2)
                throw new IllegalArgumentException("Sai thời gian hoặc tốc độ "+c.displayName);
            if(c.played()<=2.1)throw new IllegalArgumentException("Clip phải dài hơn 2,1 giây sau giảm tốc.");
            add(a,"-i",c.path);
            seconds+=c.played()-1;
        }
        int logoIdx=chosen.size();
        add(a,"-loop","1","-i",logo);
        for(int i=0;i<chosen.size();i++){
            Clip c=chosen.get(i);Geo d=new Geo(c,w,h);
            String src="["+i+":v:0]trim=start="+n(c.start)+":duration="+n(c.end-c.start)
                +",setpts=(PTS-STARTPTS)/"+n(c.speed)+",fps=30,"
                +"tpad=stop_mode=clone:stop_duration=0.2,"
                +"trim=duration="+n(c.played())+",setpts=PTS-STARTPTS,";
            if(c.zoomPercent>=100){
                g.add(src+"scale="+d.fw+":"+d.fh+":flags=lanczos,"
                    +"crop="+w+":"+h+":"+(-d.px)+":"+(-d.py)+":exact=1,"
                    +"setsar=1,format=yuv420p,fps=30[prepared"+i+"]");
            }else{
                g.add(src+"split=2[fg"+i+"][bgin"+i+"]");
                g.add("[bgin"+i+"]scale="+w+":"+h+
                    ":force_original_aspect_ratio=increase,crop="+w+":"+h+
                    ",gblur=sigma=12,format=yuv420p[bg"+i+"]");
                g.add("[fg"+i+"]scale="+d.fw+":"+d.fh+
                    ",format=yuv420p[fgdone"+i+"]");
                g.add("[bg"+i+"][fgdone"+i+"]overlay="+d.px+":"+d.py+
                    ":format=auto,format=yuv420p,setsar=1,fps=30[prepared"+i+"]");
            }
            double played=c.played();
            g.add("[prepared"+i+"]split=3[mainraw"+i+"][tailraw"+i+"][headraw"+i+"]");
            g.add("[mainraw"+i+"]trim=start=1:duration="+n(played-2)+
                ",setpts=PTS-STARTPTS,fps=30[main"+i+"]");
            g.add("[tailraw"+i+"]trim=start="+n(played-1)+
                ":duration=1,setpts=PTS-STARTPTS,fps=30[tail"+i+"]");
            g.add("[headraw"+i+"]trim=start=0:duration=1,"+
                "setpts=PTS-STARTPTS,fps=30[head"+i+"]");
        }
        for(int i=0;i<chosen.size();i++){
            int next=(i+1)%chosen.size();
            g.add("[tail"+i+"][head"+next+"]xfade=transition=fade:"+
                "duration=1:offset=0[fade"+i+"]");
        }
        StringBuilder concat=new StringBuilder();
        for(int i=0;i<chosen.size();i++)
            concat.append("[main").append(i).append("][fade").append(i).append("]");
        g.add(concat+"concat=n="+(chosen.size()*2)+":v=1:a=0[cycle]");
        Clip first=chosen.get(0);
        double pct=aspect==Aspect.H?first.logoPctH:first.logoPctV;
        int logoSize=Math.max(16,Math.min(w/3,(int)Math.round(w*pct/100.0)));
        int lx=aspect==Aspect.H?first.logoXH:first.logoXV;
        int ly=aspect==Aspect.H?first.logoYH:first.logoYV;
        lx=Math.max(0,Math.min(w-logoSize,lx));
        ly=Math.max(0,Math.min(h-logoSize,ly));
        g.add("["+logoIdx+":v]scale="+logoSize+":"+logoSize+",format=rgba[logo]");
        g.add("[cycle][logo]overlay="+lx+":"+ly+
            ":shortest=1:format=auto,format=yuv420p[vout]");
        j.graph=String.join(";\n",g);
        j.seconds=seconds;
        add(a,"-filter_complex",j.graph,
            "-map","[vout]","-an","-t",n(seconds),
            "-c:v","libx264","-preset","veryfast","-pix_fmt","yuv420p",
            "-r","30","-fps_mode","cfr","-g","30","-keyint_min","30",
            "-sc_threshold","0","-b:v","9.8M","-minrate","9.8M",
            "-maxrate","9.8M","-bufsize","3M","-x264-params",
            "nal-hrd=cbr:filler=1:force-cfr=1",
            "-movflags","+faststart","-f","mp4",dest);
        return j;
    }
    public static Job muxSeamlessCycle(Song song,int aspect,String cycle,String dest,
                                       double start,double length){
        if(song==null||song.path==null||song.duration<=0)
            throw new IllegalArgumentException("Thiếu MP3.");
        if(start<0||start>=song.duration)
            throw new IllegalArgumentException("Thời điểm bắt đầu nhạc không hợp lệ.");
        double wanted=length>0?Math.min(length,song.duration-start):song.duration-start;
        Job j=new Job();j.name="FAST_MV_MUX";j.seconds=wanted;
        j.width=Aspect.width(aspect);j.height=Aspect.height(aspect);
        add(j.args,"-hide_banner","-nostdin","-y","-loglevel","error",
            "-stream_loop","-1","-i",cycle,
            "-ss",n(start),"-i",song.path,
            "-t",n(wanted),"-map","0:v:0","-map","1:a:0",
            "-c:v","copy","-c:a","aac","-b:a","256k",
            "-ar","48000","-ac","2","-movflags","+faststart",
            "-f","mp4",dest);
        return j;
    }
    /**
     * Keeps the original MV audio; audio follows the same 1s overlap as video.
     * The title images are optional transparent PNG overlays produced by Android Canvas.
     */
    public static Job collection(List<Entry> items,String dest){
        if(items==null||items.size()<2)throw new IllegalArgumentException("Chọn ít nhất 2 MV.");
        int aspect=items.get(0).aspect(),w=Aspect.width(aspect),h=Aspect.height(aspect);
        Job j=new Job();j.width=w;j.height=h;j.name="COLLECTION";
        List<String>a=j.args,g=new ArrayList<>();
        add(a,"-hide_banner","-nostdin","-y","-loglevel","error");
        for(Entry e:items){
            if(e.aspect()!=aspect)throw new IllegalArgumentException("Không trộn MV ngang và dọc.");
            if(e.duration<=1.3)throw new IllegalArgumentException("MV quá ngắn (< 1,3 giây).");
            add(a,"-i",e.path);
        }
        int[] titleIdx=new int[items.size()];
        Arrays.fill(titleIdx,-1);
        int idx=items.size();
        for(int i=0;i<items.size();i++){
            Entry e=items.get(i);
            if(e.titlePng!=null&&!e.titlePng.isEmpty()&&e.showSeconds>0){
                titleIdx[i]=idx++;add(a,"-loop","1","-i",e.titlePng);
            }
        }
        double elapsed=items.get(0).duration;
        for(int i=0;i<items.size();i++){
            Entry e=items.get(i);
            String pre="["+i+":v:0]fps=30,scale="+w+":"+h+
                ":force_original_aspect_ratio=decrease,pad="+w+":"+h+
                ":(ow-iw)/2:(oh-ih)/2,setsar=1,format=yuv420p,"+
                "tpad=stop_mode=clone:stop_duration=0.2,trim=duration="+n(e.duration)+
                ",setpts=PTS-STARTPTS";
            if(titleIdx[i]>=0){
                g.add(pre+"[b"+i+"]");
                int left=aspect==Aspect.H?70:42, bottom=aspect==Aspect.H?31:56;
                int rows=(e.singer.isEmpty()?0:1)+(e.song.isEmpty()?0:1)+(e.poem.isEmpty()?0:1);
                int pitch=aspect==Aspect.H?47:40;
                // Title PNG canvas is rows*pitch px high. Overlay positioned at equivalent V5.3.2 y.
                int y=h-bottom-rows*pitch;
                g.add("["+titleIdx[i]+":v]format=rgba[t"+i+"]");
                g.add("[b"+i+"][t"+i+"]overlay="+left+":"+y+
                    ":shortest=0:enable='lt(t,"+n(Math.min(e.duration,e.showSeconds))+")',"+
                    "format=yuv420p,fps=30,settb=AVTB,setpts=N/(30*TB),fps=30[v"+i+"]");
            }else g.add(pre+",settb=AVTB,setpts=N/(30*TB),fps=30[v"+i+"]");
            g.add("["+i+":a:0]aresample=async=1:first_pts=0,"+
                "aformat=sample_rates=48000:channel_layouts=stereo,apad,"+
                "atrim=duration="+n(e.duration)+",asetpts=PTS-STARTPTS[a"+i+"]");
        }
        String vl="v0",al="a0";
        for(int i=1;i<items.size();i++){
            String vn="vx"+i,an="ax"+i;
            g.add("["+vl+"][v"+i+"]xfade=transition=fade:duration=1:offset="+n(elapsed-1)+"["+vn+"]");
            g.add("["+al+"][a"+i+"]acrossfade=d=1:c1=tri:c2=tri["+an+"]");
            elapsed+=items.get(i).duration-1;
            vl=vn;al=an;
        }
        g.add("["+vl+"]format=yuv420p[vout]");
        g.add("["+al+"]anull[aout]");
        j.seconds=elapsed;
        j.graph=String.join(";\n",g);
        add(a,"-filter_complex",j.graph);
        encode(a,dest,elapsed);
        return j;
    }

    /** Independent item normalization. Only ONE original video is decoded in this step. */
    public static Job normalize(Entry e,int aspect,String dest) {
        if(e.aspect()!=aspect)throw new IllegalArgumentException("Tỷ lệ MV không đồng nhất.");
        Job j=new Job();j.width=Aspect.width(aspect);j.height=Aspect.height(aspect);
        j.seconds=e.duration;j.name="NORMALIZE";
        List<String> a=j.args,g=new ArrayList<>();
        add(a,"-hide_banner","-nostdin","-y","-loglevel","error","-threads","2","-i",e.path);
        boolean title=e.titlePng!=null&&!e.titlePng.isEmpty()&&e.showSeconds>0;
        if(title)add(a,"-loop","1","-i",e.titlePng);
        String pre="[0:v:0]fps=30,scale="+j.width+":"+j.height+
            ":force_original_aspect_ratio=decrease,pad="+j.width+":"+j.height+
            ":(ow-iw)/2:(oh-ih)/2,setsar=1,format=yuv420p,"+
            "tpad=stop_mode=clone:stop_duration=0.2,trim=duration="+n(e.duration)+
            ",setpts=PTS-STARTPTS";
        if(title){
            int left=aspect==Aspect.H?70:42,bottom=aspect==Aspect.H?31:56;
            int rows=(e.singer.isEmpty()?0:1)+(e.song.isEmpty()?0:1)+(e.poem.isEmpty()?0:1);
            int pitch=aspect==Aspect.H?47:40;
            int y=j.height-bottom-rows*pitch;
            g.add(pre+"[base]");
            g.add("[1:v]format=rgba[title]");
            g.add("[base][title]overlay="+left+":"+y+":shortest=0:enable='lt(t,"+
                n(Math.min(e.duration,e.showSeconds))+")',format=yuv420p,"+
                "fps=30,settb=AVTB,setpts=N/(30*TB),fps=30[vout]");
        }else{
            g.add(pre+",settb=AVTB,setpts=N/(30*TB),fps=30[vout]");
        }
        g.add("[0:a:0]aresample=async=1:first_pts=0,"+
            "aformat=sample_rates=48000:channel_layouts=stereo,apad,"+
            "atrim=duration="+n(e.duration)+",asetpts=PTS-STARTPTS[aout]");
        j.graph=String.join(";\n",g);
        add(a,"-filter_complex",j.graph);
        encode(a,dest,e.duration);
        return j;
    }
    /** Split a normalized clip at integer-second GOP boundaries with no re-encode. */
    public static List<String> trimCopy(String input,double start,double duration,String output){
        if(start<0||duration<0.3)throw new IllegalArgumentException("MV quá ngắn cho cắt chính.");
        List<String>a=new ArrayList<>();
        add(a,"-hide_banner","-nostdin","-y","-loglevel","error","-ss",n(start),"-i",input,
            "-t",n(duration),"-map","0:v:0","-map","0:a:0",
            "-c","copy","-avoid_negative_ts","make_zero","-f","mp4",output);
        return a;
    }
    /** One-second overlapping transition: decode only TWO normalized sources. */
    public static Job transition(String previous,double previousLength,String next,int aspect,String dest){
        Job j=new Job();j.width=Aspect.width(aspect);j.height=Aspect.height(aspect);
        j.seconds=1.0;j.name="TRANSITION";
        List<String>a=j.args;
        add(a,"-hide_banner","-nostdin","-y","-loglevel","error",
            "-ss",n(previousLength-1),"-i",previous,"-i",next);
        j.graph="[0:v:0]fps=30,trim=duration=1,setpts=PTS-STARTPTS,format=yuv420p,"+
                "settb=AVTB,setpts=N/(30*TB),fps=30[v0];"+
                "[1:v:0]fps=30,trim=duration=1,setpts=PTS-STARTPTS,format=yuv420p,"+
                "settb=AVTB,setpts=N/(30*TB),fps=30[v1];"+
                "[0:a:0]aresample=48000,aformat=sample_rates=48000:channel_layouts=stereo,"+
                "atrim=duration=1,asetpts=PTS-STARTPTS[a0];"+
                "[1:a:0]aresample=48000,aformat=sample_rates=48000:channel_layouts=stereo,"+
                "atrim=duration=1,asetpts=PTS-STARTPTS[a1];"+
                "[v0][v1]xfade=transition=fade:duration=1:offset=0[vout];"+
                "[a0][a1]acrossfade=d=1:c1=tri:c2=tri[aout]";
        add(a,"-filter_complex",j.graph);
        encode(a,dest,1.0);
        return j;
    }
    /** Concat demuxer is stream-copy; every normalized main and transition must share codec/size/rate. */
    public static List<String> concatCopy(String listFile,String output){
        List<String>a=new ArrayList<>();
        add(a,"-hide_banner","-nostdin","-y","-loglevel","error",
            "-f","concat","-safe","0","-i",listFile,"-map","0:v:0","-map","0:a:0",
            "-c","copy","-movflags","+faststart","-f","mp4",output);
        return a;
    }

    /** Exact 30fps main segment; unlike -c copy trim this does not leak GOP B-frames. */
    public static Job mainExact(String input,double start,double duration,int aspect,String dest){
        if(duration<=0.35)throw new IllegalArgumentException("Đoạn MV quá ngắn để tách.");
        Job j=new Job();j.width=Aspect.width(aspect);j.height=Aspect.height(aspect);
        j.seconds=duration;j.name="MAIN";
        List<String>a=j.args;
        add(a,"-hide_banner","-nostdin","-y","-loglevel","error",
            "-ss",n(start),"-i",input);
        j.graph="[0:v:0]fps=30,trim=duration="+n(duration)+
            ",setpts=PTS-STARTPTS,format=yuv420p,settb=AVTB,setpts=N/(30*TB),fps=30[vout];"+
            "[0:a:0]aresample=async=1:first_pts=0,aformat=sample_rates=48000:channel_layouts=stereo,"+
            "apad,atrim=duration="+n(duration)+",asetpts=PTS-STARTPTS[aout]";
        add(a,"-filter_complex",j.graph);
        encode(a,dest,duration);
        return j;
    }
    /** Last pass repairs timestamps across AAC/MP4 segments and enforces CFR. */
    public static Job concatEncode(String list,double expected,int aspect,String dest){
        Job j=new Job();j.width=Aspect.width(aspect);j.height=Aspect.height(aspect);
        j.seconds=expected;j.name="FINAL_COLLECTION";
        List<String>a=j.args;
        add(a,"-hide_banner","-nostdin","-y","-loglevel","error",
            "-f","concat","-safe","0","-i",list);
        j.graph="[0:v:0]fps=30,settb=AVTB,setpts=N/(30*TB),fps=30,"+
            "format=yuv420p[vout];[0:a:0]aresample=async=1:first_pts=0,"+
            "aformat=sample_rates=48000:channel_layouts=stereo,"+
            "apad,atrim=duration="+n(expected)+",asetpts=PTS-STARTPTS[aout]";
        add(a,"-filter_complex",j.graph);
        encode(a,dest,expected);
        return j;
    }
}
