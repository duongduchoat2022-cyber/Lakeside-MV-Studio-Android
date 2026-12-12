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
 /** Validate only checked rows. Unchecked songs/clips may remain incomplete.
  * A selected song must have one existing MP4; selected rows may not reuse a clip.
  */
 public static String validateSelected(List<Song> songs,List<Clip> clips,
         Map<String,String> mapping,Set<String> selectedSongPaths){
    if(selectedSongPaths==null||selectedSongPaths.isEmpty())
        return "Chưa chọn cặp MP3–MP4 nào để xuất.";
    if(songs==null||clips==null||mapping==null)
        return "Chưa có danh sách nhạc hoặc video.";
    HashSet<String> knownSongs=new HashSet<>();
    for(Song song:songs)knownSongs.add(song.path);
    if(!knownSongs.containsAll(selectedSongPaths))
        return "Lựa chọn có bài hát đã bị xóa. Vui lòng chọn lại.";
    HashSet<String> availableClips=new HashSet<>();
    for(Clip clip:clips)availableClips.add(clip.path);
    HashSet<String> usedClips=new HashSet<>();
    for(Song song:songs){
        if(!selectedSongPaths.contains(song.path))continue;
        String path=mapping.get(song.path);
        if(path==null||path.isEmpty()||!availableClips.contains(path))
            return "Cặp đã chọn thiếu MP4: "+song.displayName;
        if(!usedClips.add(path))
            return "Các cặp đã chọn không được dùng chung một MP4.";
    }
    return null;
 }
 public static final class SelectedPair {
    public final Song song;
    public final Clip clip;
    public SelectedPair(Song song,Clip clip){this.song=song;this.clip=clip;}
 }
 /** Authoritative checked-only export plan, preserving MP3 display order. */
 public static List<SelectedPair> selectedPairs(List<Song> songs,List<Clip> clips,
        Map<String,String> mapping,Set<String> selectedSongPaths){
    String error=validateSelected(songs,clips,mapping,selectedSongPaths);
    if(error!=null)throw new IllegalArgumentException(error);
    HashMap<String,Clip> clipByPath=new HashMap<>();
    for(Clip clip:clips)clipByPath.put(clip.path,clip);
    ArrayList<SelectedPair> result=new ArrayList<>();
    for(Song song:songs){
        if(selectedSongPaths.contains(song.path))
            result.add(new SelectedPair(song,clipByPath.get(mapping.get(song.path))));
    }
    return result;
 }
 public static void fillDefaults(List<Song> songs,List<Clip>clips,Map<String,String> mapping){
    for(int i=0;i<songs.size();i++)
        if(!mapping.containsKey(songs.get(i).path))
            mapping.put(songs.get(i).path,i<clips.size()?clips.get(i).path:"");
 }
}
