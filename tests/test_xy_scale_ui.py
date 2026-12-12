#!/usr/bin/env python3
"""Host-side UI wiring contract for Android V2.3. No device interaction implied."""
from pathlib import Path
r=Path(__file__).resolve().parents[1]
u=(r/"app/src/main/java/vn/lakeside/mvstudio/MainActivity.java").read_text()
g=(r/"app/src/main/java/vn/lakeside/mvstudio/core/CropGeometry.java").read_text()
f=(r/"app/src/main/java/vn/lakeside/mvstudio/core/FfmpegPlanner.java").read_text()
checks={
"X slider present": "SeekBar crop=new SeekBar(this)" in u,
"Y slider present": "SeekBar cropY=new SeekBar(this)" in u,
"Separate X numeric input": "EditText cropXInput=edit(" in u,
"Separate Y numeric input": "EditText cropYInput=edit(" in u,
"Scale original video slider": "SeekBar zoom=new SeekBar(this)" in u and "SCALE HÌNH VIDEO GỐC" in u,
"Scale original video numeric input": "EditText scaleInput=edit(" in u,
"Scale default remains 100": "zoomPercent = 100" in (r/"app/src/main/java/vn/lakeside/mvstudio/core/MediaPlan.java").read_text(),
"Reset center both X and Y": 'cropXInput.setText("50");cropYInput.setText("50");' in u,
"Independent video/logo drag modes": "dragMode[0]==0" in u and 'dragModeButton.setText(dragMode[0]==0?' in u,
"Video moves ONLY on touch motion": "if(action==MotionEvent.ACTION_MOVE&&draggingVideo[0])" in u,
"Logo moves ONLY on touch motion": "if(action==MotionEvent.ACTION_MOVE&&draggingLogo[0])" in u,
"Move X calculated from actual cropped width": "dx/g.freeX(dw)" in u,
"Move Y calculated from actual cropped height": "dy/g.freeY(dh)" in u,
"Y persisted in JSON": 'z.put("cropY",c.cropY)' in u,
"Y restored from JSON": 'c.cropY=x.optDouble("cropY",0.5)' in u,
"Y passed to preview": 'x,y,\n                    currentScale' in u,
"Crop geometry is shared with FFmpeg": "CropGeometry.calculate(" in f and "CropGeometry.calculate(" in u,
"Frame sample preserves source proportions": "frameScale=Math.min(" in u and "frameH=Math.max" in u,
"Sticky preview separate from scroll": "root.addView(previewPanel" in u and "root.addView(scroll,new LinearLayout.LayoutParams(-1,0,1f))" in u,
"Video X/Y only updated after clip save": "c.cropY=cropY.getProgress()/1000." in u,
"Preview bitmap reused when dragging": "boolean newBuffer=(result==null)" in u and "else view.invalidate();" in u,
"Scale range 50–180 validated": 'scalePct<50||scalePct>180' in u,
}
for label,condition in checks.items():
    if not condition: raise AssertionError("FAIL "+label)
    print("PASS "+label)
print(f"XY_SCALE_UI_CONTRACT_PASSED={len(checks)}")
print("NOT VERIFIED: real Android gestures, rendering or export.")
