package vn.lakeside.mvstudio.tests;
import vn.lakeside.mvstudio.core.*;
import vn.lakeside.mvstudio.core.MediaPlan.*;
import java.util.*;

/** Pure Java geometry regression tests, run without Android SDK. */
public class CropGeometryTests {
    private static int count=0;
    static void ok(boolean yes,String description){
        if(!yes)throw new AssertionError(description);
        count++;
        System.out.println("PASS "+description);
    }
    public static void main(String[]args){
        int w=1080,h=1920;
        CropGeometry.Placement def=CropGeometry.calculate(1280,720,w,h,100,0.5,0.5);
        ok(def.width>w && def.height==h,"9:16 original 16:9 default cover; Y has no movement");
        CropGeometry.Placement xl=CropGeometry.calculate(1280,720,w,h,100,0,0.5);
        CropGeometry.Placement xr=CropGeometry.calculate(1280,720,w,h,100,1,0.5);
        ok(xl.x==0 && xr.x<0 && def.x<0,"X adjustment shifts a default vertical crop");
        CropGeometry.Placement y0=CropGeometry.calculate(1280,720,w,h,100,0.5,0);
        CropGeometry.Placement y1=CropGeometry.calculate(1280,720,w,h,100,0.5,1);
        ok(y0.y==y1.y,"Y cannot move where input height already matches output");
        CropGeometry.Placement large=CropGeometry.calculate(1280,720,w,h,130,0.5,0.5);
        CropGeometry.Placement largeTop=CropGeometry.calculate(1280,720,w,h,130,0.5,0);
        CropGeometry.Placement largeBot=CropGeometry.calculate(1280,720,w,h,130,0.5,1);
        ok(large.height>h && largeTop.y==0 && largeBot.y<0,
            "Scale 130 permits full vertical positioning");
        CropGeometry.Placement smallTop=CropGeometry.calculate(1280,720,w,h,75,0.5,0);
        CropGeometry.Placement smallBot=CropGeometry.calculate(1280,720,w,h,75,0.5,1);
        ok(smallTop.height<h && smallTop.y==0 && smallBot.y>0,
            "Scale 75 lets user position foreground on blurred fill");
        CropGeometry.Placement hd0=CropGeometry.calculate(1280,720,1920,1080,115,0,0);
        CropGeometry.Placement hd1=CropGeometry.calculate(1280,720,1920,1080,115,1,1);
        ok(hd0.x==0&&hd0.y==0&&hd1.x<0&&hd1.y<0,
            "Landscape zoom permits X and Y crop offsets");
        Clip clip=new Clip("a.mp4",10,1280,720);
        clip.zoomPercent=125;clip.cropX=0.1;clip.cropY=0.9;
        Clip cloned=clip.copy();
        ok(cloned.zoomPercent==125&&cloned.cropX==0.1&&cloned.cropY==0.9,
            "Crop X/Y and Scale retained when clip is copied");
        Song song=new Song("s.mp3",120);
        Job v=FfmpegPlanner.music(song,Arrays.asList(clip),Aspect.V,"logo.png","out.mp4",0,7);
        CropGeometry.Placement g=CropGeometry.calculate(1280,720,w,h,125,.1,.9);
        ok(v.graph.contains("crop=1080:1920:"+(-g.x)+":"+(-g.y)),
            "Normal renderer uses exact shared X/Y/Scale geometry");
        Job cycle=FfmpegPlanner.seamlessCycle(Arrays.asList(clip),Aspect.V,"logo.png","cycle.mp4");
        ok(cycle.graph.contains("crop=1080:1920:"+(-g.x)+":"+(-g.y)),
            "Fast cycle renderer uses same X/Y/Scale geometry");
        clip.zoomPercent=75;
        clip.cropX=0;clip.cropY=1;
        Job bg=FfmpegPlanner.seamlessCycle(Arrays.asList(clip),Aspect.V,"logo.png","bg.mp4");
        CropGeometry.Placement b=CropGeometry.calculate(1280,720,w,h,75,0,1);
        ok(bg.graph.contains("overlay="+b.x+":"+b.y),
            "Scale below 100 uses X/Y in blurred-background branch");
        ok(CropGeometry.clamp(-5)==0&&CropGeometry.clamp(7)==1&&
           CropGeometry.clamp(Double.NaN)==0.5,"Input percentages clamped safely");
        System.out.println("CROP_GEOMETRY_TESTS_PASSED="+count);
    }
}
