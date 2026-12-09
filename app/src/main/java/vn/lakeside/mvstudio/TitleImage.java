package vn.lakeside.mvstudio;
import android.graphics.*;
import java.io.*;
import java.util.*;
import vn.lakeside.mvstudio.core.MediaPlan;
public final class TitleImage {
    public static File create(MediaPlan.Entry e,int aspect,File folder,int number)throws IOException{
        ArrayList<String> lines=new ArrayList<>();
        if(e.singer!=null&&!e.singer.trim().isEmpty())lines.add("Ca sỹ: "+e.singer.trim());
        if(e.song!=null&&!e.song.trim().isEmpty())lines.add("Bài hát: "+e.song.trim());
        if(e.poem!=null&&!e.poem.trim().isEmpty())lines.add("Thơ: "+e.poem.trim());
        if(lines.isEmpty()||e.showSeconds<=0)return null;
        int pitch=aspect==MediaPlan.Aspect.H?47:40;
        int baseSize=aspect==MediaPlan.Aspect.H?36:29;
        int w=(aspect==MediaPlan.Aspect.H?1920:1080)-(aspect==MediaPlan.Aspect.H?70:42)-30;
        int h=lines.size()*pitch;
        Bitmap bmp=Bitmap.createBitmap(w,h,Bitmap.Config.ARGB_8888);
        Canvas cv=new Canvas(bmp);cv.drawColor(Color.TRANSPARENT,android.graphics.PorterDuff.Mode.CLEAR);
        Paint paint=new Paint(Paint.ANTI_ALIAS_FLAG|Paint.SUBPIXEL_TEXT_FLAG);
        paint.setTypeface(Typeface.create("sans-serif",Typeface.BOLD));
        for(int i=0;i<lines.size();i++){
            String text=lines.get(i);
            int size=baseSize;paint.setTextSize(size);
            while(size>14 && paint.measureText(text)>w-5){size--;paint.setTextSize(size);}
            float baseline=i*pitch+size+3;
            paint.setStyle(Paint.Style.STROKE);paint.setStrokeWidth(3);paint.setColor(Color.BLACK);
            cv.drawText(text,1,baseline,paint);
            paint.setStyle(Paint.Style.FILL);paint.setColor(Color.rgb(255,222,70));
            cv.drawText(text,1,baseline,paint);
        }
        File out=new File(folder,String.format(Locale.US,"title_%03d.png",number));
        try(FileOutputStream stream=new FileOutputStream(out)){
            if(!bmp.compress(Bitmap.CompressFormat.PNG,100,stream))
                throw new IOException("Không ghi được PNG tiêu đề");
        }finally{bmp.recycle();}
        return out;
    }
}
