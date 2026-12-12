package vn.lakeside.mvstudio;

import com.arthenica.ffmpegkit.FFmpegKit;
import com.arthenica.ffmpegkit.FFprobeKit;
import com.arthenica.ffmpegkit.FFmpegSession;
import com.arthenica.ffmpegkit.FFprobeSession;
import com.arthenica.ffmpegkit.ReturnCode;
import com.arthenica.ffmpegkit.FFmpegKitConfig;
import org.json.*;
import java.io.*;
import java.util.*;
import vn.lakeside.mvstudio.core.MediaPlan;

public final class FfmpegExecutor {
    /** Encoded presentation time reported by FFmpeg statistics, in seconds. */
    public interface Progress { void update(double outputSeconds); }
    private volatile boolean cancelled;
    public void cancel(){cancelled=true; FFmpegKit.cancel();}
    public void reset(){cancelled=false;}
    public boolean cancelled(){return cancelled;}
    public String run(String[] args) throws Exception {
        return runWithProgress(args,null);
    }
    /** Use the FFmpegKit statistics callback, not a simulated percent. */
    public String runWithProgress(String[] args,Progress progress) throws Exception {
        if(cancelled)throw new IOException("Đã hủy.");
        final java.util.concurrent.CountDownLatch latch=new java.util.concurrent.CountDownLatch(1);
        final java.util.concurrent.atomic.AtomicReference<FFmpegSession> ref=
            new java.util.concurrent.atomic.AtomicReference<>();
        FFmpegKit.executeWithArgumentsAsync(args,
            session->{ref.set(session);latch.countDown();},
            log->{},
            statistics->{
                if(progress!=null)progress.update(Math.max(0,statistics.getTime())/1000.0);
            });
        latch.await();
        FFmpegSession sess=ref.get();
        if(sess==null)throw new IOException("FFmpeg không trả về kết quả.");
        if(cancelled)throw new IOException("Đã hủy.");
        if(!ReturnCode.isSuccess(sess.getReturnCode())){
            String s=sess.getAllLogsAsString();
            if(s==null||s.isEmpty())s=sess.getOutput();
            throw new IOException("FFmpeg lỗi "+sess.getReturnCode()+":\n"+tail(s,5000));
        }
        return sess.getAllLogsAsString();
    }
    public JSONObject probe(String path)throws Exception{
        String[] args={"-v","error","-show_entries",
            "format=duration,size:stream=codec_type,codec_name,width,height,avg_frame_rate,pix_fmt,channels,sample_rate,bit_rate",
            "-of","json",path};
        FFprobeSession s=FFprobeKit.executeWithArguments(args);
        if(!ReturnCode.isSuccess(s.getReturnCode()))throw new IOException("ffprobe không đọc được: "+path);
        return new JSONObject(s.getOutput());
    }
    private static String tail(String s,int n){return s==null?"":s.substring(Math.max(0,s.length()-n));}
    private static JSONObject stream(JSONObject o,String type)throws Exception{
        JSONArray streams=o.getJSONArray("streams");
        for(int i=0;i<streams.length();i++){
            JSONObject x=streams.getJSONObject(i);
            if(type.equals(x.optString("codec_type")))return x;
        }
        throw new IOException("File thiếu stream "+type);
    }
    public static class Probe {
        public double duration,mbps;
        public int width,height;
        public boolean hasAudio;
    }
    public Probe inspect(String path)throws Exception {
        JSONObject o=probe(path);
        JSONObject v=stream(o,"video");
        Probe p=new Probe();
        p.width=v.getInt("width");p.height=v.getInt("height");
        p.duration=o.getJSONObject("format").getDouble("duration");
        p.mbps=v.optDouble("bit_rate",0)/1_000_000.0;
        try {stream(o,"audio");p.hasAudio=true;} catch(Exception ignored) {}
        return p;
    }
    public String qa(String path,MediaPlan.Job job)throws Exception{
        JSONObject o=probe(path),v=stream(o,"video"),a=stream(o,"audio");
        if(!"h264".equals(v.optString("codec_name"))||!"aac".equals(a.optString("codec_name")))
            throw new IOException("QA lỗi codec H.264 / AAC");
        if(job.width!=v.optInt("width")||job.height!=v.optInt("height"))
            throw new IOException("QA sai kích thước video.");
        if(!"yuv420p".equals(v.optString("pix_fmt")))
            throw new IOException("QA sai yuv420p.");
        if(a.optInt("channels")!=2)throw new IOException("QA không phải stereo.");
        String[]fps=v.optString("avg_frame_rate","0/1").split("/");
        if(fps.length!=2||Double.parseDouble(fps[1])==0
                ||Math.abs(Double.parseDouble(fps[0])/Double.parseDouble(fps[1])-30)>0.05)
            throw new IOException("QA không đúng 30fps.");
        double duration=o.getJSONObject("format").getDouble("duration");
        if(Math.abs(duration-job.seconds)>1.0)throw new IOException("QA thời lượng lệch quá 1s.");
        double bit=v.optDouble("bit_rate",0), aBit=a.optDouble("bit_rate",256000);
        if(bit<=0){
            long fileBytes=new File(path).length();
            bit=fileBytes*8/duration-aBit;
        }
        if(bit<9_500_000||bit>10_500_000)
            throw new IOException(String.format(Locale.US,"QA video %.3f Mbps (ngoài 9,5–10,5)",bit/1e6));
        if(aBit<200_000||aBit>310_000)throw new IOException("QA bitrate AAC không hợp lệ.");
        return String.format(Locale.US,"ĐẠT QA: %dx%d | %.2fs | %.3f Mbps | AAC %dk",
            job.width,job.height,duration,bit/1e6,(int)(aBit/1000));
    }
    /** Check build capabilities, not merely FFmpeg version string. */
    public String preflight()throws Exception {
        FFmpegSession f=FFmpegKit.executeWithArguments(new String[]{"-hide_banner","-filters"});
        String filters=f.getOutput();
        for(String need:new String[]{"xfade","acrossfade","overlay","scale","crop","gblur"}){
            if(filters==null||!filters.contains(need))throw new IOException("FFmpeg thiếu filter "+need);
        }
        FFmpegSession e=FFmpegKit.executeWithArguments(new String[]{"-hide_banner","-encoders"});
        if(e.getOutput()==null||!e.getOutput().contains("libx264"))
            throw new IOException("Bản FFmpeg Android chưa có libx264 (không thể xuất chuẩn 10Mbps).");
        return "FFmpegKitNext OK: có xfade/acrossfade/overlay/libx264";
    }
}
