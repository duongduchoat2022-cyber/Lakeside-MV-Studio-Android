package vn.lakeside.mvstudio.tests;
import java.util.*;
import vn.lakeside.mvstudio.core.*;
import vn.lakeside.mvstudio.core.MediaPlan.*;

/** Exercises the EXACT in-memory removal methods used by MainActivity. */
public final class SourceManagementTests {
    static int checks=0;
    static void ok(boolean b,String why){
        checks++;if(!b)throw new AssertionError(why);
    }
    public static void main(String[]args){
        List<Song>songs=new ArrayList<>();
        List<Clip>videos=new ArrayList<>();
        Map<String,String>pairs=new LinkedHashMap<>();
        Set<String>selectedPairs=new LinkedHashSet<>();
        Set<String>selectedVideos=new LinkedHashSet<>();
        for(int i=1;i<=3;i++){
            Song s=new Song("s"+i+".mp3",120);
            Clip c=new Clip("v"+i+".mp4",10,1280,720);
            songs.add(s);videos.add(c);
            pairs.put(s.path,c.path);
            selectedPairs.add(s.path);selectedVideos.add(c.path);
        }
        ok(PairingPolicy.validateSelected(songs,videos,pairs,selectedPairs)==null,"3 ready");
        // Removing one MP3 must remove its mapping/selection but NOT its paired MP4.
        Song s2=songs.get(1);
        ok(SourceManagementPolicy.removeSong(s2,songs,pairs,selectedPairs),"remove song2");
        ok(songs.size()==2&&videos.size()==3,"other clip kept");
        ok(!pairs.containsKey("s2.mp3")&&!selectedPairs.contains("s2.mp3"),"song mapping cleaned");
        ok(PairingPolicy.validateSelected(songs,videos,pairs,selectedPairs)==null,"other pairs still valid");
        // Removing MP4 in a checked pair must not silently auto-reuse a different MP4.
        Clip v1=videos.get(0);
        ok(SourceManagementPolicy.removeClip(v1,videos,pairs,selectedVideos),"remove clip1");
        ok(!selectedVideos.contains("v1.mp4"),"clip selection cleaned");
        ok("".equals(pairs.get("s1.mp3")),"dangling pair explicitly empty");
        ok(PairingPolicy.validateSelected(songs,videos,pairs,selectedPairs)!=null,"selected incomplete pair rejected");
        ok(SourceManagementPolicy.removeClip(videos.get(0),videos,pairs,selectedVideos),"remove spare clip");
        for(Song s:new ArrayList<>(songs))
            SourceManagementPolicy.removeSong(s,songs,pairs,selectedPairs);
        for(Clip c:new ArrayList<>(videos))
            SourceManagementPolicy.removeClip(c,videos,pairs,selectedVideos);
        ok(songs.isEmpty()&&videos.isEmpty(),"clear all lists");
        ok(pairs.isEmpty()&&selectedPairs.isEmpty()&&selectedVideos.isEmpty(),"clear mappings/selection");
        ok(!SourceManagementPolicy.removeSong(s2,songs,pairs,selectedPairs),"remove nonexistent noop");
        System.out.println("SOURCE_MANAGEMENT_TESTS_PASSED="+checks);
    }
}
