package vn.lakeside.mvstudio.core;

import java.io.IOException;
import java.io.InputStream;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/**
 * Verify actual bytes saved through a ContentResolver. MediaStore.SIZE is
 * not authoritative while IS_PENDING=1; pass it for diagnostic messages only.
 * Android-free helper so its logic can be unit-tested on the host.
 */
public final class ReadbackVerifier {
    private ReadbackVerifier() {}

    public static long verify(InputStream stream, long expectedBytes,
                              byte[] expectedHash, long indexedBytes)
                              throws IOException {
        if(stream==null)throw new IOException("Không đọc lại được MP4 đã lưu.");
        if(expectedBytes<0||expectedHash==null||expectedHash.length!=32)
            throw new IllegalArgumentException("Thông tin kiểm tra MP4 không hợp lệ.");
        try {
            MessageDigest digest=MessageDigest.getInstance("SHA-256");
            byte[] buffer=new byte[1<<20];
            long actual=0;
            int k;
            while((k=stream.read(buffer))!=-1){
                if(k==0)continue;
                digest.update(buffer,0,k);
                actual+=k;
            }
            if(actual!=expectedBytes)
                throw new IOException("MP4 lưu thực sự thiếu dữ liệu: đã đọc "+
                    actual+" byte, nguồn "+expectedBytes+
                    " byte (chỉ mục MediaStore: "+indexedBytes+" byte).");
            if(!MessageDigest.isEqual(expectedHash,digest.digest()))
                throw new IOException("MP4 lưu bị thay đổi nội dung: SHA-256 không khớp.");
            return actual;
        }catch(NoSuchAlgorithmException ex){
            throw new IOException("Thiết bị thiếu SHA-256",ex);
        }
    }
}
