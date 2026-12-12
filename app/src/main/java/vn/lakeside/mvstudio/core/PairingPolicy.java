package vn.lakeside.mvstudio.core;
import java.util.*;
import vn.lakeside.mvstudio.core.MediaPlan.*;
/** Pure, host-testable pairing rules. No silent MP4 reuse. */
public final class PairingPolicy {
 private PairingPolicy(){}
 public static String validate(List<Song> songs,List<Clip>clips,Map<String,String> mapping){
    if(songs==null||clips==null||songs.isEmpty()||clips.isEmpty())return "Hãy nạp đủ MP3 và MP4.";
    if(songs.size()!=clips.size())return "Số MP3 ("+songs.size()+") khác số MP4 ("+clips.size()+").";
    HashSet<String> available=new HashSet<>();
    for(Clip c:clips)available.add(c.path);
    HashSet<String> used=new HashSet<>();
    for(Song song:songs){
        String path=mapping.get(song.path);
        if(path==null||path.isEmpty()||!available.contains(path))return "Thiếu clip cho "+song.displayName;
        if(!used.add(path))return "Một MP4 đang được ghép với nhiều bài hát.";
    }
    return null;
 }
 public static void fillDefaults(List<Song> songs,List<Clip>clips,Map<String,String> mapping){
    for(int i=0;i<songs.size();i++)
        if(!mapping.containsKey(songs.get(i).path))
            mapping.put(songs.get(i).path,i<clips.size()?clips.get(i).path:"");
 }
}
