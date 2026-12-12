package vn.lakeside.mvstudio.core;

/**
 * Fixed placement of a source frame inside the final video canvas.
 * scalePercent=100: aspect-fill (the historical default).
 * Below 100: original image is smaller and a blurred background fills gaps.
 * X/Y are normalized 0..1 positions; 0.5 centers the source image.
 * This class is shared by FFmpeg generation and Android preview.
 */
public final class CropGeometry {
    private CropGeometry() {}
    public static final class Placement {
        public final int width, height, x, y;
        Placement(int width,int height,int x,int y) {
            this.width=width;this.height=height;this.x=x;this.y=y;
        }
        public int freeX(int canvasW){return canvasW-width;}
        public int freeY(int canvasH){return canvasH-height;}
    }
    public static double clamp(double value){
        return Double.isFinite(value)?Math.max(0,Math.min(1,value)):0.5;
    }
    public static Placement calculate(int sourceW,int sourceH,int outputW,int outputH,
                                      int scalePercent,double x,double y){
        if(sourceW<=0||sourceH<=0||outputW<=0||outputH<=0)
            throw new IllegalArgumentException("Kích thước video không hợp lệ");
        if(scalePercent<50||scalePercent>180)
            throw new IllegalArgumentException("Scale phải từ 50 đến 180%");
        double factor=Math.max((double)outputW/sourceW,(double)outputH/sourceH)
                      *scalePercent/100.0;
        int fw=2*(int)Math.ceil(sourceW*factor/2.0);
        int fh=2*(int)Math.ceil(sourceH*factor/2.0);
        int left=(int)Math.round((outputW-fw)*clamp(x));
        int top=(int)Math.round((outputH-fh)*clamp(y));
        return new Placement(fw,fh,left,top);
    }
}
