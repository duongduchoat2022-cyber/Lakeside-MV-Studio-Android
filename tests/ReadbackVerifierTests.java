package vn.lakeside.mvstudio.tests;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import vn.lakeside.mvstudio.core.ReadbackVerifier;

public final class ReadbackVerifierTests {
    private static int ok=0;
    private static void check(boolean v,String msg){
        if(!v)throw new AssertionError(msg);
        ok++;
    }
    private static byte[] sha(byte[] bytes)throws Exception{
        return MessageDigest.getInstance("SHA-256").digest(bytes);
    }
    private static boolean throwsIo(byte[] data,long n,byte[] hash,long stale)throws Exception{
        try{
            ReadbackVerifier.verify(new ByteArrayInputStream(data),n,hash,stale);
            return false;
        }catch(IOException e){return true;}
    }
    public static void main(String[] args)throws Exception{
        byte[] original="lakeside_video_payload_0123456789".getBytes(StandardCharsets.UTF_8);
        byte[] hash=sha(original);
        check(ReadbackVerifier.verify(new ByteArrayInputStream(original),
            original.length,hash,0)==original.length,"stale SIZE=0");
        check(ReadbackVerifier.verify(new ByteArrayInputStream(original),
            original.length,hash,-1)==original.length,"SIZE missing");
        check(throwsIo(new byte[]{1,2,3},original.length,hash,3),
            "truncated actual saved MP4 must fail");
        byte[] changed=original.clone();changed[3]^=1;
        check(throwsIo(changed,original.length,hash,original.length-1),
            "same length but corrupt contents must fail");
        check(throwsIo(original,original.length+1,hash,0),
            "inaccurate expected length must fail");
        System.out.println("MEDIASTORE_READBACK_TESTS_PASSED="+ok);
    }
}
