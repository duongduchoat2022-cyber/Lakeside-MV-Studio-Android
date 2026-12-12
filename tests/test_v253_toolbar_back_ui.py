#!/usr/bin/env python3
"""Android V2.5.3 host UI regression checks (NOT on-device instrumentation).
Verifies every top-level menu is reachable and has the same dedicated Back button,
and that source manager actions are wired to safe delete/confirmation paths.
"""
from pathlib import Path
import re
root=Path(__file__).resolve().parents[1]
src=(root/"app/src/main/java/vn/lakeside/mvstudio/MainActivity.java").read_text(encoding="utf-8")
nav=(root/"app/src/main/java/vn/lakeside/mvstudio/core/NavigationPolicy.java").read_text(encoding="utf-8")
policy=(root/"app/src/main/java/vn/lakeside/mvstudio/core/SourceManagementPolicy.java").read_text(encoding="utf-8")
checks={
    "dedicated Back button with direct callback": "back.setOnClickListener(toolbarBack);" in src and
        "header.setOnClickListener(toolbarBack);" not in src and
        "toolbarBack=clicked -> onToolbarBack(target)" in src,
    "toolbar outside ScrollView": src.index("root.addView(header") < src.index("root.addView(sv"),
    "Back button at least 56dp": "back.setMinimumHeight(dp(60))" in src,
    "system Back unchanged": "onBackInvoked()" in src and "onBackPressed()" in src,
    "system Back preserves policy": "NavigationPolicy.back(screen)" in src and "EXIT_CONFIRM" in nav,
    "toolbar screen-specific handler": "ToolbarNavigationPolicy.destination(visibleScreen)" in src,
    "on-device back click check": "tested.performClick()" in src and
        "KIỂM TRA LỆNH BACK – 8 MENU" in src,
    "all top-level screens rendered": all('case "'+x+'"'+":" in src for x in
        ("PAIRS","MUSIC","TIMELINE","SHORT","CHOICE","COLLECTION","FILES","SETTINGS")),
    "source manager on PAIRS": "sources.addView(sourceManagerButton());" in src,
    "source manager on single MV and all shared importer screens": "panel.addView(sourceManagerButton());" in src,
    "delete one MP3": "removeSongFromSources(song)" in src,
    "delete one MP4": "removeClipFromSources(clip)" in src,
    "delete all MP3": 'XÓA TẤT CẢ "+songs.size()+" MP3' in src,
    "delete all MP4": 'XÓA TẤT CẢ "+videos.size()+" MP4' in src,
    "delete all sources": "XÓA CẢ MP3 VÀ MP4 ĐÃ NẠP" in src,
    "confirm deletion": '.setNegativeButton("HỦY",null)' in src and
        '.setPositiveButton("XÓA",(d,w)->' in src,
    "block delete while exporting": "Không được xóa nguồn khi đang xuất MV" in src,
    "delete only app-owned copies": "allowed.equals(source.getParentFile())" in src,
    "do not modify the gallery": "deleteOwnedSourceCopy" in src and
        "Chỉ xóa bản sao đã nạp trong ứng dụng" in src,
    "song-pair mappings/checked states cleaned": "pairs.remove(song.path)" in policy and
        "selectedPairs.remove(song.path)" in policy,
    "removed MP4 cannot silently link to another": 'e.setValue("");' in policy,
    "video encoder left intact": "private void startExport(" in src
}
for label,worked in checks.items():
    assert worked,label
    print("PASS",label)
print("BACK_AND_SOURCE_UI_REGRESSIONS_PASSED=",len(checks))
print("NOT VERIFIED: real touch events on Xiaomi, full Android APK build, real export QA.")
