package vn.lakeside.mvstudio.core;

import java.util.*;
import java.io.File;

public final class MediaPlan {
    private MediaPlan() {}
    public static class Clip {
        public String path, displayName;
        public double duration, start=0, end=0, speed=0.5;
        public int width, height;
        public int zoomPercent = 100; // 100 = fill; 50-99 = blurred background and smaller FG
        public double cropX = 0.5;    // 0..1, fixed for all repeats. Lower values shift left
        public double cropY = 0.5;
        public double logoPctH=5.0, logoPctV=9.6;
        public int logoXH=1724, logoYH=889, logoXV=946, logoYV=1766;
        public Clip(String path,double seconds,int width,int height) {
            this.path=path; this.displayName=new File(path).getName(); this.duration=seconds;
            this.end=seconds; this.width=width;this.height=height;
        }
        public double played() { return (end-start)/speed; }
        public Clip copy(){ Clip c=new Clip(path,duration,width,height);
            c.displayName=displayName;c.start=start;c.end=end;c.speed=speed;
            c.cropX=cropX;c.cropY=cropY;c.zoomPercent=zoomPercent;
            c.logoPctH=logoPctH;c.logoPctV=logoPctV;
            c.logoXH=logoXH;c.logoYH=logoYH;c.logoXV=logoXV;c.logoYV=logoYV;return c; }
    }
    public static class Song {
        public String path, displayName; public double duration;
        public Song(String path,double dur) {this.path=path;this.duration=dur;this.displayName=new File(path).getName();}
    }
    public static class Entry {
        public String path, name, singer="", song="", poem="", titlePng="";
        public int width,height; public double duration, showSeconds=10;
        public Entry(String path,double duration,int width,int height) {
            this.path=path;this.name=new File(path).getName();this.duration=duration;
            this.width=width;this.height=height;
            this.song=this.name.replaceFirst("(?i)\\.mp4$","");
        }
        public int aspect(){return Aspect.fromSize(width,height);}
    }
    public static class Job {
        public final List<String> args = new ArrayList<>();
        public String graph="";
        public double seconds;
        public int width,height;
        public String name="";
        public String graphFile="";
    }
    public static class Aspect {
        public static final int H=0,V=1;
        public static int fromSize(int w,int h) {
            double a=(double)w/Math.max(h,1);
            if(Math.abs(a-16.0/9.0)<0.035)return H;
            if(Math.abs(a-9.0/16.0)<0.035)return V;
            throw new IllegalArgumentException("Chỉ nhận MV 16:9 hoặc 9:16");
        }
        public static int width(int a){return a==H?1920:1080;}
        public static int height(int a){return a==H?1080:1920;}
        public static String tag(int a){return a==H?"16x9":"9x16";}
    }
}
