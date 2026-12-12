package vn.lakeside.mvstudio.tests;

import java.util.*;
import vn.lakeside.mvstudio.core.PairingPolicy;
import vn.lakeside.mvstudio.core.MediaPlan.Song;
import vn.lakeside.mvstudio.core.MediaPlan.Clip;

/** V2.4: verify only checked MP3->MP4 rows are valid for export. */
public class PairSelectionTests {
  static int passed=0;
  static void ok(boolean yes,String label) {
    if(!yes)throw new AssertionError(label);
    passed++;
  }
  static boolean has(String err,String word){return err!=null&&err.contains(word);}
  public static void main(String[] args) {
    List<Song> songs=Arrays.asList(
      new Song("/music/01.mp3",120),new Song("/music/02.mp3",120),new Song("/music/03.mp3",120));
    List<Clip> clips=Arrays.asList(
      new Clip("/video/01.mp4",10,1280,720),new Clip("/video/02.mp4",10,1280,720),
      new Clip("/video/03.mp4",10,1280,720));
    Map<String,String> map=new LinkedHashMap<>();
    PairingPolicy.fillDefaults(songs,clips,map);
    ok(PairingPolicy.validateSelected(songs,clips,map,new HashSet<>(Arrays.asList("/music/02.mp3")))==null,
      "3 inputs: select pair 02 alone -> valid");
    ok(PairingPolicy.validateSelected(songs,clips,map,new HashSet<>(Arrays.asList("/music/01.mp3","/music/03.mp3")))==null,
      "select 2/3 pairs");
    ok(PairingPolicy.validateSelected(songs,clips,map,new HashSet<>(Arrays.asList("/music/01.mp3","/music/02.mp3","/music/03.mp3")))==null,
      "select all 3");
    ok(has(PairingPolicy.validateSelected(songs,clips,map,Collections.<String>emptySet()),"Chưa chọn"),
      "none selected -> refuse");
    ok(PairingPolicy.validateSelected(songs,clips,map,new HashSet<>(Arrays.asList("/music/deleted.mp3")))!=null,
      "nonexistent selected song -> refuse");
    map.put("/music/02.mp3","");
    ok(PairingPolicy.validateSelected(songs,clips,map,Collections.singleton("/music/01.mp3"))==null,
      "unchecked incomplete row ignored");
    ok(has(PairingPolicy.validateSelected(songs,clips,map,Collections.singleton("/music/02.mp3")),"thiếu MP4"),
      "checked incomplete row -> refuse");
    map.put("/music/02.mp3","/video/01.mp4");
    ok(PairingPolicy.validateSelected(songs,clips,map,Collections.singleton("/music/02.mp3"))==null,
      "checked row may use clip currently referenced by unchecked row");
    ok(has(PairingPolicy.validateSelected(songs,clips,map,new HashSet<>(Arrays.asList("/music/01.mp3","/music/02.mp3"))),"dùng chung"),
      "checked rows duplicate MP4 -> refuse");
    List<Clip> onlyOne=Collections.singletonList(clips.get(0));
    ok(PairingPolicy.validateSelected(songs,onlyOne,map,Collections.singleton("/music/01.mp3"))==null,
      "unequal MP3/MP4 counts allowed for selected complete row");
    ok(PairingPolicy.validateSelected(songs,onlyOne,map,Collections.singleton("/music/03.mp3"))!=null,
      "selected clip no longer available -> refuse");
    // Test the EXACT checked-only pair planner used by the export worker.
    map.put("/music/02.mp3","/video/02.mp4");
    ok(PairingPolicy.selectedPairs(songs,clips,map,
        Collections.singleton("/music/02.mp3")).size()==1,
        "3 pairs -> only 1 output job for selected pair");
    ok(PairingPolicy.selectedPairs(songs,clips,map,
        Collections.singleton("/music/02.mp3")).get(0).clip.path.equals("/video/02.mp4"),
        "checked MP3 02 uses MP4 02");
    ok(PairingPolicy.selectedPairs(songs,clips,map,new HashSet<>(Arrays.asList(
        "/music/01.mp3","/music/03.mp3"))).size()==2,
        "2 checked pairs -> 2 jobs, not 3");
    ok(PairingPolicy.selectedPairs(songs,clips,map,new HashSet<>(Arrays.asList(
        "/music/01.mp3","/music/02.mp3","/music/03.mp3"))).size()==3,
        "all checked pairs -> 3 jobs");
    // Reordering songs does not change which rows were selected (keyed by MP3 path).
    Collections.swap(songs,0,2);
    ok(PairingPolicy.validateSelected(songs,clips,map,Collections.singleton("/music/01.mp3"))==null,
      "selection stable after reordering");
    // Selection must remain independent of checkbox paths in the single-MV tab.
    ok(PairingPolicy.validateSelected(songs,clips,map,Collections.singleton("/music/03.mp3"))==null,
      "selected song valid independent of single MV clip choice");
    System.out.println("PAIR_SELECTION_TESTS_OK="+passed);
  }
}
