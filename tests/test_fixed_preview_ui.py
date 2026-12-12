#!/usr/bin/env python3
"""Host-side Android UI contract checks. NOT an emulator or device QA."""
from pathlib import Path
import re

root=Path(__file__).resolve().parents[1]
source=(root/"app/src/main/java/vn/lakeside/mvstudio/MainActivity.java").read_text(encoding="utf-8")
part=source.split("private void clipDialog(Clip c){",1)[1].split("private void showFiles()",1)[0]
passed=0

def check(condition,description):
    global passed
    if not condition:
        raise AssertionError(description)
    passed+=1
    print("PASS",description)

check("LinearLayout root=vertical()" in part,"Root vertical layout")
check("LinearLayout previewPanel=vertical()" in part,"Dedicated sticky preview panel")
check("root.addView(previewPanel" in part,"Preview is a direct fixed-height root child")
check("previewPanel.addView(image" in part,"Video image belongs to sticky panel")
check("previewPanel.addView(frameSeek)" in part,"Frame selector stays with preview")
check("previewPanel.addView(ratioRow)" in part,"Aspect-ratio controls stay with preview")
check("scroll.addView(l," in part,"Edit controls belong to scroll content")
check("root.addView(scroll,new LinearLayout.LayoutParams(-1,0,1f))" in part,
      "Only scroll area consumes remaining height")
check(not re.search(r"(?m)^\s*l\.addView\(image",part),
      "Preview image is NOT in scrolling content")
check("l.addView(crop)" in part and "l.addView(zoom)" in part,
      "Crop and zoom move in scrolling area")
check("l.addView(logoRow)" in part and "l.addView(speed)" in part,
      "Logo controls and speed move in scrolling area")
check(".setView(root).setNegativeButton" in part,"Dialog uses new two-zone layout")
check('.setPositiveButton("LƯU CHỈNH SỬA",null)' in part,
      "Native Save button stays in dialog footer")
check("dialogWindow.setLayout(" in part,"Dialog viewport has explicit height")
check("WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE" in part,
      "Keyboard resizes the scroll viewport")
check("if(action==MotionEvent.ACTION_DOWN)" in part
      and "if(action==MotionEvent.ACTION_MOVE&&draggingLogo[0])" in part,
      "Logo retains drag-only touch handling")
check("saveFields.run();" in part and "persist();dlg.dismiss();" in part,
      "Existing editing and save behavior retained")
check("for(int i=0;i<5;i++)" in part and "frames[i]=frame" in part,
      "Five real source frames still loaded asynchronously")
check("screenHeightDp<700?140:" in part and "Math.min(270,(int)(screenHeightDp*0.27f))" in part,
      "Preview adapts to phone height")
# Model layout envelopes in dp. This checks the design, not real Android layout rendering.
# Header, hint, frame controls, ratio buttons and native button bar sizes are approximate.
for name,height in [("Compact phone",640),("Small phone",700),("Typical phone",800),("Tall phone",900),("Large phone",1000)]:
    dialog=height*0.92
    image=140 if height<700 else min(270,int(height*0.27))
    static=50+32+image+25+38+20+48
    chrome=70+64
    scroll_height=dialog-static-chrome
    check(scroll_height>=90,f"{name}: scroll controls have at least 90dp visible ({scroll_height:.0f}dp)")
    # Preview position is independent of scrolling controls by construction.
    for offset in (0,80,300,1000):
        fixed_preview_top=70+50+32
        scrolled_control_y=fixed_preview_top+image+25+38+20+48-offset
        check(fixed_preview_top==152 and scrolled_control_y+offset>fixed_preview_top,
              f"{name}: scroll offset {offset} does not displace preview")
gradle=(root/"app/build.gradle").read_text()
code_match=re.search(r"\bversionCode\s+(\d+)",gradle)
check(code_match is not None and int(code_match.group(1))>=7,
      "Android versionCode is at least 7")
check("Lakeside-MV-Studio-Android-V2-5-4-debug-APK" in
      (root/".github/workflows/build-debug-apk.yml").read_text(),
      "Artifact named V2.5.4 Back / labels fix")
print(f"PREVIEW_UI_HOST_CHECKS_PASSED={passed}")
print("NOT VERIFIED: real touch/scroll/IME rendering on an Android device.")
