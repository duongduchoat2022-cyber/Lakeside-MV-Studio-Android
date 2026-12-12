package vn.lakeside.mvstudio.core;
import java.util.*;
import vn.lakeside.mvstudio.core.MediaPlan.*;

/** V2.5.2: in-memory removal only; never deletes external user files. */
public final class SourceManagementPolicy {
    private SourceManagementPolicy(){}
    public static boolean removeSong(Song song,List<Song> songs,
            Map<String,String> pairs,Set<String> selectedPairs){
        if(!songs.remove(song))return false;
        pairs.remove(song.path);
        selectedPairs.remove(song.path);
        return true;
    }
    public static boolean removeClip(Clip clip,List<Clip> clips,
            Map<String,String> pairs,Set<String> selectedPaths){
        if(!clips.remove(clip))return false;
        selectedPaths.remove(clip.path);
        for(Map.Entry<String,String> e:pairs.entrySet())
            if(clip.path.equals(e.getValue()))e.setValue("");
        return true;
    }
}
