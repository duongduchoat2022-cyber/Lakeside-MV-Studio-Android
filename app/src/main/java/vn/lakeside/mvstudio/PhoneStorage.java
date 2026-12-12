package vn.lakeside.mvstudio;

import android.content.*;
import android.database.Cursor;
import android.graphics.*;
import android.media.MediaMetadataRetriever;
import android.net.Uri;
import android.os.Build;
import android.os.Environment;
import android.provider.MediaStore;
import android.provider.OpenableColumns;
import org.json.*;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.*;
import vn.lakeside.mvstudio.core.MediaPlan;

/** The only path from an exported .part.mp4 to a gallery-visible MP4. */
public final class PhoneStorage {
    private final Context ctx;
    public PhoneStorage(Context c){ctx=c.getApplicationContext();}
    public File privateDir(){
        File root=ctx.getExternalFilesDir(null);
        if(root==null)root=ctx.getFilesDir();
        File d=new File(root,"work");if(!d.isDirectory()&&!d.mkdirs())throw new IllegalStateException("Không tạo được thư mục tạm");
        return d;
    }
    public File inputDir(){
        File d=new File(privateDir(),"source");if(!d.exists()&&!d.mkdirs())throw new IllegalStateException("Không tạo được thư mục nguồn");
        return d;
    }
    public File sessionDir() {
        File d=new File(privateDir(),"job_"+System.currentTimeMillis()+"_"+UUID.randomUUID().toString().substring(0,6));
        if(!d.mkdirs())throw new IllegalStateException("Không tạo được thư mục render");
        return d;
    }
    public String name(Uri uri){
        String name="media_"+System.currentTimeMillis();
        try(Cursor c=ctx.getContentResolver().query(uri,new String[]{OpenableColumns.DISPLAY_NAME},null,null,null)){
            if(c!=null&&c.moveToFirst())name=c.getString(0);
        }catch(Exception ignored){}
        return name==null||name.trim().isEmpty()?"media":name;
    }
    public File ingest(Uri uri,String fallbackExt)throws Exception{
        String n=name(uri);
        String ext=n.toLowerCase(Locale.ROOT);
        if(!ext.endsWith(fallbackExt))throw new IOException("Sai định dạng: "+n);
        String safe=n.replaceAll("[^\\p{L}\\p{N}. _()\\-]","_");
        File out=new File(inputDir(),UUID.randomUUID().toString().substring(0,8)+"_"+safe);
        try(InputStream in=ctx.getContentResolver().openInputStream(uri);
            FileOutputStream fos=new FileOutputStream(out)){
            if(in==null)throw new FileNotFoundException("Không đọc được nguồn");
            byte[] buf=new byte[1<<20];long transferred=0;int nRead;
            while((nRead=in.read(buf))!=-1){
                fos.write(buf,0,nRead);transferred+=nRead;
                if((transferred % (32L<<20))<buf.length &&
                   inputDir().getUsableSpace()<50_000_000L)
                    throw new IOException("Bộ nhớ sắp đầy khi nhập tệp");
            }
            fos.getFD().sync();
        }catch(Exception e){out.delete();throw e;}
        if(out.length()<128)throw new IOException("File nguồn bị rỗng: "+n);
        return out;
    }
    public long freeBytes(){return privateDir().getUsableSpace();}
    public File outputTemp(File job,String name){return new File(job,name+".part.mp4");}
    public File configFile(){return new File(ctx.getFilesDir(),"lakeside_project_v01.json");}
    public synchronized void save(JSONObject o)throws Exception {
        File dst=configFile(),tmp=new File(dst.getParentFile(),dst.getName()+".part");
        try(FileOutputStream f=new FileOutputStream(tmp)){
            f.write(o.toString(2).getBytes(StandardCharsets.UTF_8));f.getFD().sync();
        }
        if(dst.exists()&&!dst.delete())throw new IOException("Không thay được cấu hình");
        if(!tmp.renameTo(dst))throw new IOException("Không lưu được cấu hình");
    }
    public synchronized JSONObject load(){
        try{
            File f=configFile();if(!f.exists())return new JSONObject();
            byte[] b=new byte[(int)f.length()];
            try(FileInputStream is=new FileInputStream(f)){
                int k=0,n;while(k<b.length&&(n=is.read(b,k,b.length-k))>0)k+=n;
            }
            return new JSONObject(new String(b,StandardCharsets.UTF_8));
        }catch(Exception ignored){return new JSONObject();}
    }
    /**
     * Write through MediaStore.IS_PENDING=1 and only publish after bytes & video duration verified.
     * Not allowed to return success if only ffmpeg process ended successfully.
     */
    public Uri publish(File source,String baseName,double expectedDuration)throws Exception{
        if(!source.exists()||source.length()<10_000)throw new IOException("File xuất chưa có dữ liệu.");
        String filename=baseName.replaceAll("[^\\p{L}\\p{N}. _()\\-]","_");
        if(!filename.endsWith(".mp4"))filename+=".mp4";
        ContentValues v=new ContentValues();
        v.put(MediaStore.Video.Media.DISPLAY_NAME,filename);
        v.put(MediaStore.Video.Media.MIME_TYPE,"video/mp4");
        v.put(MediaStore.Video.Media.RELATIVE_PATH,Environment.DIRECTORY_MOVIES+"/Lakeside MV Studio");
        v.put(MediaStore.Video.Media.IS_PENDING,1);
        Uri uri=ctx.getContentResolver().insert(MediaStore.Video.Media.EXTERNAL_CONTENT_URI,v);
        if(uri==null)throw new IOException("MediaStore không tạo được file.");
        boolean ok=false;
        try{
            // MediaStore.SIZE may be stale while IS_PENDING=1 on some Android providers.
            // Hash the copy as it is written. If the provider reports a different SIZE,
            // verify the *actual saved bytes* through ContentResolver, not the index.
            final long expectedBytes=source.length();
            java.security.MessageDigest copiedHash=
                java.security.MessageDigest.getInstance("SHA-256");
            try(InputStream in=new FileInputStream(source);
                OutputStream out=ctx.getContentResolver().openOutputStream(uri,"w")){
                if(out==null)throw new IOException("Không ghi được thư viện video.");
                byte[] buf=new byte[1<<20];int k;long written=0;
                while((k=in.read(buf))!=-1){
                    if(k==0)continue;
                    out.write(buf,0,k);
                    copiedHash.update(buf,0,k);
                    written+=k;
                }
                out.flush();
                if(written!=expectedBytes)
                    throw new IOException("Lỗi chép MP4: ghi "+written+
                        " byte, file nguồn "+expectedBytes+" byte.");
            }
            long indexedBytes=-1;
            try(Cursor cur=ctx.getContentResolver().query(uri,
                new String[]{MediaStore.Video.Media.SIZE},null,null,null)){
                if(cur!=null&&cur.moveToFirst()&&!cur.isNull(0))
                    indexedBytes=cur.getLong(0);
            }catch(Exception ignored){
                // Index metadata is not authoritative while the entry is pending.
            }
            if(indexedBytes!=expectedBytes){
                // False SIZE mismatches must not reject a complete video.
                try(InputStream check=ctx.getContentResolver().openInputStream(uri)){
                    vn.lakeside.mvstudio.core.ReadbackVerifier.verify(
                        check,expectedBytes,copiedHash.digest(),indexedBytes);
                }
                // The on-disk bytes and SHA-256 match; continue duration/frame QA.
            }
            MediaMetadataRetriever retriever=new MediaMetadataRetriever();
            try{
                retriever.setDataSource(ctx,uri);
                String d=retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION);
                if(d==null||Math.abs(Double.parseDouble(d)/1000-expectedDuration)>1.5)
                    throw new IOException("Thời lượng file lưu sai.");
                if(retriever.getFrameAtTime(0)==null)throw new IOException("Không giải mã được ảnh đầu.");
            } finally{retriever.release();}
            v.clear();v.put(MediaStore.Video.Media.IS_PENDING,0);
            if(ctx.getContentResolver().update(uri,v,null,null)!=1)
                throw new IOException("Không công khai được file MediaStore");
            ok=true;return uri;
        }finally{
            if(!ok){try{ctx.getContentResolver().delete(uri,null,null);}catch(Exception ignored){}}
        }
    }
    public static void deleteTree(File f){
        if(f==null||!f.exists())return;
        if(f.isDirectory()){File[]kids=f.listFiles();if(kids!=null)for(File k:kids)deleteTree(k);}
        f.delete();
    }
}
