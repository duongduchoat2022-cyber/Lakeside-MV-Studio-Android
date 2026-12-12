@echo off
REM ============================================================================
REM LAKESIDE MV STUDIO - HO SO TIEP NOI DU AN (DOC KHI CHUYEN CHAT)
REM PHIEN BAN MA NGUON: V5.2 | GHI CHU THEM NGAY 2026-12-08
REM PHAM VI: Chi bo sung COMMENT; KHONG doi bat ky lenh xu ly nao.
REM NGUON: Doi chieu lich su truy xuat duoc + file BAT V5.2 nguoi dung gui.
REM ============================================================================
REM [0] NGUYEN TAC BAT BUOC
REM - Truoc khi sua: doc het block nay, doc cac comment V5/V5.1/V5.2 trong code.
REM - Giu nguyen chuc nang V5.1 da duoc nguoi dung xac nhan chay tot.
REM - Moi tinh nang moi phai CO LAP, khong tu y sua logic on dinh.
REM - Phan biet: da viet code / mo duoc GUI / test FFmpeg / QA / da giao file.
REM - Moi lan sua code: cap nhat NHAT KY PHIEN BAN o cuoi khoi nay.
REM - Khong tu nhan tinh nang chay tot neu chi xem code hoac mo phong.
REM [1] NHAT KY HINH THANH (CHI GHI NHUNG GI CO NGUON)
REM - V1: Yeu cau goc lap 2 ty le, crop tinh, logo goc, video ~10Mbps,
REM   MP3 nguyen bai, QA tung file. Chua phuc hoi du source code V1.
REM - V2: Da co kiem tra FFmpeg/ffprobe, layout rieng ngang/doc,
REM   preview frame, luu settings JSON; co ban V2_DA_SUA_LOI.
REM - V3: Ban V3/V3_FULL tiep tuc GUI va chuc nang xu ly video.
REM - V4: Ban V4_MULTICLIP cho nhieu clip/phan canh; co ban V4.1 GUI.
REM - V5.0: V5_TIMELINE_SHORTS; timeline cat/ghep clip, crop/toc do
REM   tung phan canh, chuyen canh xfade, tu chon doan nhac de lam Shorts.
REM   Lich su bao: da thu FFmpeg thuc te ghep clip/logo/Shorts 20s.
REM - V5.1: V5_1_TIMELINE_NHAP_SO_DONG_BO; sua nhap Start/End timeline,
REM   nhan dau phay hoac cham thap phan; nguoi dung XAC NHAN CHAY TOT.
REM - V5.2: V5_2_GHEP_1_NHAC_N_VIDEO, them tab GHEP THEO LUA CHON.
REM   Tick DUNG 1 MP3 + 1..N MP4; moi MP4 cho ra video DOC LAP.
REM   Chon MV 16:9, 9:16, ca hai; Shorts doc lap 9:16; hoac ca hai.
REM   Tab nay KHONG noi N MP4 thanh mot video. Timeline moi lam viec do.
REM   Da mo phong lenh FFmpeg; nguoi dung bao V5.2 DA KHOI CHAY tren PC.
REM   CHUA CO bang chung kiem tra hoan tat tat ca GUI/export/QA V5.2.
REM [2] KIEN TRUC MA NGUON V5.2 - CAC VI TRI CAN DOC
REM - BAT launcher tu doc chinh file nay, tach theo marker :PS_BODY,
REM   ParseInput kiem tra PowerShell va Invoke-Expression.
REM - GUI: Windows Forms / System.Drawing, PowerShell -STA.
REM - 6 tab: KHUNG HINH / TOC DO, LOGO, TIMELINE / CAT CLIP,
REM   SHORTS, XUAT MV, GHEP THEO LUA CHON (V5.2).
REM - Section V5.2 bat dau tai comment 'NEW SELECTION-BASED ONE-TO-MANY MODE'.
REM - Ham chinh V5.2: ChoiceCounts, RefreshChoiceLists, ChoiceClips,
REM   NewChoiceJob, QueueChoice, co phan luu/nap Choice* trong JSON.
REM - Lua chon V5.2 su dung lai trim/crop/speed tren scene khi san co.
REM - Video H264/libx264 30fps, AAC 256k, muc tieu 10Mbps;
REM   kiem tra output bang ffprobe va QA thuc te sau khi xuat.
REM [3] NHUNG DIEU KHONG DUOC NHAM
REM - Ban goc co label title GUI 'V5.1' va status 'V5' tai mot so vi tri
REM   du tab V5.2 da duoc them: NHAN CU, KHONG PHAI CHUNG CU THIEU V5.2.
REM - Algorithm tim doan Shorts danh gia DAC TRUNG TIN HIEU, KHONG PHAI
REM   AI hieu loi bai hat / dam bao tim dung chorus hay nhat.
REM - 'Qua QA ky thuat' khong thay the xem crop, watermark, loop, nghe am.
REM - Ban dang co ~6206 dong truoc khi them comment nay.
REM [4] QUY TAC DU AN V1 CON HIEU LUC (TRU KHI YEU CAU MOI THAY THE)
REM - 16:9 = 1920x1080; 9:16 = 1080x1920; 30fps CFR, yuv420p.
REM - Bitrate VIDEO do thuc te 9.5..10.5Mbps; AAC stereo 256kbps.
REM - Clip hinh toc do 0.5x mac dinh; nhac MP3 khong doi toc do/cao do.
REM - Logo PNG Lakeside GOC; che kin Gemini; crop 9:16 co dinh/clip.
REM - Can kiem dinh hinh+tieng dau/giua/cuoi, noi lap, va file tai duoc.
REM - KHONG su dung Remotion; dung FFmpeg; khong thay logo AI.
REM [5] PHAN BIET TRANG THAI
REM - V5.1: nguoi dung da xac nhan chay tot.
REM - V5.2: nguoi dung da xac nhan khoi chay; chua co xac nhan QA het.
REM - Khong co du lich su de mo ta chinh xac moi loi tu V1..V4.
REM [6] NHAT KY PHIEN BAN MOI (THEM DONG O DAY SAU MOI LAN SUA)
REM - 2026-12-08 | V5.2 + comments | them ho so du an trong BAT,
REM   KHONG sua code thuc thi; chua kiem thu GUI Windows tai day.
REM [7] DANH SACH KIEM THU CAN LAM KHI NANG CAP
REM - Khoi dong Windows, kiem tra tat ca tab, nhap MP3/MP4, Save/Load.
REM - V5.1: Start/End 1.5 va 1,5, timeline, 2 crop/zoom, Shorts.
REM - V5.2: tick 1 MP3/N MP4; ratio MV, Shorts, combined, filenames.
REM - Test FFmpeg that: 16:9/9:16, watermark/PNG, bitrate, QA, loop.
REM - Ghi ket qua PASS/FAIL/CHUA TEST va loi trong khoi nay.
REM [8] V5.3 | 2026-12-08 | NEW MODULE "NOI NHIEU MV" (KHONG DUNG V5.2)
REM - THEM TAB "Nối nhiều MV"; load MP4 co ca hinh va am thanh; 16x9/9x16.
REM - KÉO THA VA NUT LEN/XUONG; NÓI THEO THU TU DA CHON.
REM - THONG TIN 3 DONG: Ca sỹ, Bài hát, Thơ (mau vang, canh trai duoi).
REM   Ca sy/Tho co nut AP DUNG TAT CA; BAI HAT nhap rieng moi MV.
REM - Thoi gian chu mac dinh 10s, tuy chinh rieng 0..600s, khong sua MV goc.
REM - xfade video 1s + acrossfade audio 1s; H264 30fps 10Mbps CBR,
REM   AAC stereo 256kbps; metadata, QA codec/fps/duration/bitrate.
REM - SAVE/LOAD RIENG tai %%LOCALAPPDATA%%\LakesideMVStudio\V5_3_NoiNhieuMV.json.
REM - SOURCE V5.2 SAU :PS_BODY GIU NGUYEN; V5.3 CHI THEM MODULE TRUOC RUN.
REM - Dung ffprobe kiem tra co am thanh, ty le, thoi luong; khong tron ratio.
REM - Khong tu cho la PASS GUI Windows neu chua chay tren PC Windows that.
REM - V5.2 REGRESSION: CHUA THU GUI that moi; duoc bao ve bang diff byte.
REM - V5.3 TEST: xem file NhatKy_KiemThu_V5_3.txt giao kem, ket qua ghi ro.
REM - KIEM THU TRONG PHIEN: ffmpeg graph 3 clip/2 diem noi 16x9 va 9x16: PASS.
REM - KIEM THU 2 CLIP MAU THUC TE (DA CAT 3-4s): PASS 1920x1080 va 1080x1920.
REM   Bitrate video 9.812 va 9.703 Mbps; AAC 251kbps, 30fps; DA XEM frame.
REM - KIEM TRA V5.2: SOURCE POWERSHELL GIU NGUYEN (diff); GUI WINDOWS CHUA TEST.
REM - TRANG THAI: V5.3 CHUA DUOC NGUOI DUNG XAC NHAN CHAY TREN PC.
REM - KET QUA XUAT: tao MP4 + sidecar .lks_v53.json (QA/thu tu/ten/timing).
REM [9] V5.3.1 | 2026-12-08 | SUA XUAT COLLECTION (GIU NGUYEN V5.2)
REM - PHAN ANH PC: chon XUAT collection hien Save As, sau do ma loi
REM   -1414549496 = FFmpeg AVERROR_OPTION_NOT_FOUND.
REM - KHONG KHANG DINH DUOC OPTION LOI CHI TU MA SO; bao cao FFmpeg cua
REM   PC nguoi dung chua duoc cung cap, nghi duong dan C:\ trong drawtext.
REM - KHAC PHUC: fontfile/textfile duoc staging trong thu muc tam, su dung
REM   ten ASCII tuong doi, ProcessStartInfo.WorkingDirectory = thu muc tam.
REM - BO SaveFileDialog: luu tu dong vao Thu muc luu dang cai trong V5.2
REM   (script:tbOut.Text); neu trung ten them _02, _03 ...; khong ghi de.
REM - Khi loi: copy FFmpeg report ra file <ten_collection>.mp4.ffmpeg_error.log
REM   trong thu muc dau ra de anh co the gui lai, hien 14 dong cuoi log.
REM - CHUA THU GUI WINDOWS THUC; can chay tren PC anh de xac nhan.
REM - Toan bo phan PowerShell V5.2 o truoc marker MODULE V5.3 GIU NGUYEN.
REM [10] V5.3.2 | 2026-12-08 | SUA TUONG THICH FFMPEG 9 (WIN10)
REM - NHAN DUOC LOG PC FFmpeg 9.0.2: Unrecognized option 'filter_complex_script'.
REM - NGUYEN NHAN DA XAC MINH: FFmpeg 9 da bo -filter_complex_script.
REM - FIX: thay DUY NHAT tham so -filter_complex_script thanh -/filter_complex.
REM   Cu phap moi nap graph tu file, phu hop FFmpeg 7+ va FFmpeg 9.
REM - DUY TRI: font/text relative path, crossfade tieng/hinh, auto save V5.3.1.
REM - DUNG FILE V5.2 CU GIU NGUYEN; khong doi logic V5.2/GUI timeline/shorts.
REM - TEST FFmpeg 7.1.5 Linux: PASS 3 MV 16:9, 2 MV 9:16, 12 MV 16:9.
REM - 12 MV = 12 lan dung clip mau 3s (25s sau 11 diem crossfade),
REM   KHONG phai 12 MV nguon thuc cua nguoi dung; bitrate ~9.92Mbps.
REM - Do tren Windows FFmpeg 9.0.2: CHUA THU; cu phap doc-file moi duoc
REM   ghi trong tai lieu FFmpeg 9; can chay tren PC Windows cua nguoi dung.
REM - GUI Windows + 12 MV tren PC nguoi dung: CHUA XAC NHAN, can test.
REM ============================================================================
setlocal
set "LKS_GUI_SELF=%~f0"
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:LKS_GUI_SELF,[Text.Encoding]::UTF8); $p=$t -split '(?m)^:PS_BODY\r?\n',2; if($p.Count -ne 2){throw 'Missing PS_BODY'}; $tok=$null; $err=$null; [void][System.Management.Automation.Language.Parser]::ParseInput($p[1],[ref]$tok,[ref]$err); if($err.Count -gt 0){$err|Select-Object -First 10|ForEach-Object {Write-Host $_.Message}; throw 'PowerShell syntax failed'}; Invoke-Expression $p[1]"
set "LKS_RC=%ERRORLEVEL%"
if not "%LKS_RC%"=="0" (
  echo LAKESIDE MV STUDIO V5 ERROR: %LKS_RC%
  pause
)
exit /b %LKS_RC%
































:PS_BODY
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
































$script:ff='D:\Setup\ffmpeg-9.0.2-essentials_build\bin\ffmpeg.exe'
$script:probe='D:\Setup\ffmpeg-9.0.2-essentials_build\bin\ffprobe.exe'
































if(-not (Test-Path -LiteralPath $script:ff)){
    $c=Get-Command ffmpeg.exe -ErrorAction SilentlyContinue
    if($c){$script:ff=$c.Source}
}
if(-not (Test-Path -LiteralPath $script:probe)){
    $c=Get-Command ffprobe.exe -ErrorAction SilentlyContinue
    if($c){$script:probe=$c.Source}
}
if(-not (Test-Path -LiteralPath $script:ff) -or
   -not (Test-Path -LiteralPath $script:probe)){
    [System.Windows.Forms.MessageBox]::Show(
        'Khong tim thay FFmpeg va ffprobe tren o D:',
        'Lakeside MV Studio'
    )|Out-Null
    exit 1
}
































$script:meta=$null
$script:frame=$null
$script:proc=$null
$script:job=$null
$script:queue=@()
$script:busy=$false
$script:updating=$false
$script:dragging=$false
$script:dragTarget=''
$script:dragStart=$null
$script:dragOld=$null
































$script:layoutH=@{
    Zoom=100; X=0; Y=0
    LogoPct=5.0; LogoX=1724; LogoY=889
}
$script:layoutV=@{
    Zoom=100; X=0; Y=0
    LogoPct=9.6; LogoX=946; LogoY=1766
}
































$script:tempFrame=Join-Path $env:TEMP 'LAKESIDE_MV_V2_FRAME.png'
$script:settingsPath='D:\LAKESIDE_MV_STUDIO_V5_2_GUI_settings.json'
































function Inv([double]$x){
    return $x.ToString(
        '0.###',
        [Globalization.CultureInfo]::InvariantCulture
    )
}
function ErrorBox([string]$s){
    [System.Windows.Forms.MessageBox]::Show(
        $s,'Lakeside MV Studio V5','OK','Error'
    )|Out-Null
}
function InfoBox([string]$s){
    [System.Windows.Forms.MessageBox]::Show(
        $s,'Lakeside MV Studio V5','OK','Information'
    )|Out-Null
}
function MakeLabel(
    [string]$t,[int]$x,[int]$y,[int]$w,[int]$h=24
){
    $c=New-Object System.Windows.Forms.Label
    $c.Text=$t
    $c.SetBounds($x,$y,$w,$h)
    $c.TextAlign='MiddleLeft'
    return $c
}
function MakeButton(
    [string]$t,[int]$x,[int]$y,[int]$w,[int]$h=27
){
    $c=New-Object System.Windows.Forms.Button
    $c.Text=$t
    $c.SetBounds($x,$y,$w,$h)
    return $c
}
function MakeNumber(
    [int]$x,[int]$y,[int]$w,
    [decimal]$min,[decimal]$max,[decimal]$value,
    [int]$places=0,[decimal]$step=1
){
    $c=New-Object System.Windows.Forms.NumericUpDown
    $c.SetBounds($x,$y,$w,26)
    $c.Minimum=$min
    $c.Maximum=$max
    $c.DecimalPlaces=$places
    $c.Increment=$step
    $c.Value=$value
    return $c
}
function Picker($txt,[string]$filter){
    $d=New-Object System.Windows.Forms.OpenFileDialog
    $d.Filter=$filter
    $d.CheckFileExists=$true
    if($txt.Text -and (Test-Path -LiteralPath $txt.Text)){
        $d.InitialDirectory=[IO.Path]::GetDirectoryName($txt.Text)
    }
    if($d.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK){
        $txt.Text=$d.FileName
        return $true
    }
    return $false
}
function ProbeDuration([string]$path){
    $r=& $script:probe -v error `
        -show_entries format=duration `
        -of default=noprint_wrappers=1:nokey=1 $path
































    if($LASTEXITCODE -ne 0 -or -not $r){
        throw ('Khong doc duoc thoi luong: '+$path)
    }
    return [double]::Parse(
        ([string]($r|Select-Object -First 1)).Trim(),
        [Globalization.CultureInfo]::InvariantCulture
    )
}
function ProbeVideo([string]$path){
    $r=& $script:probe -v error -select_streams v:0 `
        -show_entries 'stream=width,height:format=duration' `
        -of json $path
































    if($LASTEXITCODE -ne 0){
        throw ('Khong doc duoc video: '+$path)
    }
    $j=($r -join [Environment]::NewLine)|ConvertFrom-Json
    $v=@($j.streams)[0]
    if(-not $v){
        throw 'Video khong co hinh.'
    }
    return @{
        W=[int]$v.width
        H=[int]$v.height
        D=[double]::Parse(
            [string]$j.format.duration,
            [Globalization.CultureInfo]::InvariantCulture
        )
    }
}
function AspectSize{
    if($script:aspect.SelectedIndex -eq 1){
        return @{W=1080;H=1920}
    }
    return @{W=1920;H=1080}
}
function Layout{
    if($script:aspect.SelectedIndex -eq 1){
        return $script:layoutV
    }
    return $script:layoutH
}
function GetGeometry(
    [int]$sw,[int]$sh,[int]$dw,[int]$dh,
    [double]$zoom,[int]$x,[int]$y
){
    $base=[Math]::Max($dw/[double]$sw,$dh/[double]$sh)
    $factor=$base*$zoom/100.0
    $fw=[int](2*[Math]::Ceiling(($sw*$factor)/2.0))
    $fh=[int](2*[Math]::Ceiling(($sh*$factor)/2.0))
    $limX=[int][Math]::Floor([Math]::Abs($fw-$dw)/2.0)
    $limY=[int][Math]::Floor([Math]::Abs($fh-$dh)/2.0)
    $dx=[Math]::Max(-$limX,[Math]::Min($limX,$x))
    $dy=[Math]::Max(-$limY,[Math]::Min($limY,$y))
    $px=[int][Math]::Floor(($dw-$fw)/2.0+$dx)
    $py=[int][Math]::Floor(($dh-$fh)/2.0+$dy)
    return @{
        FW=$fw;FH=$fh;DX=$dx;DY=$dy;PX=$px;PY=$py
    }
}
function ClampLayout{
    if(-not $script:meta){return}
    $s=Layout
    $sz=AspectSize
    $g=GetGeometry `
        $script:meta.W $script:meta.H `
        $sz.W $sz.H $s.Zoom $s.X $s.Y
    $s.X=$g.DX
    $s.Y=$g.DY
    $logoSize=[int][Math]::Round(
        $sz.W*$s.LogoPct/100.0
    )
    $s.LogoX=[Math]::Max(
        0,[Math]::Min($sz.W-$logoSize,$s.LogoX)
    )
    $s.LogoY=[Math]::Max(
        0,[Math]::Min($sz.H-$logoSize,$s.LogoY)
    )
}
function SaveSettings{
    try{
        $o=@{
            Video=$script:tbVideo.Text
            Music=$script:tbMusic.Text
            Logo=$script:tbLogo.Text
            Output=$script:tbOut.Text
            H=$script:layoutH
            V=$script:layoutV
            Speed=[double]$script:numSpeed.Value
        }
        $o|ConvertTo-Json -Depth 6|
            Set-Content -LiteralPath $script:settingsPath `
            -Encoding UTF8
    }catch{}
}
































$form=New-Object System.Windows.Forms.Form
$form.Text='LAKESIDE MV STUDIO V5.1 - SUA NHAP GIO TIMELINE'
$form.ClientSize=[System.Drawing.Size]::new(1200,690)
$form.MinimumSize=[System.Drawing.Size]::new(1000,590)
$form.StartPosition='CenterScreen'
$form.WindowState=[System.Windows.Forms.FormWindowState]::Maximized
$form.AutoScaleMode=[System.Windows.Forms.AutoScaleMode]::None
$form.Font=[System.Drawing.Font]::new('Segoe UI',9)
$form.BackColor=[System.Drawing.Color]::FromArgb(
    245,247,250
)
































$root=New-Object System.Windows.Forms.TableLayoutPanel
$root.Dock='Fill'
$root.ColumnCount=1
$root.RowCount=4
$root.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute,58))|Out-Null
$root.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Percent,100))|Out-Null
$root.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute,206))|Out-Null
$root.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute,26))|Out-Null
$form.Controls.Add($root)
































$files=New-Object System.Windows.Forms.TableLayoutPanel
$files.Dock='Fill'
$files.ColumnCount=3
$files.RowCount=2
$files.Padding=[System.Windows.Forms.Padding]::new(
    8,5,8,2
)
$files.ColumnStyles.Add(
    [System.Windows.Forms.ColumnStyle]::new(
        [System.Windows.Forms.SizeType]::Absolute,104
    )
)|Out-Null
$files.ColumnStyles.Add(
    [System.Windows.Forms.ColumnStyle]::new(
        [System.Windows.Forms.SizeType]::Percent,100
    )
)|Out-Null
$files.ColumnStyles.Add(
    [System.Windows.Forms.ColumnStyle]::new(
        [System.Windows.Forms.SizeType]::Absolute,112
    )
)|Out-Null
































for($i=0;$i -lt 2;$i++){
    $files.RowStyles.Add(
        [System.Windows.Forms.RowStyle]::new(
            [System.Windows.Forms.SizeType]::Percent,50
        )
    )|Out-Null
}
$root.Controls.Add($files,0,0)
































$script:tbVideo=New-Object System.Windows.Forms.TextBox
$script:tbMusic=New-Object System.Windows.Forms.TextBox
$script:tbLogo=New-Object System.Windows.Forms.TextBox
$script:tbOut=New-Object System.Windows.Forms.TextBox
$txtList=@($script:tbLogo,$script:tbOut)
$labels=@('Logo PNG:','Thu muc luu:')
$buttons=@('Chon PNG','Chon Thu Muc')
$pickBtns=@()
































for($i=0;$i -lt 2;$i++){
    $lbl=New-Object System.Windows.Forms.Label
    $lbl.Text=$labels[$i]
    $lbl.Dock='Fill'
    $lbl.TextAlign='MiddleLeft'
    $files.Controls.Add($lbl,0,$i)
































    $txt=$txtList[$i]
    $txt.ReadOnly=$true
    $txt.Dock='Fill'
    $txt.Margin=[System.Windows.Forms.Padding]::new(
        2,4,5,2
    )
    $files.Controls.Add($txt,1,$i)
































    $b=New-Object System.Windows.Forms.Button
    $b.Text=$buttons[$i]
    $b.Dock='Fill'
    $b.Margin=[System.Windows.Forms.Padding]::new(
        3,3,1,2
    )
    $files.Controls.Add($b,2,$i)
    $pickBtns+=,$b
}
































$script:tbOut.Text='D:\MV_LAKESIDE_OUTPUT'
if(Test-Path -LiteralPath 'D:\Huy hiệu logo Lakeside Homestay.png'){
    $script:tbLogo.Text='D:\Huy hiệu logo Lakeside Homestay.png'
}
































































# V3 pair lists. Music and clip ordering can be edited independently.
$script:musicItems=[System.Collections.ArrayList]::new()
$script:videoItems=[System.Collections.ArrayList]::new()
$script:layouts=@{}
$script:musicFolder=''
$script:videoFolder=''
$script:activeVideoPath=''
$script:currentRow=-1
$script:syncLists=$false
$script:loadingBatch=$false
$script:batchSettingsPath='D:\LAKESIDE_MV_STUDIO_V5_2_BATCH.json'
$script:legacyBatchPath='D:\LAKESIDE_MV_STUDIO_V5_BATCH.json'
$script:choiceMusicPath=''
$script:choiceVideoPaths=@{}
$script:choiceSync=$false
$script:sequenceInstances=@{}
$script:shortSettings=@{}
$script:timelineRects=[System.Collections.ArrayList]::new()
$script:timelineMode=''
$script:timelineStartX=0
$script:timelineInitial=0.0
$script:syncTimeline=$false
$script:timelinePps=12.0
$script:trimFieldBusy=$false
$script:batchExported=0
$script:batchSkipped=0
$script:dragOrigin=$null
































# Resizable separation between the 3 source lists and large preview area.
$midSplit=New-Object System.Windows.Forms.SplitContainer
$midSplit.Dock='Fill'
$midSplit.Orientation=[System.Windows.Forms.Orientation]::Horizontal
$midSplit.SplitterWidth=6
$root.Controls.Add($midSplit,0,1)
$form.Add_Shown({
    $available=[int]$midSplit.ClientSize.Height
    if($available -gt 310){
        $midSplit.SplitterDistance=[int][Math]::Min(142,[Math]::Max(96,$available*0.28))
    }
})








$pairPanel=New-Object System.Windows.Forms.TableLayoutPanel
$pairPanel.Dock='Fill';$pairPanel.ColumnCount=3;$pairPanel.RowCount=1
$pairPanel.ColumnStyles.Add([System.Windows.Forms.ColumnStyle]::new([System.Windows.Forms.SizeType]::Percent,35))|Out-Null
$pairPanel.ColumnStyles.Add([System.Windows.Forms.ColumnStyle]::new([System.Windows.Forms.SizeType]::Percent,29))|Out-Null
$pairPanel.ColumnStyles.Add([System.Windows.Forms.ColumnStyle]::new([System.Windows.Forms.SizeType]::Percent,36))|Out-Null
$midSplit.Panel1.Controls.Add($pairPanel)
$leftListGroup=New-Object System.Windows.Forms.GroupBox
$leftListGroup.Text='MP3 | CHON / XOA / XOA HET | [x]=xuat'
$leftListGroup.Dock='Fill';$pairPanel.Controls.Add($leftListGroup,0,0)
$rightListGroup=New-Object System.Windows.Forms.GroupBox
$rightListGroup.Text='MP4 | CHON / XOA / XOA HET | so dau file'
$rightListGroup.Dock='Fill';$pairPanel.Controls.Add($rightListGroup,1,0)
$mpPanel=New-Object System.Windows.Forms.TableLayoutPanel
$mpPanel.Dock='Fill';$mpPanel.ColumnCount=1;$mpPanel.RowCount=2
$mpPanel.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute,34))|Out-Null
$mpPanel.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Percent,100))|Out-Null
$leftListGroup.Controls.Add($mpPanel)
$vpPanel=New-Object System.Windows.Forms.TableLayoutPanel
$vpPanel.Dock='Fill';$vpPanel.ColumnCount=1;$vpPanel.RowCount=2
$vpPanel.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute,34))|Out-Null
$vpPanel.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Percent,100))|Out-Null
$rightListGroup.Controls.Add($vpPanel)
$mpButtons=New-Object System.Windows.Forms.FlowLayoutPanel
$mpButtons.Dock='Fill';$mpButtons.WrapContents=$false;$mpPanel.Controls.Add($mpButtons,0,0)
$vpButtons=New-Object System.Windows.Forms.FlowLayoutPanel
$vpButtons.Dock='Fill';$vpButtons.WrapContents=$false;$vpPanel.Controls.Add($vpButtons,0,0)
$pickMusicFolder=MakeButton 'CHON MP3' 0 0 100 26
$musicDelete=MakeButton 'XOA' 0 0 54 26
$musicClear=MakeButton 'XOA HET' 0 0 64 26
$musicUp=MakeButton 'Len' 0 0 36 26
$musicDown=MakeButton 'Xuong' 0 0 46 26
$musicMark=MakeButton 'Dau/Bo' 0 0 53 26
$musicMarkAll=MakeButton 'Tat ca' 0 0 57 26
$mpButtons.Controls.AddRange(@($pickMusicFolder,$musicDelete,$musicClear,$musicUp,$musicDown,$musicMark,$musicMarkAll))
$pickVideoFolder=MakeButton 'CHON MP4' 0 0 102 26
$videoDelete=MakeButton 'XOA' 0 0 56 26
$videoClear=MakeButton 'XOA HET' 0 0 66 26
$videoUp=MakeButton 'Len' 0 0 37 26
$videoDown=MakeButton 'Xuong' 0 0 49 26
$vpButtons.Controls.AddRange(@($pickVideoFolder,$videoDelete,$videoClear,$videoUp,$videoDown))
$script:musicBox=New-Object System.Windows.Forms.ListBox
$script:musicBox.Dock='Fill';$script:musicBox.IntegralHeight=$false
$script:musicBox.SelectionMode=[System.Windows.Forms.SelectionMode]::MultiExtended
$script:musicBox.HorizontalScrollbar=$true;$script:musicBox.AllowDrop=$true
$mpPanel.Controls.Add($script:musicBox,0,1)
$script:videoBox=New-Object System.Windows.Forms.ListBox
$script:videoBox.Dock='Fill';$script:videoBox.IntegralHeight=$false
$script:videoBox.SelectionMode=[System.Windows.Forms.SelectionMode]::MultiExtended
$script:videoBox.HorizontalScrollbar=$true;$script:videoBox.AllowDrop=$true
$vpPanel.Controls.Add($script:videoBox,0,1)
















# Sequence of source clips for the currently selected song.
$script:sequenceExtras=@{}
$script:syncSequence=$false
$script:sequenceDragStart=$null
$sequenceGroup=New-Object System.Windows.Forms.GroupBox
$sequenceGroup.Dock='Fill'
$sequenceGroup.Text='CAC PHAN CANH | THEM TRUNG MP4 | CROP RIENG | KEO TIMELINE'
$pairPanel.Controls.Add($sequenceGroup,2,0)
$sequenceLayout=New-Object System.Windows.Forms.TableLayoutPanel
$sequenceLayout.Dock='Fill';$sequenceLayout.ColumnCount=1;$sequenceLayout.RowCount=2
$sequenceLayout.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute,32))|Out-Null
$sequenceLayout.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Percent,100))|Out-Null
$sequenceGroup.Controls.Add($sequenceLayout)
$sequenceTools=New-Object System.Windows.Forms.FlowLayoutPanel
$sequenceTools.Dock='Fill';$sequenceTools.WrapContents=$false
$sequenceLayout.Controls.Add($sequenceTools,0,0)
$sequenceAdd=MakeButton 'Them clip' 0 0 94 26
$sequenceRemove=MakeButton 'Xoa clip' 0 0 89 26
$sequenceUp=MakeButton 'Len' 0 0 48 26
$sequenceDown=MakeButton 'Xuong' 0 0 57 26
$sequenceTools.Controls.AddRange(@($sequenceAdd,$sequenceRemove,$sequenceUp,$sequenceDown))
$script:sequenceBox=New-Object System.Windows.Forms.ListBox
$script:sequenceBox.Dock='Fill';$script:sequenceBox.AllowDrop=$true
$script:sequenceBox.HorizontalScrollbar=$true;$script:sequenceBox.IntegralHeight=$false
$sequenceLayout.Controls.Add($script:sequenceBox,0,1)








$previewGrid=New-Object System.Windows.Forms.TableLayoutPanel
$previewGrid.Dock='Fill'
$previewGrid.ColumnCount=1
$previewGrid.RowCount=2
$previewGrid.RowStyles.Add(
    [System.Windows.Forms.RowStyle]::new(
        [System.Windows.Forms.SizeType]::Absolute,37
    )
)|Out-Null
$previewGrid.RowStyles.Add(
    [System.Windows.Forms.RowStyle]::new(
        [System.Windows.Forms.SizeType]::Percent,100
    )
)|Out-Null
$midSplit.Panel2.Controls.Add($previewGrid)
































$timeRow=New-Object System.Windows.Forms.FlowLayoutPanel
$timeRow.Dock='Fill'
$timeRow.WrapContents=$false
$timeRow.Padding=[System.Windows.Forms.Padding]::new(
    9,1,0,0
)
$timeRow.Controls.Add((
    MakeLabel 'Thoi diem clip:' 0 0 103
))
































$script:trackTime=New-Object System.Windows.Forms.TrackBar
$script:trackTime.Width=290
$script:trackTime.Height=34
$script:trackTime.Minimum=0
$script:trackTime.Maximum=90
$script:trackTime.TickFrequency=10
$timeRow.Controls.Add($script:trackTime)
































$script:timeLabel=MakeLabel '0.0 s' 0 0 65
$timeRow.Controls.Add($script:timeLabel)
































$frameBtn=New-Object System.Windows.Forms.Button
$frameBtn.Text='Lay khung hinh'
$frameBtn.Width=134
$frameBtn.Height=28
$timeRow.Controls.Add($frameBtn)
































$timeRow.Controls.Add((
    MakeLabel '   Ty le xem:' 0 0 94
))
































$script:aspect=New-Object System.Windows.Forms.ComboBox
$script:aspect.DropDownStyle='DropDownList'
$script:aspect.Width=155
[void]$script:aspect.Items.Add('16:9 - YouTube')
[void]$script:aspect.Items.Add('9:16 - TikTok')
$script:aspect.SelectedIndex=0
$timeRow.Controls.Add($script:aspect)
$timeRow.Controls.Add((
    MakeLabel '  Keo hinh / logo ben phai' 0 0 200
))
$collapseLists=MakeButton 'THU GON DANH SACH' 0 0 164 28
$timeRow.Controls.Add($collapseLists)
$collapseLists.Add_Click({
    if($midSplit.ClientSize.Height -lt 280){return}
    if($midSplit.SplitterDistance -gt 105){
        $midSplit.SplitterDistance=94
        $collapseLists.Text='MO RONG DANH SACH'
    }else{
        $midSplit.SplitterDistance=142
        $collapseLists.Text='THU GON DANH SACH'
    }
})
$previewGrid.Controls.Add($timeRow,0,0)
































# FIX V2: Let Windows finish the layout before setting
# SplitterDistance. Do NOT set PanelMinSize too early.
$split=New-Object System.Windows.Forms.SplitContainer
$split.Dock='Fill'
$split.Orientation='Vertical'
$split.SplitterWidth=8
$previewGrid.Controls.Add($split,0,1)
































$form.Add_Shown({
    $available=[int]$split.ClientSize.Width
    if($available -gt 100){
        $split.SplitterDistance=[int][Math]::Floor($available/2)
    }
})
































$leftGroup=New-Object System.Windows.Forms.GroupBox
$leftGroup.Text='Hinh goc - xem watermark Gemini'
$leftGroup.Dock='Fill'
$split.Panel1.Controls.Add($leftGroup)
































$script:sourcePic=New-Object System.Windows.Forms.PictureBox
$script:sourcePic.Dock='Fill'
$script:sourcePic.BackColor=[System.Drawing.Color]::Black
$script:sourcePic.SizeMode='Zoom'
$leftGroup.Controls.Add($script:sourcePic)
































$rightGroup=New-Object System.Windows.Forms.GroupBox
$rightGroup.Text='Xem truoc - keo HINH hoac LOGO bang chuot'
$rightGroup.Dock='Fill'
$split.Panel2.Controls.Add($rightGroup)
































$script:outputPic=New-Object System.Windows.Forms.PictureBox
$script:outputPic.Dock='Fill'
$script:outputPic.BackColor=[System.Drawing.Color]::Black
$script:outputPic.SizeMode='Zoom'
$script:outputPic.Cursor=[System.Windows.Forms.Cursors]::Hand
$rightGroup.Controls.Add($script:outputPic)
































$tab=New-Object System.Windows.Forms.TabControl
$tab.Dock='Fill'
$root.Controls.Add($tab,0,2)
































$pageFrame=New-Object System.Windows.Forms.TabPage
$pageFrame.Text='KHUNG HINH / TOC DO'
$pageLogo=New-Object System.Windows.Forms.TabPage
$pageLogo.Text='LOGO'
$pageExport=New-Object System.Windows.Forms.TabPage
$pageExport.Text='XUAT MV'
$pageTimeline=New-Object System.Windows.Forms.TabPage
$pageTimeline.Text='TIMELINE / CAT CLIP'
$pageShort=New-Object System.Windows.Forms.TabPage
$pageShort.Text='SHORTS'
$pageChoice=New-Object System.Windows.Forms.TabPage
$pageChoice.Text='GHEP THEO LUA CHON (V5.2)'
$tab.TabPages.AddRange(@(
    $pageFrame,$pageLogo,$pageTimeline,$pageShort,$pageExport,$pageChoice
))
































# Compact settings leave the vast majority of screen height to the two previews.
$pageFrame.Controls.Add((MakeLabel 'ZOOM (%):' 12 10 86))
$script:numZoom=MakeNumber 97 8 78 60 250 100 0 5
$pageFrame.Controls.Add($script:numZoom)
$pageFrame.Controls.Add((MakeLabel 'X (px):' 191 10 55))
$script:numX=MakeNumber 247 8 81 -5000 5000 0 0 10
$pageFrame.Controls.Add($script:numX)
$pageFrame.Controls.Add((MakeLabel 'Y (px):' 350 10 54))
$script:numY=MakeNumber 405 8 82 -5000 5000 0 0 10
$pageFrame.Controls.Add($script:numY)
$pageFrame.Controls.Add((MakeLabel 'TOC DO:' 506 10 77))
$script:numSpeed=MakeNumber 587 8 83 0.2 2.0 0.5 1 0.1
$pageFrame.Controls.Add($script:numSpeed)
$resetFrame=MakeButton 'CAN GIUA / ZOOM 100%' 694 8 195 27
$pageFrame.Controls.Add($resetFrame)
$pageFrame.Controls.Add((MakeLabel 'V5: Crop/zoom/toc do theo TUNG PHAN CANH. Mot MP4 them nhieu lan; moi lan cat va crop rieng.' 12 51 1130))








$pageLogo.Controls.Add((MakeLabel 'SIZE LOGO (%):' 12 10 120))
$script:numLogoPct=MakeNumber 138 8 78 1 40 5 1 0.5
$pageLogo.Controls.Add($script:numLogoPct)
$pageLogo.Controls.Add((MakeLabel 'X (px):' 243 10 65))
$script:numLogoX=MakeNumber 310 8 88 0 5000 1724 0 10
$pageLogo.Controls.Add($script:numLogoX)
$pageLogo.Controls.Add((MakeLabel 'Y (px):' 424 10 65))
$script:numLogoY=MakeNumber 492 8 88 0 5000 889 0 10
$pageLogo.Controls.Add($script:numLogoY)
$resetLogo=MakeButton 'LOGO GOC DUOI PHAI' 602 8 202 27
$pageLogo.Controls.Add($resetLogo)
$applyLogoAll=MakeButton 'AP DUNG TAT' 824 8 154 27
$pageLogo.Controls.Add($applyLogoAll)
$pageLogo.Controls.Add((MakeLabel 'Chinh mau 16:9/9:16 roi AP DUNG TAT cung ty le cho tat ca bai. Can kiem tra watermark moi clip.' 12 51 1130))








$exportPreview=MakeButton 'THU 25 GIAY' 12 7 169 33
$exportH=MakeButton 'XUAT CAP DANG CHON' 190 7 218 33
$exportV=MakeButton 'XUAT BAI DANH DAU' 418 7 217 33
$exportBoth=MakeButton 'XUAT TAT CA' 646 7 178 33
$openFolder=MakeButton 'MO THU MUC' 835 7 164 33
$pageExport.Controls.AddRange(@(
    $exportPreview,$exportH,$exportV,$exportBoth,$openFolder
))
$pageExport.Controls.Add((MakeLabel 'TY LE XUAT:' 12 51 104))
$script:exportRatio=New-Object System.Windows.Forms.ComboBox
$script:exportRatio.DropDownStyle='DropDownList'
$script:exportRatio.SetBounds(124,48,232,27)
[void]$script:exportRatio.Items.Add('CHI 16:9 - YouTube')
[void]$script:exportRatio.Items.Add('CHI 9:16 - TikTok')
[void]$script:exportRatio.Items.Add('CA HAI TY LE')
$script:exportRatio.SelectedIndex=0
$pageExport.Controls.Add($script:exportRatio)
$pageExport.Controls.Add((MakeLabel 'Ap dung cho cap dang chon, bai danh dau va tat ca. MP3 day du | H264 10Mbps | AAC 256k.' 368 51 825))









# V5: Timeline editor on its own tab, preserving both large preview windows.
$pageTimeline.Controls.Add((MakeLabel 'Keo MEP TRAI / MEP PHAI de cat; keo GIUA de doi thu tu. Moi phan canh co crop rieng.' 12 4 1120))
$pageTimeline.Controls.Add((MakeLabel 'Bat dau (s):' 13 33 94))
$script:trimStart=MakeNumber 107 31 96 0 36000 0 2 0.1
$pageTimeline.Controls.Add($script:trimStart)
$pageTimeline.Controls.Add((MakeLabel 'Ket thuc (s):' 222 33 97))
$script:trimEnd=MakeNumber 318 31 96 0 36000 10 2 0.1
$pageTimeline.Controls.Add($script:trimEnd)
$applyTrim=MakeButton 'CAT THEO SO' 430 30 135 28
$pageTimeline.Controls.Add($applyTrim)
$duplicateClip=MakeButton 'NHAN DOI CLIP DANG CHON' 581 30 212 28
$pageTimeline.Controls.Add($duplicateClip)
$resetTrim=MakeButton 'LAY TOAN BO CLIP' 803 30 184 28
$pageTimeline.Controls.Add($resetTrim)
$script:timelineSummary=MakeLabel 'Tong: 0s' 994 31 190 27
$pageTimeline.Controls.Add($script:timelineSummary)
$timelineScroll=New-Object System.Windows.Forms.Panel
$timelineScroll.SetBounds(12,67,1147,89)
$timelineScroll.Anchor='Top,Left,Right'
$timelineScroll.AutoScroll=$true
$timelineScroll.BorderStyle='FixedSingle'
$timelineScroll.BackColor=[System.Drawing.Color]::FromArgb(30,35,43)
$pageTimeline.Controls.Add($timelineScroll)
$script:timelineCanvas=New-Object System.Windows.Forms.PictureBox
$script:timelineCanvas.Location=[System.Drawing.Point]::new(0,0)
$script:timelineCanvas.Width=1100
$script:timelineCanvas.Height=65
$script:timelineCanvas.BackColor=[System.Drawing.Color]::FromArgb(30,35,43)
$script:timelineCanvas.Cursor=[System.Windows.Forms.Cursors]::Hand
$timelineScroll.Controls.Add($script:timelineCanvas)

# V5: music slice settings are per song. Default 20 seconds.
$pageShort.Controls.Add((MakeLabel 'CACH TIM DOAN:' 13 10 119))
$script:shortMode=New-Object System.Windows.Forms.ComboBox
$script:shortMode.DropDownStyle='DropDownList'
$script:shortMode.SetBounds(135,8,176,26)
[void]$script:shortMode.Items.Add('TU DONG PHAN TICH')
[void]$script:shortMode.Items.Add('NHAP THOI GIAN')
$script:shortMode.SelectedIndex=0
$pageShort.Controls.Add($script:shortMode)
$pageShort.Controls.Add((MakeLabel 'DAI (GIAY):' 330 10 96))
$script:shortLength=MakeNumber 424 8 78 2 180 20 0 1
$pageShort.Controls.Add($script:shortLength)
$pageShort.Controls.Add((MakeLabel 'BAT DAU:' 521 10 85))
$script:shortStart=New-Object System.Windows.Forms.TextBox
$script:shortStart.SetBounds(601,8,82,27)
$script:shortStart.Text='00:00'
$pageShort.Controls.Add($script:shortStart)
$pageShort.Controls.Add((MakeLabel 'KET THUC:' 704 10 82))
$script:shortEnd=New-Object System.Windows.Forms.TextBox
$script:shortEnd.SetBounds(784,8,82,27)
$script:shortEnd.Text=''
$pageShort.Controls.Add($script:shortEnd)
$pageShort.Controls.Add((MakeLabel 'De trong: dung thoi luong. Dinh dang MM:SS hoac giay.' 875 10 305))
$findHook=MakeButton 'TIM DOAN HAY (BAI NAY)' 12 46 222 32
$shortOne=MakeButton 'XUAT SHORT BAI NAY' 249 46 200 32
$shortMarked=MakeButton 'XUAT SHORT DANH DAU' 464 46 216 32
$shortAll=MakeButton 'XUAT SHORT TAT CA' 696 46 192 32
$pageShort.Controls.AddRange(@($findHook,$shortOne,$shortMarked,$shortAll))
$script:shortResult=MakeLabel 'Tuy chon rieng tung bai. Tu dong chi la goi y, co the chinh tay. MP4 9:16 co nhac.' 12 88 1120 30
$pageShort.Controls.Add($script:shortResult)
$pageShort.Controls.Add((MakeLabel 'Shorts duoc luu trong thu muc XUAT. Dung cung timeline/crop; nhac lay dung doan da chon; khong thay doi MP3 goc.' 12 127 1130 26))


# V5.2: this tab is additive; original V5.1 export buttons and pairing remain untouched.
$pageChoice.Controls.Add((MakeLabel 'MP3: DANH DAU DUNG 1 BAI' 12 3 315 23))
$pageChoice.Controls.Add((MakeLabel 'MP4: DANH DAU BAO NHIEU CLIP TUY Y' 328 3 436 23))
$script:choiceMusicBox=New-Object System.Windows.Forms.CheckedListBox
$script:choiceMusicBox.CheckOnClick=$true
$script:choiceMusicBox.HorizontalScrollbar=$true
$script:choiceMusicBox.SetBounds(12,26,305,130)
$pageChoice.Controls.Add($script:choiceMusicBox)
$script:choiceVideoBox=New-Object System.Windows.Forms.CheckedListBox
$script:choiceVideoBox.CheckOnClick=$true
$script:choiceVideoBox.HorizontalScrollbar=$true
$script:choiceVideoBox.SetBounds(328,26,430,130)
$pageChoice.Controls.Add($script:choiceVideoBox)
$choiceAll=MakeButton 'CHON TAT CA MP4' 770 7 153 27
$choiceNone=MakeButton 'BO CHON MP4' 931 7 133 27
$choiceRefresh=MakeButton 'LAM MOI' 1072 7 88 27
$pageChoice.Controls.AddRange(@($choiceAll,$choiceNone,$choiceRefresh))
$script:choiceWhat=New-Object System.Windows.Forms.ComboBox
$script:choiceWhat.DropDownStyle='DropDownList'
$script:choiceWhat.SetBounds(770,41,181,25)
[void]$script:choiceWhat.Items.Add('CA MV + SHORTS')
[void]$script:choiceWhat.Items.Add('CHI MV')
[void]$script:choiceWhat.Items.Add('CHI SHORTS')
$script:choiceWhat.SelectedIndex=0
$pageChoice.Controls.Add($script:choiceWhat)
$script:choiceRatio=New-Object System.Windows.Forms.ComboBox
$script:choiceRatio.DropDownStyle='DropDownList'
$script:choiceRatio.SetBounds(960,41,198,25)
[void]$script:choiceRatio.Items.Add('MV 16:9')
[void]$script:choiceRatio.Items.Add('MV 9:16')
[void]$script:choiceRatio.Items.Add('MV CA HAI TY LE')
$script:choiceRatio.SelectedIndex=0
$pageChoice.Controls.Add($script:choiceRatio)
$script:choiceSummary=MakeLabel 'Chon 1 MP3 va cac MP4 de xuat doc lap.' 770 72 398 28
$pageChoice.Controls.Add($script:choiceSummary)
$choiceExport=MakeButton 'XUAT 1 NHAC x N CLIP DA TICK' 770 103 390 35
$pageChoice.Controls.Add($choiceExport)
$pageChoice.Controls.Add((MakeLabel 'Moi MP4 = 1 video doc lap. Clip cung ten/duong dan khong bi noi voi clip khac. Khong can xoa file da nap.' 12 158 1140 22))

$footer=New-Object System.Windows.Forms.TableLayoutPanel
$footer.Dock='Fill'
$footer.ColumnCount=1
$footer.RowCount=2
$footer.RowStyles.Add(
    [System.Windows.Forms.RowStyle]::new(
        [System.Windows.Forms.SizeType]::Absolute,16
    )
)|Out-Null
$footer.RowStyles.Add(
    [System.Windows.Forms.RowStyle]::new(
        [System.Windows.Forms.SizeType]::Percent,100
    )
)|Out-Null
$root.Controls.Add($footer,0,3)
































$script:status=New-Object System.Windows.Forms.Label
$script:status.Text='V5: TIMELINE CAT CLIP, CROP RIENG TUNG CANH, SHORTS TU DONG.'
$script:status.Dock='Fill'
$script:status.TextAlign='MiddleLeft'
$footer.Controls.Add($script:status,0,0)
































$script:progress=New-Object System.Windows.Forms.ProgressBar
$script:progress.Dock='Fill'
$script:progress.Minimum=0
$script:progress.Maximum=100
$footer.Controls.Add($script:progress,0,1)
































function PullLayout{
    if($script:updating){return}
    $s=Layout
    $s.Zoom=[int]$script:numZoom.Value
    $s.X=[int]$script:numX.Value
    $s.Y=[int]$script:numY.Value
    $s.LogoPct=[double]$script:numLogoPct.Value
    $s.LogoX=[int]$script:numLogoX.Value
    $s.LogoY=[int]$script:numLogoY.Value
    ClampLayout
    PushLayout
    SaveBatch
}
function PushLayout{
    $script:updating=$true
    $s=Layout
    $script:numZoom.Value=[decimal]$s.Zoom
    $script:numX.Value=[decimal]$s.X
    $script:numY.Value=[decimal]$s.Y
    $script:numLogoPct.Value=[decimal]$s.LogoPct
    $script:numLogoX.Value=[decimal]$s.LogoX
    $script:numLogoY.Value=[decimal]$s.LogoY
    $script:updating=$false
    DrawFrame
}
function PictureCoordinate($point){
    if(-not $script:outputPic.Image){
        return $null
    }
    $box=$script:outputPic.ClientSize
    $img=$script:outputPic.Image
    $scale=[Math]::Min(
        $box.Width/[double]$img.Width,
        $box.Height/[double]$img.Height
    )
    $ww=$img.Width*$scale
    $hh=$img.Height*$scale
    $left=($box.Width-$ww)/2.0
    $top=($box.Height-$hh)/2.0
































    if(
        $point.X -lt $left -or
        $point.X -gt ($left+$ww) -or
        $point.Y -lt $top -or
        $point.Y -gt ($top+$hh)
    ){
        return $null
    }
    return [System.Drawing.Point]::new(
        [int][Math]::Round(($point.X-$left)/$scale),
        [int][Math]::Round(($point.Y-$top)/$scale)
    )
}
function DrawFrame{
    if(-not $script:frame -or -not $script:meta){
        return
    }
    $sz=AspectSize
    $s=Layout
    $ginfo=GetGeometry `
        $script:meta.W $script:meta.H `
        $sz.W $sz.H $s.Zoom $s.X $s.Y
































    $bmp=[System.Drawing.Bitmap]::new($sz.W,$sz.H)
    $graphics=[System.Drawing.Graphics]::FromImage($bmp)
    try{
        $graphics.Clear([System.Drawing.Color]::Black)
        $graphics.InterpolationMode=[System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
































        if($s.Zoom -lt 100){
            $base=[Math]::Max(
                $sz.W/[double]$script:meta.W,
                $sz.H/[double]$script:meta.H
            )
            $bw=[int][Math]::Ceiling(
                $script:meta.W*$base
            )
            $bh=[int][Math]::Ceiling(
                $script:meta.H*$base
            )
            $bx=[int][Math]::Floor(($sz.W-$bw)/2.0)
            $by=[int][Math]::Floor(($sz.H-$bh)/2.0)
            $graphics.DrawImage(
                $script:frame,
                [System.Drawing.Rectangle]::new(
                    $bx,$by,$bw,$bh
                )
            )
            $brush=[System.Drawing.SolidBrush]::new(
                [System.Drawing.Color]::FromArgb(
                    95,25,25,25
                )
            )
            $graphics.FillRectangle(
                $brush,0,0,$sz.W,$sz.H
            )
            $brush.Dispose()
        }
































        $graphics.DrawImage(
            $script:frame,
            [System.Drawing.Rectangle]::new(
                $ginfo.PX,$ginfo.PY,
                $ginfo.FW,$ginfo.FH
            )
        )
































        if(Test-Path -LiteralPath $script:tbLogo.Text -PathType Leaf){
            $logo=[System.Drawing.Image]::FromFile(
                $script:tbLogo.Text
            )
            try{
                $lw=[int][Math]::Round(
                    $sz.W*$s.LogoPct/100.0
                )
                $graphics.DrawImage(
                    $logo,
                    [System.Drawing.Rectangle]::new(
                        $s.LogoX,$s.LogoY,$lw,$lw
                    )
                )
            }finally{
                $logo.Dispose()
            }
        }
    }finally{
        $graphics.Dispose()
    }
    $old=$script:outputPic.Image
    $script:outputPic.Image=$bmp
    if($old){
        $old.Dispose()
    }
}
function ExtractFrame{
    if(-not (Test-Path -LiteralPath $script:tbVideo.Text -PathType Leaf)){
        throw 'Chua chon MP4.'
    }
    if(-not $script:meta){
        $script:meta=ProbeVideo $script:tbVideo.Text
    }
    $sec=[Math]::Max(
        0,[Math]::Min(
            $script:meta.D-0.05,
            $script:trackTime.Value/10.0
        )
    )
    & $script:ff -hide_banner -nostdin -loglevel error -y `
        -ss (Inv $sec) -i $script:tbVideo.Text `
        -frames:v 1 -update 1 $script:tempFrame |
        Out-Null
































    if($LASTEXITCODE -ne 0 -or
       -not (Test-Path -LiteralPath $script:tempFrame)){
        throw 'FFmpeg khong lay duoc khung hinh.'
    }
    $fromFile=[System.Drawing.Image]::FromFile(
        $script:tempFrame
    )
    try{
        $newBmp=[System.Drawing.Bitmap]::new(
            $fromFile
        )
    }finally{
        $fromFile.Dispose()
    }
    $script:sourcePic.Image=$null
    if($script:frame){
        $script:frame.Dispose()
    }
    $script:frame=$newBmp
    $script:sourcePic.Image=$newBmp
    DrawFrame
    $script:status.Text=(
        'Khung hinh '+(Inv $sec)+'s | '+
        $script:meta.W+'x'+$script:meta.H+
        ' | Zoom '+(Layout).Zoom+'%'
    )
}
function SelectVideo{
    $script:meta=ProbeVideo $script:tbVideo.Text
    if($script:meta.D -lt 2){
        throw 'Video qua ngan (duoi 2s).'
    }
    $max=[Math]::Min(
        36000,
        [int][Math]::Floor(
            ($script:meta.D-0.05)*10
        )
    )
    $script:trackTime.Maximum=[Math]::Max(1,$max)
    $script:trackTime.Value=0
    $script:timeLabel.Text='0.0 s'
    ClampLayout
    PushLayout
    ExtractFrame
}
































































function MusicOrder([string]$p){
    $fallback=9999
    if([IO.Path]::GetFileName($p) -match '^\s*(\d{1,2})(?:[\s._-]|$)'){$fallback=[int]$Matches[1]}
    try{
        $json=& $script:probe -v error -show_entries format_tags=track -of json $p
        if($LASTEXITCODE -eq 0){
            $o=($json -join [Environment]::NewLine)|ConvertFrom-Json
            if(([string]$o.format.tags.track) -match '^\s*(\d+)'){return [int]$Matches[1]}
        }
    }catch{}
    return $fallback
}
function VideoOrder([string]$p){
    if([IO.Path]::GetFileName($p) -match '^\s*(\d{1,2})'){return [int]$Matches[1]}
    return 9999
}
function NewLayout{
    return @{
        H=@{Zoom=100;X=0;Y=0;LogoPct=5.0;LogoX=1724;LogoY=889}
        V=@{Zoom=100;X=0;Y=0;LogoPct=9.6;LogoX=946;LogoY=1766}
        Speed=0.5
    }
}
function EnsureLayout([string]$p){
    if(-not $script:layouts.ContainsKey($p)){$script:layouts[$p]=NewLayout}
    return $script:layouts[$p]
}
















function ExtraClips([string]$musicPath){
    if(-not $script:sequenceExtras.ContainsKey($musicPath)){
        $script:sequenceExtras[$musicPath]=[System.Collections.ArrayList]::new()
    }
    return ,$script:sequenceExtras[$musicPath]
}

function NewClipInstance([string]$path){
    $meta=VideoInfo $path
    $template=EnsureLayout $path
    $c=NewLayout
    foreach($key in @('Zoom','X','Y','LogoPct','LogoX','LogoY')){
        $c.H[$key]=$template.H[$key]
        $c.V[$key]=$template.V[$key]
    }
    return @{
        Id=([Guid]::NewGuid().ToString('N'))
        Path=$path; Start=0.0; End=[double]$meta.D
        H=$c.H; V=$c.V; Speed=[double]$template.Speed
    }
}
function SequenceClips([int]$row){
    if($row -lt 0 -or $row -ge $script:musicItems.Count -or $row -ge $script:videoItems.Count){
        throw ('Khong co cap MP3/MP4 o hang '+($row+1))
    }
    $song=[string]$script:musicItems[$row].Path
    if(-not $script:sequenceInstances.ContainsKey($song)){
        $list=[System.Collections.ArrayList]::new()
        [void]$list.Add((NewClipInstance ([string]$script:videoItems[$row].Path)))
        if($script:sequenceExtras.ContainsKey($song)){
            foreach($extra in @($script:sequenceExtras[$song])){
                $path=[string]$extra
                if($path -and (Test-Path -LiteralPath $path -PathType Leaf)){
                    [void]$list.Add((NewClipInstance $path))
                }
            }
        }
        $script:sequenceInstances[$song]=$list
    }
    return ,$script:sequenceInstances[$song]
}
function CurrentClip{
    if($script:currentRow -lt 0 -or $script:sequenceBox.SelectedIndex -lt 0){return $null}
    $arr=SequenceClips $script:currentRow
    if($script:sequenceBox.SelectedIndex -ge $arr.Count){return $null}
    return $arr[$script:sequenceBox.SelectedIndex]
}
function RefreshTimeline{
    if(-not $script:timelineCanvas){return}
    $total=0.0;$width=30
    if($script:currentRow -ge 0 -and $script:currentRow -lt $script:musicItems.Count -and
       $script:currentRow -lt $script:videoItems.Count){
        $arr=SequenceClips $script:currentRow
        foreach($c in $arr){
            $seconds=([double]$c.End-[double]$c.Start)/[double]$c.Speed
            $total+=$seconds
            $width+=[Math]::Max(64,[int][Math]::Round($seconds*$script:timelinePps))
        }
    }
    $script:timelineCanvas.Width=[Math]::Max(1000,$width+40)
    $count=0
    if($script:currentRow -ge 0 -and $script:currentRow -lt $script:musicItems.Count -and
       $script:currentRow -lt $script:videoItems.Count){
        $count=(SequenceClips $script:currentRow).Count
    }
    $effective=[Math]::Max(0,($total-[Math]::Max(0,$count-1)))
    $script:timelineSummary.Text=('Tong: '+(Inv $effective)+'s (fade 1s)')
    $script:timelineCanvas.Invalidate()
}
function SyncTrimControls{
    if(-not $script:trimStart -or -not $script:trimEnd){return}
    $clip=CurrentClip
    if(-not $clip){return}
    $script:syncTimeline=$true
    try{
        $script:trimStart.Value=[decimal][Math]::Min(36000,[Math]::Max(0,[double]$clip.Start))
        $script:trimEnd.Value=[decimal][Math]::Min(36000,[Math]::Max(0,[double]$clip.End))
    }finally{$script:syncTimeline=$false}
}
# V5.1: Live numeric-editor to Timeline sync.
# Read Text rather than Value: NumericUpDown can keep typed digits pending until focus changes.
# Guard against partial typing and against programmatic updates from SyncTrimControls.
function ReadTrimTypedNumber($numberBox){
    if(-not $numberBox){return $null}
    $raw=([string]$numberBox.Text).Trim().Replace(',','.')
    if($raw -notmatch '^\d+(?:\.\d{1,2})?$'){return $null}
    return [double]::Parse($raw,[System.Globalization.CultureInfo]::InvariantCulture)
}
function ApplyTrimLive{
    if($script:busy -or $script:loadingBatch -or $script:syncTimeline -or
       $script:syncSequence -or $script:trimFieldBusy -or $script:updating){return}
    if($script:currentRow -lt 0 -or $script:sequenceBox.SelectedIndex -lt 0){return}
    $clip=CurrentClip
    if(-not $clip){return}
    $first=ReadTrimTypedNumber $script:trimStart
    $last=ReadTrimTypedNumber $script:trimEnd
    # An unfinished edit, e.g. "3." or blank, must not change the project.
    if($null -eq $first -or $null -eq $last){return}
    $first=[Math]::Round([double]$first,2)
    $last=[Math]::Round([double]$last,2)
    $meta=VideoInfo ([string]$clip.Path)
    $minSource=1.25*[double]$clip.Speed
    if($first -lt 0 -or $last -gt ([double]$meta.D+0.001) -or
       ($last-$first) -lt ($minSource-0.00001)){
        $script:status.Text=('CAT CLIP: can 0 <= bat dau < ket thuc <= '+
            (Inv ([double]$meta.D))+'s va moi canh >= 1.25s sau khi giam toc.')
        return
    }
    if([Math]::Abs([double]$clip.Start-$first) -lt 0.005 -and
       [Math]::Abs([double]$clip.End-$last) -lt 0.005){return}
    $script:trimFieldBusy=$true
    try{
        $clip.Start=$first
        $clip.End=$last
        # Refresh the list and the drawn bar, but DO NOT call ShowSequenceClip:
        # it resets the numeric boxes and would disrupt keyboard typing/caret.
        DisplaySequence $script:currentRow
        RefreshTimeline
        SaveBatch
        $script:status.Text=('Da cap nhat Timeline: '+(Inv $first)+' - '+(Inv $last)+
            's | Canh '+($script:sequenceBox.SelectedIndex+1))
    }finally{$script:trimFieldBusy=$false}
}

function SetTrim([double]$first,[double]$last){
    $clip=CurrentClip
    if(-not $clip){throw 'Hay chon mot phan canh tren timeline.'}
    $meta=VideoInfo ([string]$clip.Path)
    $first=[Math]::Max(0,[Math]::Min(([double]$meta.D-0.05),$first))
    $last=[Math]::Min([double]$meta.D,$last)
    if($last -le $first){throw 'Diem ket thuc phai lon hon diem bat dau.'}
    if(($last-$first)/[double]$clip.Speed -lt 1.25){
        throw 'Moi phan canh phai dai it nhat 1.25 giay sau khi doi toc do de chuyen canh 1s.'
    }
    $clip.Start=[Math]::Round($first,2)
    $clip.End=[Math]::Round($last,2)
    DisplaySequence $script:currentRow
    SyncTrimControls
    RefreshTimeline
    SaveBatch
}
function ShortCfg([string]$music){
    if(-not $script:shortSettings.ContainsKey($music)){
        $script:shortSettings[$music]=@{Mode='AUTO';Start=0.0;End=-1.0;Length=20.0}
    }
    return $script:shortSettings[$music]
}
function TimeSeconds([string]$value){
    $value=$value.Trim()
    if(-not $value){return -1.0}
    if($value -match '^\d+(?:[.,]\d+)?$'){
        return [double]::Parse($value.Replace(',','.'),[Globalization.CultureInfo]::InvariantCulture)
    }
    if($value -match '^(\d+):([0-5]?\d)(?:[.,](\d+))?$'){
        $result=[double]([int]$Matches[1]*60+[int]$Matches[2])
        if($Matches[3]){$result += [double]::Parse(('0.'+$Matches[3]),[Globalization.CultureInfo]::InvariantCulture)}
        return $result
    }
    throw ('Thoi gian khong hop le: '+$value+'. Nhap 01:12 hoac 72.')
}
function FormatTime([double]$seconds){
    if($seconds -lt 0){return ''}
    $minutes=[int][Math]::Floor($seconds/60)
    $sec=$seconds-$minutes*60
    return ('{0:00}:{1:00.0}' -f $minutes,$sec)
}
function SaveShortFields{
    if($script:syncTimeline -or $script:currentRow -lt 0 -or $script:shortMode.SelectedIndex -lt 0){return}
    $song=[string]$script:musicItems[$script:currentRow].Path
    $cfg=ShortCfg $song
    $cfg.Mode='AUTO'
    if($script:shortMode.SelectedIndex -eq 1){$cfg.Mode='MANUAL'}
    $cfg.Length=[double]$script:shortLength.Value
    if($cfg.Mode -eq 'MANUAL'){
        $start=TimeSeconds $script:shortStart.Text
        $end=TimeSeconds $script:shortEnd.Text
        if($start -lt 0){throw 'Nhap thoi diem BAT DAU cho che do thu cong.'}
        if($end -ge 0 -and $end -le $start){throw 'KET THUC phai lon hon BAT DAU.'}
        $cfg.Start=$start;$cfg.End=$end
    }
    SaveBatch
}
function ShowShortFields{
    if(-not $script:shortMode -or $script:currentRow -lt 0){return}
    $song=[string]$script:musicItems[$script:currentRow].Path
    $cfg=ShortCfg $song
    $script:syncTimeline=$true
    try{
        $script:shortMode.SelectedIndex=0
        if($cfg.Mode -eq 'MANUAL'){$script:shortMode.SelectedIndex=1}
        $script:shortLength.Value=[decimal][Math]::Max(2,[Math]::Min(180,[double]$cfg.Length))
        $script:shortStart.Text=FormatTime ([double]$cfg.Start)
        $script:shortEnd.Text=FormatTime ([double]$cfg.End)
        $script:shortResult.Text=('Bai '+($script:currentRow+1)+': '+[IO.Path]::GetFileName($song)+
            ' | '+$cfg.Mode+' | '+(Inv ([double]$cfg.Length))+'s')
    }finally{$script:syncTimeline=$false}
}


function SequencePaths([int]$row){
    $arr=SequenceClips $row
    $list=[System.Collections.ArrayList]::new()
    foreach($clip in $arr){[void]$list.Add([string]$clip.Path)}
    return ,$list
}

function VideoInfo([string]$path){
    $item=@($script:videoItems|Where-Object {$_.Path -eq $path}|Select-Object -First 1)
    if($item.Count -gt 0){return $item[0].Meta}
    if(-not (Test-Path -LiteralPath $path -PathType Leaf)){
        throw ('Mat clip: '+$path)
    }
    return (ProbeVideo $path)
}

function DisplaySequence([int]$row){
    $script:syncSequence=$true
    try{
        $before=$script:sequenceBox.SelectedIndex
        $script:sequenceBox.BeginUpdate()
        $script:sequenceBox.Items.Clear()
        if($row -lt 0 -or $row -ge $script:musicItems.Count -or $row -ge $script:videoItems.Count){return}
        $arr=SequenceClips $row
        for($i=0;$i -lt $arr.Count;$i++){
            $c=$arr[$i]
            $secs=([double]$c.End-[double]$c.Start)/[double]$c.Speed
            [void]$script:sequenceBox.Items.Add(
                ('{0:00} [{1:F2}-{2:F2}s / {3:F1}s] {4}' -f ($i+1),[double]$c.Start,[double]$c.End,$secs,[IO.Path]::GetFileName([string]$c.Path))
            )
        }
        if($before -ge 0 -and $before -lt $arr.Count){$script:sequenceBox.SelectedIndex=$before}
    }finally{
        $script:sequenceBox.EndUpdate()
        $script:syncSequence=$false
    }
    RefreshTimeline
}


function ShowSequenceClip([int]$index){
    if($script:currentRow -lt 0){return}
    $arr=SequenceClips $script:currentRow
    if($index -lt 0 -or $index -ge $arr.Count){return}
    $c=$arr[$index]
    $path=[string]$c.Path
    $script:syncSequence=$true
    $script:updating=$true
    try{
        $script:sequenceBox.SelectedIndex=$index
        $script:tbVideo.Text=$path
        $script:tbMusic.Text=[string]$script:musicItems[$script:currentRow].Path
        $script:activeVideoPath=$path
        $script:layoutH=$c.H
        $script:layoutV=$c.V
        $script:meta=VideoInfo $path
        $script:numSpeed.Value=[decimal][Math]::Max(0.2,[Math]::Min(2.0,[double]$c.Speed))
        $script:trackTime.Maximum=[Math]::Max(1,[Math]::Min(36000,[int][Math]::Floor(($script:meta.D-0.05)*10)))
        $script:trackTime.Value=[Math]::Max(0,[Math]::Min($script:trackTime.Maximum,[int][Math]::Round([double]$c.Start*10)))
        $script:timeLabel.Text=((Inv ($script:trackTime.Value/10.0))+' s')
    }finally{
        $script:updating=$false
        $script:syncSequence=$false
    }
    ClampLayout
    PushLayout
    SyncTrimControls
    RefreshTimeline
    ExtractFrame
    $script:status.Text=('Bai '+($script:currentRow+1)+' | Phan canh '+($index+1)+'/'+$arr.Count+' | '+[IO.Path]::GetFileName($path))
}

function PreviewLibraryClip{
    if($script:busy -or $script:syncLists){return}
    $index=$script:videoBox.SelectedIndex
    if($index -lt 0 -or $index -ge $script:videoItems.Count){return}
    $v=$script:videoItems[$index]
    try{
        $script:tbVideo.Text=$v.Path
        $script:activeVideoPath=$v.Path
        $script:meta=$v.Meta
        $c=EnsureLayout $v.Path
        $script:layoutH=$c.H
        $script:layoutV=$c.V
        $script:numSpeed.Value=[decimal]$c.Speed
        $script:trackTime.Maximum=[Math]::Max(1,[Math]::Min(36000,[int][Math]::Floor(($script:meta.D-0.05)*10)))
        $script:trackTime.Value=0
        $script:timeLabel.Text='0.0 s'
        ClampLayout
        PushLayout
        ExtractFrame
        $script:status.Text=('Kho clip: '+[IO.Path]::GetFileName($v.Path)+' | bai dang chon: '+($script:currentRow+1))
    }catch{ErrorBox $_.Exception.Message}
}

















function InsertSequenceClip([string]$path,[int]$position){
    if($script:busy){return}
    if($script:currentRow -lt 0){ErrorBox 'Chon bai hat truoc khi them clip.';return}
    if(-not (Test-Path -LiteralPath $path -PathType Leaf)){ErrorBox 'Khong tim thay video duoc them.';return}
    $meta=VideoInfo $path
    if($meta.D -lt 1.25){ErrorBox 'Clip qua ngan.';return}
    $arr=SequenceClips $script:currentRow
    $position=[Math]::Max(0,[Math]::Min($arr.Count,$position))
    $arr.Insert($position,(NewClipInstance $path))
    DisplaySequence $script:currentRow
    ShowSequenceClip $position
    SaveBatch
}


function DeleteSequenceClip{
    if($script:busy -or $script:currentRow -lt 0){return}
    $index=$script:sequenceBox.SelectedIndex
    $arr=SequenceClips $script:currentRow
    if($index -lt 0 -or $index -ge $arr.Count){return}
    if($arr.Count -le 1){InfoBox 'Phai giu it nhat mot phan canh cho bai hat.';return}
    $arr.RemoveAt($index)
    DisplaySequence $script:currentRow
    ShowSequenceClip ([Math]::Min($index,$arr.Count-1))
    SaveBatch
}


function MoveSequenceClip([int]$from,[int]$to){
    if($script:busy -or $script:currentRow -lt 0){return}
    $arr=SequenceClips $script:currentRow
    $max=$arr.Count-1
    if($from -lt 0 -or $from -gt $max){return}
    $to=[Math]::Min($max,[Math]::Max(0,$to))
    if($from -eq $to){return}
    $item=$arr[$from]
    $arr.RemoveAt($from)
    $arr.Insert($to,$item)
    DisplaySequence $script:currentRow
    ShowSequenceClip $to
    SaveBatch
}


function SaveBatch{
    if($script:loadingBatch){return}
    try{
        $mus=@(foreach($m in $script:musicItems){@{Path=$m.Path;Export=$m.Export}})
        $vid=@(foreach($v in $script:videoItems){$v.Path})
        $savedClips=@{}
        foreach($song in @($script:sequenceInstances.Keys)){
            $savedClips[$song]=@($script:sequenceInstances[$song].ToArray())
        }
        @{
            MusicFolder=$script:musicFolder;VideoFolder=$script:videoFolder
            Music=$mus;Video=$vid;Layouts=$script:layouts
            SequencesV5=$savedClips;ShortSettings=$script:shortSettings
            ChoiceMusicPath=$script:choiceMusicPath;ChoiceVideoPaths=@($script:choiceVideoPaths.Keys)
            ChoiceWhat=$script:choiceWhat.SelectedIndex;ChoiceRatio=$script:choiceRatio.SelectedIndex
            Logo=$script:tbLogo.Text;Output=$script:tbOut.Text
            Row=$script:currentRow;ExportRatio=$script:exportRatio.SelectedIndex
            FormatVersion=5
        }|ConvertTo-Json -Depth 16|Set-Content -LiteralPath $script:batchSettingsPath -Encoding UTF8
    }catch{
        if($script:status){$script:status.Text=('LOI LUU V5: '+$_.Exception.Message)}
    }
}

$script:exportRatio.Add_SelectedIndexChanged({SaveBatch})
function ClearPreviewForEmptyPair{
    $script:currentRow=-1
    $script:activeVideoPath=''
    $script:tbMusic.Text=''
    $script:tbVideo.Text=''
    $script:meta=$null
    $script:trackTime.Value=0
    $script:timeLabel.Text='0.0 s'
    $script:sequenceBox.Items.Clear()
    RefreshTimeline
    $script:sourcePic.Image=$null
    if($script:frame){
        $script:frame.Dispose()
        $script:frame=$null
    }
    if($script:outputPic.Image){
        $old=$script:outputPic.Image
        $script:outputPic.Image=$null
        $old.Dispose()
    }
    $script:status.Text=('MP3: '+$script:musicItems.Count+' | MP4: '+$script:videoItems.Count+
        ' | Chon du MP3 va MP4 de xem preview.')
}
function DisplayLists([int]$row){
    $script:syncLists=$true
    $script:musicBox.BeginUpdate();$script:videoBox.BeginUpdate()
    try{
        $script:musicBox.Items.Clear();$script:videoBox.Items.Clear()
        for($i=0;$i -lt $script:musicItems.Count;$i++){
            $m=$script:musicItems[$i]
            $box='[ ]';if($m.Export){$box='[x]'}
            [void]$script:musicBox.Items.Add(('{0:00} {1} [T{2}] {3}' -f ($i+1),$box,$m.Order,[IO.Path]::GetFileName($m.Path)))
        }
        for($i=0;$i -lt $script:videoItems.Count;$i++){
            $v=$script:videoItems[$i]
            [void]$script:videoBox.Items.Add(('{0:00} [{1}] {2}' -f ($i+1),$v.Order,[IO.Path]::GetFileName($v.Path)))
        }
    }finally{
        $script:musicBox.EndUpdate();$script:videoBox.EndUpdate()
        $script:syncLists=$false
    }
    $count=[Math]::Min($script:musicItems.Count,$script:videoItems.Count)
    if($count -gt 0){
        $row=[Math]::Max(0,[Math]::Min($count-1,$row))
        SelectRow $row
    }else{
        ClearPreviewForEmptyPair
    }
    if($tab.SelectedTab -eq $pageChoice){RefreshChoiceLists}
}
function SelectRow([int]$row,[bool]$preserveMusicSelection=$false){
    if($script:syncLists -or $script:busy){return}
    if($row -lt 0 -or $row -ge $script:musicItems.Count -or $row -ge $script:videoItems.Count){return}
    $script:syncLists=$true
    try{
        if(-not $preserveMusicSelection){$script:musicBox.SelectedIndex=$row}
        $script:videoBox.SelectedIndex=$row
        $script:currentRow=$row
        DisplaySequence $row
        ShowSequenceClip 0
        ShowShortFields
    }catch{
        ErrorBox ('Preview loi hang '+($row+1)+': '+$_.Exception.Message)
    }finally{$script:syncLists=$false}
}




# V4.4: removing a media item only updates the project list. No disk deletion.
function RemoveMediaItems([string]$kind,[bool]$all){
    if($script:busy){InfoBox 'Dang xuat MV, khong the thay doi danh sach.';return}
    $box=$script:musicBox
    $items=$script:musicItems
    $label='MP3'
    if($kind -eq 'V'){$box=$script:videoBox;$items=$script:videoItems;$label='MP4'}
    if($items.Count -eq 0){InfoBox ('Danh sach '+$label+' dang trong.');return}
    $selected=[System.Collections.ArrayList]::new()
    if($all){
        for($i=0;$i -lt $items.Count;$i++){[void]$selected.Add([int]$i)}
    }else{
        foreach($i in $box.SelectedIndices){[void]$selected.Add([int]$i)}
    }
    if($selected.Count -eq 0){
        InfoBox ('Chon mot hoac nhieu file '+$label+' tren danh sach de xoa.')
        return
    }
    $count=$selected.Count
    $msg=('XOA '+$count+' '+$label+' KHOI DANH SACH DUNG MV?'+[Environment]::NewLine+
          'KHONG xoa file goc tren o dia.'+[Environment]::NewLine+
          'Thu tu ghep cap se duoc cap nhat. Neu xoa MP4 dang dung trong chuoi, clip do cung bi go khoi chuoi.')
    $answer=[System.Windows.Forms.MessageBox]::Show($msg,'Xac nhan xoa khoi danh sach','YesNo','Question')
    if($answer -ne [System.Windows.Forms.DialogResult]::Yes){return}
    $removed=[System.Collections.ArrayList]::new()
    foreach($i in @($selected|Sort-Object -Descending)){
        $p=[string]$items[[int]$i].Path
        [void]$removed.Add($p)
        $items.RemoveAt([int]$i)
    }
    if($kind -eq 'M'){
        foreach($p in $removed){
            if($script:sequenceExtras.ContainsKey($p)){$script:sequenceExtras.Remove($p)}
            if($script:sequenceInstances.ContainsKey($p)){$script:sequenceInstances.Remove($p)}
            if($script:shortSettings.ContainsKey($p)){$script:shortSettings.Remove($p)}
        }
    }else{
        foreach($song in @($script:sequenceExtras.Keys)){
            $extra=$script:sequenceExtras[$song]
            if($null -ne $extra){
                for($j=$extra.Count-1;$j -ge 0;$j--){
                    if(@($removed) -icontains [string]$extra[$j]){$extra.RemoveAt($j)}
                }
            }
        }
    }
    if($kind -eq 'V'){
        foreach($song in @($script:sequenceInstances.Keys)){
            $arr=$script:sequenceInstances[$song]
            for($j=$arr.Count-1;$j -ge 0;$j--){
                if(@($removed) -icontains [string]$arr[$j].Path){$arr.RemoveAt($j)}
            }
            if($arr.Count -eq 0){$script:sequenceInstances.Remove($song)}
        }
    }
    DisplayLists ([Math]::Min([Math]::Max(0,$script:currentRow),[Math]::Max(0,$items.Count-1)))
    SaveBatch
    $script:status.Text=('Da xoa '+$count+' '+$label+' KHOI DANH SACH. File goc khong bi xoa.')
}


function MoveRow([string]$kind,[int]$from,[int]$to){
    if($script:busy){return}
    $list=$script:musicItems
    if($kind -eq 'V'){$list=$script:videoItems}
    if($from -lt 0 -or $from -ge $list.Count){return}
    $to=[Math]::Max(0,[Math]::Min($list.Count-1,$to))
    if($from -eq $to){return}
    $element=$list[$from]
    $list.RemoveAt($from)
    $list.Insert($to,$element)
    DisplayLists $to
    SaveBatch
}


# V4.3: select individual source files, including many at once, and append them.
function AskMediaFiles([string]$kind,[string]$initial){
    $d=New-Object System.Windows.Forms.OpenFileDialog
    $d.Multiselect=$true
    $d.CheckFileExists=$true
    $d.RestoreDirectory=$true
    if($kind -eq 'M'){
        $d.Title='CHON MOT HOAC NHIEU BAI HAT MP3 (Ctrl/Shift)'
        $d.Filter='Nhac MP3 (*.mp3)|*.mp3'
    }else{
        $d.Title='CHON MOT HOAC NHIEU CLIP MP4 (Ctrl/Shift)'
        $d.Filter='Video MP4 (*.mp4)|*.mp4'
    }
    if($initial -and (Test-Path -LiteralPath $initial -PathType Container)){
        $d.InitialDirectory=$initial
    }
    try{
        if($d.ShowDialog($form) -eq [System.Windows.Forms.DialogResult]::OK){
            foreach($p in $d.FileNames){Write-Output ([string]$p)}
        }
    }finally{$d.Dispose()}
}
function ImportMusicFiles([string[]]$paths,[bool]$replace){
    if($script:busy){throw 'FFmpeg dang xuat; khong the sua danh sach.'}
    $new=[System.Collections.ArrayList]::new()
    if(-not $replace){
        foreach($item in $script:musicItems){[void]$new.Add($item)}
    }
    foreach($p in @($paths)){
        if(-not $p){continue}
        if(-not (Test-Path -LiteralPath $p -PathType Leaf)){throw ('MP3 khong ton tai: '+$p)}
        if([IO.Path]::GetExtension($p) -ine '.mp3'){throw ('Khong phai MP3: '+$p)}
        $full=[IO.Path]::GetFullPath($p)
        $exists=$false
        foreach($item in $new){
            if([string]::Equals([string]$item.Path,$full,[StringComparison]::OrdinalIgnoreCase)){
                $exists=$true;break
            }
        }
        if($exists){continue}
        [void]$new.Add([pscustomobject]@{
            Path=$full
            Order=(MusicOrder $full)
            Export=$true
        })
    }
    if($new.Count -eq 0){throw 'Chua co file MP3 nao.'}
    $ordered=@($new|Sort-Object Order,Path)
    $script:musicItems.Clear()
    foreach($item in $ordered){[void]$script:musicItems.Add($item)}
    if(@($paths).Count -gt 0){
        $script:musicFolder=[IO.Path]::GetDirectoryName([string]$paths[0])
    }
    DisplayLists ([Math]::Max(0,$script:currentRow))
    SaveBatch
}
function ImportVideoFiles([string[]]$paths,[bool]$replace){
    if($script:busy){throw 'FFmpeg dang xuat; khong the sua danh sach.'}
    $new=[System.Collections.ArrayList]::new()
    if(-not $replace){
        foreach($item in $script:videoItems){[void]$new.Add($item)}
    }
    foreach($p in @($paths)){
        if(-not $p){continue}
        if(-not (Test-Path -LiteralPath $p -PathType Leaf)){throw ('MP4 khong ton tai: '+$p)}
        if([IO.Path]::GetExtension($p) -ine '.mp4'){throw ('Khong phai MP4: '+$p)}
        $full=[IO.Path]::GetFullPath($p)
        $exists=$false
        foreach($item in $new){
            if([string]::Equals([string]$item.Path,$full,[StringComparison]::OrdinalIgnoreCase)){
                $exists=$true;break
            }
        }
        if($exists){continue}
        $meta=ProbeVideo $full
        if($meta.D -lt 2){throw ('Clip MP4 qua ngan (duoi 2 giay): '+$full)}
        [void]$new.Add([pscustomobject]@{
            Path=$full
            Order=(VideoOrder $full)
            Meta=$meta
        })
    }
    if($new.Count -eq 0){throw 'Chua co file MP4 nao.'}
    $ordered=@($new|Sort-Object Order,Path)
    $script:videoItems.Clear()
    foreach($item in $ordered){[void]$script:videoItems.Add($item)}
    if(@($paths).Count -gt 0){
        $script:videoFolder=[IO.Path]::GetDirectoryName([string]$paths[0])
    }
    DisplayLists ([Math]::Max(0,$script:currentRow))
    SaveBatch
}
# Load-all-folder remains available via right-click on the file buttons.
function LoadMusic([string]$folder){
    $files=@(Get-ChildItem -LiteralPath $folder -Filter '*.mp3' -File -ErrorAction Stop)
    if($files.Count -eq 0){throw ('Khong co MP3 trong: '+$folder)}
    ImportMusicFiles @($files|ForEach-Object {$_.FullName}) $true
    $script:musicFolder=$folder
}
function LoadVideos([string]$folder){
    $files=@(Get-ChildItem -LiteralPath $folder -Filter '*.mp4' -File -ErrorAction Stop)
    if($files.Count -eq 0){throw ('Khong co MP4 trong: '+$folder)}
    ImportVideoFiles @($files|ForEach-Object {$_.FullName}) $true
    $script:videoFolder=$folder
}


function AskFolder([string]$initial){
    $d=New-Object System.Windows.Forms.FolderBrowserDialog
    if($initial -and (Test-Path -LiteralPath $initial)){$d.SelectedPath=$initial}
    if($d.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK){return $d.SelectedPath}
    return $null
}
function ToggleExport{
    $i=$script:musicBox.SelectedIndex
    if($i -lt 0){return}
    $script:musicItems[$i].Export=-not $script:musicItems[$i].Export
    DisplayLists $i
    SaveBatch
}
function AttachReorder($box,[string]$kind){
    $box.Add_KeyDown({
        param($sender,$e)
        $from=$sender.SelectedIndex
        if($e.Control -and $e.KeyCode -eq [System.Windows.Forms.Keys]::A){
            $sender.SelectAll()
            $e.SuppressKeyPress=$true
            return
        }
        if($e.KeyCode -eq [System.Windows.Forms.Keys]::Delete){
            RemoveMediaItems $kind $false
            $e.SuppressKeyPress=$true
            return
        }
        if($e.KeyCode -eq [System.Windows.Forms.Keys]::Up){
            MoveRow $kind $from ($from-1)
            $e.SuppressKeyPress=$true
        }elseif($e.KeyCode -eq [System.Windows.Forms.Keys]::Down){
            MoveRow $kind $from ($from+1)
            $e.SuppressKeyPress=$true
        }
    }.GetNewClosure())
    $box.Add_MouseDown({param($sender,$e);$script:dragOrigin=$e.Location})
    $box.Add_MouseMove({
        param($sender,$e)
        if($null -eq $script:dragOrigin){return}
        if($e.Button -ne [System.Windows.Forms.MouseButtons]::Left){return}
        if(([Math]::Abs($e.X-$script:dragOrigin.X)+[Math]::Abs($e.Y-$script:dragOrigin.Y)) -lt 7){return}
        $i=$sender.IndexFromPoint($script:dragOrigin)
        $script:dragOrigin=$null
        if($i -ge 0){[void]$sender.DoDragDrop(($kind+':'+$i),[System.Windows.Forms.DragDropEffects]::Move)}
    }.GetNewClosure())
    $box.Add_DragEnter({
        param($sender,$e)
        if(([string]$e.Data.GetData([string])).StartsWith($kind+':')){
            $e.Effect=[System.Windows.Forms.DragDropEffects]::Move
        }
    }.GetNewClosure())
    $box.Add_DragOver({
        param($sender,$e)
        if(([string]$e.Data.GetData([string])).StartsWith($kind+':')){
            $e.Effect=[System.Windows.Forms.DragDropEffects]::Move
        }
    }.GetNewClosure())
    $box.Add_DragDrop({
        param($sender,$e)
        $raw=[string]$e.Data.GetData([string])
        if($raw -notmatch ('^'+$kind+':(\d+)\z')){return}
        $from=[int]$Matches[1]
        $point=$sender.PointToClient([System.Drawing.Point]::new($e.X,$e.Y))
        $to=$sender.IndexFromPoint($point)
        if($to -lt 0){$to=$sender.Items.Count-1}
        MoveRow $kind $from $to
    }.GetNewClosure())
    $box.Add_MouseUp({$script:dragOrigin=$null})
}
$pickBtns[0].Add_Click({
    if(Picker $script:tbLogo 'PNG (*.png)|*.png|Tat ca (*.*)|*.*'){
        try{DrawFrame;SaveSettings;SaveBatch}catch{ErrorBox $_.Exception.Message}
    }
})
$pickBtns[1].Add_Click({
    $folder=AskFolder $script:tbOut.Text
    if($folder){$script:tbOut.Text=$folder;SaveSettings;SaveBatch}
})


$pickMusicFolder.Add_Click({
    $selected=@(AskMediaFiles 'M' $script:musicFolder)
    if($selected.Count -gt 0){
        try{ImportMusicFiles $selected $false}
        catch{ErrorBox $_.Exception.Message}
    }
})
$pickVideoFolder.Add_Click({
    $selected=@(AskMediaFiles 'V' $script:videoFolder)
    if($selected.Count -gt 0){
        try{ImportVideoFiles $selected $false}
        catch{ErrorBox $_.Exception.Message}
    }
})
# Optional folder loading without losing the direct Open File behavior.
$mpFolderMenu=New-Object System.Windows.Forms.ContextMenuStrip
$mpFolderOption=$mpFolderMenu.Items.Add('Nap tat ca file MP3 trong thu muc...')
$mpFolderOption.Add_Click({
    $folder=AskFolder $script:musicFolder
    if($folder){
        try{LoadMusic $folder;SaveBatch}
        catch{ErrorBox $_.Exception.Message}
    }
})
$pickMusicFolder.ContextMenuStrip=$mpFolderMenu
$vpFolderMenu=New-Object System.Windows.Forms.ContextMenuStrip
$vpFolderOption=$vpFolderMenu.Items.Add('Nap tat ca file MP4 trong thu muc...')
$vpFolderOption.Add_Click({
    $folder=AskFolder $script:videoFolder
    if($folder){
        try{LoadVideos $folder;SaveBatch}
        catch{ErrorBox $_.Exception.Message}
    }
})
$pickVideoFolder.ContextMenuStrip=$vpFolderMenu
$selectTip=New-Object System.Windows.Forms.ToolTip
$selectTip.SetToolTip($pickMusicFolder,'Click: chon mot/nhieu file MP3. Chuot phai: nap tat ca MP3 trong thu muc.')
$selectTip.SetToolTip($pickVideoFolder,'Click: chon mot/nhieu file MP4. Chuot phai: nap tat ca MP4 trong thu muc.')


$musicDelete.Add_Click({RemoveMediaItems 'M' $false})
$musicClear.Add_Click({RemoveMediaItems 'M' $true})
$videoDelete.Add_Click({RemoveMediaItems 'V' $false})
$videoClear.Add_Click({RemoveMediaItems 'V' $true})
$musicUp.Add_Click({MoveRow 'M' $script:musicBox.SelectedIndex ($script:musicBox.SelectedIndex-1)})
$musicDown.Add_Click({MoveRow 'M' $script:musicBox.SelectedIndex ($script:musicBox.SelectedIndex+1)})
$videoUp.Add_Click({MoveRow 'V' $script:videoBox.SelectedIndex ($script:videoBox.SelectedIndex-1)})
$videoDown.Add_Click({MoveRow 'V' $script:videoBox.SelectedIndex ($script:videoBox.SelectedIndex+1)})
$musicMark.Add_Click({ToggleExport})
$musicMarkAll.Add_Click({
    $all=@($script:musicItems|Where-Object {$_.Export}).Count -eq $script:musicItems.Count
    foreach($m in $script:musicItems){$m.Export=-not $all}
    DisplayLists $script:currentRow
    SaveBatch
})
$script:musicBox.Add_DoubleClick({ToggleExport})
$script:musicBox.Add_SelectedIndexChanged({if(-not $script:syncLists){SelectRow $script:musicBox.SelectedIndex $true}})
$script:videoBox.Add_SelectedIndexChanged({if(-not $script:syncLists){PreviewLibraryClip}})
AttachReorder $script:musicBox 'M'
AttachReorder $script:videoBox 'V'
















$sequenceAdd.Add_Click({
    $i=$script:videoBox.SelectedIndex
    if($i -lt 0){InfoBox 'Chon clip trong kho MP4 truoc.';return}
    InsertSequenceClip ([string]$script:videoItems[$i].Path) ($script:sequenceBox.Items.Count)
})
$sequenceRemove.Add_Click({DeleteSequenceClip})
$sequenceUp.Add_Click({ $i=$script:sequenceBox.SelectedIndex;MoveSequenceClip $i ($i-1) })
$sequenceDown.Add_Click({ $i=$script:sequenceBox.SelectedIndex;MoveSequenceClip $i ($i+1) })
$script:sequenceBox.Add_SelectedIndexChanged({
    if(-not $script:syncSequence -and $script:sequenceBox.SelectedIndex -ge 0){
        try{ShowSequenceClip $script:sequenceBox.SelectedIndex}catch{ErrorBox $_.Exception.Message}
    }
})
$script:sequenceBox.Add_KeyDown({
    param($sender,$e)
    if($e.KeyCode -eq [System.Windows.Forms.Keys]::Delete){
        DeleteSequenceClip;$e.SuppressKeyPress=$true
    }elseif($e.KeyCode -eq [System.Windows.Forms.Keys]::Up){
        MoveSequenceClip $sender.SelectedIndex ($sender.SelectedIndex-1);$e.SuppressKeyPress=$true
    }elseif($e.KeyCode -eq [System.Windows.Forms.Keys]::Down){
        MoveSequenceClip $sender.SelectedIndex ($sender.SelectedIndex+1);$e.SuppressKeyPress=$true
    }
})
$script:sequenceBox.Add_MouseDown({param($sender,$e);$script:sequenceDragStart=$e.Location})
$script:sequenceBox.Add_MouseMove({
    param($sender,$e)
    if($null -eq $script:sequenceDragStart){return}
    if($e.Button -ne [System.Windows.Forms.MouseButtons]::Left){return}
    if([Math]::Abs($e.X-$script:sequenceDragStart.X)+[Math]::Abs($e.Y-$script:sequenceDragStart.Y) -lt 7){return}
    $i=$sender.IndexFromPoint($script:sequenceDragStart)
    $script:sequenceDragStart=$null
    if($i -ge 0){[void]$sender.DoDragDrop(('S:'+$i),[System.Windows.Forms.DragDropEffects]::Move)}
})
$script:sequenceBox.Add_MouseUp({$script:sequenceDragStart=$null})
$script:sequenceBox.Add_DragEnter({
    param($sender,$e)
    $raw=[string]$e.Data.GetData([string])
    if($raw -match '^(V|S):[0-9]+\z'){$e.Effect=[System.Windows.Forms.DragDropEffects]::Move}
})
$script:sequenceBox.Add_DragOver({
    param($sender,$e)
    $raw=[string]$e.Data.GetData([string])
    if($raw -match '^(V|S):[0-9]+\z'){$e.Effect=[System.Windows.Forms.DragDropEffects]::Move}
})
$script:sequenceBox.Add_DragDrop({
    param($sender,$e)
    try{
        $raw=[string]$e.Data.GetData([string])
        if($raw -notmatch '^(V|S):(\d+)\z'){return}
        $kind=$Matches[1];$from=[int]$Matches[2]
        $pt=$sender.PointToClient([System.Drawing.Point]::new($e.X,$e.Y))
        $to=$sender.IndexFromPoint($pt)
        if($to -lt 0){$to=$sender.Items.Count}
        if($kind -eq 'V'){
            if($from -ge 0 -and $from -lt $script:videoItems.Count){
                InsertSequenceClip ([string]$script:videoItems[$from].Path) $to
            }
        }else{MoveSequenceClip $from $to}
    }catch{ErrorBox $_.Exception.Message}
})
















































$script:trackTime.Add_Scroll({
    $script:timeLabel.Text=(
        (Inv ($script:trackTime.Value/10.0))+' s'
    )
})
$script:trackTime.Add_MouseUp({
    try{
        ExtractFrame
    }catch{
        ErrorBox $_.Exception.Message
    }
})
$frameBtn.Add_Click({
    try{
        ExtractFrame
    }catch{
        ErrorBox $_.Exception.Message
    }
})
$script:aspect.Add_SelectedIndexChanged({
    ClampLayout
    PushLayout
    # Changing the preview aspect also sets the default export aspect.
    if($script:exportRatio -and -not $script:busy){
        $script:exportRatio.SelectedIndex=$script:aspect.SelectedIndex
    }
})
foreach($ctrl in @(
    $script:numZoom,
    $script:numX,
    $script:numY,
    $script:numLogoPct,
    $script:numLogoX,
    $script:numLogoY
)){
    $ctrl.Add_ValueChanged({
        if(-not $script:updating){
            PullLayout
        }
    })
}

$script:numSpeed.Add_ValueChanged({
    if($script:updating -or $script:syncSequence){return}
    $clip=CurrentClip
    if($clip){
        $clip.Speed=[double]$script:numSpeed.Value
        RefreshTimeline
    }elseif($script:activeVideoPath -and $script:layouts.ContainsKey($script:activeVideoPath)){
        $script:layouts[$script:activeVideoPath].Speed=[double]$script:numSpeed.Value
    }
    SaveSettings
    SaveBatch
})

$resetFrame.Add_Click({
    $s=Layout
    $s.Zoom=100
    $s.X=0
    $s.Y=0
    PushLayout
})
$resetLogo.Add_Click({
    $s=Layout
    $dim=AspectSize
    $px=[int][Math]::Round(
        $dim.W*$s.LogoPct/100.0
    )
    if($script:aspect.SelectedIndex -eq 0){
        $r=100
        $b=95
    }else{
        $r=30
        $b=50
    }
    $s.LogoX=$dim.W-$px-$r
    $s.LogoY=$dim.H-$px-$b
    ClampLayout
    PushLayout
})
































$script:outputPic.Add_MouseDown({
    param($sender,$e)
    if($e.Button -ne [System.Windows.Forms.MouseButtons]::Left){
        return
    }
    $p=PictureCoordinate $e.Location
    if($null -eq $p){
        return
    }
































    $s=Layout
    $dim=AspectSize
    $lw=[int][Math]::Round(
        $dim.W*$s.LogoPct/100.0
    )
    $script:dragTarget='frame'
    if(
        $p.X -ge $s.LogoX -and
        $p.X -lt ($s.LogoX+$lw) -and
        $p.Y -ge $s.LogoY -and
        $p.Y -lt ($s.LogoY+$lw)
    ){
        $script:dragTarget='logo'
    }
































    $script:dragging=$true
    $script:dragStart=$p
    $script:dragOld=@{
        X=$s.X
        Y=$s.Y
        LX=$s.LogoX
        LY=$s.LogoY
    }
})
$script:outputPic.Add_MouseMove({
    param($sender,$e)
    if(-not $script:dragging){
        return
    }
    $p=PictureCoordinate $e.Location
    if($null -eq $p){
        return
    }
































    $s=Layout
    $dx=$p.X-$script:dragStart.X
    $dy=$p.Y-$script:dragStart.Y
































    if($script:dragTarget -eq 'logo'){
        $s.LogoX=$script:dragOld.LX+$dx
        $s.LogoY=$script:dragOld.LY+$dy
    }else{
        $s.X=$script:dragOld.X+$dx
        $s.Y=$script:dragOld.Y+$dy
    }
    ClampLayout
    PushLayout
})
$script:outputPic.Add_MouseUp({
    $script:dragging=$false
    SaveSettings
    SaveBatch
})
$script:outputPic.Add_MouseLeave({
    $script:dragging=$false
})
$tab.Add_SelectedIndexChanged({
    if($tab.SelectedTab -eq $pageFrame -or
       $tab.SelectedTab -eq $pageLogo){
        PushLayout
    }
})

































# V5 timeline rendering and mouse trimming. Timing is in original source seconds.
$script:timelineCanvas.Add_Paint({
    param($sender,$e)
    $g=$e.Graphics
    $g.Clear([System.Drawing.Color]::FromArgb(30,35,43))
    $script:timelineRects.Clear()
    if($script:currentRow -lt 0 -or $script:currentRow -ge $script:musicItems.Count -or
       $script:currentRow -ge $script:videoItems.Count){return}
    $arr=SequenceClips $script:currentRow
    $x=12
    for($i=0;$i -lt $arr.Count;$i++){
        $c=$arr[$i]
        $secs=([double]$c.End-[double]$c.Start)/[double]$c.Speed
        $w=[int][Math]::Max(64,[Math]::Round($secs*$script:timelinePps))
        $r=[System.Drawing.Rectangle]::new($x,20,$w,37)
        [void]$script:timelineRects.Add([pscustomobject]@{Index=$i;Rect=$r})
        $color=[System.Drawing.Color]::FromArgb(44,112,147)
        if($i%2 -ne 0){$color=[System.Drawing.Color]::FromArgb(130,95,47)}
        if($i -eq $script:sequenceBox.SelectedIndex){$color=[System.Drawing.Color]::FromArgb(41,132,91)}
        $fill=[System.Drawing.SolidBrush]::new($color)
        try{$g.FillRectangle($fill,$r)}finally{$fill.Dispose()}
        $pen=[System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(205,216,225),1.4)
        try{$g.DrawRectangle($pen,$r)}finally{$pen.Dispose()}
        $handle=[System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(240,232,178))
        try{
            $g.FillRectangle($handle,($x+2),23,5,30)
            $g.FillRectangle($handle,($x+$w-7),23,5,30)
        }finally{$handle.Dispose()}
        $name=[IO.Path]::GetFileNameWithoutExtension([string]$c.Path)
        if($name.Length -gt 18){$name=$name.Substring(0,18)}
        $top=('{0:00} {1}' -f ($i+1),$name)
        $bottom=('{0:0.00}-{1:0.00}s  / {2:0.0}s' -f [double]$c.Start,[double]$c.End,$secs)
        $br=[System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
        try{
            $g.DrawString($top,$sender.Font,$br,[float]($x+9),[float]22)
            $g.DrawString($bottom,$sender.Font,$br,[float]($x+9),[float]38)
        }finally{$br.Dispose()}
        $x+=$w
    }
})
$script:timelineCanvas.Add_MouseDown({
    param($sender,$e)
    if($script:busy -or $e.Button -ne [System.Windows.Forms.MouseButtons]::Left){return}
    foreach($item in $script:timelineRects){
        $r=$item.Rect
        if($e.X -ge $r.Left -and $e.X -lt $r.Right -and
           $e.Y -ge $r.Top -and $e.Y -lt $r.Bottom){
            $idx=[int]$item.Index
            $script:timelineDragIndex=$idx
            $script:timelineStartX=$e.X
            $arr=SequenceClips $script:currentRow
            $clip=$arr[$idx]
            $script:timelineInitial=[double]$clip.Start
            $script:timelineEndInitial=[double]$clip.End
            $script:timelineMode='MOVE'
            if([Math]::Abs($e.X-$r.Left) -le 9){$script:timelineMode='LEFT'}
            elseif([Math]::Abs($e.X-$r.Right) -le 9){$script:timelineMode='RIGHT'}
            try{ShowSequenceClip $idx}catch{ErrorBox $_.Exception.Message}
            return
        }
    }
})
$script:timelineCanvas.Add_MouseMove({
    param($sender,$e)
    if($script:busy){return}
    if(-not $script:timelineMode){return}
    if($e.Button -ne [System.Windows.Forms.MouseButtons]::Left){return}
    if($script:currentRow -lt 0){return}
    $arr=SequenceClips $script:currentRow
    if($script:timelineDragIndex -ge $arr.Count){return}
    $clip=$arr[$script:timelineDragIndex]
    $shift=($e.X-$script:timelineStartX)/$script:timelinePps*[double]$clip.Speed
    $minSource=1.3*[double]$clip.Speed
    if($script:timelineMode -eq 'LEFT'){
        $clip.Start=[Math]::Round([Math]::Max(0,[Math]::Min(([double]$clip.End-$minSource),($script:timelineInitial+$shift))),2)
    }elseif($script:timelineMode -eq 'RIGHT'){
        $meta=VideoInfo ([string]$clip.Path)
        $clip.End=[Math]::Round([Math]::Max(([double]$clip.Start+$minSource),[Math]::Min([double]$meta.D,($script:timelineEndInitial+$shift))),2)
    }else{return}
    SyncTrimControls
    RefreshTimeline
})
$script:timelineCanvas.Add_MouseUp({
    param($sender,$e)
    if(-not $script:timelineMode){return}
    $action=$script:timelineMode
    $from=$script:timelineDragIndex
    $script:timelineMode=''
    if($action -eq 'MOVE' -and [Math]::Abs($e.X-$script:timelineStartX) -gt 12){
        $to=$from
        foreach($item in $script:timelineRects){
            if($e.X -ge $item.Rect.Left -and $e.X -lt $item.Rect.Right){
                $to=[int]$item.Index
                break
            }
        }
        MoveSequenceClip $from $to
    }else{
        if($script:currentRow -ge 0){
            DisplaySequence $script:currentRow
            ShowSequenceClip $from
        }
        SaveBatch
    }
})
# Keep the visual Timeline in sync on mouse spin AND while typing.
# ValueChanged covers arrows; TextChanged covers uncommitted keyboard input.
$script:trimStart.Add_ValueChanged({try{ApplyTrimLive}catch{if($script:status){$script:status.Text=('LOI CAT CLIP: '+$_.Exception.Message)}}})
$script:trimEnd.Add_ValueChanged({try{ApplyTrimLive}catch{if($script:status){$script:status.Text=('LOI CAT CLIP: '+$_.Exception.Message)}}})
$script:trimStart.Add_TextChanged({try{ApplyTrimLive}catch{if($script:status){$script:status.Text=('LOI CAT CLIP: '+$_.Exception.Message)}}})
$script:trimEnd.Add_TextChanged({try{ApplyTrimLive}catch{if($script:status){$script:status.Text=('LOI CAT CLIP: '+$_.Exception.Message)}}})
# KeyUp/Leave also synchronize controls on WinForms versions that defer TextChanged.
$script:trimStart.Add_KeyUp({try{ApplyTrimLive}catch{if($script:status){$script:status.Text=('LOI CAT CLIP: '+$_.Exception.Message)}}})
$script:trimEnd.Add_KeyUp({try{ApplyTrimLive}catch{if($script:status){$script:status.Text=('LOI CAT CLIP: '+$_.Exception.Message)}}})
$script:trimStart.Add_Leave({try{ApplyTrimLive}catch{if($script:status){$script:status.Text=('LOI CAT CLIP: '+$_.Exception.Message)}}})
$script:trimEnd.Add_Leave({try{ApplyTrimLive}catch{if($script:status){$script:status.Text=('LOI CAT CLIP: '+$_.Exception.Message)}}})
$applyTrim.Add_Click({
    try{
        if($script:busy){return}
        SetTrim ([double]$script:trimStart.Value) ([double]$script:trimEnd.Value)
        ShowSequenceClip $script:sequenceBox.SelectedIndex
    }catch{ErrorBox $_.Exception.Message}
})
$duplicateClip.Add_Click({
    if($script:busy){return}
    $clip=CurrentClip
    if(-not $clip){InfoBox 'Hay chon phan canh truoc.';return}
    $arr=SequenceClips $script:currentRow
    $idx=$script:sequenceBox.SelectedIndex
    $copy=NewClipInstance ([string]$clip.Path)
    $copy.Start=[double]$clip.Start;$copy.End=[double]$clip.End
    $copy.Speed=[double]$clip.Speed
    foreach($ratio in @('H','V')){
        foreach($key in @('Zoom','X','Y','LogoPct','LogoX','LogoY')){
            $copy[$ratio][$key]=$clip[$ratio][$key]
        }
    }
    $arr.Insert(($idx+1),$copy)
    DisplaySequence $script:currentRow
    ShowSequenceClip ($idx+1)
    SaveBatch
})
$resetTrim.Add_Click({
    try{
        $clip=CurrentClip
        if(-not $clip){return}
        $meta=VideoInfo ([string]$clip.Path)
        SetTrim 0 ([double]$meta.D)
        ShowSequenceClip $script:sequenceBox.SelectedIndex
    }catch{ErrorBox $_.Exception.Message}
})
$timelineScroll.Add_Resize({RefreshTimeline})

$applyLogoAll.Add_Click({
    if($script:busy -or $script:currentRow -lt 0){return}
    $source=Layout
    $which='H';if($script:aspect.SelectedIndex -eq 1){$which='V'}
    $answer=[System.Windows.Forms.MessageBox]::Show(
        ('Ap dung SIZE/X/Y logo '+$which+' cho tat ca clip va phan canh da nap?'+[Environment]::NewLine+
         'CROP/ZOOM/TOC DO se duoc giu nguyen.'),
        'AP DUNG TAT LOGO','YesNo','Question')
    if($answer -ne [System.Windows.Forms.DialogResult]::Yes){return}
    for($r=0;$r -lt [Math]::Min($script:musicItems.Count,$script:videoItems.Count);$r++){
        $arr=SequenceClips $r
        foreach($clip in $arr){
            foreach($k in @('LogoPct','LogoX','LogoY')){$clip[$which][$k]=$source[$k]}
        }
    }
    foreach($path in @($script:layouts.Keys)){
        $cfg=$script:layouts[$path]
        foreach($k in @('LogoPct','LogoX','LogoY')){$cfg[$which][$k]=$source[$k]}
    }
    SaveBatch
    InfoBox ('Da ap dung vi tri/kich thuoc logo '+$which+' cho tat ca phan canh. Hay kiem tra watermark tren mau.')
})

function SafeName([string]$x){
    return (
        ($x -replace '[<>:"/\\|?*]','_').Trim()
    )
}
function NewJob([string]$aspect,[bool]$preview){
    if(-not (Test-Path -LiteralPath $script:tbVideo.Text -PathType Leaf)){
        throw 'Chua chon video MP4.'
    }
    if(-not (Test-Path -LiteralPath $script:tbMusic.Text -PathType Leaf)){
        throw 'Chua chon bai hat MP3.'
    }
    if(-not (Test-Path -LiteralPath $script:tbLogo.Text -PathType Leaf)){
        throw 'Chua chon logo PNG.'
    }
































    $full=ProbeDuration $script:tbMusic.Text
    $length=$full
    if($preview){
        $length=[Math]::Min(25,$full)
    }
    $speed=[double]$script:numSpeed.Value
    $seg=$script:meta.D/$speed
    if($seg -le 1.2){
        throw 'Video qua ngan cho xfade 1s.'
    }
    $count=[Math]::Max(
        2,
        [int][Math]::Ceiling(
            ($length-1)/($seg-1)
        )
    )
    if($count -gt 500){
        throw 'File MP3 qua dai so voi clip.'
    }
































    $n='01'
    $videoBase=[IO.Path]::GetFileName(
        $script:tbVideo.Text
    )
    if($videoBase -match '^\s*(\d{1,2})'){
        $n=('{0:00}' -f [int]$Matches[1])
    }
































    $song=SafeName (
        [IO.Path]::GetFileNameWithoutExtension(
            $script:tbMusic.Text
        )
    )
    if($song.Length -gt 90){
        $song=$song.Substring(0,90)
    }
































    $suffix='_'+$aspect+'_10Mbps'
    if($preview){
        $suffix='_'+$aspect+'_PREVIEW25s'
    }
    $dest=Join-Path $script:tbOut.Text (
        $n+'_'+$song+$suffix+'.mp4'
    )
































    if($aspect -eq '16x9'){
        $s=$script:layoutH
        $w=1920
        $h=1080
    }else{
        $s=$script:layoutV
        $w=1080
        $h=1920
    }
































    $geom=GetGeometry `
        $script:meta.W $script:meta.H `
        $w $h $s.Zoom $s.X $s.Y
    $logoW=[int][Math]::Round(
        $w*$s.LogoPct/100.0
    )
    $dir=[IO.Path]::GetDirectoryName($dest)
    if(-not (Test-Path -LiteralPath $dir)){
        New-Item -ItemType Directory `
            -Force -Path $dir|Out-Null
    }
































    return [pscustomobject]@{
        Name=[IO.Path]::GetFileName($dest)
        Aspect=$aspect
        Preview=$preview
        Source=$script:tbVideo.Text
        Music=$script:tbMusic.Text
        Logo=$script:tbLogo.Text
        Length=$length
        Segment=$seg
        Speed=$speed
        Count=$count
        W=$w
        H=$h
        SrcW=$script:meta.W
        SrcH=$script:meta.H
        Zoom=$s.Zoom
        X=$geom.DX
        Y=$geom.DY
        FW=$geom.FW
        FH=$geom.FH
        PX=$geom.PX
        PY=$geom.PY
        LogoW=$logoW
        LogoX=$s.LogoX
        LogoY=$s.LogoY
        Final=$dest
        Part=($dest+'.part.mp4')
        Progress=(Join-Path $dir (
            'LKS_V5_PROGRESS_'+$aspect+'.txt'
        ))
        Report=(Join-Path $dir (
            'LKS_V5_FFMPEG_'+$aspect+'.log'
        ))
    }
}

















function BuildSequence([int]$row,$j){
    $clips=SequenceClips $row
    if($clips.Count -lt 1){throw 'Chuoi clip trong.'}
    $oneCycle=[System.Collections.ArrayList]::new()
    foreach($clip in $clips){
        $path=[string]$clip.Path
        if(-not (Test-Path -LiteralPath $path -PathType Leaf)){
            throw ('Clip khong con ton tai: '+$path)
        }
        $meta=VideoInfo $path
        $rate=[double]$clip.Speed
        if($rate -lt 0.2 -or $rate -gt 2){throw ('Toc do khong hop le: '+$path)}
        $start=[double]$clip.Start
        $end=[double]$clip.End
        if($start -lt 0 -or $end -gt ([double]$meta.D+0.01) -or $end -le $start){
            throw ('Diem cat clip khong hop le: '+$path)
        }
        $duration=($end-$start)/$rate
        if($duration -le 1.2){throw ('Phan canh ngan hon 1.2s sau khi doi toc do: '+$path)}
        $layout=$clip.H
        if($j.Aspect -eq '9x16'){$layout=$clip.V}
        $g=GetGeometry ([int]$meta.W) ([int]$meta.H) ([int]$j.W) ([int]$j.H) ([double]$layout.Zoom) ([int]$layout.X) ([int]$layout.Y)
        [void]$oneCycle.Add([pscustomobject]@{
            Path=$path; In=$start; Out=$end
            Speed=$rate; D=$duration
            Zoom=[double]$layout.Zoom
            X=[int]$g.DX;Y=[int]$g.DY
            FW=[int]$g.FW;FH=[int]$g.FH
            PX=[int]$g.PX;PY=[int]$g.PY
        })
    }
    $segments=[System.Collections.ArrayList]::new()
    $elapsed=0.0;$k=0
    while($elapsed -lt ([double]$j.Length+1.3)){
        $segment=$oneCycle[$k % $oneCycle.Count]
        [void]$segments.Add($segment)
        if($segments.Count -eq 1){$elapsed=[double]$segment.D}
        else{$elapsed += ([double]$segment.D-1.0)}
        if($segments.Count -gt 120){
            throw 'Qua 120 phan canh. Hay tang thoi luong cat hoac toc do.'
        }
        $k++
    }
    $j|Add-Member -NotePropertyName Segments -NotePropertyValue ($segments.ToArray()) -Force
    $j|Add-Member -NotePropertyName SourceSequence -NotePropertyValue @($clips|ForEach-Object {$_.Path}) -Force
    $j.Count=$segments.Count
}

function Arguments($j){
    $segments=@($j.Segments)
    if($segments.Count -lt 1){throw 'Khong co doan video de xuat.'}
    $inputs=@()
    foreach($part in $segments){
        $inputs+=@('-i',[string]$part.Path)
    }
    $logoInput=$segments.Count
    $musicInput=$segments.Count+1
    $inputs+=@('-loop','1','-i',$j.Logo)
    if($j.PSObject.Properties.Name -contains 'ShortStart'){
        $inputs+=@('-ss',(Inv ([double]$j.ShortStart)),'-i',$j.Music)
    }else{$inputs+=@('-i',$j.Music)}
    $pieces=@()
    for($i=0;$i -lt $segments.Count;$i++){
        $part=$segments[$i]
        $speed=Inv ([double]$part.Speed)
        $seg=Inv ([double]$part.D)
        $sourceLength=Inv ([double]$part.Out-[double]$part.In)
        $sourceIn=Inv ([double]$part.In)
        $start=('['+$i+':v]trim=start='+$sourceIn+':duration='+$sourceLength+
                ',setpts=(PTS-STARTPTS)/'+$speed+
                ',fps=30,tpad=stop_mode=clone:stop_duration=0.20,'+
                'trim=duration='+$seg+',setpts=PTS-STARTPTS,')
        if([double]$part.Zoom -ge 100){
            $cx=-[int]$part.PX
            $cy=-[int]$part.PY
            $pieces+=($start+
                'scale='+$part.FW+':'+$part.FH+':flags=lanczos,'+
                'crop='+$j.W+':'+$j.H+':'+$cx+':'+$cy+':exact=1,'+
                'setsar=1,format=yuv420p,settb=AVTB,setpts=N/(30*TB),fps=30[v'+$i+']')
        }else{
            $pieces+=($start+'split=2[fg'+$i+'][bgin'+$i+']')
            $pieces+=('[bgin'+$i+']scale='+$j.W+':'+$j.H+
                ':force_original_aspect_ratio=increase,crop='+$j.W+':'+$j.H+
                ',gblur=sigma=12,format=yuv420p[bg'+$i+']')
            $pieces+=('[fg'+$i+']scale='+$part.FW+':'+$part.FH+
                ':flags=lanczos,format=yuv420p[fgout'+$i+']')
            $pieces+=('[bg'+$i+'][fgout'+$i+']overlay='+$part.PX+':'+$part.PY+
                ':format=auto,format=yuv420p,setsar=1,settb=AVTB,setpts=N/(30*TB),fps=30[v'+$i+']')
        }
    }
    $last='v0'
    $elapsed=[double]$segments[0].D
    for($i=1;$i -lt $segments.Count;$i++){
        $name='x'+$i
        $offset=Inv ([Math]::Max(0,($elapsed-1.0)))
        $pieces+=('['+$last+'][v'+$i+']xfade=transition=fade:duration=1:offset='+
            $offset+'['+$name+']')
        $last=$name
        $elapsed += ([double]$segments[$i].D-1.0)
    }
    # Overlay original approved logo only once so it stays static for the entire MV.
    $pieces+=('['+$logoInput+':v]scale='+$j.LogoW+':'+$j.LogoW+',format=rgba[logo]')
    $pieces+=('['+$last+'][logo]overlay='+$j.LogoX+':'+$j.LogoY+
        ':shortest=1:format=auto,format=yuv420p[v]')
    $graph=$pieces -join ';'
    return (@(
        '-hide_banner','-nostdin','-y','-loglevel','error',
        '-stats_period','1','-progress',$j.Progress
    )+$inputs+@(
        '-filter_complex',$graph,
        '-map','[v]',
        '-map',($musicInput.ToString()+':a:0'),
        '-t',(Inv ([double]$j.Length)),
        '-r','30','-fps_mode','cfr','-c:v','libx264','-preset','veryfast',
        '-b:v','10000k','-minrate','10000k','-maxrate','10000k',
        '-bufsize','20000k','-x264-params','nal-hrd=vbr:filler=1:force-cfr=1',
        '-pix_fmt','yuv420p','-c:a','aac','-b:a','256k','-ac','2',
        '-ar','48000','-movflags','+faststart','-f','mp4',$j.Part
    ))
}
















function QuoteArgument([string]$s){
    return '"' + $s.Replace('"','\"') + '"'
}
function CheckQA($j){
    $r=& $script:probe -v error `
        -show_entries 'stream=codec_type,codec_name,width,height,avg_frame_rate,bit_rate,channels:format=duration,size' `
        -of json $j.Part
    if($LASTEXITCODE -ne 0){
        throw 'ffprobe khong doc duoc file vua xuat.'
    }
    $o=($r -join [Environment]::NewLine)|ConvertFrom-Json
    $v=@(
        $o.streams|Where-Object {
            $_.codec_type -eq 'video'
        }
    )[0]
    $a=@(
        $o.streams|Where-Object {
            $_.codec_type -eq 'audio'
        }
    )[0]
    if(-not $v -or -not $a){
        throw 'Khong du video/audio.'
    }
































    $d=[double]::Parse(
        [string]$o.format.duration,
        [Globalization.CultureInfo]::InvariantCulture
    )
    $size=(Get-Item -LiteralPath $j.Part).Length
    $audio=256000.0
    if($a.bit_rate){
        $audio=[double]$a.bit_rate
    }
    if($v.bit_rate){
        $vbit=[double]$v.bit_rate
    }else{
        $vbit=$size*8/$d-$audio
    }
































    $fr=([string]$v.avg_frame_rate).Split('/')
    $fps=0.0
    if($fr.Count -eq 2 -and
       [double]$fr[1] -gt 0){
        $fps=[double]$fr[0]/[double]$fr[1]
    }
































    if($v.codec_name -ne 'h264' -or
       $a.codec_name -ne 'aac'){
        throw 'Codec FAIL.'
    }
    if($v.width -ne $j.W -or
       $v.height -ne $j.H){
        throw 'Resolution FAIL.'
    }
    if([Math]::Abs($fps-30) -gt 0.05){
        throw '30fps FAIL.'
    }
    if([Math]::Abs($d-$j.Length) -gt 1){
        throw 'Thoi luong FAIL.'
    }
    if([int]$a.channels -ne 2 -or
       $audio -lt 220000 -or
       $audio -gt 320000){
        throw 'AAC stereo 256k FAIL.'
    }
    if($vbit -lt 9500000 -or
       $vbit -gt 10500000){
        throw (
            'Bitrate '+
            [Math]::Round($vbit/1000000,3)+
            ' Mbps FAIL.'
        )
    }
    return (
        '{0:F2} Mbps | {1:F1} MiB | {2:F2}s' -f
        ($vbit/1e6),($size/1MB),$d
    )
}
































function StartNextJob{
    if($script:queue.Count -eq 0){
        $script:busy=$false
        $script:job=$null
        $script:proc=$null
        $script:progress.Value=100
        $script:status.Text='DA XUAT, DAT QA KY THUAT. KIEM TRA CROP/LOGO VA NHAC THUC TE.'
        InfoBox ('Da xuat '+$script:batchExported+' video; bo qua '+$script:batchSkipped+' video da dat QA/cung nguon. KIEM TRA HINH, LOGO, NHAC VA CHO LAP.')
        return
    }
































    $j=$script:queue[0]
    if($script:queue.Count -eq 1){
        $script:queue=@()
    }else{
        $script:queue=@(
            $script:queue[1..(
                $script:queue.Count-1
            )]
        )
    }
    $script:job=$j
    $script:progress.Value=0
































    if(Test-Path -LiteralPath $j.Part){
        Remove-Item -LiteralPath $j.Part -Force
    }
    if(Test-Path -LiteralPath $j.Progress){
        Remove-Item -LiteralPath $j.Progress -Force
    }
    if(Test-Path -LiteralPath $j.Report){
        Remove-Item -LiteralPath $j.Report -Force
    }
































    $argv=Arguments $j
    $procStart=New-Object System.Diagnostics.ProcessStartInfo
    $procStart.FileName=$script:ff
    $procStart.Arguments=(
        $argv|ForEach-Object {
            QuoteArgument $_
        }
    ) -join ' '
    $procStart.UseShellExecute=$false
    $procStart.CreateNoWindow=$true
    $procStart.EnvironmentVariables['FFREPORT']=(
        'file='+$j.Report.Replace(':','\:')+
        ':level=32'
    )
    $procStart.Arguments='"-report" '+$procStart.Arguments
































    $proc=New-Object System.Diagnostics.Process
    $proc.StartInfo=$procStart
    if(-not $proc.Start()){
        throw 'Khong khoi dong duoc FFmpeg.'
    }
    $script:proc=$proc
    $script:status.Text=('DANG XUAT: '+$j.Name)
}
































$script:timer=New-Object System.Windows.Forms.Timer
$script:timer.Interval=800
































$script:timer.Add_Tick({
    if(-not $script:busy -or -not $script:proc){
        return
    }
    $j=$script:job
    $proc=$script:proc
































    if(Test-Path -LiteralPath $j.Progress){
        try{
            $lines=Get-Content -LiteralPath $j.Progress `
                -Tail 30 -ErrorAction SilentlyContinue
            $sec=$null
































            foreach($line in $lines){
                if($line -match '^out_time=(\d\d):(\d\d):(\d\d(?:\.\d+)?)'){
                    $sec=(
                        [int]$Matches[1]*3600+
                        [int]$Matches[2]*60+
                        [double]::Parse(
                            $Matches[3],
                            [Globalization.CultureInfo]::InvariantCulture
                        )
                    )
                }
            }
































            if($null -ne $sec){
                $percent=[int][Math]::Min(
                    99,[Math]::Max(
                        0,100*$sec/$j.Length
                    )
                )
                $script:progress.Value=$percent
                $script:status.Text=(
                    'DANG XUAT '+$j.Name+
                    ' | '+$percent+'% | '+
                    (Inv $sec)+'/'+(Inv $j.Length)+
                    ' giay'
                )
            }
        }catch{}
    }
































    if($proc.HasExited){
        $script:timer.Stop()
        $code=$proc.ExitCode
        $proc.Dispose()
        $script:proc=$null
































        if($code -ne 0){
            $script:busy=$false
            $script:queue=@()
            $script:status.Text=('LOI FFmpeg. XEM LOG: '+$j.Report)
            if($j.PSObject.Properties.Name -contains 'Row'){Manifest $j 'FFMPEG_FAIL' ('code '+$code)}
            ErrorBox (
                'FFmpeg dung voi ma '+$code+
                '. File log: '+$j.Report
            )
            return
        }
































        try{
            $q=CheckQA $j
            if(Test-Path -LiteralPath $j.Final){
                $backup=$j.Final+'.OLD_'+(
                    Get-Date -Format 'yyyyMMdd_HHmmss'
                )
                Move-Item -LiteralPath $j.Final `
                    -Destination $backup
            }
            Move-Item -LiteralPath $j.Part `
                -Destination $j.Final
            if($j.PSObject.Properties.Name -contains 'Signature'){
                @{
                    Signature=$j.Signature;Status='TECH_QA_PASS';QA=$q
                    Source=$j.Source;Music=$j.Music;Duration=$j.Length
                    ClipSequence=@($j.SourceSequence)
                    Trims=@($j.Segments|ForEach-Object {@{Path=$_.Path;In=$_.In;Out=$_.Out;Speed=$_.Speed;X=$_.X;Y=$_.Y}})
                    When=(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
                }|ConvertTo-Json -Depth 6|Set-Content -LiteralPath $j.Sidecar -Encoding UTF8
                Manifest $j 'TECH_QA_PASS' $q
            }
            $script:batchExported++
































            $script:status.Text=(
                'DAT QA KY THUAT: '+
                $j.Name+' | '+$q
            )
































            if($script:queue.Count -gt 0){
                StartNextJob
                $script:timer.Start()
            }else{
                StartNextJob
            }
        }catch{
            $script:busy=$false
            $script:queue=@()
            $script:status.Text=('QA FAIL: '+$_.Exception.Message)
            if($j.PSObject.Properties.Name -contains 'Row'){Manifest $j 'QA_FAIL' $_.Exception.Message}
            ErrorBox (
                'MV khong dat QA. File .part.mp4 '+
                'duoc giu lai. '+
                $_.Exception.Message
            )
        }
    }
})
































































function Signature($j){
    $m=Get-Item -LiteralPath $j.Music
    $l=Get-Item -LiteralPath $j.Logo
    $raw=($j.Music+'|'+$m.Length+'|'+$m.LastWriteTimeUtc.Ticks+'|'+
        $j.Logo+'|'+$l.Length+'|'+$l.LastWriteTimeUtc.Ticks+'|'+
        $j.Aspect+'|'+$j.Length+'|'+$j.LogoX+'|'+$j.LogoY+'|'+$j.LogoW+'|V5-TRIM-SHORT')
    if($j.PSObject.Properties.Name -contains 'ShortStart'){$raw+=('|SHORTSTART|'+$j.ShortStart)}
    foreach($part in @($j.Segments)){
        $f=Get-Item -LiteralPath $part.Path
        $raw+=('|'+$part.Path+'|'+$f.Length+'|'+$f.LastWriteTimeUtc.Ticks+'|'+
            $part.Speed+'|'+$part.In+'|'+$part.Out+'|'+$part.D+'|'+$part.Zoom+'|'+
            $part.X+'|'+$part.Y+'|'+$part.FW+'|'+$part.FH+'|'+$part.PX+'|'+$part.PY)
    }
    $sha=[Security.Cryptography.SHA256]::Create()
    try{return [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($raw))).Replace('-','')}
    finally{$sha.Dispose()}
}
function Manifest($j,[string]$status,[string]$info){
    try{
        $file=Join-Path $script:tbOut.Text 'LAKESIDE_BATCH_MANIFEST.csv'
        if(-not (Test-Path -LiteralPath $file)){
            'Time,Row,Ratio,MP3,MP4,Status,Result,Info'|Set-Content -LiteralPath $file -Encoding UTF8
        }
        $values=@((Get-Date -Format 'yyyy-MM-dd HH:mm:ss'),$j.Row,$j.Aspect,$j.Music,$j.Source,$status,$j.Final,$info)
        $csv=($values|ForEach-Object {'"'+([string]$_).Replace('"','""')+'"'}) -join ','
        Add-Content -LiteralPath $file -Value $csv -Encoding UTF8
    }catch{}
}
function ExistingValid($j){
    if(-not (Test-Path -LiteralPath $j.Final -PathType Leaf)){return $false}
    if(-not (Test-Path -LiteralPath $j.Sidecar -PathType Leaf)){return $false}
    try{
        $record=Get-Content -LiteralPath $j.Sidecar -Raw -Encoding UTF8|ConvertFrom-Json
        if($record.Signature -ne $j.Signature){return $false}
        $temp=$j.Part
        try{$j.Part=$j.Final;$qa=CheckQA $j}finally{$j.Part=$temp}
        Manifest $j 'TECH_QA_REUSED' $qa
        return $true
    }catch{return $false}
}
function QueueBatch([int[]]$indices,[bool]$preview){
    if($script:busy){InfoBox 'Dang xuat file. Khong the chay lan moi.';return}
    try{
        if($indices.Count -eq 0){throw 'Chua chon bai nao.'}
        # One explicit choice controls all full-length exports.
        $runAspects=@()
        if($preview){
            if($script:aspect.SelectedIndex -eq 1){$runAspects=@('9x16')}
            else{$runAspects=@('16x9')}
        }elseif($script:exportRatio.SelectedIndex -eq 0){
            $runAspects=@('16x9')
        }elseif($script:exportRatio.SelectedIndex -eq 1){
            $runAspects=@('9x16')
        }elseif($script:exportRatio.SelectedIndex -eq 2){
            $runAspects=@('16x9','9x16')
        }else{
            throw 'Hay chon ty le xuat: 16:9, 9:16 hoac ca hai.'
        }
        if(-not (Test-Path -LiteralPath $script:tbLogo.Text -PathType Leaf)){
            throw 'Chua chon logo PNG.'
        }
        if(-not (Test-Path -LiteralPath $script:tbOut.Text)){
            New-Item -ItemType Directory -Force -Path $script:tbOut.Text|Out-Null
        }
        $mapping=@()
        foreach($i in $indices){
            if($i -lt 0 -or $i -ge $script:musicItems.Count -or $i -ge $script:videoItems.Count){
                throw ('Thieu MP3 hoac clip o hang '+($i+1))
            }
            $music=$script:musicItems[$i].Path
            $video=$script:videoItems[$i].Path
            if(-not (Test-Path -LiteralPath $music) -or -not (Test-Path -LiteralPath $video)){
                throw ('Mat file goc o hang '+($i+1))
            }
            $mapping+=('{0:00}  {1}  ==>  {2}' -f ($i+1),[IO.Path]::GetFileName($music),[IO.Path]::GetFileName($video))
        }
        $message=('TY LE XUAT: '+($runAspects -join ', ')+' | SO MP4: '+($indices.Count*$runAspects.Count)+[Environment]::NewLine)+'KIEM TRA CAP NHAC/CLIP:'+[Environment]::NewLine+($mapping -join [Environment]::NewLine)+
            [Environment]::NewLine+'Xuat file theo danh sach nay?'
        $answer=[System.Windows.Forms.MessageBox]::Show($message,'Xac nhan ghep cap','YesNo','Question')
        if($answer -ne [System.Windows.Forms.DialogResult]::Yes){return}
        $oldRow=$script:currentRow
        $queue=@()
        $script:batchSkipped=0
        $script:batchExported=0
        foreach($i in $indices){
            $music=$script:musicItems[$i]
            $video=$script:videoItems[$i]
            $script:tbMusic.Text=$music.Path
            $script:tbVideo.Text=$video.Path
            $script:meta=$video.Meta
            $script:activeVideoPath=$video.Path
            $selectedClips=SequenceClips $i
            $cfg=$selectedClips[0]
            $script:layoutH=$cfg.H
            $script:layoutV=$cfg.V
            $script:updating=$true
            try{$script:numSpeed.Value=[decimal]$cfg.Speed}finally{$script:updating=$false}
            foreach($aspect in $runAspects){
                $j=NewJob $aspect $preview
                $song=SafeName ([IO.Path]::GetFileNameWithoutExtension($music.Path))
                if($song.Length -gt 70){$song=$song.Substring(0,70)}
                $suffix='_10Mbps'
                if($preview){$suffix='_PREVIEW25s'}
                $j.Name=('{0:00}' -f ($i+1))+'_'+$song+'_'+$aspect+$suffix+'.mp4'
                $j.Final=Join-Path $script:tbOut.Text $j.Name
                $j.Part=$j.Final+'.part.mp4'
                $j|Add-Member -NotePropertyName Row -NotePropertyValue ($i+1)
                $j|Add-Member -NotePropertyName Sidecar -NotePropertyValue ($j.Final+'.qa.json')
                BuildSequence $i $j
                $j|Add-Member -NotePropertyName Signature -NotePropertyValue (Signature $j)
                if(-not $preview -and (ExistingValid $j)){
                    $script:batchSkipped++
                }else{$queue+=,$j}
            }
        }
        if($oldRow -ge 0){SelectRow $oldRow}
        if($queue.Count -eq 0){
            InfoBox ('Tat ca '+$script:batchSkipped+' file da co, cung nguon va DAT QA ky thuat.')
            return
        }
        $bytes=0.0
        foreach($j in $queue){$bytes+=(10000000.0+256000.0)*$j.Length/8.0}
        $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($script:tbOut.Text))
        if($drive.AvailableFreeSpace -lt $bytes*1.3){throw 'Khong du dung luong dia.'}
        SaveSettings
        SaveBatch
        $script:queue=$queue
        $script:busy=$true
        $tab.SelectedTab=$pageExport
        StartNextJob
        $script:timer.Start()
    }catch{
        $script:busy=$false
        ErrorBox $_.Exception.Message
        if($script:currentRow -ge 0){SelectRow $script:currentRow}
    }
}
$exportPreview.Add_Click({
    if($script:currentRow -ge 0){QueueBatch @($script:currentRow) $true}
})
$exportH.Add_Click({
    if($script:currentRow -ge 0){QueueBatch @($script:currentRow) $false}
})
$exportV.Add_Click({
    $wanted=@(for($i=0;$i -lt $script:musicItems.Count;$i++){
        if($script:musicItems[$i].Export){$i}
    })
    QueueBatch $wanted $false
})
$exportBoth.Add_Click({
    $wanted=@(for($i=0;$i -lt $script:musicItems.Count;$i++){$i})
    QueueBatch $wanted $false
})
$openFolder.Add_Click({
    try{
        if(-not (Test-Path -LiteralPath $script:tbOut.Text)){
            New-Item -ItemType Directory -Force -Path $script:tbOut.Text|Out-Null
        }
        Start-Process explorer.exe -ArgumentList @($script:tbOut.Text)
    }catch{ErrorBox $_.Exception.Message}
})

# V5 music highlight: audio features (RMS dynamics, rises, repeated envelopes).
# This is a heuristic candidate, NOT semantic recognition of the best chorus.
function FindHook([string]$music,[double]$wantLength){
    $full=ProbeDuration $music
    if($full -le $wantLength+2){return 0.0}
    $rawPath=Join-Path $env:TEMP ('LKS_V5_ANALYZE_'+[Guid]::NewGuid().ToString('N')+'.raw')
    try{
        & $script:ff -hide_banner -loglevel error -nostdin -y `
            -i $music -map '0:a:0' -vn -ac 1 -ar 1000 -c:a pcm_s16le -f s16le $rawPath | Out-Null
        if($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $rawPath)){
            throw ('Khong phan tich duoc nhac: '+[IO.Path]::GetFileName($music))
        }
        [byte[]]$bytes=[IO.File]::ReadAllBytes($rawPath)
        $n=[int][Math]::Floor($bytes.Length/2000)
        if($n -lt [int]$wantLength+1){return 0.0}
        [double[]]$energy=New-Object double[] $n
        $maxE=0.000001
        for($sec=0;$sec -lt $n;$sec++){
            $sum=0.0
            $offset=$sec*2000
            for($j=0;$j -lt 1000;$j+=2){
                $sample=[BitConverter]::ToInt16($bytes,$offset+$j*2)
                $sum+=$sample*$sample
            }
            $energy[$sec]=[Math]::Sqrt($sum/500.0)/32768.0
            if($energy[$sec] -gt $maxE){$maxE=$energy[$sec]}
        }
        for($i=0;$i -lt $n;$i++){$energy[$i]=[Math]::Min(1.0,$energy[$i]/$maxE)}
        $window=[int][Math]::Max(2,[Math]::Ceiling($wantLength))
        $pattern=[int][Math]::Min(10,$window)
        $best=-100.0;$bestStart=0
        $begin=5
        if($n -lt $window+9){$begin=0}
        for($i=$begin;$i -le ($n-$window-1);$i++){
            $sum=0.0;$variation=0.0;$rising=0.0
            for($k=0;$k -lt $window;$k++){
                $sum+=$energy[$i+$k]
                if($k -gt 0){$variation+=[Math]::Abs($energy[$i+$k]-$energy[$i+$k-1])}
            }
            $energyAvg=$sum/$window
            $variation=$variation/[Math]::Max(1,$window-1)
            $half=[int][Math]::Floor($window/2)
            if($half -gt 0){
                $a=0.0;$b=0.0
                for($k=0;$k -lt $half;$k++){
                    $a+=$energy[$i+$k]
                    $b+=$energy[$i+$window-$half+$k]
                }
                $rising=[Math]::Max(0,[Math]::Min(1,($b-$a)/$half+0.5))
            }
            $similarity=0.0
            for($other=0;$other -le ($n-$pattern);$other+=5){
                if([Math]::Abs($other-$i) -lt ($window+5)){continue}
                $diff=0.0
                for($k=0;$k -lt $pattern;$k++){
                    $diff+=[Math]::Abs($energy[$i+$k]-$energy[$other+$k])
                }
                $match=[Math]::Max(0,1-$diff/$pattern)
                if($match -gt $similarity){$similarity=$match}
            }
            $position=[Math]::Min(1.0,($i/$n))
            $mid=1-[Math]::Min(1,[Math]::Abs($position-0.55)/0.55)
            $score=(0.53*$energyAvg + 0.17*[Math]::Min(1,$variation*4) +
                    0.15*$rising + 0.10*$similarity + 0.05*$mid)
            if($score -gt $best){$best=$score;$bestStart=$i}
        }
        return [double]$bestStart
    }finally{
        if(Test-Path -LiteralPath $rawPath){Remove-Item -LiteralPath $rawPath -Force -ErrorAction SilentlyContinue}
    }
}
function ShortChoice([string]$music){
    $cfg=ShortCfg $music
    $full=ProbeDuration $music
    $length=[double]$cfg.Length
    if($cfg.Mode -eq 'MANUAL'){
        $begin=[double]$cfg.Start
        if([double]$cfg.End -gt $begin){$length=[double]$cfg.End-$begin}
    }else{
        $script:shortResult.Text=('Dang phan tich: '+[IO.Path]::GetFileName($music))
        [System.Windows.Forms.Application]::DoEvents()
        $begin=FindHook $music $length
        $cfg.LastAuto=$begin
    }
    if($begin -lt 0 -or $begin -ge $full){throw 'Diem nhac bat dau nam ngoai MP3.'}
    $length=[Math]::Min($length,($full-$begin))
    if($length -lt 2){throw 'Doan nhac qua ngan (duoi 2s).'}
    return @{Start=[double]$begin;Length=[double]$length}
}
function QueueShort([int[]]$indices){
    if($script:busy){InfoBox 'Dang xuat, hay hoan thanh lenh hien tai.';return}
    try{
        if($indices.Count -eq 0){throw 'Chua danh dau bai nao.'}
        SaveShortFields
        if(-not (Test-Path -LiteralPath $script:tbLogo.Text -PathType Leaf)){throw 'Chua chon logo PNG.'}
        if(-not (Test-Path -LiteralPath $script:tbOut.Text)){
            New-Item -ItemType Directory -Force -Path $script:tbOut.Text|Out-Null
        }
        $request=('Xuat '+$indices.Count+' SHORTS 9:16, co nhac MP3, moi bai dung timeline/crop rieng?')
        $answer=[System.Windows.Forms.MessageBox]::Show($request,'XAC NHAN SHORTS','YesNo','Question')
        if($answer -ne [System.Windows.Forms.DialogResult]::Yes){return}
        $oldRow=$script:currentRow
        $queue=@();$script:batchSkipped=0;$script:batchExported=0
        foreach($i in $indices){
            if($i -lt 0 -or $i -ge $script:musicItems.Count -or $i -ge $script:videoItems.Count){
                throw ('Thieu cap MP3/MP4 o hang '+($i+1))
            }
            $music=$script:musicItems[$i]
            $video=$script:videoItems[$i]
            if(-not (Test-Path -LiteralPath $music.Path) -or -not (Test-Path -LiteralPath $video.Path)){
                throw ('Thieu file bai '+($i+1))
            }
            $sel=ShortChoice ([string]$music.Path)
            $script:tbMusic.Text=$music.Path
            $script:tbVideo.Text=$video.Path
            $script:meta=$video.Meta
            $script:activeVideoPath=$video.Path
            $clips=SequenceClips $i
            $s=$clips[0]
            $script:layoutH=$s.H;$script:layoutV=$s.V
            $script:updating=$true
            try{$script:numSpeed.Value=[decimal]$s.Speed}finally{$script:updating=$false}
            $j=NewJob '9x16' $false
            $j.Length=[double]$sel.Length
            $j|Add-Member -NotePropertyName ShortStart -NotePropertyValue ([double]$sel.Start)
            $j|Add-Member -NotePropertyName IsShort -NotePropertyValue $true
            $song=SafeName ([IO.Path]::GetFileNameWithoutExtension($music.Path))
            if($song.Length -gt 65){$song=$song.Substring(0,65)}
            $j.Name=('{0:00}_SHORT_{1}_{2}s_T{3}s_9x16_10Mbps.mp4' -f
                ($i+1),$song,([int][Math]::Round($j.Length)),([int][Math]::Round($sel.Start)))
            $j.Final=Join-Path $script:tbOut.Text $j.Name
            $j.Part=$j.Final+'.part.mp4'
            $j|Add-Member -NotePropertyName Row -NotePropertyValue ($i+1)
            $j|Add-Member -NotePropertyName Sidecar -NotePropertyValue ($j.Final+'.qa.json')
            BuildSequence $i $j
            $j|Add-Member -NotePropertyName Signature -NotePropertyValue (Signature $j)
            if(ExistingValid $j){$script:batchSkipped++}else{$queue+=,$j}
        }
        if($oldRow -ge 0){SelectRow $oldRow}
        SaveBatch
        if($queue.Count -eq 0){InfoBox ('Da co '+$script:batchSkipped+' SHORTS dat QA.');return}
        $bytes=0.0
        foreach($j in $queue){$bytes+=(10000000.0+256000.0)*$j.Length/8.0}
        $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($script:tbOut.Text))
        if($drive.AvailableFreeSpace -lt $bytes*1.3){throw 'Khong du dung luong dia.'}
        $script:queue=$queue;$script:busy=$true
        $tab.SelectedTab=$pageShort
        StartNextJob
        $script:timer.Start()
    }catch{
        $script:busy=$false
        ErrorBox ('XUAT SHORTS: '+$_.Exception.Message)
        if($script:currentRow -ge 0){SelectRow $script:currentRow}
    }
}
$script:shortMode.Add_SelectedIndexChanged({
    if($script:syncTimeline){return}
    try{SaveShortFields}catch{ErrorBox $_.Exception.Message}
})
$script:shortLength.Add_ValueChanged({
    if($script:syncTimeline){return}
    try{SaveShortFields}catch{ErrorBox $_.Exception.Message}
})
$script:shortStart.Add_Leave({
    if($script:syncTimeline){return}
    try{SaveShortFields}catch{ErrorBox $_.Exception.Message}
})
$script:shortEnd.Add_Leave({
    if($script:syncTimeline){return}
    try{SaveShortFields}catch{ErrorBox $_.Exception.Message}
})
$findHook.Add_Click({
    try{
        if($script:busy -or $script:currentRow -lt 0){return}
        SaveShortFields
        $song=[string]$script:musicItems[$script:currentRow].Path
        $cfg=ShortCfg $song
        $begin=FindHook $song ([double]$cfg.Length)
        $cfg.LastAuto=$begin
        $script:shortResult.Text=('Goi y: '+(FormatTime $begin)+' -> '+(FormatTime ($begin+[double]$cfg.Length))+
            ' | Phan tich nang luong, do bien thien, mau lap. Khong phai AI nghe nhac.')
        SaveBatch
    }catch{ErrorBox ('Tim nhac: '+$_.Exception.Message)}
})
$shortOne.Add_Click({
    if($script:currentRow -ge 0){QueueShort @($script:currentRow)}
})
$shortMarked.Add_Click({
    $wanted=@(for($i=0;$i -lt $script:musicItems.Count;$i++){
        if($script:musicItems[$i].Export){$i}
    })
    QueueShort $wanted
})
$shortAll.Add_Click({
    $wanted=@(for($i=0;$i -lt $script:musicItems.Count;$i++){$i})
    QueueShort $wanted
})

function BuildChoiceSequence($clips,$j){
    if($clips.Count -lt 1){throw 'Chuoi clip trong.'}
    $oneCycle=[System.Collections.ArrayList]::new()
    foreach($clip in $clips){
        $path=[string]$clip.Path
        if(-not (Test-Path -LiteralPath $path -PathType Leaf)){
            throw ('Clip khong con ton tai: '+$path)
        }
        $meta=VideoInfo $path
        $rate=[double]$clip.Speed
        if($rate -lt 0.2 -or $rate -gt 2){throw ('Toc do khong hop le: '+$path)}
        $start=[double]$clip.Start
        $end=[double]$clip.End
        if($start -lt 0 -or $end -gt ([double]$meta.D+0.01) -or $end -le $start){
            throw ('Diem cat clip khong hop le: '+$path)
        }
        $duration=($end-$start)/$rate
        if($duration -le 1.2){throw ('Phan canh ngan hon 1.2s sau khi doi toc do: '+$path)}
        $layout=$clip.H
        if($j.Aspect -eq '9x16'){$layout=$clip.V}
        $g=GetGeometry ([int]$meta.W) ([int]$meta.H) ([int]$j.W) ([int]$j.H) ([double]$layout.Zoom) ([int]$layout.X) ([int]$layout.Y)
        [void]$oneCycle.Add([pscustomobject]@{
            Path=$path; In=$start; Out=$end
            Speed=$rate; D=$duration
            Zoom=[double]$layout.Zoom
            X=[int]$g.DX;Y=[int]$g.DY
            FW=[int]$g.FW;FH=[int]$g.FH
            PX=[int]$g.PX;PY=[int]$g.PY
        })
    }
    $segments=[System.Collections.ArrayList]::new()
    $elapsed=0.0;$k=0
    while($elapsed -lt ([double]$j.Length+1.3)){
        $segment=$oneCycle[$k % $oneCycle.Count]
        [void]$segments.Add($segment)
        if($segments.Count -eq 1){$elapsed=[double]$segment.D}
        else{$elapsed += ([double]$segment.D-1.0)}
        if($segments.Count -gt 120){
            throw 'Qua 120 phan canh. Hay tang thoi luong cat hoac toc do.'
        }
        $k++
    }
    $j|Add-Member -NotePropertyName Segments -NotePropertyValue ($segments.ToArray()) -Force
    $j|Add-Member -NotePropertyName SourceSequence -NotePropertyValue @($clips|ForEach-Object {$_.Path}) -Force
    $j.Count=$segments.Count
}


# -------------------- V5.2: NEW SELECTION-BASED ONE-TO-MANY MODE --------------------
# Everything in this section is isolated from the stable V5.1 pairing/Shorts controls.
function ChoiceCounts {
    $musicPath=[string]$script:choiceMusicPath
    $mp3Found=@($script:musicItems|Where-Object {$_.Path -eq $musicPath}).Count
    $videos=@($script:videoItems|Where-Object {$script:choiceVideoPaths.ContainsKey([string]$_.Path)})
    $v=$videos.Count
    $mv=0; $shorts=0
    if($mp3Found -eq 1){
        if($script:choiceWhat.SelectedIndex -ne 2){
            $mv=$v
            if($script:choiceRatio.SelectedIndex -eq 2){$mv=$v*2}
        }
        if($script:choiceWhat.SelectedIndex -ne 1){$shorts=$v}
    }
    return @{Music=$mp3Found;Videos=$v;MVs=$mv;Shorts=$shorts}
}
function UpdateChoiceSummary {
    if(-not $script:choiceSummary){return}
    $c=ChoiceCounts
    $script:choiceSummary.Text=('1 MP3: '+$c.Music+' | MP4 tick: '+$c.Videos+
        ' | Xuat: '+$c.MVs+' MV + '+$c.Shorts+' Shorts = '+($c.MVs+$c.Shorts)+' file')
}
function RefreshChoiceLists {
    if(-not $script:choiceMusicBox -or -not $script:choiceVideoBox){return}
    $script:choiceSync=$true
    try{
        $script:choiceMusicBox.BeginUpdate()
        $script:choiceVideoBox.BeginUpdate()
        $script:choiceMusicBox.Items.Clear()
        $script:choiceVideoBox.Items.Clear()
        for($i=0;$i -lt $script:musicItems.Count;$i++){
            $path=[string]$script:musicItems[$i].Path
            [void]$script:choiceMusicBox.Items.Add(('{0:00} | {1}' -f ($i+1),[IO.Path]::GetFileName($path)))
            if($path -eq [string]$script:choiceMusicPath){
                $script:choiceMusicBox.SetItemChecked($i,$true)
            }
        }
        for($i=0;$i -lt $script:videoItems.Count;$i++){
            $path=[string]$script:videoItems[$i].Path
            [void]$script:choiceVideoBox.Items.Add(('{0:00} | {1}' -f ($i+1),[IO.Path]::GetFileName($path)))
            if($script:choiceVideoPaths.ContainsKey($path)){
                $script:choiceVideoBox.SetItemChecked($i,$true)
            }
        }
    }finally{
        $script:choiceMusicBox.EndUpdate()
        $script:choiceVideoBox.EndUpdate()
        $script:choiceSync=$false
    }
    UpdateChoiceSummary
}
$script:choiceMusicBox.Add_ItemCheck({
    param($sender,$e)
    if($script:choiceSync -or $script:busy){return}
    $i=[int]$e.Index
    if($i -lt 0 -or $i -ge $script:musicItems.Count){return}
    $path=[string]$script:musicItems[$i].Path
    if($e.NewValue -eq [System.Windows.Forms.CheckState]::Checked){
        $script:choiceMusicPath=$path
        $script:choiceSync=$true
        try{
            for($k=0;$k -lt $sender.Items.Count;$k++){
                if($k -ne $i -and $sender.GetItemChecked($k)){
                    $sender.SetItemChecked($k,$false)
                }
            }
        }finally{$script:choiceSync=$false}
    }elseif($path -eq [string]$script:choiceMusicPath){
        $script:choiceMusicPath=''
    }
    UpdateChoiceSummary
    SaveBatch
})
$script:choiceVideoBox.Add_ItemCheck({
    param($sender,$e)
    if($script:choiceSync -or $script:busy){return}
    $i=[int]$e.Index
    if($i -lt 0 -or $i -ge $script:videoItems.Count){return}
    $path=[string]$script:videoItems[$i].Path
    if($e.NewValue -eq [System.Windows.Forms.CheckState]::Checked){
        $script:choiceVideoPaths[$path]=$true
    }else{
        if($script:choiceVideoPaths.ContainsKey($path)){$script:choiceVideoPaths.Remove($path)}
    }
    UpdateChoiceSummary
    SaveBatch
})
$choiceAll.Add_Click({
    if($script:busy){return}
    foreach($item in $script:videoItems){$script:choiceVideoPaths[[string]$item.Path]=$true}
    RefreshChoiceLists
    SaveBatch
})
$choiceNone.Add_Click({
    if($script:busy){return}
    $script:choiceVideoPaths.Clear()
    RefreshChoiceLists
    SaveBatch
})
$choiceRefresh.Add_Click({RefreshChoiceLists})
$script:choiceWhat.Add_SelectedIndexChanged({UpdateChoiceSummary; SaveBatch})
$script:choiceRatio.Add_SelectedIndexChanged({UpdateChoiceSummary; SaveBatch})
$tab.Add_SelectedIndexChanged({
    if($tab.SelectedTab -eq $pageChoice){RefreshChoiceLists}
})

function ChoiceClips([string]$songPath,[string]$videoPath){
    # Reuse only scene instances for THIS particular source MP4.
    # This preserves trimmed halves with independent crops if they exist
    # in the selected song's timeline, never combines different MP4 sources.
    $selected=[System.Collections.ArrayList]::new()
    if($script:sequenceInstances.ContainsKey($songPath)){
        foreach($scene in @($script:sequenceInstances[$songPath])){
            if([string]::Equals([string]$scene.Path,$videoPath,[StringComparison]::OrdinalIgnoreCase)){
                [void]$selected.Add($scene)
            }
        }
    }
    if($selected.Count -eq 0){
        # If the MP4 has its own V5.1 paired row, reuse the crop/trim
        # settings from THAT row even when a different song is selected.
        $videoIndex=-1
        for($i=0;$i -lt $script:videoItems.Count;$i++){
            if([string]::Equals([string]$script:videoItems[$i].Path,$videoPath,[StringComparison]::OrdinalIgnoreCase)){
                $videoIndex=$i;break
            }
        }
        if($videoIndex -ge 0 -and $videoIndex -lt $script:musicItems.Count){
            $pairSong=[string]$script:musicItems[$videoIndex].Path
            if($script:sequenceInstances.ContainsKey($pairSong)){
                foreach($scene in @($script:sequenceInstances[$pairSong])){
                    if([string]::Equals([string]$scene.Path,$videoPath,[StringComparison]::OrdinalIgnoreCase)){
                        [void]$selected.Add($scene)
                    }
                }
            }
        }
    }
    if($selected.Count -eq 0){
        [void]$selected.Add((NewClipInstance $videoPath))
    }
    return ,$selected
}



function NewChoiceJob(
    [int]$mi,[int]$vi,$clips,[string]$aspect,[bool]$isShort,$shortSelection
){
    $j=NewJob $aspect $false
    if($isShort){
        $j.Length=[double]$shortSelection.Length
        $j|Add-Member -NotePropertyName ShortStart -NotePropertyValue ([double]$shortSelection.Start)
        $j|Add-Member -NotePropertyName IsShort -NotePropertyValue $true
    }
    $mp3Name=SafeName ([IO.Path]::GetFileNameWithoutExtension([string]$script:musicItems[$mi].Path))
    $mp4Name=SafeName ([IO.Path]::GetFileNameWithoutExtension([string]$script:videoItems[$vi].Path))
    if($mp3Name.Length -gt 45){$mp3Name=$mp3Name.Substring(0,45)}
    if($mp4Name.Length -gt 35){$mp4Name=$mp4Name.Substring(0,35)}
    $prefix=('LKS52_M{0:00}_V{1:00}_' -f ($mi+1),($vi+1))
    if($isShort){
        $j.Name=$prefix+$mp3Name+'_'+$mp4Name+
            ('_SHORT_{0}s_T{1}s_9x16_10Mbps.mp4' -f ([int][Math]::Round($j.Length)),([int][Math]::Round($shortSelection.Start)))
    }else{
        $j.Name=$prefix+$mp3Name+'_'+$mp4Name+'_MV_'+$aspect+'_10Mbps.mp4'
    }
    $j.Final=Join-Path $script:tbOut.Text $j.Name
    $j.Part=$j.Final+'.part.mp4'
    $j|Add-Member -NotePropertyName Row -NotePropertyValue (('M{0:00}-V{1:00}' -f ($mi+1),($vi+1)))
    $j|Add-Member -NotePropertyName Sidecar -NotePropertyValue ($j.Final+'.qa.json')
    BuildChoiceSequence $clips $j
    $j|Add-Member -NotePropertyName Signature -NotePropertyValue (Signature $j)
    return $j
}
function QueueChoice {
    if($script:busy){InfoBox 'Dang xuat FFmpeg, khong the bat dau lenh moi.';return}
    $oldRow=$script:currentRow
    try{
        $mi=-1
        for($k=0;$k -lt $script:musicItems.Count;$k++){
            if([string]$script:musicItems[$k].Path -eq [string]$script:choiceMusicPath){$mi=$k;break}
        }
        if($mi -lt 0){throw 'Hay tick DUNG MOT MP3 trong tab GHEP THEO LUA CHON.'}
        $vi=@(for($k=0;$k -lt $script:videoItems.Count;$k++){
            if($script:choiceVideoPaths.ContainsKey([string]$script:videoItems[$k].Path)){$k}
        })
        if($vi.Count -lt 1){throw 'Hay tick it nhat MOT MP4 trong tab GHEP THEO LUA CHON.'}
        if(-not (Test-Path -LiteralPath $script:tbLogo.Text -PathType Leaf)){throw 'Chua chon PNG logo goc.'}
        if(-not (Test-Path -LiteralPath ([string]$script:musicItems[$mi].Path) -PathType Leaf)){
            throw 'MP3 da chon khong ton tai tren o dia.'
        }
        if(-not (Test-Path -LiteralPath $script:tbOut.Text -PathType Container)){
            New-Item -ItemType Directory -Force -Path $script:tbOut.Text|Out-Null
        }
        $doMv=($script:choiceWhat.SelectedIndex -ne 2)
        $doShort=($script:choiceWhat.SelectedIndex -ne 1)
        $aspects=@()
        if($doMv){
            switch($script:choiceRatio.SelectedIndex){
                0 {$aspects=@('16x9')}
                1 {$aspects=@('9x16')}
                2 {$aspects=@('16x9','9x16')}
                default {throw 'Phai chon ti le MV 16:9, 9:16 hoac ca hai.'}
            }
        }
        $nMv=$vi.Count*$aspects.Count
        $nShort=0;if($doShort){$nShort=$vi.Count}
        $music=[string]$script:musicItems[$mi].Path
        $details=@()
        foreach($index in $vi){
            $video=[string]$script:videoItems[$index].Path
            if(-not (Test-Path -LiteralPath $video -PathType Leaf)){
                throw ('Mat clip MP4: '+$video)
            }
            $details+=('MP4 {0:00} => {1}' -f ($index+1),[IO.Path]::GetFileName($video))
        }
        $textPrompt=('GHEP THEO LUA CHON: 1 MP3 x '+$vi.Count+' MP4'+[Environment]::NewLine+
            'NHAC: '+[IO.Path]::GetFileName($music)+[Environment]::NewLine+
            'TAO: '+$nMv+' MV + '+$nShort+' SHORTS = '+($nMv+$nShort)+' FILE DOC LAP'+[Environment]::NewLine+
            'MOI MP4 TAO VIDEO RIENG. KHONG NOI CAC MP4 VOI NHAU.'+[Environment]::NewLine+
            ($details -join [Environment]::NewLine)+[Environment]::NewLine+
            'Ban dong y xuat?')
        $answer=[System.Windows.Forms.MessageBox]::Show(
            $textPrompt,'XAC NHAN 1 NHAC x N CLIP','YesNo','Question')
        if($answer -ne [System.Windows.Forms.DialogResult]::Yes){return}
        $shortSel=$null
        if($doShort){
            if($script:currentRow -ge 0 -and $script:currentRow -lt $script:musicItems.Count -and
               [string]$script:musicItems[$script:currentRow].Path -eq $music){
                SaveShortFields
            }
            $shortSel=ShortChoice $music
        }
        $queue=@();$script:batchSkipped=0;$script:batchExported=0
        foreach($index in $vi){
            $video=[string]$script:videoItems[$index].Path
            $scenes=ChoiceClips $music $video
            if($scenes.Count -lt 1){throw ('Chua co phan canh: '+$video)}
            $first=$scenes[0]
            $script:tbMusic.Text=$music
            $script:tbVideo.Text=$video
            $script:meta=VideoInfo $video
            $script:activeVideoPath=$video
            $script:layoutH=$first.H
            $script:layoutV=$first.V
            $script:updating=$true
            try{$script:numSpeed.Value=[decimal][Math]::Max(0.2,[Math]::Min(2.0,[double]$first.Speed))}
            finally{$script:updating=$false}
            foreach($aspect in $aspects){
                $j=NewChoiceJob $mi $index $scenes $aspect $false $null
                if(ExistingValid $j){$script:batchSkipped++}else{$queue+=,$j}
            }
            if($doShort){
                $j=NewChoiceJob $mi $index $scenes '9x16' $true $shortSel
                if(ExistingValid $j){$script:batchSkipped++}else{$queue+=,$j}
            }
        }
        if($oldRow -ge 0){SelectRow $oldRow}
        SaveBatch
        if($queue.Count -eq 0){
            InfoBox ('Tat ca '+$script:batchSkipped+' video da ton tai va dat QA ky thuat.')
            return
        }
        $bytes=0.0
        foreach($j in $queue){$bytes+=(10000000.0+256000.0)*[double]$j.Length/8.0}
        $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($script:tbOut.Text))
        if($drive.AvailableFreeSpace -lt $bytes*1.3){throw 'Khong du dung luong dia cho danh sach da chon.'}
        $script:queue=$queue
        $script:busy=$true
        $tab.SelectedTab=$pageChoice
        StartNextJob
        $script:timer.Start()
    }catch{
        $script:busy=$false
        ErrorBox ('GHEP THEO LUA CHON: '+$_.Exception.Message)
        if($oldRow -ge 0){SelectRow $oldRow}
    }
}
$choiceExport.Add_Click({QueueChoice})

function RestoreOrder($saved,$target,[bool]$music){
    $new=[System.Collections.ArrayList]::new()
    foreach($x in @($saved)){
        $p=[string]$x
        if($music){$p=[string]$x.Path}
        $found=@($target|Where-Object {$_.Path -eq $p}|Select-Object -First 1)
        if($found.Count -gt 0){
            $entry=$found[0]
            if($music){$entry.Export=[bool]$x.Export}
            [void]$new.Add($entry)
        }
    }
    foreach($entry in $target){
        if(@($new|Where-Object {$_.Path -eq $entry.Path}).Count -eq 0){
            [void]$new.Add($entry)
        }
    }
    $target.Clear()
    foreach($entry in $new){[void]$target.Add($entry)}
}
$script:loadingBatch=$true
try{
    $loadPath=$script:batchSettingsPath
    if(-not (Test-Path -LiteralPath $loadPath) -and (Test-Path -LiteralPath $script:legacyBatchPath)){
        $loadPath=$script:legacyBatchPath
    }
    if(Test-Path -LiteralPath $loadPath){
        $saved=Get-Content -LiteralPath $loadPath -Raw -Encoding UTF8|ConvertFrom-Json
        if($null -ne $saved.ExportRatio -and [int]$saved.ExportRatio -ge 0 -and [int]$saved.ExportRatio -le 2){
            $script:exportRatio.SelectedIndex=[int]$saved.ExportRatio
        }
        if($saved.Logo -and (Test-Path -LiteralPath $saved.Logo)){$script:tbLogo.Text=$saved.Logo}
        if($saved.Output){$script:tbOut.Text=$saved.Output}
        if($saved.Layouts){
            foreach($prop in $saved.Layouts.PSObject.Properties){
                $sourceConfig=$prop.Value
                $config=NewLayout
                foreach($ratio in @('H','V')){
                    foreach($name in @('Zoom','X','Y','LogoPct','LogoX','LogoY')){
                        if($null -ne $sourceConfig.$ratio.$name){
                            $config[$ratio][$name]=$sourceConfig.$ratio.$name
                        }
                    }
                }
                if($sourceConfig.Speed -ge 0.2 -and $sourceConfig.Speed -le 2){
                    $config.Speed=[double]$sourceConfig.Speed
                }
                $script:layouts[$prop.Name]=$config
            }
        }
        if($saved.Sequences){
            foreach($prop in $saved.Sequences.PSObject.Properties){
                $arr=[System.Collections.ArrayList]::new()
                foreach($clip in @($prop.Value)){
                    if($clip){[void]$arr.Add([string]$clip)}
                }
                $script:sequenceExtras[$prop.Name]=$arr
            }
        }


        # Restore only files explicitly chosen in V4.4, not an entire directory.
        if($saved.Music){
            $mpaths=@(foreach($entry in @($saved.Music)){
                if($entry.Path -and (Test-Path -LiteralPath ([string]$entry.Path) -PathType Leaf)){
                    [string]$entry.Path
                }
            })
            if($mpaths.Count -gt 0){
                ImportMusicFiles $mpaths $true
                RestoreOrder $saved.Music $script:musicItems $true
            }
        }
        if($saved.Video){
            $vpaths=@(foreach($p in @($saved.Video)){
                if($p -and (Test-Path -LiteralPath ([string]$p) -PathType Leaf)){
                    [string]$p
                }
            })
            if($vpaths.Count -gt 0){
                ImportVideoFiles $vpaths $true
                RestoreOrder $saved.Video $script:videoItems $false
            }
        }



        # V5: restore per-instance clip trims, crops, logo, and per-song music selections.
        # If loading a V4.4 file, legacy Sequences are converted lazily by SequenceClips.
        if($saved.SequencesV5){
            foreach($prop in $saved.SequencesV5.PSObject.Properties){
                $arr=[System.Collections.ArrayList]::new()
                foreach($record in @($prop.Value)){
                    $p=[string]$record.Path
                    if(-not $p -or -not (Test-Path -LiteralPath $p -PathType Leaf)){continue}
                    $c=NewClipInstance $p
                    if($null -ne $record.Id){$c.Id=[string]$record.Id}
                    if($null -ne $record.Start){$c.Start=[double]$record.Start}
                    if($null -ne $record.End){$c.End=[double]$record.End}
                    if($record.Speed -ge 0.2 -and $record.Speed -le 2){$c.Speed=[double]$record.Speed}
                    foreach($ratio in @('H','V')){
                        foreach($key in @('Zoom','X','Y','LogoPct','LogoX','LogoY')){
                            if($null -ne $record.$ratio.$key){$c[$ratio][$key]=$record.$ratio.$key}
                        }
                    }
                    [void]$arr.Add($c)
                }
                if($arr.Count -gt 0){$script:sequenceInstances[$prop.Name]=$arr}
            }
        }
        if($saved.ShortSettings){
            foreach($prop in $saved.ShortSettings.PSObject.Properties){
                $short=ShortCfg $prop.Name
                foreach($key in @('Mode','Start','End','Length','LastAuto')){
                    if($null -ne $prop.Value.$key){$short[$key]=$prop.Value.$key}
                }
            }
        }

        # V5.2: independent selection; V5.1 JSON does not contain these keys.
        if($saved.ChoiceMusicPath){$script:choiceMusicPath=[string]$saved.ChoiceMusicPath}
        foreach($path in @($saved.ChoiceVideoPaths)){
            if($path){$script:choiceVideoPaths[[string]$path]=$true}
        }
        if($null -ne $saved.ChoiceWhat -and [int]$saved.ChoiceWhat -ge 0 -and [int]$saved.ChoiceWhat -le 2){
            $script:choiceWhat.SelectedIndex=[int]$saved.ChoiceWhat
        }
        if($null -ne $saved.ChoiceRatio -and [int]$saved.ChoiceRatio -ge 0 -and [int]$saved.ChoiceRatio -le 2){
            $script:choiceRatio.SelectedIndex=[int]$saved.ChoiceRatio
        }

        # Materialize every legacy sequence once before first V5 save, or
        # the older extra clips of songs not yet selected would be lost.
        for($r=0;$r -lt [Math]::Min($script:musicItems.Count,$script:videoItems.Count);$r++){
            $null=SequenceClips $r
        }
        DisplayLists ([int]$saved.Row)
    }else{
        # Start a new V4.4 workspace with no preloaded songs or videos.
        # All V4.3 settings remain unchanged in their own JSON file.
        $script:musicItems.Clear()
        $script:videoItems.Clear()
        DisplayLists 0
    }
}catch{
    $script:status.Text=('Cau hinh cu loi: '+$_.Exception.Message)
}finally{
    $script:loadingBatch=$false
}
if($script:currentRow -ge 0){SelectRow $script:currentRow}
RefreshChoiceLists
































$form.Add_FormClosing({
    param($sender,$e)
    if(
        $script:busy -and
        $script:proc -and
        -not $script:proc.HasExited
    ){
        $ans=[System.Windows.Forms.MessageBox]::Show(
            'FFmpeg dang xuat. Dong cua so se DUNG video dang xuat. Dong?',
            'Lakeside MV Studio V5',
            'YesNo','Warning'
        )
        if($ans -ne [System.Windows.Forms.DialogResult]::Yes){
            $e.Cancel=$true
            return
        }
        try{
            $script:proc.Kill()
        }catch{}
    }
    SaveSettings
    SaveBatch
    $script:timer.Stop()
































    if($script:sourcePic.Image){
        $script:sourcePic.Image=$null
    }
    if($script:frame){
        $script:frame.Dispose()
    }
    if($script:outputPic.Image){
        $script:outputPic.Image.Dispose()
        $script:outputPic.Image=$null
    }
})

# ===========================================================================
# V5.3 - MODULE DOC LAP: "Noi nhieu MV"
# KHONG sua code xu ly V5.2. JSON va FFmpeg job tach rieng.
# ===========================================================================
$script:collItems=[System.Collections.ArrayList]::new()
$script:collSync=$false
$script:collEditIndex=-1
$script:collDragIndex=-1
$script:collProc=$null
$script:collJob=$null
$script:collRunning=$false
$script:collCancelled=$false
$script:collLastDirectory=''
$script:collDir=Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'LakesideMVStudio'
$script:collConfig=Join-Path $script:collDir 'V5_3_NoiNhieuMV.json'
$script:collTimer=New-Object System.Windows.Forms.Timer
$script:collTimer.Interval=900

function CollSave {
    if($script:collSync){return}
    try {
        if(-not (Test-Path -LiteralPath $script:collDir)){
            [void][IO.Directory]::CreateDirectory($script:collDir)
        }
        $items=@(foreach($e in $script:collItems){
            @{ Path=$e.Path; Singer=$e.Singer; Song=$e.Song;
               Poem=$e.Poem; ShowSeconds=[double]$e.ShowSeconds }
        })
        $json=@{
            FormatVersion='5.3'; LastDirectory=$script:collLastDirectory
            Items=$items
        }|ConvertTo-Json -Depth 8
        [IO.File]::WriteAllText($script:collConfig,$json,[Text.UTF8Encoding]::new($false))
    } catch {
        if($script:collStatus){$script:collStatus.Text='Loi luu Collection: '+$_.Exception.Message}
    }
}
function CollProbe([string]$path) {
    if(-not (Test-Path -LiteralPath $path -PathType Leaf)){throw "Khong tim thay MV: $path"}
    if([IO.Path]::GetExtension($path) -ine '.mp4'){throw "File khong phai MP4: $path"}
    $output=@(& $script:probe -v error -show_entries `
        'format=duration:stream=codec_type,codec_name,width,height,channels,sample_rate' `
        -of json $path 2>&1)
    if($LASTEXITCODE -ne 0){throw ('ffprobe loi: '+$path)}
    $o=($output -join [Environment]::NewLine)|ConvertFrom-Json
    $v=@($o.streams|Where-Object {$_.codec_type -eq 'video'})
    $a=@($o.streams|Where-Object {$_.codec_type -eq 'audio'})
    if($v.Count -lt 1){throw ('MV khong co hinh: '+$path)}
    if($a.Count -lt 1){throw ('MV khong co am thanh: '+$path)}
    $w=[int]$v[0].width; $h=[int]$v[0].height
    $ratio=[double]$w/[Math]::Max(1,$h)
    $aspect=''
    if([Math]::Abs($ratio-16.0/9.0) -lt 0.035){$aspect='16x9'}
    elseif([Math]::Abs($ratio-9.0/16.0) -lt 0.035){$aspect='9x16'}
    else{throw ('Khong dung ty le 16:9/9:16: '+$path)}
    $d=0.0
    if(-not [double]::TryParse([string]$o.format.duration,
        [Globalization.NumberStyles]::Float,
        [Globalization.CultureInfo]::InvariantCulture,[ref]$d)){
        throw ('Khong xac dinh duoc thoi luong: '+$path)
    }
    if($d -le 1.25){throw ('MV qua ngan de noi chuyen canh 1s: '+$path)}
    return [pscustomobject]@{
        Duration=$d; Ratio=$aspect; W=$w; H=$h
    }
}
function CollNewEntry([string]$path,$saved) {
    $path=[IO.Path]::GetFullPath($path)
    $meta=CollProbe $path
    $song=[IO.Path]::GetFileNameWithoutExtension($path)
    $singer='';$poem='';$seconds=10.0
    if($null -ne $saved) {
        if($null -ne $saved.Song){$song=[string]$saved.Song}
        if($null -ne $saved.Singer){$singer=[string]$saved.Singer}
        if($null -ne $saved.Poem){$poem=[string]$saved.Poem}
        if($null -ne $saved.ShowSeconds){
            $seconds=[Math]::Max(0,[Math]::Min(600,[double]$saved.ShowSeconds))
        }
    }
    return [pscustomobject]@{
        Path=$path; Singer=$singer; Song=$song; Poem=$poem
        ShowSeconds=$seconds; Ratio=$meta.Ratio; Duration=$meta.Duration
    }
}
function CollRefresh([int]$index=-1) {
    $script:collSync=$true
    try {
        $script:collList.BeginUpdate()
        $script:collList.Items.Clear()
        for($i=0;$i -lt $script:collItems.Count;$i++) {
            $e=$script:collItems[$i]
            $it=[System.Windows.Forms.ListViewItem]::new([string]($i+1))
            [void]$it.SubItems.Add([IO.Path]::GetFileName([string]$e.Path))
            [void]$it.SubItems.Add((Inv ([double]$e.Duration))+'s')
            [void]$it.SubItems.Add([string]$e.Ratio)
            [void]$it.SubItems.Add((Inv ([double]$e.ShowSeconds))+'s')
            [void]$script:collList.Items.Add($it)
        }
        $script:collList.EndUpdate()
        if($index -ge 0 -and $index -lt $script:collItems.Count){
            $script:collList.Items[$index].Selected=$true
            $script:collList.Items[$index].Focused=$true
            $script:collList.Items[$index].EnsureVisible()
        }
    } finally {$script:collSync=$false}
    CollSelect
}
function CollSelect {
    if($script:collSync){return}
    $i=-1
    if($script:collList.SelectedIndices.Count -gt 0){
        $i=[int]$script:collList.SelectedIndices[0]
    }
    $script:collSync=$true
    try {
        $script:collEditIndex=$i
        $on=($i -ge 0 -and $i -lt $script:collItems.Count)
        foreach($c in @($script:collSinger,$script:collSong,$script:collPoem,$script:collSeconds,
            $script:collAllSinger,$script:collAllPoem)){$c.Enabled=$on -and (-not $script:collRunning)}
        if($on){
            $e=$script:collItems[$i]
            $script:collSinger.Text=[string]$e.Singer
            $script:collSong.Text=[string]$e.Song
            $script:collPoem.Text=[string]$e.Poem
            $script:collSeconds.Value=[decimal][Math]::Max(0,[Math]::Min(600,[double]$e.ShowSeconds))
        }else{
            $script:collSinger.Text=''
            $script:collSong.Text=''
            $script:collPoem.Text=''
            $script:collSeconds.Value=10
        }
    } finally {$script:collSync=$false}
    $script:collSummary.Text=('Da nap {0} MV | {1}' -f $script:collItems.Count,
        $(if($script:collItems.Count -gt 0){'Keo tha dong de doi thu tu; hoac dung nut LEN / XUONG.'}
          else{'Chon MP4 da hoan thanh (co tieng) de bat dau.'}))
}
function CollEdited {
    if($script:collSync -or $script:collRunning){return}
    $i=$script:collEditIndex
    if($i -lt 0 -or $i -ge $script:collItems.Count){return}
    $e=$script:collItems[$i]
    $e.Singer=$script:collSinger.Text
    $e.Song=$script:collSong.Text
    $e.Poem=$script:collPoem.Text
    $e.ShowSeconds=[double]$script:collSeconds.Value
    if($i -lt $script:collList.Items.Count){
        $script:collList.Items[$i].SubItems[4].Text=(Inv ([double]$e.ShowSeconds))+'s'
    }
}
function CollAddPaths([string[]]$paths) {
    if($script:busy -or $script:collRunning){InfoBox 'Dang xuat video. Khong the sua danh sach.';return}
    $added=0; $errors=[System.Collections.ArrayList]::new()
    foreach($p in @($paths)) {
        if([string]::IsNullOrWhiteSpace($p)){continue}
        try {
            $full=[IO.Path]::GetFullPath($p)
            $duplicate=$false
            foreach($old in $script:collItems){
                if([string]::Equals($old.Path,$full,[StringComparison]::OrdinalIgnoreCase)){
                    $duplicate=$true;break
                }
            }
            if($duplicate){continue}
            [void]$script:collItems.Add((CollNewEntry $full $null))
            $script:collLastDirectory=[IO.Path]::GetDirectoryName($full)
            $added++
        }catch{[void]$errors.Add($_.Exception.Message)}
    }
    $index=if($added -gt 0){$script:collItems.Count-$added}else{-1}
    CollRefresh $index
    CollSave
    if($errors.Count -gt 0){
        ErrorBox (('Da nap {0} MV; {1} file bi bo qua.' -f $added,$errors.Count)+
            [Environment]::NewLine+(@($errors|Select-Object -First 5) -join [Environment]::NewLine))
    }
}
function CollMove([int]$from,[int]$to) {
    if($script:busy -or $script:collRunning){return}
    if($from -lt 0 -or $from -ge $script:collItems.Count){return}
    $to=[Math]::Max(0,[Math]::Min($script:collItems.Count-1,$to))
    if($from -eq $to){return}
    $e=$script:collItems[$from]
    $script:collItems.RemoveAt($from)
    $script:collItems.Insert($to,$e)
    CollRefresh $to
    CollSave
}
function CollRemove {
    if($script:busy -or $script:collRunning){return}
    $indices=@($script:collList.SelectedIndices|ForEach-Object {[int]$_}|Sort-Object -Descending)
    if($indices.Count -lt 1){return}
    foreach($i in $indices){$script:collItems.RemoveAt($i)}
    CollRefresh ([Math]::Min($indices[-1],$script:collItems.Count-1))
    CollSave
}
function CollApplyAll([string]$kind) {
    if($script:busy -or $script:collRunning -or $script:collItems.Count -lt 1){return}
    CollEdited
    if($kind -eq 'Singer') {
        foreach($e in $script:collItems){$e.Singer=$script:collSinger.Text}
    } else {
        foreach($e in $script:collItems){$e.Poem=$script:collPoem.Text}
    }
    CollSave
    $script:collStatus.Text='Da ap dung '+$(if($kind -eq 'Singer'){'CA SI'}else{'THO'})+' cho tat ca MV.'
}
# Chuan hoa duong dan FILTERGRAPH: FFmpeg co hai lop xu ly ky tu escape.
function CollFilterPath([string]$path) {
    $s=[IO.Path]::GetFullPath($path).Replace('\','/')
    # Bao ve Windows drive colon qua hai lop: C\\:/ duoc parser dich thanh C:/.
    $s=$s.Replace(':','\\:')
    $s=$s.Replace("'","\\'")
    return $s
}
function CollFontSize([string]$text,[int]$w,[int]$base,[int]$left) {
    $size=$base
    $bmp=[System.Drawing.Bitmap]::new(2,2)
    $g=[System.Drawing.Graphics]::FromImage($bmp)
    try {
        while($size -gt 14){
            $font=[System.Drawing.Font]::new('Arial',[single]$size,
                [System.Drawing.FontStyle]::Bold,[System.Drawing.GraphicsUnit]::Pixel)
            try{$textWidth=$g.MeasureString($text,$font).Width}
            finally{$font.Dispose()}
            if($textWidth -le ($w-$left-30)){break}
            $size--
        }
    }finally{$g.Dispose();$bmp.Dispose()}
    return $size
}
function CollGraph($items,[string]$ratio,[string]$working) {
    $w=1920;$h=1080;$font=36;$pitch=47;$left=70;$bottom=31
    if($ratio -eq '9x16'){$w=1080;$h=1920;$font=29;$pitch=40;$left=42;$bottom=56}
    $fontPath=Join-Path $env:WINDIR 'Fonts\arialbd.ttf'
    if(-not (Test-Path -LiteralPath $fontPath)){
        $fontPath=Join-Path $env:WINDIR 'Fonts\segoeuib.ttf'
    }
    if(-not (Test-Path -LiteralPath $fontPath)){throw 'Khong tim thay font Arial Bold / Segoe UI Bold tren Windows.'}
    # V5.3.1 Windows FIX: FFmpeg drawtext parser interprets drive colon
    # and backslashes in C:\... paths as filter options (AVERROR_OPTION_NOT_FOUND).
    # Copy the font into the private working directory; use plain ASCII relative
    # filenames for ALL drawtext fontfile/textfile values. The ffmpeg process
    # WorkingDirectory is set to this directory in CollExport.
    $localFont=Join-Path $working 'lks_collection_font.ttf'
    [IO.File]::Copy($fontPath,$localFont,$true)
    $fontEsc='lks_collection_font.ttf'
    $lines=[System.Collections.ArrayList]::new()
    $durations=@(); $total=0.0
    for($i=0;$i -lt $items.Count;$i++){
        $e=$items[$i]
        $d=[double]$e.Duration; $durations+=,$d
        $dur=Inv $d
        # tpad ngan ngan ngan frame thieu 1-2 frames cua MP4 tai duoi.
        $v="[${i}:v:0]fps=30,scale=${w}:${h}:force_original_aspect_ratio=decrease,"+
           "pad=${w}:${h}:(ow-iw)/2:(oh-ih)/2,setsar=1,format=yuv420p,"+
           "tpad=stop_mode=clone:stop_duration=0.20,trim=duration=${dur},setpts=PTS-STARTPTS"
        $rows=[System.Collections.ArrayList]::new()
        $entries=@(
            [pscustomobject]@{Prefix='Ca sỹ: '; Value=[string]$e.Singer}
            [pscustomobject]@{Prefix='Bài hát: '; Value=[string]$e.Song}
            [pscustomobject]@{Prefix='Thơ: '; Value=[string]$e.Poem}
        )
        foreach($pair in $entries){
            if(-not [string]::IsNullOrWhiteSpace([string]$pair.Value)){
                [void]$rows.Add(([string]$pair.Prefix+[string]$pair.Value))
            }
        }
        $shown=[Math]::Min($d,[Math]::Max(0,[double]$e.ShowSeconds))
        if($rows.Count -gt 0 -and $shown -gt 0){
            for($r=0;$r -lt $rows.Count;$r++){
                $textPath=Join-Path $working ('line_{0:D3}_{1}.txt' -f $i,$r)
                [IO.File]::WriteAllText($textPath,[string]$rows[$r],[Text.UTF8Encoding]::new($false))
                # File lives in the FFmpeg working directory; no C: path escaping.
                $txtEsc=[IO.Path]::GetFileName($textPath)
                $sz=CollFontSize ([string]$rows[$r]) $w $font $left
                $y=$h-$bottom-($rows.Count-$r)*$pitch
                $v+=","+"drawtext=fontfile=${fontEsc}:textfile=${txtEsc}:"+
                    "fontcolor=0xFFDE46:fontsize=${sz}:borderw=2:bordercolor=black@0.8:"+
                    "x=${left}:y=${y}:enable='lt(t,$(Inv $shown))'"
            }
        }
        $v+=",fps=30,settb=AVTB[v${i}]"
        [void]$lines.Add($v)
        [void]$lines.Add(("[${i}:a:0]aresample=async=1:first_pts=0,"+
            "aformat=sample_rates=48000:channel_layouts=stereo,"+
            "apad,atrim=duration=${dur},asetpts=PTS-STARTPTS[a${i}]"))
        $total+=$d
    }
    $vLast='v0';$aLast='a0'
    $time=$durations[0]
    for($i=1;$i -lt $items.Count;$i++){
        $offset=$time-1.0
        if($offset -lt 0){throw 'Thoi luong MV qua ngan de chuyen canh.'}
        $vNext='vx'+$i; $aNext='ax'+$i
        [void]$lines.Add(('['+$vLast+'][v'+$i+']xfade=transition=fade:duration=1:offset='+
            (Inv $offset)+'['+$vNext+']'))
        [void]$lines.Add(('['+$aLast+'][a'+$i+']acrossfade=d=1:c1=tri:c2=tri['+
            $aNext+']'))
        $vLast=$vNext; $aLast=$aNext
        $time+=$durations[$i]-1.0
    }
    $graphFile=Join-Path $working 'collection_filtergraph.txt'
    [IO.File]::WriteAllText($graphFile,($lines -join ";`n"),
        [Text.UTF8Encoding]::new($false))
    return [pscustomobject]@{
        File=$graphFile; Video=$vLast; Audio=$aLast
        Width=$w; Height=$h; Duration=$time
    }
}
function CollQA([string]$path,$job) {
    $output=@(& $script:probe -v error -show_entries `
        'stream=codec_type,codec_name,width,height,pix_fmt,avg_frame_rate,bit_rate,channels,sample_rate:format=duration,size' `
        -of json $path 2>&1)
    if($LASTEXITCODE -ne 0){throw 'QA: ffprobe khong doc duoc MP4.'}
    $obj=($output -join [Environment]::NewLine)|ConvertFrom-Json
    $v=@($obj.streams|Where-Object {$_.codec_type -eq 'video'})
    $a=@($obj.streams|Where-Object {$_.codec_type -eq 'audio'})
    if($v.Count -lt 1 -or $a.Count -lt 1){throw 'QA: Thieu hinh hoac tieng.'}
    if($v[0].codec_name -ne 'h264' -or $a[0].codec_name -ne 'aac'){throw 'QA: codec khong phai H.264/AAC.'}
    if($v[0].width -ne $job.Width -or $v[0].height -ne $job.Height){throw 'QA: sai do phan giai.'}
    if($v[0].pix_fmt -ne 'yuv420p'){throw 'QA: pix_fmt khong phai yuv420p.'}
    if([int]$a[0].channels -ne 2){throw 'QA: khong phai stereo.'}
    $fps=([string]$v[0].avg_frame_rate).Split('/')
    if($fps.Count -ne 2 -or [double]$fps[1] -eq 0 -or
       [Math]::Abs(([double]$fps[0]/[double]$fps[1])-30.0) -gt 0.05){
        throw 'QA: khong phai 30fps.'
    }
    $d=[double]::Parse([string]$obj.format.duration,[Globalization.CultureInfo]::InvariantCulture)
    if([Math]::Abs($d-$job.Duration) -gt 1.0){throw ('QA: thoi luong lech '+(Inv ($d-$job.Duration))+'s.')}
    $size=[double](Get-Item -LiteralPath $path).Length
    $aBit=256000.0
    if($a[0].bit_rate){$aBit=[double]$a[0].bit_rate}
    $vBit=($size*8/$d)-$aBit
    if($v[0].bit_rate){$vBit=[double]$v[0].bit_rate}
    if($vBit -lt 9500000 -or $vBit -gt 10500000){
        throw ('QA: video bitrate '+(Inv ($vBit/1000000))+' Mbps, ngoai 9.5-10.5.')
    }
    if($aBit -lt 200000 -or $aBit -gt 310000){throw 'QA: bitrate AAC bat thuong.'}
    return ('QA THONG SO OK | {0}x{1} | {2}s | {3} Mbps | {4} MiB' -f
        $job.Width,$job.Height,(Inv $d),(Inv ($vBit/1e6)),(Inv ($size/1MB)))
}
function CollExport {
    if($script:busy -or $script:collRunning){ErrorBox 'Dang xuat, khong the chay them.';return}
    CollEdited
    CollSave
    if($script:collItems.Count -lt 2){ErrorBox 'Can it nhat 2 MV de noi Collection.';return}
    $ratio=[string]$script:collItems[0].Ratio
    foreach($item in $script:collItems){
        if($item.Ratio -ne $ratio){ErrorBox 'Co ca MV ngang va doc. Hay chi chon MV cung ty le trong mot Collection.';return}
    }
    if(-not (Test-Path -LiteralPath $script:ff) -or -not (Test-Path -LiteralPath $script:probe)){
        ErrorBox 'Khong tim thay ffmpeg / ffprobe.';return
    }
    $support=@(& $script:ff -hide_banner -filters 2>&1) -join "`n"
    if($support -notmatch '\bdrawtext\b' -or $support -notmatch '\bxfade\b' -or
       $support -notmatch '\bacrossfade\b'){
        ErrorBox 'FFmpeg hien tai thieu drawtext, xfade hoac acrossfade.';return
    }
    # V5.3.1: Use the SAME destination folder that V5.2 already shows.
    # No Save As prompt; never overwrite a completed or in-progress Collection.
    $outDir=([string]$script:tbOut.Text).Trim()
    if([string]::IsNullOrWhiteSpace($outDir)){
        ErrorBox 'Chua dat Thu muc luu o dau giao dien V5.2.';return
    }
    try{
        $outDir=[IO.Path]::GetFullPath($outDir)
        if(-not (Test-Path -LiteralPath $outDir -PathType Container)){
            [void][IO.Directory]::CreateDirectory($outDir)
        }
    }catch{
        ErrorBox ('Khong truy cap duoc thu muc luu V5.2: '+$_.Exception.Message);return
    }
    $baseName='LAKESIDE_MV_COLLECTION_'+$ratio+'_10Mbps'
    $num=1
    do {
        $name=if($num -eq 1){$baseName+'.mp4'}
              else{$baseName+'_'+('{0:D2}' -f $num)+'.mp4'}
        $final=Join-Path $outDir $name
        $part=$final+'.part.mp4'
        $isSource=$false
        foreach($entry in $script:collItems){
            if([string]::Equals($final,[IO.Path]::GetFullPath([string]$entry.Path),
                    [StringComparison]::OrdinalIgnoreCase)){
                $isSource=$true;break
            }
        }
        $conflict=(Test-Path -LiteralPath $final) -or
                  (Test-Path -LiteralPath $part) -or $isSource
        $num++
        if($num -gt 10000){ErrorBox 'Thu muc luu co qua nhieu ten Collection trung.';return}
    }while($conflict)
    try{
        $working=Join-Path ([IO.Path]::GetTempPath()) ('LKS_COLL_V53_'+[Guid]::NewGuid().ToString('N'))
        [void][IO.Directory]::CreateDirectory($working)
        $items=@($script:collItems.ToArray())
        $graph=CollGraph $items $ratio $working
        $progressPath=Join-Path $working 'progress.txt'
        $reportPath=Join-Path $working 'ffmpeg_report.log'
        $argv=[System.Collections.ArrayList]::new()
        foreach($token in @('-y','-hide_banner','-nostdin','-report','-filter_complex_threads','4')){[void]$argv.Add($token)}
        foreach($item in $items){
            [void]$argv.Add('-threads');[void]$argv.Add('2')
            [void]$argv.Add('-i');[void]$argv.Add([string]$item.Path)
        }
        foreach($token in @('-/filter_complex',$graph.File,
            '-map',('['+$graph.Video+']'),'-map',('['+$graph.Audio+']'),
            '-c:v','libx264','-preset','fast','-threads','4','-pix_fmt','yuv420p',
            '-r','30','-fps_mode','cfr',
            '-b:v','10M','-minrate','10M','-maxrate','10M','-bufsize','20M',
            '-x264-params','nal-hrd=cbr:filler=1',
            '-c:a','aac','-b:a','256k','-ar','48000','-ac','2',
            '-movflags','+faststart',
            '-stats_period','1','-progress',$progressPath,
            '-f','mp4',$part)){
            [void]$argv.Add([string]$token)
        }
        $psi=New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName=$script:ff
        # Resolves fontfile/textfile relative paths without Windows drive escaping.
        $psi.WorkingDirectory=$working
        $psi.Arguments=(@($argv.ToArray())|ForEach-Object {QuoteArgument ([string]$_)}) -join ' '
        $psi.UseShellExecute=$false
        $psi.CreateNoWindow=$true
        # FFmpeg report is ALWAYS written in the job directory, even on failure.
        # Relative name is safe from FFREPORT drive-letter colon parsing.
        $psi.EnvironmentVariables['FFREPORT']='file=ffmpeg_report.log:level=32'
        $script:collJob=[pscustomobject]@{
            Final=$final; Part=$part; Working=$working; Progress=$progressPath
            Report=$reportPath; Duration=[double]$graph.Duration
            Width=$graph.Width; Height=$graph.Height; Ratio=$ratio
        }
        $script:collProc=[System.Diagnostics.Process]::Start($psi)
        if($null -eq $script:collProc){throw 'Khong khoi dong duoc FFmpeg.'}
        $script:collRunning=$true
        $script:busy=$true
        $script:collCancelled=$false
        $script:collExport.Enabled=$false
        $script:collCancel.Enabled=$true
        $script:collStatus.Text='Dang xuat Collection...'
        $script:collTimer.Start()
    }catch{
        $script:collRunning=$false;$script:busy=$false
        $script:collExport.Enabled=$true;$script:collCancel.Enabled=$false
        if($working -and (Test-Path -LiteralPath $working)){
            try{Remove-Item -LiteralPath $working -Force -Recurse -ErrorAction SilentlyContinue}catch{}
        }
        ErrorBox ('Khong the xuat Collection: '+$_.Exception.Message)
    }
}
function CollFinish {
    $script:collTimer.Stop()
    $job=$script:collJob
    $proc=$script:collProc
    if($null -eq $job -or $null -eq $proc){return}
    $code=$proc.ExitCode
    try{$proc.Dispose()}catch{}
    $script:collProc=$null
    $script:collRunning=$false
    $script:busy=$false
    $script:collExport.Enabled=$true
    $script:collCancel.Enabled=$false
    if($code -ne 0 -or $script:collCancelled){
        # Keep diagnostic logs next to the requested Collection destination.
        # Without this, FFmpeg's Option not found has no actionable detail.
        $diag=$job.Final+'.ffmpeg_error.log'
        $tail=''
        try {
            if(Test-Path -LiteralPath $job.Report){
                Copy-Item -LiteralPath $job.Report -Destination $diag -Force
                $tail=(@(Get-Content -LiteralPath $job.Report -Tail 14 -ErrorAction Stop) -join [Environment]::NewLine)
            }else{
                $tail='Khong thay ffmpeg_report.log. Thu muc tam: '+$job.Working
            }
        }catch{$tail='Khong sao chep duoc log: '+$_.Exception.Message}
        $script:collStatus.Text='Collection CHUA DAT: FFmpeg loi '+$code+' | Log: '+$diag
        ErrorBox ('Khong xuat duoc Collection. Ma FFmpeg '+$code+
            [Environment]::NewLine+'Log: '+$diag+
            [Environment]::NewLine+[Environment]::NewLine+$tail)
        return
    }
    try{
        if(-not (Test-Path -LiteralPath $job.Part)){throw 'Khong co file .part.mp4.'}
        $message=CollQA $job.Part $job
        if(Test-Path -LiteralPath $job.Final){Remove-Item -LiteralPath $job.Final -Force}
        [IO.File]::Move($job.Part,$job.Final)
        # Nhat ky ket qua va thu tu MV goc, luu CANH file Collection.
        try {
            $sources=@(foreach($e in $script:collItems){
                @{ Path=$e.Path; Song=$e.Song; Singer=$e.Singer;
                   Poem=$e.Poem; ShowSeconds=$e.ShowSeconds; Ratio=$e.Ratio }
            })
            $record=@{
                Version='5.3'; CheckedAt=(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
                Output=$job.Final; DurationExpected=$job.Duration
                OutputW=$job.Width; OutputH=$job.Height
                QA=$message; CrossfadeSeconds=1; SourceMV=$sources
                Note='QA tu dong: codec, kich thuoc, fps, bit_rate, duration. Can xem va nghe thuc te.'
            } | ConvertTo-Json -Depth 10
            [IO.File]::WriteAllText(($job.Final+'.lks_v53.json'),
                $record,[Text.UTF8Encoding]::new($false))
        }catch{
            $script:collStatus.Text='Canh bao: khong ghi duoc file QA JSON: '+$_.Exception.Message
        }
        $script:collProgress.Value=100
        $script:collStatus.Text=$message
        CollSave
        InfoBox ('COLLECTION DA XUAT + QA KY THUAT.'+[Environment]::NewLine+
            $message+[Environment]::NewLine+
            'Hay xem, nghe dau/giua/cuoi, cac diem chuyen canh va chu.'+
            [Environment]::NewLine+$job.Final)
        try{Remove-Item -LiteralPath $job.Working -Force -Recurse -ErrorAction SilentlyContinue}catch{}
    }catch{
        $script:collStatus.Text='COLLECTION CHUA DAT QA: '+$_.Exception.Message
        ErrorBox ('QA khong dat, KHONG doi ten file .part.mp4: '+
            $_.Exception.Message+[Environment]::NewLine+'Log: '+$job.Report)
    }
}
$script:collTimer.Add_Tick({
    if(-not $script:collRunning -or -not $script:collProc){return}
    if($script:collProc.HasExited){CollFinish;return}
    try {
        $progress=$script:collJob.Progress
        if(Test-Path -LiteralPath $progress){
            $rows=@(Get-Content -LiteralPath $progress -Tail 35 -ErrorAction SilentlyContinue |
                Where-Object {$_ -like 'out_time=*'})
            if($rows.Count -gt 0){
                $timeStr=([string]$rows[-1]).Substring(9)
                $ts=[TimeSpan]::Parse($timeStr,[Globalization.CultureInfo]::InvariantCulture)
                $pct=[int][Math]::Max(0,[Math]::Min(99,
                    100*$ts.TotalSeconds/[Math]::Max(1,$script:collJob.Duration)))
                $script:collProgress.Value=$pct
                $script:collStatus.Text=('Dang xuat Collection: '+$pct+'% ('+
                    (Inv $ts.TotalSeconds)+'/'+(Inv $script:collJob.Duration)+'s)')
            }
        }
    }catch{}
})
function CollCancelExport {
    if(-not $script:collRunning -or -not $script:collProc){return}
    $ans=[System.Windows.Forms.MessageBox]::Show(
        'Dung xuat MV Collection dang chay?', 'Lakeside MV Studio V5.3',
        'YesNo','Warning')
    if($ans -ne [System.Windows.Forms.DialogResult]::Yes){return}
    $script:collCancelled=$true
    try{if(-not $script:collProc.HasExited){$script:collProc.Kill()}}catch{}
}
function CollLoad {
    if(-not (Test-Path -LiteralPath $script:collConfig)){CollRefresh;return}
    $errors=0
    try{
        $data=Get-Content -LiteralPath $script:collConfig -Raw -Encoding UTF8|ConvertFrom-Json
        if($data.LastDirectory){$script:collLastDirectory=[string]$data.LastDirectory}
        foreach($saved in @($data.Items)){
            if($null -eq $saved -or -not $saved.Path){continue}
            try{
                [void]$script:collItems.Add((CollNewEntry ([string]$saved.Path) $saved))
            }catch{$errors++}
        }
    }catch{
        $script:collStatus.Text='Khong doc duoc cau hinh V5.3: '+$_.Exception.Message
    }
    CollRefresh $(if($script:collItems.Count -gt 0){0}else{-1})
    if($errors -gt 0){$script:collStatus.Text='Bo qua '+$errors+' MV mat file hoac khong hop le.'}
}
# ------------------------ GIAO DIEN DOC LAP ------------------------------
$form.Text='LAKESIDE MV STUDIO V5.3.2 - Nối nhiều MV'
$pageCollection=New-Object System.Windows.Forms.TabPage
$pageCollection.Text='Nối nhiều MV'
$pageCollection.AutoScroll=$true
[void]$tab.TabPages.Add($pageCollection)
$collSurface=New-Object System.Windows.Forms.Panel
$collSurface.Size=[System.Drawing.Size]::new(1180,344)
$collSurface.Location=[System.Drawing.Point]::new(0,0)
$pageCollection.Controls.Add($collSurface)

$cbPick=MakeButton 'THÊM MP4' 10 10 96 28
$cbFolder=MakeButton 'THÊM THƯ MỤC' 112 10 136 28
$cbRemove=MakeButton 'XÓA ĐÃ CHỌN' 254 10 124 28
$cbUp=MakeButton 'LÊN' 384 10 63 28
$cbDown=MakeButton 'XUỐNG' 452 10 70 28
$cbClear=MakeButton 'XÓA DANH SÁCH' 529 10 146 28
$collSurface.Controls.AddRange(@($cbPick,$cbFolder,$cbRemove,$cbUp,$cbDown,$cbClear))

$script:collList=New-Object System.Windows.Forms.ListView
$script:collList.SetBounds(12,45,736,219)
$script:collList.View='Details'
$script:collList.FullRowSelect=$true
$script:collList.GridLines=$true
$script:collList.MultiSelect=$true
$script:collList.HideSelection=$false
$script:collList.AllowDrop=$true
$collCols=@(
    @{ Name='STT'; Width=45 }
    @{ Name='Tên MV'; Width=420 }
    @{ Name='Giây'; Width=73 }
    @{ Name='Tỷ lệ'; Width=82 }
    @{ Name='Hiện'; Width=90 }
)
foreach($spec in $collCols){
    [void]$script:collList.Columns.Add([string]$spec.Name,[int]$spec.Width)
}
$collSurface.Controls.Add($script:collList)
$script:collSummary=MakeLabel 'Chon cac MV MP4 da hoan thanh.' 14 269 732 24
$collSurface.Controls.Add($script:collSummary)

$metaTitle=MakeLabel 'THÔNG TIN HIỆN ĐẦU MỖI BÀI (MẶC ĐỊNH 10 GIÂY)' 768 8 402 26
$collSurface.Controls.Add($metaTitle)
$collSurface.Controls.Add((MakeLabel 'Ca sỹ:' 767 42 65 26))
$script:collSinger=New-Object System.Windows.Forms.TextBox
$script:collSinger.SetBounds(833,43,219,26)
$collSurface.Controls.Add($script:collSinger)
$script:collAllSinger=MakeButton 'ÁP DỤNG TẤT CẢ' 1056 43 111 27
$collSurface.Controls.Add($script:collAllSinger)
$collSurface.Controls.Add((MakeLabel 'Bài hát:' 767 82 65 26))
$script:collSong=New-Object System.Windows.Forms.TextBox
$script:collSong.SetBounds(833,82,335,26)
$collSurface.Controls.Add($script:collSong)
$collSurface.Controls.Add((MakeLabel 'Thơ:' 767 121 65 26))
$script:collPoem=New-Object System.Windows.Forms.TextBox
$script:collPoem.SetBounds(833,121,219,26)
$collSurface.Controls.Add($script:collPoem)
$script:collAllPoem=MakeButton 'ÁP DỤNG TẤT CẢ' 1056 121 111 27
$collSurface.Controls.Add($script:collAllPoem)
$collSurface.Controls.Add((MakeLabel 'Hiện chữ:' 767 159 96 26))
$script:collSeconds=MakeNumber 866 159 93 0 600 10 1 0.5
$collSurface.Controls.Add($script:collSeconds)
$collSurface.Controls.Add((MakeLabel 'giây / bài' 968 159 130 26))
$collSurface.Controls.Add((MakeLabel 'Chữ vàng, canh trái góc dưới. Không sửa MV gốc.' 768 193 398 24))
$collSurface.Controls.Add((MakeLabel 'Chuyển hình xfade + chuyển tiếng acrossfade 1 giây.' 768 221 403 24))
$collSurface.Controls.Add((MakeLabel 'Danh sách phải cùng một tỷ lệ (16:9 HOẶC 9:16).' 768 248 398 24))
$script:collExport=MakeButton 'XUẤT MV COLLECTION' 769 280 258 35
$script:collCancel=MakeButton 'DỪNG' 1036 280 132 35
$script:collCancel.Enabled=$false
$collSurface.Controls.AddRange(@($script:collExport,$script:collCancel))
$script:collProgress=New-Object System.Windows.Forms.ProgressBar
$script:collProgress.SetBounds(12,299,738,13)
$collSurface.Controls.Add($script:collProgress)
$script:collStatus=MakeLabel 'V5.3: Tab độc lập; giữ nguyên mã xuất V5.2.' 12 319 1145 22
$collSurface.Controls.Add($script:collStatus)

$script:collSinger.Add_TextChanged({CollEdited})
$script:collSong.Add_TextChanged({CollEdited})
$script:collPoem.Add_TextChanged({CollEdited})
$script:collSeconds.Add_ValueChanged({CollEdited})
foreach($field in @($script:collSinger,$script:collSong,$script:collPoem,$script:collSeconds)){
    $field.Add_Leave({CollSave})
}
$script:collList.Add_SelectedIndexChanged({CollSelect;CollSave})
$cbPick.Add_Click({
    if($script:busy -or $script:collRunning){return}
    $d=New-Object System.Windows.Forms.OpenFileDialog
    $d.Multiselect=$true
    $d.Filter='Video MP4 (*.mp4)|*.mp4'
    $d.Title='Chọn các MV đã hoàn thành (Ctrl/Shift chọn nhiều)'
    if($script:collLastDirectory -and (Test-Path -LiteralPath $script:collLastDirectory)){
        $d.InitialDirectory=$script:collLastDirectory
    }
    try {
        if($d.ShowDialog($form) -eq [System.Windows.Forms.DialogResult]::OK){CollAddPaths $d.FileNames}
    }finally{$d.Dispose()}
})
$cbFolder.Add_Click({
    if($script:busy -or $script:collRunning){return}
    $d=New-Object System.Windows.Forms.FolderBrowserDialog
    if($script:collLastDirectory -and (Test-Path -LiteralPath $script:collLastDirectory)){
        $d.SelectedPath=$script:collLastDirectory
    }
    try {
        if($d.ShowDialog($form) -eq [System.Windows.Forms.DialogResult]::OK){
            $paths=@(Get-ChildItem -LiteralPath $d.SelectedPath -Filter '*.mp4' -File |
                Sort-Object Name | ForEach-Object {$_.FullName})
            if($paths.Count -eq 0){InfoBox 'Khong co MP4 trong thu muc.'}
            else{CollAddPaths $paths}
        }
    }catch{ErrorBox $_.Exception.Message}finally{$d.Dispose()}
})
$cbRemove.Add_Click({CollRemove})
$cbClear.Add_Click({
    if($script:busy -or $script:collRunning){return}
    if($script:collItems.Count -eq 0){return}
    $answer=[System.Windows.Forms.MessageBox]::Show('Xoa toan bo DANH SACH MV (khong xoa file goc)?',
        'V5.3 - Noi nhieu MV','YesNo','Question')
    if($answer -ne [System.Windows.Forms.DialogResult]::Yes){return}
    $script:collItems.Clear()
    CollRefresh
    CollSave
})
$cbUp.Add_Click({
    if($script:collList.SelectedIndices.Count -gt 0){
        $i=[int]$script:collList.SelectedIndices[0];CollMove $i ($i-1)
    }
})
$cbDown.Add_Click({
    if($script:collList.SelectedIndices.Count -gt 0){
        $i=[int]$script:collList.SelectedIndices[0];CollMove $i ($i+1)
    }
})
$script:collAllSinger.Add_Click({CollApplyAll 'Singer'})
$script:collAllPoem.Add_Click({CollApplyAll 'Poem'})
$script:collExport.Add_Click({CollExport})
$script:collCancel.Add_Click({CollCancelExport})
$script:collList.Add_ItemDrag({
    param($sender,$e)
    if($script:busy -or $script:collRunning){return}
    $data=New-Object System.Windows.Forms.DataObject
    $data.SetData('LKS_COLLECTION_ROW',[string]$e.Item.Index)
    [void]$sender.DoDragDrop($data,[System.Windows.Forms.DragDropEffects]::Move)
})
$script:collList.Add_DragEnter({
    param($sender,$e)
    if($e.Data.GetDataPresent('LKS_COLLECTION_ROW')){
        $e.Effect=[System.Windows.Forms.DragDropEffects]::Move
    }else{$e.Effect=[System.Windows.Forms.DragDropEffects]::None}
})
$script:collList.Add_DragOver({
    param($sender,$e)
    if($e.Data.GetDataPresent('LKS_COLLECTION_ROW')){
        $e.Effect=[System.Windows.Forms.DragDropEffects]::Move
    }
})
$script:collList.Add_DragDrop({
    param($sender,$e)
    if(-not $e.Data.GetDataPresent('LKS_COLLECTION_ROW')){return}
    $from=[int]($e.Data.GetData('LKS_COLLECTION_ROW'))
    $p=$sender.PointToClient([System.Drawing.Point]::new($e.X,$e.Y))
    $target=$sender.GetItemAt($p.X,$p.Y)
    $to=if($null -ne $target){$target.Index}else{$script:collItems.Count-1}
    CollMove $from $to
})
$tab.Add_SelectedIndexChanged({
    if($tab.SelectedTab -eq $pageCollection){
        $root.RowStyles[2].Height=390
    }else{
        $root.RowStyles[2].Height=206
    }
})
$form.Add_Resize({
    if($tab.SelectedTab -eq $pageCollection){
        $root.RowStyles[2].Height=[Math]::Min(390,[Math]::Max(210,$form.ClientSize.Height-240))
    }
})
$form.Add_FormClosing({
    param($sender,$e)
    if($e.Cancel){return}
    if($script:collRunning -and $script:collProc -and -not $script:collProc.HasExited){
        $answer=[System.Windows.Forms.MessageBox]::Show(
            'MV Collection dang xuat. Dong cua so se DUNG xuat. Dong?',
            'Lakeside MV Studio V5.3','YesNo','Warning')
        if($answer -ne [System.Windows.Forms.DialogResult]::Yes){
            $e.Cancel=$true;return
        }
        $script:collCancelled=$true
        try{$script:collProc.Kill()}catch{}
    }
    $script:collTimer.Stop()
    CollSave
})
CollLoad
# ======================== HET MODULE V5.3 ===============================

[void][System.Windows.Forms.Application]::Run($form)