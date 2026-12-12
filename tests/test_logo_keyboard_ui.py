#!/usr/bin/env python3
"""V2.5 host regression contracts: NOT device UI automation.

Check actual MainActivity drag/IME wiring, then model representative geometry.
The Android keyboard on Xiaomi/HyperOS still needs hands-on QA.
"""
from pathlib import Path
import re

root=Path(__file__).resolve().parents[1]
ui=(root/"app/src/main/java/vn/lakeside/mvstudio/MainActivity.java").read_text(encoding="utf-8")
manifest=(root/"app/src/main/AndroidManifest.xml").read_text(encoding="utf-8")
part=ui.split("private void clipDialog(Clip c){",1)[1].split("private void showFiles()",1)[0]
checks={
    "Logo visibly selectable with yellow preview-only outline":
        "boolean showLogoSelection" in ui and "canvas.drawRect(" in ui,
    "Touch directly on logo auto-selects without changing drag setting first":
        "boolean hitLogo=logoReady" in part and "if(dragMode[0]==1||hitLogo)" in part,
    "Logo mode can drag starting anywhere in preview":
        "vuốt ở bất kỳ điểm" in part or
        "bất kỳ điểm nào trên Preview" in part,
    "No coordinate jump on ACTION_DOWN":
        "originLogoXY[0]=oldX;originLogoXY[1]=oldY;" in part,
    "Coordinates updated only during ACTION_MOVE":
        "if(action==MotionEvent.ACTION_MOVE&&draggingLogo[0])" in part,
    "X preserved as origin + finger delta":
        "int x=originLogoXY[0]+Math.round(dx*dw/pw);" in part,
    "Y preserved as origin + finger delta":
        "int y=originLogoXY[1]+Math.round(dy*dh/ph);" in part,
    "Touch hit target enlarged (56 dp minimum)":
        "dp(56)-side" in part,
    "Logo size, X, Y inputs separate and labeled":
        all(item in part for item in
            ["Vị trí logo X (pixel","Vị trí logo Y (pixel",
             "logoRow.addView(logoSize);","logoRow.addView(logoX);","logoRow.addView(logoY);"]),
    "IME adjustResize on dialog and activity":
        "SOFT_INPUT_ADJUST_RESIZE" in part and 'android:windowSoftInputMode="adjustResize"' in manifest,
    "Listen for Android IME visibility":
        "WindowInsets.Type.ime()" in part and "OnGlobalLayoutListener keyboardObserver" in part,
    "Keyboard height controls dialog height":
        "screenPixels-keyboardPixels-dp(18)" in part and
        "dialogWindow.setLayout(dialogWidth,open?" in part,
    "Preview stays visible but gets smaller while typing":
        "open?Math.min(dp(100),normalPreviewHeight)" in part,
    "Scrolling controls remain separate below preview":
        "root.addView(scroll,new LinearLayout.LayoutParams(-1,0,1f))" in part,
    "All nine numeric fields register focus scrolling":
        "start,end,speed,cropXInput,cropYInput,scaleInput,logoSize,logoX,logoY" in part,
    "Coordinates auto-scrolled into view after resize":
        "revealEditorInput(scroll,(EditText)active)" in part and
        "scroll.smoothScrollBy" in ui,
    "Preview restores after keyboard closes":
        "normalPreviewHeight" in part and
        "frameSeek.setVisibility(open?View.GONE:View.VISIBLE)" in part,
    "Listener removed on dialog dismiss":
        "removeOnGlobalLayoutListener(keyboardObserver)" in part,
    "Back and core Android navigation still present":
        "navigateBack()" in ui and "onBackPressed()" in ui,
    "Do not change default 0.5x":
        'c.speed=sp' in part and
        "0,5×" in part,
}
passed=0
for label,ok in checks.items():
    if not ok:raise AssertionError(label)
    passed+=1
    print("PASS",label)

# Model drag math used by Java. Starting a touch outside logo in LOGO mode
# must preserve the original position and use only movement deltas.
for aspect, dw, dh, pw, ph, oldx, oldy, sizepct in [
    ("16:9",1920,1080,640,360,1724,889,5.0),
    ("9:16",1080,1920,360,640,946,1766,9.6),
]:
    side=round(dw*sizepct/100)
    def at(finger_dx, finger_dy):
        return (
            min(dw-side,max(0,oldx+round(finger_dx*dw/pw))),
            min(dh-side,max(0,oldy+round(finger_dy*dh/ph))),
        )
    assert at(0,0)==(oldx,oldy), f"{aspect} jumps on touch"
    # Drag toward left/up should move logo in both output orientations.
    tx,ty=at(-18,-24)
    assert tx<oldx and ty<oldy,f"{aspect} drag ineffective"
    passed+=2
    print("PASS",aspect,"no touch jump; two-axis drag")

# Model available vertical editor space with soft keyboard and compact preview.
# This is only an envelope check, not Android rendering/IME testing.
for phone_dp,keyboard_dp in [(700,260),(800,300),(900,340),(1000,360)]:
    available=max(210,phone_dp-keyboard_dp-18)
    compact_preview=min(100,140 if phone_dp<700 else min(270,int(phone_dp*.27)))
    # Native dialog buttons ~60dp; header + compact image + scroll title ~90.
    editor_scroll=available-compact_preview-60-90
    assert editor_scroll>=90,(phone_dp,keyboard_dp,editor_scroll)
    passed+=1
    print("PASS",phone_dp,"dp: editor viewport while keyboard open",editor_scroll)
print("LOGO_IME_HOST_CONTRACTS_PASSED=",passed)
print("NOT VERIFIED: Xiaomi finger events, keyboard inset behavior, real APK execution.")
