package vn.lakeside.mvstudio.core;
import java.io.*;
public final class HookPicker {
    private HookPicker(){}
    /** PCM: mono s16le at exactly 1000 samples/second. Follows V5.2 energy, variation, rise, repetition weights. */
    public static int bestSecond(byte[] pcm,int duration){
        int seconds=pcm.length/2000;
        if(seconds<=duration+2)return 0;
        double[] energy=new double[seconds];double peak=0.000001;
        for(int i=0;i<seconds;i++){
            double sum=0;int off=i*2000;
            for(int j=0;j<1000;j+=2){
                int lo=pcm[off+j*2]&255,hi=pcm[off+j*2+1];
                short sample=(short)((hi<<8)|lo);
                sum+=(double)sample*sample;
            }
            energy[i]=Math.sqrt(sum/500)/32768.;
            peak=Math.max(peak,energy[i]);
        }
        for(int i=0;i<seconds;i++)energy[i]=Math.min(1,energy[i]/peak);
        int win=Math.max(2,duration),pattern=Math.min(10,win);
        int bestAt=0,first=seconds<win+9?0:5;
        double best=-100;
        for(int i=first;i<=seconds-win-1;i++){
            double sum=0,change=0,up=0,repeat=0;
            for(int k=0;k<win;k++){
                sum+=energy[i+k];
                if(k>0)change+=Math.abs(energy[i+k]-energy[i+k-1]);
            }
            int half=win/2;
            if(half>0){
                double a=0,b=0;
                for(int k=0;k<half;k++){a+=energy[i+k];b+=energy[i+win-half+k];}
                up=Math.max(0,Math.min(1,(b-a)/half+0.5));
            }
            for(int other=0;other<=seconds-pattern;other+=5){
                if(Math.abs(other-i)<win+5)continue;
                double diff=0;
                for(int k=0;k<pattern;k++)diff+=Math.abs(energy[i+k]-energy[other+k]);
                repeat=Math.max(repeat,Math.max(0,1-diff/pattern));
            }
            double position=(double)i/seconds;
            double mid=1-Math.min(1,Math.abs(position-0.55)/0.55);
            double score=0.53*(sum/win)+0.17*Math.min(1,change/Math.max(1,win-1)*4)
                +0.15*up+0.10*repeat+0.05*mid;
            if(score>best){best=score;bestAt=i;}
        }
        return bestAt;
    }
}
