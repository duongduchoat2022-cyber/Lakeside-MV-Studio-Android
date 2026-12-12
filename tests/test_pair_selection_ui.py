#!/usr/bin/env python3
"""Regression guards that the V2.4 UI selection is actually respected by export."""
from pathlib import Path
s=Path("app/src/main/java/vn/lakeside/mvstudio/MainActivity.java").read_text()
requirements={
 "checkbox row keyed by MP3": 'include.setChecked(selectedPairSongs.contains(song.path))',
 "checkbox listener": 'include.setOnCheckedChangeListener((button,checked)->',
 "select all": '☑ CHỌN TẤT CẢ',
 "clear selection": '☐ BỎ CHỌN TẤT CẢ',
 "selection count visible": 'selectionSummary.setText(pairCountLabel())',
 "confirmed only checked": 'if(!selectedPairSongs.contains(song.path))continue;',
 "selected check validation": 'PairingPolicy.validateSelected(',
 "frozen export list": 'ArrayList<PairExport> batchSnapshot=new ArrayList<>();',
 "actual plan generated from selected-only core": 'PairingPolicy.selectedPairs(songs,videos,songPairs,selectedPairSongs)',
 "worker uses frozen list": 'worker.execute(()->exportInternal(kind,batchSnapshot));',
 "batch render uses frozen list": 'for(PairExport pairing:batchSnapshot)',
 "persist selected": 'o.put("selectedPairSongs",pairSelected);',
 "restore selected": 'o.optJSONArray("selectedPairSongs")',
 "legacy upgrade": 'if(pairSelection==null)',
 "no reuse of unselected pair in final loop": 'for(int i=0;i<songs.size();i++){\\n                    Song s=songs.get(i);\\n                    Clip c=clipForSong(s);',
}
for label,needle in requirements.items():
    actual=needle not in s if label=="no reuse of unselected pair in final loop" else needle in s
    assert actual,label
print("PAIR_SELECTION_UI_STRUCTURE_OK=",len(requirements))
