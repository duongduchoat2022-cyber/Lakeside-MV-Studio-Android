package vn.lakeside.mvstudio;

import android.app.*;
import android.content.*;
import android.graphics.Color;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.Rect;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.BitmapDrawable;
import android.net.Uri;
import android.database.Cursor;
import android.provider.MediaStore;
import android.os.*;
import android.window.OnBackInvokedCallback;
import android.window.OnBackInvokedDispatcher;
import android.text.*;
import android.view.*;
import android.widget.*;
import android.media.MediaMetadataRetriever;
import org.json.*;
import java.io.*;
import java.util.*;
import java.util.concurrent.*;
import vn.lakeside.mvstudio.core.*;
import vn.lakeside.mvstudio.core.MediaPlan.*;

/**
 * Lakeside MV Studio Android alpha.
 * UI is separated from the pure FFmpeg plan builder; V5.3.2 Windows source is unchanged.
 * No silent success: export -> ffprobe QA -> MediaStore publish -> reopen/verify -> show URI.
 */
public class MainActivity extends Activity {
    private static final int PICK_SONG=101,PICK_VIDEO=102,PICK_LOGO=103,PICK_COLLECTION=104;
    private final ArrayList<Song> songs=new ArrayList<>();
    private final ArrayList<Clip> videos=new ArrayList<>();
    private final ArrayList<Entry> collection=new ArrayList<>();
    private final LinkedHashSet<String> selectedPaths=new LinkedHashSet<>();
    private final LinkedHashMap<String,String> songPairs=new LinkedHashMap<>();
    // Selection belongs to each MP3 pair, independent of the clip checkboxes
    // used by the separate "Dựng một MV" workflow.
    private final LinkedHashSet<String> selectedPairSongs=new LinkedHashSet<>();
    private ProgressBar exportProgress;
    private TextView exportProgressText;
    private long exportBeganAt=0L;
    private int completedJobs=0,plannedJobs=0;
    private volatile int progressPercent=0;
    private volatile String progressState="Đang chuẩn bị...";
    private Bitmap logoPreviewCache;
    private String logoPreviewCachePath="";
    private boolean internalBackRegistered=false;
    private final ExecutorService worker=Executors.newSingleThreadExecutor();
    private PhoneStorage storage;
    private final FfmpegExecutor ff=new FfmpegExecutor();
    private LinearLayout page,base;private TextView status;
    /** Actual toolbar View, used in on-device navigation self-test. */
    private Button toolbarBackControl;
    private String screen="HOME",logoPath="",lastSavedUri="";
    private int songIndex=0,ratioMode=0,choiceWhat=0,selectedCollection=0;
    private int shortSeconds=20,shortStart=0;
    private volatile boolean working=false;
    private final int BLUE=Color.rgb(11,104,222), DARK=Color.rgb(17,36,70);
    private final int LIGHT=Color.rgb(239,245,255);

    @Override public void onCreate(Bundle b){
        super.onCreate(b);
        storage=new PhoneStorage(this);
        restore();
        // Android 13+ gesture Back must be registered explicitly for targetSdk 35.
        if(Build.VERSION.SDK_INT>=33) {
            getOnBackInvokedDispatcher().registerOnBackInvokedCallback(
                OnBackInvokedDispatcher.PRIORITY_DEFAULT, new OnBackInvokedCallback() {
                    @Override public void onBackInvoked(){runOnUiThread(()->navigateBack());}
                });
            internalBackRegistered=true;
        }
        render("HOME");
    }
    @Override protected void onDestroy(){
        if(working)ff.cancel();
        super.onDestroy();worker.shutdownNow();
        if(logoPreviewCache!=null&&!logoPreviewCache.isRecycled())logoPreviewCache.recycle();
    }
    @Override public void onBackPressed(){
        // Fallback for Android 10–12. The callback above handles Android 13+ gestures.
        navigateBack();
    }
    /**
     * V2.5.3: Toolbar Back is an explicit action for EVERY top-level feature.
     * All eight feature screens are entered from HOME. The Android system
     * Back gesture remains handled by navigateBack() unchanged.
     * Capture the render target in the listener, not the mutable screen field.
     */
    private void onToolbarBack(String visibleScreen){
        android.util.Log.i("LKS_NAV", "Toolbar Back tapped: visible="+visibleScreen
            +", current="+screen+", working="+working);
        if(working){navigateBack();return;}
        String destination=ToolbarNavigationPolicy.destination(visibleScreen);
        if("EXIT_CONFIRM".equals(destination))navigateBack();
        else render(destination);
    }
    private void navigateBack(){
        if(working){
            new AlertDialog.Builder(this).setTitle("MV đang được xuất")
                .setMessage("Anh muốn tiếp tục xuất hay hủy? Quay lại không tự làm mất tiến trình.")
                .setPositiveButton("Tiếp tục xuất",(d,w)->{})
                .setNegativeButton("Hủy xuất",(d,w)->{ff.cancel();say("Đang hủy xuất và dọn file tạm...");})
                .show();
            return;
        }
        String backDestination=NavigationPolicy.back(screen);
        if(backDestination.equals("EXIT_CONFIRM")){
            new AlertDialog.Builder(this).setTitle("Thoát Lakeside MV Studio?")
                .setNegativeButton("Ở lại",null)
                .setPositiveButton("Thoát",(d,w)->finish()).show();
        }else render(backDestination);
    }
    private int dp(float x){return (int)(getResources().getDisplayMetrics().density*x+0.5f);}
    private GradientDrawable bg(int color,int radius){
        GradientDrawable gd=new GradientDrawable();gd.setColor(color);gd.setCornerRadius(dp(radius));return gd;
    }
    private TextView text(String s,int sp,boolean bold){
        TextView t=new TextView(this);t.setText(s);t.setTextSize(sp);t.setTextColor(DARK);
        if(bold)t.setTypeface(null,1);t.setPadding(dp(4),dp(6),dp(4),dp(6));
        return t;
    }
    private void label(String s){page.addView(text(s,19,true));}
    private void small(String s){TextView t=text(s,13,false);t.setTextColor(0xff596780);page.addView(t);}
    private LinearLayout vertical(){
        LinearLayout l=new LinearLayout(this);l.setOrientation(LinearLayout.VERTICAL);return l;
    }
    private LinearLayout row(){
        LinearLayout l=new LinearLayout(this);l.setOrientation(LinearLayout.HORIZONTAL);l.setGravity(Gravity.CENTER_VERTICAL);return l;
    }
    private void section(LinearLayout l){
        l.setPadding(dp(12),dp(12),dp(12),dp(12));l.setBackground(bg(Color.WHITE,16));
        LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(-1,-2);
        p.setMargins(0,dp(8),0,dp(8));page.addView(l,p);
    }
    private Button btn(String label,Runnable callback,boolean primary){
        Button b=new Button(this);b.setAllCaps(false);b.setText(label);
        b.setTextColor(primary?Color.WHITE:BLUE);
        b.setTextSize(14);b.setBackground(bg(primary?BLUE:LIGHT,12));
        b.setOnClickListener(v->{if(working&&!label.equals("HỦY XUẤT")&&!label.startsWith("❮")){toast("Đang xuất, hãy chờ hoàn tất hoặc hủy");return;}callback.run();});
        return b;
    }
    /** V2.5.4: Allow long labels to wrap without being clipped by a fixed 48/52dp height. */
    private void action(String label,Runnable r){
        Button b=btn(label,r,true);
        b.setMinHeight(dp(52));
        b.setPadding(dp(10),dp(10),dp(10),dp(10));
        LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(-1,-2);
        p.setMargins(0,dp(8),0,dp(6));page.addView(b,p);
    }
    private void addHalf(LinearLayout r,Button b){
        b.setMinHeight(dp(52));
        b.setPadding(dp(4),dp(8),dp(4),dp(8));
        b.setMaxLines(3);
        LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(0,-2,1);
        p.setMargins(dp(2),0,dp(2),0);r.addView(b,p);
    }
    private EditText edit(String value,boolean numeric){
        EditText e=new EditText(this);e.setSingleLine(true);e.setTextSize(14);
        e.setText(value==null?"":value);e.setSelectAllOnFocus(true);
        if(numeric)e.setInputType(android.text.InputType.TYPE_CLASS_NUMBER
            |android.text.InputType.TYPE_NUMBER_FLAG_DECIMAL);
        return e;
    }
    private void toast(String s){runOnUiThread(()->Toast.makeText(this,s,Toast.LENGTH_LONG).show());}
    /**
     * V2.5.2: The toolbar (including the Back button) is OUTSIDE the ScrollView.
     * Thus it remains visible, tappable, and does not compete with long menus.
     * Android gesture Back keeps the existing navigateBack() callback unchanged.
     */
    private void render(String target){
        screen=target;
        toolbarBackControl=null;
        long renderStarted=android.os.SystemClock.uptimeMillis();
        LinearLayout root=vertical();
        root.setBackgroundColor(0xfff5f8fd);
        // Target SDK 35: Android 15+ enforces edge-to-edge. The screenshot of
        // V2.5.3 shows system clock/icons behind our header, overlapping Back's
        // upper hit area. Respect system bars instead of drawing toolbar under them.
        if(Build.VERSION.SDK_INT>=35){
            root.setOnApplyWindowInsetsListener((view,insets)->{
                android.graphics.Insets top=insets.getInsets(WindowInsets.Type.statusBars());
                android.graphics.Insets nav=insets.getInsets(WindowInsets.Type.navigationBars());
                view.setPadding(top.left,top.top,top.right,nav.bottom);
                return insets;
            });
        }
        LinearLayout header=row();
        header.setPadding(dp(12),dp(12),dp(12),dp(6));
        header.setBackgroundColor(0xfff5f8fd);
        header.setElevation(dp(8));
        if(!target.equals("HOME")) {
            // Match the visible page, not the global mutable "screen" field.
            // One unambiguous click target; don't attach a second overlapping
            // listener to the whole header (which contains the screen title).
            View.OnClickListener toolbarBack=clicked -> onToolbarBack(target);
            Button back=new Button(this);
            back.setText("❮  Quay lại");
            back.setAllCaps(false);
            back.setTextColor(BLUE);
            back.setTextSize(17);
            back.setTypeface(null,1);
            back.setBackground(bg(LIGHT,12));
            back.setContentDescription("Quay lại màn hình chính");
            back.setMinimumHeight(dp(60));
            back.setPadding(dp(8),0,dp(8),0);
            back.setOnTouchListener((view,event)->{
                if(event.getActionMasked()==MotionEvent.ACTION_DOWN)
                    android.util.Log.d("LKS_NAV","Back TOUCH DOWN "+target);
                if(event.getActionMasked()==MotionEvent.ACTION_UP)
                    android.util.Log.d("LKS_NAV","Back TOUCH UP "+target);
                return false; // Keep Android's normal Button click behavior.
            });
            back.setOnClickListener(toolbarBack);
            toolbarBackControl=back;
            header.addView(back,new LinearLayout.LayoutParams(dp(132),dp(60)));
        }
        TextView title=text(target.equals("HOME")?"Lakeside MV Studio":
            target.equals("PAIRS")?"Ghép từng cặp MP3 – MP4":target.equals("MUSIC")?"Dựng một MV":target.equals("TIMELINE")?"Cắt clip & Timeline":
            target.equals("SHORT")?"Tạo Shorts":target.equals("CHOICE")?"Ghép theo lựa chọn":
            target.equals("COLLECTION")?"Nối nhiều MV":target.equals("FILES")?"Thư viện":"Cài đặt",22,true);
        header.addView(title,new LinearLayout.LayoutParams(0,-2,1));
        root.addView(header,new LinearLayout.LayoutParams(-1,-2));

        ScrollView sv=new ScrollView(this);
        sv.setFillViewport(true);
        base=vertical();
        base.setPadding(dp(12),dp(4),dp(12),dp(12));
        sv.addView(base);
        page=vertical();
        base.addView(page);
        switch(target){
            case "PAIRS":showPairs();break;
            case "MUSIC":showMusic();break;
            case "TIMELINE":showTimeline();break;
            case "SHORT":showShorts();break;
            case "CHOICE":showChoice();break;
            case "COLLECTION":showCollection();break;
            case "FILES":showFiles();break;
            case "SETTINGS":showSettings();break;
            default:showHome();
        }
        root.addView(sv,new LinearLayout.LayoutParams(-1,0,1));
        // Progress/status remain visible while the user scrolls.
        LinearLayout footer=vertical();
        footer.setPadding(dp(12),dp(2),dp(12),dp(8));
        status=text("Sẵn sàng · MP3 "+songs.size()+" · MP4 "+videos.size()
            +" · Collection "+collection.size(),12,false);
        status.setTextColor(0xff4c6286);
        footer.addView(status);
        if(working){
            exportProgress=new ProgressBar(this,null,android.R.attr.progressBarStyleHorizontal);
            exportProgress.setMax(100);exportProgress.setProgress(progressPercent);
            footer.addView(exportProgress,new LinearLayout.LayoutParams(-1,dp(18)));
            exportProgressText=text(progressState,14,true);
            footer.addView(exportProgressText);
            Button cancel=btn("HỦY XUẤT",()->{ff.cancel();say("Đã gửi lệnh hủy, đang dọn file tạm");},false);
            footer.addView(cancel);
        }
        root.addView(footer,new LinearLayout.LayoutParams(-1,-2));
        setContentView(root);
        if(Build.VERSION.SDK_INT>=35)root.requestApplyInsets();
        android.util.Log.d("LKS_LAYOUT","render "+target+" took "+
            (android.os.SystemClock.uptimeMillis()-renderStarted)+" ms");
    }
    private void say(String msg){runOnUiThread(()->{if(status!=null)status.setText(msg);});}
    private void showHome(){
        small("Dựng MV nhanh · giữ nguyên tiêu chuẩn 10 Mbps / AAC 256k / 30fps.");
        label("Chọn chức năng");
        action("①  GHÉP MP3 – MP4 THEO TỪNG CẶP",()->render("PAIRS"));
        action("②  Dựng một MV",()->render("MUSIC"));
        action("③  Một MP3 – Nhiều MV riêng",()->render("CHOICE"));
        action("④  Nối nhiều MV (Collection)",()->render("COLLECTION"));
        action("⑤  Tạo Shorts",()->render("SHORT"));
        action("⑥  Chỉnh sửa clip",()->render("TIMELINE"));
        action("▤  Thư viện video đã xuất",()->render("FILES"));
        action("⚙  Cài đặt và kiểm tra FFmpeg",()->render("SETTINGS"));
        small("Android V2.5.3 Alpha · Chọn từng cặp cần xuất. Lõi FFmpeg 9.0.2 cho Android.");
    }
    private void openPicker(int code,String mime,boolean multi){
        Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT);
        i.addCategory(Intent.CATEGORY_OPENABLE);i.setType(mime);
        i.putExtra(Intent.EXTRA_ALLOW_MULTIPLE,multi);
        i.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION|Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION);
        startActivityForResult(i,code);
    }
    @Override protected void onActivityResult(int req,int res,Intent data){
        super.onActivityResult(req,res,data);
        if(res!=RESULT_OK||data==null)return;
        ArrayList<Uri> list=new ArrayList<>();
        if(data.getClipData()!=null){
            for(int i=0;i<data.getClipData().getItemCount();i++)
                list.add(data.getClipData().getItemAt(i).getUri());
        }else if(data.getData()!=null)list.add(data.getData());
        if(list.isEmpty())return;
        String keepScreen=screen;
        say("Đang nhập "+list.size()+" file...");
        worker.execute(()->{
            int ok=0;String err="";
            for(Uri uri:list){
                try{
                    try{getContentResolver().takePersistableUriPermission(uri,
                        Intent.FLAG_GRANT_READ_URI_PERMISSION);}catch(Exception ignored){}
                    String ext=req==PICK_SONG?".mp3":req==PICK_LOGO?".png":".mp4";
                    File f=storage.ingest(uri,ext);
                    if(req==PICK_LOGO){logoPath=f.getAbsolutePath();}
                    else if(req==PICK_SONG){
                        JSONObject o=ff.probe(f.getAbsolutePath());
                        Song s=new Song(f.getAbsolutePath(),o.getJSONObject("format").getDouble("duration"));
                        s.displayName=storage.name(uri);songs.add(s);
                        selectedPairSongs.add(s.path);
                    }else {
                        FfmpegExecutor.Probe p=ff.inspect(f.getAbsolutePath());
                        if(req==PICK_COLLECTION){
                            if(!p.hasAudio)throw new IOException("MV thiếu âm thanh: "+f.getName());
                            Entry e=new Entry(f.getAbsolutePath(),p.duration,p.width,p.height);
                            e.name=storage.name(uri);e.song=e.name.replaceFirst("(?i)\\.mp4$","");
                            collection.add(e);
                        }else{
                            Clip c=new Clip(f.getAbsolutePath(),p.duration,p.width,p.height);
                            c.displayName=storage.name(uri);videos.add(c);selectedPaths.add(c.path);
                        }
                    }
                    ok++;
                }catch(Exception e){err+=storage.name(uri)+": "+e.getMessage()+"\n";}
            }
            ensureDefaultPairs();
            persist();final String issue=err,rest=keepScreen;final int imported=ok;
            runOnUiThread(()->{render(rest);toast("Đã nhập "+imported+" tệp."+(
                issue.isEmpty()?"":"\nCó lỗi:\n"+issue.substring(0,Math.min(300,issue.length()))));});
        });
    }
    /**
     * V2.5.2: A single source manager accessible immediately beside MP3/MP4
     * import buttons in every editing mode, especially the main PAIRS screen.
     * Input files are PRIVATE COPIES ingested with SAF. Gallery originals and
     * published MV outputs must never be touched by these deletion actions.
     */
    private void deleteOwnedSourceCopy(String path){
        try{
            File source=new File(path).getCanonicalFile();
            File allowed=storage.inputDir().getCanonicalFile();
            if(!allowed.equals(source.getParentFile())){
                android.util.Log.w("LKS","Từ chối xóa file ngoài thư mục nguồn: "+path);
                return;
            }
            if(source.exists()&&!source.delete())
                toast("Không xóa được bản sao tạm: "+source.getName());
        }catch(Exception ex){
            android.util.Log.e("LKS","Lỗi dọn file nguồn",ex);
            toast("Không xóa được bản sao tạm. Hãy xem nhật ký.");
        }
    }
    private void removeSongFromSources(Song song){
        if(!SourceManagementPolicy.removeSong(song,songs,songPairs,selectedPairSongs))return;
        deleteOwnedSourceCopy(song.path);
        songIndex=Math.max(0,Math.min(songIndex,songs.size()-1));
    }
    private void removeClipFromSources(Clip clip){
        if(!SourceManagementPolicy.removeClip(clip,videos,songPairs,selectedPaths))return;
        deleteOwnedSourceCopy(clip.path);
    }
    private void confirmSourceRemoval(String title,String detail,Runnable removal,Dialog manageDialog){
        if(working){toast("Không được xóa nguồn khi đang xuất MV.");return;}
        new AlertDialog.Builder(this)
            .setTitle(title)
            .setMessage(detail+"\\n\\nChỉ xóa bản sao đã nạp trong ứng dụng; MP3/MP4 gốc và MV đã xuất vẫn giữ nguyên.")
            .setNegativeButton("HỦY",null)
            .setPositiveButton("XÓA",(d,w)->{
                if(working){toast("Đang xuất MV, không thể xóa.");return;}
                if(manageDialog!=null)manageDialog.dismiss();
                removal.run();
                persist();
                render(screen);
                if(manageDialog!=null)showManageSourcesDialog();
            }).show();
    }
    private Button sourceManagerButton(){
        return btn("🗑 QUẢN LÝ / XÓA MP3, MP4 ("+songs.size()+" nhạc · "+
            videos.size()+" clip)",this::showManageSourcesDialog,false);
    }
    /** Dialog is scrollable; no navigating away from PAIRS is necessary. */
    private void showManageSourcesDialog(){
        if(working){toast("Đang xuất MV, chưa thể thay đổi danh sách nguồn.");return;}
        LinearLayout body=vertical();
        body.setPadding(dp(12),dp(6),dp(12),dp(12));
        final AlertDialog[] manager={null};
        TextView info=text("Xóa từng file hoặc xóa toàn bộ danh sách đã nạp.\\n"+
            "Không xóa MP3/MP4 gốc hay video đã xuất.",14,false);
        body.addView(info);
        body.addView(text("NHẠC MP3 ("+songs.size()+")",17,true));
        if(songs.isEmpty())body.addView(text("Chưa nạp MP3",13,false));
        for(Song song:new ArrayList<>(songs)){
            LinearLayout r=row();
            TextView name=text(song.displayName,14,false);
            name.setMaxLines(2);
            name.setEllipsize(android.text.TextUtils.TruncateAt.END);
            r.addView(name,new LinearLayout.LayoutParams(0,-2,1));
            r.addView(btn("XÓA",()->confirmSourceRemoval(
                "Xóa bài nhạc MP3?",song.displayName,
                ()->removeSongFromSources(song),manager[0]),false),
                new LinearLayout.LayoutParams(dp(76),dp(48)));
            body.addView(r);
        }
        if(!songs.isEmpty())body.addView(btn("XÓA TẤT CẢ "+songs.size()+" MP3",()->
            confirmSourceRemoval("Xóa toàn bộ MP3 đã nạp?",
                "Danh sách "+songs.size()+" bài nhạc sẽ được làm trống.",
                ()->{for(Song s:new ArrayList<>(songs))removeSongFromSources(s);},manager[0]),false));
        body.addView(text("VIDEO MP4 ("+videos.size()+")",17,true));
        if(videos.isEmpty())body.addView(text("Chưa nạp MP4",13,false));
        for(Clip clip:new ArrayList<>(videos)){
            LinearLayout r=row();
            TextView name=text(clip.displayName,14,false);
            name.setMaxLines(2);
            name.setEllipsize(android.text.TextUtils.TruncateAt.END);
            r.addView(name,new LinearLayout.LayoutParams(0,-2,1));
            r.addView(btn("XÓA",()->confirmSourceRemoval(
                "Xóa clip MP4?",clip.displayName,
                ()->removeClipFromSources(clip),manager[0]),false),
                new LinearLayout.LayoutParams(dp(76),dp(48)));
            body.addView(r);
        }
        if(!videos.isEmpty())body.addView(btn("XÓA TẤT CẢ "+videos.size()+" MP4",()->
            confirmSourceRemoval("Xóa toàn bộ MP4 đã nạp?",
                "Danh sách "+videos.size()+" clip sẽ được làm trống.",
                ()->{for(Clip c:new ArrayList<>(videos))removeClipFromSources(c);},manager[0]),false));
        if(!songs.isEmpty()||!videos.isEmpty()){
            body.addView(btn("XÓA CẢ MP3 VÀ MP4 ĐÃ NẠP",()->confirmSourceRemoval(
                "Xóa toàn bộ MP3 và MP4?",
                "Xóa "+songs.size()+" nhạc và "+videos.size()+" clip khỏi ứng dụng.",
                ()->{
                    for(Song s:new ArrayList<>(songs))removeSongFromSources(s);
                    for(Clip c:new ArrayList<>(videos))removeClipFromSources(c);
                },manager[0]),false));
        }
        ScrollView list=new ScrollView(this);
        list.setFillViewport(false);
        list.addView(body);
        manager[0]=new AlertDialog.Builder(this)
            .setTitle("QUẢN LÝ / XÓA NGUỒN MP3 – MP4")
            .setView(list)
            .setNegativeButton("ĐÓNG",null)
            .create();
        manager[0].show();
    }

    private void inputSources(boolean showMusic,boolean showVideos){
        LinearLayout panel=vertical();
        panel.addView(text("Nguồn đầu vào",18,true));
        if(showMusic)panel.addView(btn("＋ Thêm MP3",()->openPicker(PICK_SONG,"audio/*",true),false));
        if(showVideos)panel.addView(btn("＋ Thêm MP4",()->openPicker(PICK_VIDEO,"video/*",true),false));
        panel.addView(btn("Logo PNG: "+(logoPath.isEmpty()?"Chưa chọn":new File(logoPath).getName()),
            ()->openPicker(PICK_LOGO,"image/png",false),false));
        panel.addView(sourceManagerButton());
        section(panel);
        if(showMusic&&!songs.isEmpty()){
            label("Chọn bài nhạc");
            Spinner spinner=new Spinner(this);
            String[] names=new String[songs.size()];
            for(int i=0;i<songs.size();i++)names[i]=songs.get(i).displayName;
            spinner.setAdapter(new ArrayAdapter<String>(this,android.R.layout.simple_spinner_dropdown_item,names));
            spinner.setSelection(Math.min(songIndex,songs.size()-1));
            spinner.setOnItemSelectedListener(new android.widget.AdapterView.OnItemSelectedListener(){
                public void onNothingSelected(android.widget.AdapterView<?>p){}
                public void onItemSelected(android.widget.AdapterView<?>p,View v,int pos,long id){
                    songIndex=pos;persist();
                }
            });
            page.addView(spinner);
            page.addView(btn("XÓA MP3 ĐANG CHỌN",()->{
                if(songs.isEmpty())return;
                Song chosen=songs.get(Math.min(songIndex,songs.size()-1));
                confirmSourceRemoval("Xóa MP3 đã chọn?",chosen.displayName,
                    ()->removeSongFromSources(chosen),null);
            },false));
        }
        if(showVideos&&!videos.isEmpty()){
            label("Danh sách clip");
            for(int i=0;i<videos.size();i++){
                Clip c=videos.get(i);
                LinearLayout rr=row();CheckBox cb=new CheckBox(this);
                cb.setChecked(selectedPaths.contains(c.path));
                cb.setOnCheckedChangeListener((button,yes)->{
                    if(yes)selectedPaths.add(c.path);else selectedPaths.remove(c.path);persist();
                });
                rr.addView(cb);
                TextView name=text(c.displayName+"  ("+String.format(Locale.US,"%.1fs",c.duration)+")",13,false);
                rr.addView(name,new LinearLayout.LayoutParams(0,-2,1));
                rr.addView(btn("Sửa",()->clipDialog(c),false));
                rr.addView(btn("×",()->confirmSourceRemoval(
                    "Xóa MP4 đã chọn?",c.displayName,
                    ()->removeClipFromSources(c),null),false));
                page.addView(rr);
            }
        }
    }
    private void showRatio(){
        label("Tỷ lệ xuất");
        LinearLayout rr=row();
        addHalf(rr,btn(ratioMode==0?"● 16:9":"16:9",()->{ratioMode=0;persist();render(screen);},ratioMode==0));
        addHalf(rr,btn(ratioMode==1?"● 9:16":"9:16",()->{ratioMode=1;persist();render(screen);},ratioMode==1));
        addHalf(rr,btn(ratioMode==2?"● Cả hai":"Cả hai",()->{ratioMode=2;persist();render(screen);},ratioMode==2));
        page.addView(rr);
    }
    private ArrayList<Clip> selectedVideos(){
        ArrayList<Clip>a=new ArrayList<>();
        for(Clip c:videos)if(selectedPaths.contains(c.path))a.add(c);
        return a;
    }

    /** Pairing is explicit and persisted. Never silently reuse the last MP4. */
    private void ensureDefaultPairs(){
        PairingPolicy.fillDefaults(songs,videos,songPairs);
    }
    private Clip clipForSong(Song song){
        String path=songPairs.get(song.path);
        if(path==null)return null;
        for(Clip c:videos)if(path.equals(c.path))return c;
        return null;
    }
    private void moveSong(int from,int delta){
        int to=from+delta;
        if(to<0||to>=songs.size())return;
        Collections.swap(songs,from,to);
        persist();render("PAIRS");
    }
    private int pairCount(){
        int count=0;
        for(Song song:songs)if(selectedPairSongs.contains(song.path))count++;
        return count;
    }
    private String pairCountLabel(){
        int chosen=pairCount();
        int files=chosen*(ratioMode==2?2:1);
        return "Đã chọn "+chosen+"/"+songs.size()+" cặp · Dự kiến "+files+
            " MV ("+(ratioMode==0?"16:9":ratioMode==1?"9:16":"cả hai tỷ lệ")+")";
    }
    private String checkPairs(){
        String issue=PairingPolicy.validateSelected(
            songs,videos,songPairs,selectedPairSongs);
        if(issue!=null)return issue;
        if(logoPath.isEmpty()||!new File(logoPath).isFile())
            return "Chưa có logo Lakeside PNG gốc.";
        return null;
    }
    private void showPairs(){
        small("Chức năng chính: mỗi MP3 ghép với đúng một MP4. Có thể đổi từng cặp trước khi xuất.");
        LinearLayout sources=vertical();
        sources.addView(btn("＋ NẠP / THÊM MP3",()->openPicker(PICK_SONG,"audio/*",true),false));
        sources.addView(btn("＋ NẠP / THÊM MP4",()->openPicker(PICK_VIDEO,"video/*",true),false));
        sources.addView(btn("Logo gốc: "+(logoPath.isEmpty()?"CHƯA CHỌN":
            new File(logoPath).getName()),()->openPicker(PICK_LOGO,"image/png",false),false));
        sources.addView(sourceManagerButton());
        section(sources);
        ensureDefaultPairs();
        TextView selectionSummary=text(pairCountLabel(),16,true);
        page.addView(selectionSummary);
        TextView readinessInfo=text("",13,false);
        Runnable updateReadiness=()->{
            String error=checkPairs();
            readinessInfo.setText(error==null?"Có thể xuất các cặp đã tích.":
                "Chưa thể xuất: "+error);
        };
        page.addView(readinessInfo);
        updateReadiness.run();
        LinearLayout selectActions=row();
        addHalf(selectActions,btn("☑ CHỌN TẤT CẢ",()->{
            for(Song song:songs)selectedPairSongs.add(song.path);
            persist();render("PAIRS");
        },false));
        addHalf(selectActions,btn("☐ BỎ CHỌN TẤT CẢ",()->{
            selectedPairSongs.clear();persist();render("PAIRS");
        },false));
        page.addView(selectActions);
        if(!videos.isEmpty()) {
            label("Tích cặp muốn xuất — cặp bỏ tích sẽ không được xuất");
            for(int i=0;i<songs.size();i++){
                final int rowIndex=i;
                Song song=songs.get(i);
                LinearLayout panel=vertical();
                CheckBox include=new CheckBox(this);
                include.setText(String.format(Locale.US,"XUẤT CẶP %02d",i+1));
                include.setTextSize(16);
                include.setTypeface(null,1);
                include.setChecked(selectedPairSongs.contains(song.path));
                include.setOnCheckedChangeListener((button,checked)->{
                    if(checked)selectedPairSongs.add(song.path);
                    else selectedPairSongs.remove(song.path);
                    selectionSummary.setText(pairCountLabel());
                    updateReadiness.run();
                    persist();
                });
                panel.addView(include);
                panel.addView(text("MP3: "+song.displayName,15,false));
                panel.addView(text("Chọn clip MP4 tương ứng:",14,false));
                Spinner select=new Spinner(this);
                String[] options=new String[videos.size()+1];
                options[0]="— CHƯA GHÉP CLIP —";
                int pos=0;
                for(int v=0;v<videos.size();v++){
                    options[v+1]=videos.get(v).displayName;
                    if(videos.get(v).path.equals(songPairs.get(song.path)))pos=v+1;
                }
                select.setAdapter(new ArrayAdapter<>(this,android.R.layout.simple_spinner_dropdown_item,options));
                select.setSelection(pos);
                panel.addView(select);
                Clip clip=clipForSong(song);
                TextView clipInfo=text("",13,false);
                Runnable updateClipInfo=()->{
                    Clip attached=clipForSong(song);
                    clipInfo.setText(attached==null?"CHƯA GHÉP MP4":
                        String.format(Locale.US,
                            "Tốc độ: %.2f× · Scale: %d%% · X: %.0f%% · Y: %.0f%%",
                            attached.speed,attached.zoomPercent,
                            attached.cropX*100,attached.cropY*100));
                };
                panel.addView(clipInfo);
                updateClipInfo.run();
                select.setOnItemSelectedListener(new android.widget.AdapterView.OnItemSelectedListener(){
                    public void onNothingSelected(android.widget.AdapterView<?>p){}
                    public void onItemSelected(android.widget.AdapterView<?>p,View v,int selected,long id){
                        songPairs.put(song.path,selected==0?"":videos.get(selected-1).path);
                        updateClipInfo.run();updateReadiness.run();persist();
                    }
                });
                // Full-width label avoids clipping "Sửa hình / logo" on narrow phones.
                Button editClip=btn("✎ SỬA HÌNH / LOGO",()->{
                    Clip c=clipForSong(song);
                    if(c==null){toast("Chọn clip MP4 trước.");return;}
                    clipDialog(c);
                },false);
                editClip.setMinHeight(dp(52));
                panel.addView(editClip,new LinearLayout.LayoutParams(-1,-2));
                LinearLayout actions=row();
                addHalf(actions,btn("▲ Chuyển lên",()->moveSong(rowIndex,-1),false));
                addHalf(actions,btn("▼ Chuyển xuống",()->moveSong(rowIndex,1),false));
                panel.addView(actions);
                section(panel);
            }
        }
        showRatio();
        action("KIỂM TRA CẶP ĐÃ CHỌN & XUẤT MV",()->confirmPairs());
        small("Chỉ xuất cặp có dấu tích. Chọn 16:9 hoặc 9:16 để mỗi cặp tạo 1 MV.");
    }
    private void confirmPairs(){
        String issue=checkPairs();
        if(issue!=null){new AlertDialog.Builder(this).setTitle("Cần sửa danh sách cặp")
            .setMessage(issue).setPositiveButton("Đã hiểu",null).show();return;}
        StringBuilder sb=new StringBuilder();
        int shown=0;
        for(int i=0;i<songs.size();i++){
            Song song=songs.get(i);
            if(!selectedPairSongs.contains(song.path))continue;
            Clip clip=clipForSong(song);
            shown++;
            sb.append(String.format(Locale.US,"%02d",i+1)).append(". ")
                .append(song.displayName).append("\n      ↳ ")
                .append(clip.displayName).append("\n\n");
        }
        sb.append("Đã chọn: ").append(shown).append("/").append(songs.size()).append(" cặp");
        sb.append("\nTỷ lệ: ").append(ratioMode==0?"16:9":ratioMode==1?"9:16":"Cả hai");
        sb.append("\nTổng số file xuất: ").append(shown*(ratioMode==2?2:1));
        new AlertDialog.Builder(this).setTitle("XÁC NHẬN CHỈ CÁC CẶP ĐÃ TÍCH")
            .setMessage(sb.toString())
            .setNegativeButton("Sửa lại",null)
            .setPositiveButton("XUẤT "+shown+" CẶP",(d,w)->startExport("BATCH")).show();
    }
    private void showMusic(){
        small("1 MP3 + 1 hoặc nhiều MP4; phát chậm clip và lặp hình đến hết bài.");
        inputSources(true,true);showRatio();
        action("Xem video nguồn (chưa áp dụng crop/logo)",()->previewSelected());
        action("XUẤT MV",()->startExport("MUSIC"));
        small("Để ghép nhiều cặp riêng biệt, chọn chức năng đầu tiên tại Trang chủ.");
        small("MP3 gốc không đổi tốc độ. Tiếng trong clip nguồn bị loại bỏ hoàn toàn.");
    }
    private void showTimeline(){
        small("Chọn Clip để sửa Start/End, tốc độ, zoom và vị trí crop DỌC cố định.");
        inputSources(false,true);
        LinearLayout r=row();
        addHalf(r,btn("▲ Chuyển lên",()->shiftClip(-1),false));
        addHalf(r,btn("▼ Chuyển xuống",()->shiftClip(1),false));
        page.addView(r);
        action("Xem video nguồn",()->previewSelected());
        action("Tiếp tục dựng MV",()->render("MUSIC"));
    }
    private void shiftClip(int d){
        ArrayList<Clip>a=selectedVideos();
        if(a.isEmpty())return;
        int from=videos.indexOf(a.get(0)),to=Math.max(0,Math.min(videos.size()-1,from+d));
        if(from==to)return;
        Clip x=videos.remove(from);videos.add(to,x);persist();render(screen);
    }
    private void showShorts(){
        small("Chọn MP3, chọn clip hình rồi tìm đoạn nổi bật bằng phân tích năng lượng.");
        inputSources(true,true);showRatio();
        label("Thời lượng Shorts");
        LinearLayout rr=row();
        for(int secs:new int[]{15,20,30}){
            addHalf(rr,btn(shortSeconds==secs?"● "+secs+"s":secs+"s",()->{
                shortSeconds=secs;persist();render("SHORT");
            },shortSeconds==secs));
        }
        page.addView(rr);
        small("Đoạn đề xuất bắt đầu: "+formatTime(shortStart)+
            " · Thuật toán là phân tích âm thanh, không phải AI hiểu lời.");
        action("TÌM ĐOẠN HAY",()->analyzeHook());
        action("NGHE / XEM NGUỒN",()->previewSelected());
        action("XUẤT SHORTS",()->startExport("SHORT"));
    }
    private String formatTime(int x){return String.format(Locale.US,"%02d:%02d",x/60,x%60);}
    private void analyzeHook(){
        if(songs.isEmpty()){toast("Chưa nạp MP3.");return;}
        say("Đang phân tích MP3...");
        worker.execute(()->{
            try{
                File pcm=new File(storage.privateDir(),"hook_"+System.currentTimeMillis()+".raw");
                ff.run(new String[]{"-y","-hide_banner","-loglevel","error",
                    "-i",songs.get(songIndex).path,"-map","0:a:0","-vn",
                    "-ac","1","-ar","1000","-c:a","pcm_s16le","-f","s16le",pcm.getAbsolutePath()});
                byte[] bytes=new byte[(int)pcm.length()];
                try(FileInputStream f=new FileInputStream(pcm)){int n=0,k;
                    while(n<bytes.length&&(k=f.read(bytes,n,bytes.length-n))>0)n+=k;}
                pcm.delete();shortStart=HookPicker.bestSecond(bytes,shortSeconds);
                persist();runOnUiThread(()->render("SHORT"));
            }catch(Exception e){toast("Phân tích nhạc lỗi: "+e.getMessage());}
        });
    }
    private void showChoice(){
        small("Đúng V5.2: 1 bài nhạc × N clip, mỗi clip xuất một MV độc lập.");
        inputSources(true,true);showRatio();
        label("Chế độ xuất");
        // V2.5.4: Three equal columns at 48dp clipped "MV + Shorts" on Xiaomi.
        // The combined mode gets a full-width button; shorter modes share row 2.
        String[] modes={"MV + Shorts","Chỉ MV","Chỉ Shorts"};
        Button combined=btn((choiceWhat==0?"● ":"")+modes[0],()->{
            choiceWhat=0;persist();render("CHOICE");
        },choiceWhat==0);
        combined.setMinHeight(dp(52));
        page.addView(combined,new LinearLayout.LayoutParams(-1,-2));
        LinearLayout rr=row();
        for(int i=1;i<3;i++){final int v=i;
            addHalf(rr,btn((i==choiceWhat?"● ":"")+modes[i],
                ()->{choiceWhat=v;persist();render("CHOICE");},choiceWhat==i));
        }
        page.addView(rr);
        int n=selectedVideos().size();
        small("Đã chọn "+n+" clip, không nối các clip ở chế độ này.");
        action("XUẤT THEO LỰA CHỌN",()->startExport("CHOICE"));
    }
    private void showCollection(){
        small("Ghép MV đã hoàn thành; giữ âm thanh gốc; 1 giây xfade + acrossfade.");
        action("＋ Thêm MV",()->openPicker(PICK_COLLECTION,"video/*",true));
        if(!collection.isEmpty())page.addView(btn("XÓA TOÀN BỘ DANH SÁCH",()->new AlertDialog.Builder(this)
            .setTitle("Xóa danh sách Collection?")
            .setMessage("Chỉ xóa bản sao tạm trong ứng dụng, không xóa MV gốc trong thư viện máy.")
            .setNegativeButton("Hủy",null)
            .setPositiveButton("Xóa",(d,w)->{
                for(Entry ent:collection)new File(ent.path).delete();
                collection.clear();selectedCollection=0;persist();render("COLLECTION");
            }).show(),false));
        if(collection.isEmpty()){small("Chưa có MV. Chọn ít nhất hai video MP4.");return;}
        label("Danh sách MV (đúng thứ tự nối)");
        for(int i=0;i<collection.size();i++){
            final int at=i;
            Entry e=collection.get(i);
            // Long Collection filenames used to be squeezed beside three icons
            // into a fixed 50dp row. Put the whole filename on its own line.
            Button b=btn((i+1)+". "+e.name,()->{selectedCollection=at;render("COLLECTION");},i==selectedCollection);
            b.setMinHeight(dp(52));
            b.setPadding(dp(10),dp(8),dp(10),dp(8));
            page.addView(b,new LinearLayout.LayoutParams(-1,-2));
            LinearLayout rr=row();
            addHalf(rr,btn("▲ Lên",()->moveCollection(at,at-1),false));
            addHalf(rr,btn("▼ Xuống",()->moveCollection(at,at+1),false));
            rr.addView(btn("× XÓA",()->{
                Entry removed=collection.remove(at);new File(removed.path).delete();
                selectedCollection=0;persist();render("COLLECTION");
            },false),new LinearLayout.LayoutParams(dp(90),-2));
            // Drag and drop also available, up/down are always accessible.
            b.setOnLongClickListener(v->{
                android.content.ClipData data=android.content.ClipData.newPlainText("index",Integer.toString(at));
                v.startDragAndDrop(data,new View.DragShadowBuilder(v),at,0);return true;
            });
            rr.setOnDragListener((v,event)->{
                if(event.getAction()==DragEvent.ACTION_DRAG_STARTED)return true;
                if(event.getAction()==DragEvent.ACTION_DROP){
                    Object local=event.getLocalState();
                    if(local instanceof Integer)moveCollection((Integer)local,at);
                    return true;
                }
                return true;
            });
            page.addView(rr);
        }
        Entry e=collection.get(Math.min(selectedCollection,collection.size()-1));
        label("Thông tin đầu bài đang chọn");
        LinearLayout fields=vertical();
        fields.addView(text("Ca sỹ",14,false));
        EditText singer=edit(e.singer,false);fields.addView(singer);
        fields.addView(btn("ÁP DỤNG CA SỸ CHO TẤT CẢ",()->{
            e.singer=singer.getText().toString();
            for(Entry each:collection)each.singer=e.singer;
            persist();toast("Đã áp dụng tên ca sỹ");},false));
        fields.addView(text("Bài hát",14,false));
        EditText song=edit(e.song,false);fields.addView(song);
        fields.addView(text("Thơ",14,false));
        EditText poem=edit(e.poem,false);fields.addView(poem);
        fields.addView(btn("ÁP DỤNG THƠ CHO TẤT CẢ",()->{
            e.poem=poem.getText().toString();
            for(Entry each:collection)each.poem=e.poem;
            persist();toast("Đã áp dụng tác giả thơ");},false));
        fields.addView(text("Hiện thông tin (giây, mặc định 10)",14,false));
        EditText show=edit(String.format(Locale.US,"%.1f",e.showSeconds),true);fields.addView(show);
        Button save=btn("LƯU THÔNG TIN BÀI NÀY",()->{
            try{
                e.singer=singer.getText().toString();e.song=song.getText().toString();
                e.poem=poem.getText().toString();e.showSeconds=Double.parseDouble(show.getText().toString().replace(',','.'));
                if(e.showSeconds<0||e.showSeconds>e.duration)throw new Exception("Giây phải từ 0 đến thời lượng MV");
                persist();toast("Đã lưu thông tin bài.");
            }catch(Exception ex){toast(ex.getMessage());}
        },true);
        fields.addView(save);section(fields);
        small("Chữ vàng, canh trái góc dưới. Mỗi bài tự hiện 10s hoặc số giây đã đặt.");
        action("XUẤT MV COLLECTION",()->{
            try{
                double seconds=Double.parseDouble(show.getText().toString().replace(',','.'));
                if(seconds<0||seconds>e.duration)
                    throw new IllegalArgumentException("Thời gian chữ phải từ 0 đến thời lượng MV.");
                e.singer=singer.getText().toString();e.song=song.getText().toString();
                e.poem=poem.getText().toString();e.showSeconds=seconds;
                persist();startExport("COLLECTION");
            }catch(Exception ex){toast(ex.getMessage());}
        });
    }
    private void moveCollection(int from,int to){
        if(from<0||to<0||from>=collection.size()||to>=collection.size()||from==to)return;
        Entry e=collection.remove(from);collection.add(to,e);selectedCollection=to;persist();render("COLLECTION");
    }
    private void previewSelected(){
        ArrayList<Clip> a=selectedVideos();
        if(a.isEmpty()){toast("Chọn ít nhất một clip");return;}
        VideoView vv=new VideoView(this);
        Dialog d=new Dialog(this);
        LinearLayout l=vertical();l.addView(text("Xem nguồn (chưa áp dụng crop/logo)",16,true));
        l.addView(vv,new LinearLayout.LayoutParams(-1,dp(240)));
        l.addView(btn("Đóng",d::dismiss,false));
        d.setContentView(l);d.show();
        vv.setVideoPath(a.get(0).path);
        vv.setMediaController(new MediaController(this));vv.start();
    }

    /**
     * Render original video with the SAME fixed X/Y/Scale geometry as FFmpeg.
     * Geometry is computed at output resolution then mapped into the preview.
     * Moving the crop does not change between video loops.
     */
    private void drawClipPreview(ImageView view,Bitmap frame,Clip clip,int aspect,
                                 double cropX,double cropY,int scalePercent,
                                 double logoPct,int logoX,int logoY,
                                 boolean showLogoSelection){
        if(frame==null)return;
        int pw=aspect==Aspect.H?640:360,ph=aspect==Aspect.H?360:640;
        int dw=Aspect.width(aspect),dh=Aspect.height(aspect);
        CropGeometry.Placement g=CropGeometry.calculate(
            clip.width,clip.height,dw,dh,scalePercent,cropX,cropY);
        Bitmap result=null;
        // Reuse preview pixels during finger drag to avoid repeated ~1MB allocations.
        if(view.getDrawable() instanceof BitmapDrawable){
            Bitmap prior=((BitmapDrawable)view.getDrawable()).getBitmap();
            if(prior!=null&&!prior.isRecycled()&&prior.isMutable()&&
               prior.getWidth()==pw&&prior.getHeight()==ph)result=prior;
        }
        boolean newBuffer=(result==null);
        if(newBuffer)result=Bitmap.createBitmap(pw,ph,Bitmap.Config.ARGB_8888);
        Canvas canvas=new Canvas(result);canvas.drawColor(Color.BLACK);
        Paint paint=new Paint(Paint.ANTI_ALIAS_FLAG|Paint.FILTER_BITMAP_FLAG);
        if(scalePercent<100){
            // Reduced-resolution background approximates the actual FFmpeg blur.
            double cover=Math.max((double)pw/clip.width,(double)ph/clip.height);
            float bw=(float)(clip.width*cover),bh=(float)(clip.height*cover);
            Bitmap tiny=Bitmap.createScaledBitmap(frame,
                Math.max(8,frame.getWidth()/24),Math.max(8,frame.getHeight()/24),true);
            canvas.drawBitmap(tiny,null,new RectF((pw-bw)/2,(ph-bh)/2,
                (pw+bw)/2,(ph+bh)/2),paint);
            tiny.recycle();
            canvas.drawColor(0x33000000);
        }
        float sx=(float)pw/dw,sy=(float)ph/dh;
        float left=g.x*sx,top=g.y*sy;
        canvas.drawBitmap(frame,null,new RectF(left,top,
            left+g.width*sx,top+g.height*sy),paint);
        if(!logoPath.isEmpty()){
            if(logoPreviewCache==null||!logoPath.equals(logoPreviewCachePath)){
                if(logoPreviewCache!=null&&!logoPreviewCache.isRecycled())logoPreviewCache.recycle();
                logoPreviewCache=BitmapFactory.decodeFile(logoPath);
                logoPreviewCachePath=logoPath;
            }
            Bitmap logo=logoPreviewCache;
            if(logo!=null){
                float side=(float)(pw*logoPct/100.0);
                float x=logoX*sx,y=logoY*sy;
                canvas.drawBitmap(logo,null,new RectF(x,y,x+side,y+side),paint);
                if(showLogoSelection){
                    // The selection border is preview-only: never alter the approved PNG.
                    Paint selection=new Paint(Paint.ANTI_ALIAS_FLAG);
                    selection.setColor(0xffffdf32);
                    selection.setStyle(Paint.Style.STROKE);
                    selection.setStrokeWidth(3f);
                    canvas.drawRect(new RectF(x+1,y+1,x+side-1,y+side-1),selection);
                }
            }
        }
        if(newBuffer)view.setImageBitmap(result);
        else view.invalidate();
    }
    private static double numeric(EditText e,double fallback){
        try{return Double.parseDouble(e.getText().toString().replace(',','.'));}
        catch(Exception ex){return fallback;}
    }
    /**
     * Reveal an active coordinate field inside the scrolling part of the editor.
     * Soft-input adjustResize alone is unreliable for fixed-height dialogs.
     */
    private void revealEditorInput(ScrollView scroll, EditText field){
        if(field==null||!field.isShown()||scroll.getHeight()<=0)return;
        Rect r=new Rect();
        field.getDrawingRect(r);
        scroll.offsetDescendantRectToMyCoords(field,r);
        int below=r.bottom+dp(20)-scroll.getHeight();
        if(below>0)scroll.smoothScrollBy(0,below);
        else if(r.top<dp(6))scroll.smoothScrollBy(0,r.top-dp(10));
    }

    private void clipDialog(Clip c){
        // V2.2: Two independent regions. The REAL preview remains visible while
        // only the controls below can scroll; native dialog buttons stay at bottom.
        LinearLayout root=vertical();
        root.setPadding(dp(14),dp(4),dp(14),dp(4));
        LinearLayout previewPanel=vertical();
        root.addView(previewPanel,new LinearLayout.LayoutParams(-1,-2));
        previewPanel.addView(text(c.displayName+" – Chỉnh ảnh & logo",17,true));
        TextView dragHelp=text("Chạm trực tiếp logo để chọn rồi kéo; hoặc bật CHỈNH LOGO để kéo từ bất kỳ điểm nào trong Preview.",12,false);
        previewPanel.addView(dragHelp);
        ImageView image=new ImageView(this);
        image.setScaleType(ImageView.ScaleType.FIT_CENTER);
        image.setBackground(bg(0xff131a2b,12));
        image.setContentDescription("Preview cố định: kéo hình theo X/Y hoặc giữ và kéo logo");
        int screenHeightDp=(int)(getResources().getDisplayMetrics().heightPixels/
            getResources().getDisplayMetrics().density);
        // Keep the useful large preview on tall phones; reserve a usable
        // scrolling editor viewport on compact phones.
        int previewHeightDp=screenHeightDp<700?140:
            Math.min(270,(int)(screenHeightDp*0.27f));
        previewPanel.addView(image,new LinearLayout.LayoutParams(-1,dp(previewHeightDp)));
        TextView frameLabel=text("Đang lấy khung hình thực...",13,false);
        previewPanel.addView(frameLabel);
        SeekBar frameSeek=new SeekBar(this);frameSeek.setMax(4);frameSeek.setProgress(0);
        previewPanel.addView(frameSeek);
        previewPanel.addView(text("Mốc: 0% · 25% · 50% · 75% · 100%  |  Tỷ lệ:",12,false));
        LinearLayout ratioRow=row();previewPanel.addView(ratioRow);

        // All editable controls are children of this ScrollView, NOT previewPanel.
        ScrollView scroll=new ScrollView(this);
        scroll.setFillViewport(false);
        scroll.setVerticalScrollBarEnabled(true);
        scroll.setScrollbarFadingEnabled(false);
        LinearLayout l=vertical();
        l.setPadding(dp(2),dp(8),dp(2),dp(16));
        scroll.addView(l,new ScrollView.LayoutParams(-1,-2));
        root.addView(scroll,new LinearLayout.LayoutParams(-1,0,1f));
        l.addView(text("↓ CUỘN PHẦN CÔNG CỤ ĐỂ CHỈNH · PREVIEW GIỮ NGUYÊN",12,true));
        final int[] asp={ratioMode==0?Aspect.H:Aspect.V};
        Button h=btn("16:9",()->{},false),v=btn("9:16",()->{},false);
        Button dragModeButton=btn("CHỈNH HÌNH",()->{},false);
        final int[] dragMode={0}; // 0: moving source, 1: moving logo
        final boolean[] logoSelected={false};
        addHalf(ratioRow,h);addHalf(ratioRow,v);addHalf(ratioRow,dragModeButton);
        EditText start=edit(String.format(Locale.US,"%.2f",c.start),true);
        EditText end=edit(String.format(Locale.US,"%.2f",c.end),true);
        EditText speed=edit(String.format(Locale.US,"%.2f",c.speed),true);
        l.addView(text("Bắt đầu (giây)",14,false));l.addView(start);
        l.addView(text("Kết thúc (giây)",14,false));l.addView(end);
        l.addView(text("Tốc độ hình – mặc định 0,5× (không thay đổi MP3)",14,true));l.addView(speed);
        l.addView(text("VỊ TRÍ HÌNH GỐC (cố định toàn MV)",14,true));
        l.addView(text("X: trái ↔ phải (0–100%)",13,false));
        SeekBar crop=new SeekBar(this);crop.setMax(1000);
        crop.setProgress((int)Math.round(c.cropX*1000));l.addView(crop);
        EditText cropXInput=edit(Integer.toString((int)Math.round(c.cropX*100)),true);
        l.addView(text("Tọa độ X (%) – có thể nhập số",12,false));l.addView(cropXInput);
        l.addView(text("Y: lên ↕ xuống (0–100%)",13,false));
        SeekBar cropY=new SeekBar(this);cropY.setMax(1000);
        cropY.setProgress((int)Math.round(c.cropY*1000));l.addView(cropY);
        EditText cropYInput=edit(Integer.toString((int)Math.round(c.cropY*100)),true);
        l.addView(text("Tọa độ Y (%) – có thể nhập số",12,false));l.addView(cropYInput);
        Button center=btn("CĂN GIỮA X/Y",()->{
            cropXInput.setText("50");cropYInput.setText("50");
            crop.setProgress(500);cropY.setProgress(500);
        },false);l.addView(center);
        l.addView(text("SCALE HÌNH VIDEO GỐC (%) – mặc định 100%",14,true));
        l.addView(text("100% = phủ kín như bản cũ; >100% phóng to để crop X/Y; "+
            "<100% thu nhỏ trên nền mờ. Với Scale 100%, chiều nào vừa khít sẽ không dịch được.",12,false));
        SeekBar zoom=new SeekBar(this);zoom.setMax(130);
        zoom.setProgress(c.zoomPercent-50);l.addView(zoom);
        EditText scaleInput=edit(Integer.toString(c.zoomPercent),true);
        l.addView(text("Nhập Scale (%): 50–180",12,false));l.addView(scaleInput);
        TextView zoomText=text("",13,true);
        l.addView(zoomText);
        l.addView(text("Logo Lakeside – kích thước (%) và tọa độ X, Y",14,true));
        EditText logoSize=edit("",true),logoX=edit("",true),logoY=edit("",true);
        LinearLayout logoRow=vertical();l.addView(logoRow);
        logoRow.addView(text("Kích thước logo (% chiều rộng khung)",12,false));
        logoRow.addView(logoSize);
        logoRow.addView(text("Vị trí logo X (pixel khung xuất)",12,false));
        logoRow.addView(logoX);
        logoRow.addView(text("Vị trí logo Y (pixel khung xuất)",12,false));
        logoRow.addView(logoY);
        l.addView(text("Khi nhập số, ô đang sửa sẽ tự cuộn lên trên bàn phím.",12,false));
        final double[] sizes={c.logoPctH,c.logoPctV};
        final int[] xs={c.logoXH,c.logoXV},ys={c.logoYH,c.logoYV};
        final Bitmap[] frames=new Bitmap[5];
        final Runnable[] refresh={null};
        Runnable saveFields=()->{
            int ix=asp[0]==Aspect.H?0:1;
            sizes[ix]=numeric(logoSize,sizes[ix]);
            xs[ix]=(int)numeric(logoX,xs[ix]);ys[ix]=(int)numeric(logoY,ys[ix]);
        };
        Runnable loadFields=()->{
            int ix=asp[0]==Aspect.H?0:1;
            logoSize.setText(String.format(Locale.US,"%.1f",sizes[ix]));
            logoX.setText(Integer.toString(xs[ix]));
            logoY.setText(Integer.toString(ys[ix]));
        };
        refresh[0]=()->{
            int pos=frameSeek.getProgress();
            frameLabel.setText("Khung hình "+(pos*25)+"% thời lượng clip · "+
                (asp[0]==Aspect.H?"16:9":"9:16"));
            double x=crop.getProgress()/1000.0,y=cropY.getProgress()/1000.0;
            int currentScale=zoom.getProgress()+50;
            CropGeometry.Placement placement=CropGeometry.calculate(
                c.width,c.height,Aspect.width(asp[0]),Aspect.height(asp[0]),
                currentScale,x,y);
            zoomText.setText("Scale "+currentScale+"% · X "+Math.round(x*100)+
                "% · Y "+Math.round(y*100)+"%"+
                (placement.freeX(Aspect.width(asp[0]))==0?" · X đang vừa khít":"")+
                (placement.freeY(Aspect.height(asp[0]))==0?" · Y đang vừa khít":""));
            Bitmap frame=frames[pos];
            if(frame!=null){
                drawClipPreview(image,frame,c,asp[0],x,y,
                    currentScale,numeric(logoSize,6.0),
                    (int)numeric(logoX,0),(int)numeric(logoY,0),
                    logoSelected[0]);
            }
        };
        loadFields.run();
        dragModeButton.setOnClickListener(v1->{
            dragMode[0]=1-dragMode[0];
            logoSelected[0]=dragMode[0]==1;
            dragModeButton.setText(dragMode[0]==0?"CHỈNH HÌNH":"ĐANG CHỈNH LOGO");
            dragHelp.setText(dragMode[0]==0
                ?"Chạm trực tiếp logo để chọn và kéo; ngoài logo là kéo hình gốc."
                :"ĐANG CHỈNH LOGO: vuốt ở bất kỳ điểm nào trên Preview để di chuyển logo; không nhảy tới điểm chạm.");
            refresh[0].run();
        });
        h.setOnClickListener(v1->{saveFields.run();asp[0]=Aspect.H;loadFields.run();refresh[0].run();});
        v.setOnClickListener(v1->{saveFields.run();asp[0]=Aspect.V;loadFields.run();refresh[0].run();});

        // Sliders and numeric fields reflect the same edit state.
        // Text input does not get overwritten halfway through typing.
        SeekBar.OnSeekBarChangeListener listener=new SeekBar.OnSeekBarChangeListener(){
            public void onProgressChanged(SeekBar b,int progress,boolean from){
                if(from){
                    if(b==crop)cropXInput.setText(Integer.toString(Math.round(progress/10f)));
                    if(b==cropY)cropYInput.setText(Integer.toString(Math.round(progress/10f)));
                    if(b==zoom)scaleInput.setText(Integer.toString(progress+50));
                }
                refresh[0].run();
            }
            public void onStartTrackingTouch(SeekBar b){}
            public void onStopTrackingTouch(SeekBar b){}
        };
        crop.setOnSeekBarChangeListener(listener);
        cropY.setOnSeekBarChangeListener(listener);
        zoom.setOnSeekBarChangeListener(listener);
        frameSeek.setOnSeekBarChangeListener(listener);
        cropXInput.addTextChangedListener(new TextWatcher(){
            public void beforeTextChanged(CharSequence s,int st,int count,int after){}
            public void onTextChanged(CharSequence s,int st,int before,int count){
                double x=numeric(cropXInput,Double.NaN);
                if(Double.isFinite(x)&&x>=0&&x<=100)crop.setProgress((int)Math.round(x*10));
            }
            public void afterTextChanged(Editable e){}
        });
        cropYInput.addTextChangedListener(new TextWatcher(){
            public void beforeTextChanged(CharSequence s,int st,int count,int after){}
            public void onTextChanged(CharSequence s,int st,int before,int count){
                double y=numeric(cropYInput,Double.NaN);
                if(Double.isFinite(y)&&y>=0&&y<=100)cropY.setProgress((int)Math.round(y*10));
            }
            public void afterTextChanged(Editable e){}
        });
        scaleInput.addTextChangedListener(new TextWatcher(){
            public void beforeTextChanged(CharSequence s,int st,int count,int after){}
            public void onTextChanged(CharSequence s,int st,int before,int count){
                double value=numeric(scaleInput,Double.NaN);
                if(Double.isFinite(value)&&value>=50&&value<=180)
                    zoom.setProgress((int)Math.round(value)-50);
            }
            public void afterTextChanged(Editable e){}
        });
        TextWatcher watcher=new TextWatcher(){
            public void beforeTextChanged(CharSequence s,int st,int c,int after){}
            public void onTextChanged(CharSequence s,int st,int before,int count){refresh[0].run();}
            public void afterTextChanged(Editable e){}
        };
        logoSize.addTextChangedListener(watcher);
        logoX.addTextChangedListener(watcher);
        logoY.addTextChangedListener(watcher);

        // Preview has explicit VIDEO and LOGO drag modes.
        // ACTION_DOWN NEVER changes coordinates; only ACTION_MOVE does.
        // Crop X/Y have one fixed value for the whole clip and all MV loops.
        final boolean[] draggingLogo={false},draggingVideo={false};
        final float[] dragStart={0f,0f};
        final int[] originLogoXY={0,0};
        final double[] originFrameXY={0.5,0.5};
        image.setOnTouchListener((view,event)->{
            int action=event.getActionMasked();
            int pw=asp[0]==Aspect.H?640:360,ph=asp[0]==Aspect.H?360:640;
            float viewScale=Math.min((float)view.getWidth()/pw,(float)view.getHeight()/ph);
            if(viewScale<=0)return false;
            float offX=(view.getWidth()-pw*viewScale)/2f;
            float offY=(view.getHeight()-ph*viewScale)/2f;
            int dw=Aspect.width(asp[0]),dh=Aspect.height(asp[0]);
            int size=(int)Math.round(dw*numeric(logoSize,6)/100.0);
            if(action==MotionEvent.ACTION_DOWN){
                if(event.getX()<offX||event.getX()>offX+pw*viewScale||
                   event.getY()<offY||event.getY()>offY+ph*viewScale)return false;
                draggingVideo[0]=false;draggingLogo[0]=false;
                // Automatic logo hit testing works even in the HÌNH mode.
                // For a tiny logo, enlarge only the touch target (not the PNG).
                int oldX=(int)numeric(logoX,0),oldY=(int)numeric(logoY,0);
                float left=offX+oldX*(float)pw/dw*viewScale;
                float top=offY+oldY*(float)ph/dh*viewScale;
                float side=size*(float)pw/dw*viewScale;
                float touchPad=Math.max(0f,(dp(56)-side)/2f);
                boolean logoReady=!logoPath.isEmpty()&&logoPreviewCache!=null;
                boolean hitLogo=logoReady&&
                    event.getX()>=left-touchPad&&event.getX()<=left+side+touchPad&&
                    event.getY()>=top-touchPad&&event.getY()<=top+side+touchPad;
                if(dragMode[0]==1&&!logoReady){
                    toast("Chưa có logo PNG hợp lệ. Hãy chọn logo ở màn hình nguồn.");
                    return false;
                }
                if(dragMode[0]==1||hitLogo){
                    // CHỈNH LOGO mode accepts a drag from anywhere on the image.
                    // Preserve its initial position, so a touch cannot make it jump.
                    draggingLogo[0]=true;
                    logoSelected[0]=true;
                    dragMode[0]=1;
                    dragModeButton.setText("ĐANG CHỈNH LOGO");
                    dragHelp.setText("Logo đã chọn (viền vàng). Vuốt trên Preview để di chuyển, hoặc nhập X/Y bên dưới.");
                    originLogoXY[0]=oldX;originLogoXY[1]=oldY;
                    refresh[0].run();
                }else{
                    draggingVideo[0]=true;
                    logoSelected[0]=false;
                    originFrameXY[0]=crop.getProgress()/1000.0;
                    originFrameXY[1]=cropY.getProgress()/1000.0;
                    refresh[0].run();
                }
                dragStart[0]=event.getX();dragStart[1]=event.getY();
                view.getParent().requestDisallowInterceptTouchEvent(true);
                return true;
            }
            if(action==MotionEvent.ACTION_MOVE&&draggingVideo[0]){
                // A positive finger delta moves the image right/down in the preview.
                // For a zoomed image the available offset range is negative.
                CropGeometry.Placement g=CropGeometry.calculate(c.width,c.height,
                    dw,dh,zoom.getProgress()+50,originFrameXY[0],originFrameXY[1]);
                double dx=(event.getX()-dragStart[0])/viewScale*dw/pw;
                double dy=(event.getY()-dragStart[1])/viewScale*dh/ph;
                double x=g.freeX(dw)==0?originFrameXY[0]:
                    CropGeometry.clamp(originFrameXY[0]+dx/g.freeX(dw));
                double y=g.freeY(dh)==0?originFrameXY[1]:
                    CropGeometry.clamp(originFrameXY[1]+dy/g.freeY(dh));
                cropXInput.setText(Integer.toString((int)Math.round(x*100)));
                cropYInput.setText(Integer.toString((int)Math.round(y*100)));
                // Preserve precise slider position within the 0.1% grid.
                crop.setProgress((int)Math.round(x*1000));
                cropY.setProgress((int)Math.round(y*1000));
                return true;
            }
            if(action==MotionEvent.ACTION_MOVE&&draggingLogo[0]){
                float dx=(event.getX()-dragStart[0])/viewScale;
                float dy=(event.getY()-dragStart[1])/viewScale;
                int x=originLogoXY[0]+Math.round(dx*dw/pw);
                int y=originLogoXY[1]+Math.round(dy*dh/ph);
                x=Math.max(0,Math.min(dw-size,x));
                y=Math.max(0,Math.min(dh-size,y));
                logoX.setText(Integer.toString(x));
                logoY.setText(Integer.toString(y));
                return true;
            }
            if(action==MotionEvent.ACTION_UP||action==MotionEvent.ACTION_CANCEL){
                boolean hadDrag=draggingLogo[0]||draggingVideo[0];
                draggingLogo[0]=false;draggingVideo[0]=false;
                view.getParent().requestDisallowInterceptTouchEvent(false);
                return hadDrag;
            }
            return draggingLogo[0]||draggingVideo[0];
        });
        AlertDialog dlg=new AlertDialog.Builder(this)
            .setTitle("CHỈNH CLIP – XEM TRƯỚC THỰC")
            .setView(root).setNegativeButton("Hủy",null)
            .setPositiveButton("LƯU CHỈNH SỬA",null).create();
        dlg.setOnShowListener(ignored->dlg.getButton(AlertDialog.BUTTON_POSITIVE)
            .setOnClickListener(v1->{
                try{
                    saveFields.run();
                    double a=numeric(start,-1),b=numeric(end,-1),sp=numeric(speed,-1);
                    // Avoid a false failure caused only by decimal rounding in UI.
                    if(b>c.duration&&b-c.duration<=0.02)b=c.duration;
                    if(a<0||b>c.duration||b<=a||sp<0.2||sp>2||(b-a)/sp<=2.1)
                        throw new Exception("Thời gian clip hoặc tốc độ không hợp lệ. "+
                            "Thời lượng nguồn: "+String.format(Locale.US,"%.3f",c.duration)+
                            " giây. Kiểm tra Bắt đầu / Kết thúc / Tốc độ.");
                    for(int ix=0;ix<2;ix++){
                        int dw=ix==0?1920:1080,dh=ix==0?1080:1920;
                        int side=(int)Math.round(dw*sizes[ix]/100);
                        if(sizes[ix]<2||sizes[ix]>30||xs[ix]<0||ys[ix]<0||
                            xs[ix]+side>dw||ys[ix]+side>dh)
                            throw new Exception("Logo ngoài khung "+(ix==0?"16:9":"9:16"));
                    }
                    double xPct=numeric(cropXInput,Double.NaN);
                    double yPct=numeric(cropYInput,Double.NaN);
                    double scalePct=numeric(scaleInput,Double.NaN);
                    if(!Double.isFinite(xPct)||xPct<0||xPct>100||
                       !Double.isFinite(yPct)||yPct<0||yPct>100)
                        throw new Exception("Tọa độ X/Y hình phải nằm trong khoảng 0–100%.");
                    if(!Double.isFinite(scalePct)||scalePct<50||scalePct>180)
                        throw new Exception("Scale hình gốc phải nằm trong khoảng 50–180%.");
                    c.start=a;c.end=b;c.speed=sp;
                    c.cropX=crop.getProgress()/1000.;
                    c.cropY=cropY.getProgress()/1000.;
                    c.zoomPercent=zoom.getProgress()+50;
                    c.logoPctH=sizes[0];c.logoPctV=sizes[1];
                    c.logoXH=xs[0];c.logoYH=ys[0];c.logoXV=xs[1];c.logoYV=ys[1];
                    persist();dlg.dismiss();render(screen);
                }catch(Exception ex){new AlertDialog.Builder(this).setTitle("Chưa lưu")
                    .setMessage(ex.getMessage()).setPositiveButton("Sửa lại",null).show();}
            }));
        dlg.show();
        // V2.5: Keyboard must never cover the X/Y/Size field being edited.
        // The preview is sticky during normal scrolling. When the IME opens
        // it temporarily shrinks; only the numeric controls continue scrolling.
        Window dialogWindow=dlg.getWindow();
        if(dialogWindow!=null){
            final int widthPixels=getResources().getDisplayMetrics().widthPixels;
            final int screenPixels=getResources().getDisplayMetrics().heightPixels;
            final int dialogWidth=Math.min(widthPixels-dp(12),dp(560));
            final int normalHeight=(int)(screenPixels*0.92f);
            final int normalPreviewHeight=dp(previewHeightDp);
            dialogWindow.setSoftInputMode(
                WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE|
                WindowManager.LayoutParams.SOFT_INPUT_STATE_ALWAYS_HIDDEN);
            dialogWindow.setLayout(dialogWidth,normalHeight);

            // Focus changes and IME resize may arrive in either order.
            // Scroll again after the IME has resized the ScrollView.
            EditText[] numericFields={
                start,end,speed,cropXInput,cropYInput,scaleInput,logoSize,logoX,logoY
            };
            for(EditText field:numericFields){
                field.setOnFocusChangeListener((focusedView,hasFocus)->{
                    if(hasFocus){
                        scroll.postDelayed(()->revealEditorInput(scroll,field),110);
                        scroll.postDelayed(()->revealEditorInput(scroll,field),320);
                    }
                });
            }

            final View decor=dialogWindow.getDecorView();
            final boolean[] keyboardOpen={false};
            final ViewTreeObserver.OnGlobalLayoutListener keyboardObserver=()->{
                if(!dlg.isShowing())return;
                int keyboardPixels=0;
                if(Build.VERSION.SDK_INT>=30){
                    WindowInsets insets=decor.getRootWindowInsets();
                    if(insets!=null&&insets.isVisible(WindowInsets.Type.ime())){
                        keyboardPixels=insets.getInsets(WindowInsets.Type.ime()).bottom;
                    }
                }
                if(keyboardPixels<=dp(130)){
                    Rect visible=new Rect();
                    decor.getWindowVisibleDisplayFrame(visible);
                    keyboardPixels=Math.max(0,screenPixels-visible.bottom);
                }
                boolean open=keyboardPixels>dp(130);
                if(open==keyboardOpen[0])return;
                keyboardOpen[0]=open;
                LinearLayout.LayoutParams imageParams=
                    (LinearLayout.LayoutParams)image.getLayoutParams();
                imageParams.height=open?Math.min(dp(100),normalPreviewHeight):
                    normalPreviewHeight;
                image.setLayoutParams(imageParams);
                frameLabel.setVisibility(open?View.GONE:View.VISIBLE);
                frameSeek.setVisibility(open?View.GONE:View.VISIBLE);
                ratioRow.setVisibility(open?View.GONE:View.VISIBLE);
                dragHelp.setVisibility(open?View.GONE:View.VISIBLE);
                int available=Math.max(dp(210),screenPixels-keyboardPixels-dp(18));
                dialogWindow.setLayout(dialogWidth,open?Math.min(normalHeight,available):
                    normalHeight);
                if(open){
                    scroll.postDelayed(()->{
                        View active=dlg.getCurrentFocus();
                        if(active instanceof EditText)
                            revealEditorInput(scroll,(EditText)active);
                    },120);
                }
            };
            decor.getViewTreeObserver().addOnGlobalLayoutListener(keyboardObserver);
            dlg.setOnDismissListener(ignored->
                decor.getViewTreeObserver().removeOnGlobalLayoutListener(keyboardObserver));
        }
        // Read source frames asynchronously to keep editing UI responsive.
        worker.execute(()->{
            MediaMetadataRetriever mmr=new MediaMetadataRetriever();
            try{
                mmr.setDataSource(c.path);
                for(int i=0;i<5;i++){
                    long micros=(long)(Math.max(0.01,Math.min(c.duration-0.02,
                        c.duration*(i*0.25)))*1_000_000L);
                    // Preserve original source aspect ratio for faithful 9:16 preview.
                    double frameScale=Math.min(768.0/Math.max(1,c.width),
                                               768.0/Math.max(1,c.height));
                    int frameW=Math.max(2,(int)Math.round(c.width*frameScale));
                    int frameH=Math.max(2,(int)Math.round(c.height*frameScale));
                    Bitmap frame=mmr.getScaledFrameAtTime(
                        micros,MediaMetadataRetriever.OPTION_CLOSEST,frameW,frameH);
                    frames[i]=frame;
                    runOnUiThread(()->{if(dlg.isShowing())refresh[0].run();});
                }
            }catch(Exception ex){
                runOnUiThread(()->{if(dlg.isShowing())frameLabel.setText("Không đọc được khung hình: "+ex.getMessage());});
            }finally{try{mmr.release();}catch(Exception ignored){}}
        });
        refresh[0].run();
    }
    private void showFiles(){
        label("Video đã xuất vào điện thoại");
        small("Movies / Lakeside MV Studio · Mở video từ đây hoặc trong ứng dụng Thư viện.");
        int found=0;
        String[] projection={MediaStore.Video.Media._ID,MediaStore.Video.Media.DISPLAY_NAME,
            MediaStore.Video.Media.SIZE,MediaStore.Video.Media.DURATION};
        try(Cursor c=getContentResolver().query(MediaStore.Video.Media.EXTERNAL_CONTENT_URI,
            projection,MediaStore.Video.Media.RELATIVE_PATH+" LIKE ?",
            new String[]{Environment.DIRECTORY_MOVIES+"/Lakeside MV Studio%"},
            MediaStore.Video.Media.DATE_ADDED+" DESC")){
            if(c!=null)while(c.moveToNext()){
                long id=c.getLong(0),size=c.getLong(2),duration=c.getLong(3);
                String filename=c.getString(1);
                Uri uri=ContentUris.withAppendedId(MediaStore.Video.Media.EXTERNAL_CONTENT_URI,id);
                LinearLayout entry=vertical();
                entry.addView(text(filename,14,true));
                entry.addView(text((size/1_000_000)+" MB · "+(duration/1000)+" giây",12,false));
                entry.addView(btn("▶ MỞ VIDEO",()->{
                    try{
                        Intent in=new Intent(Intent.ACTION_VIEW);
                        in.setDataAndType(uri,"video/mp4");
                        in.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
                        startActivity(in);
                    }catch(Exception ex){toast("Không mở được: "+ex.getMessage());}
                },false));
                section(entry);found++;
            }
        }catch(Exception ex){small("Không đọc được thư viện video: "+ex.getMessage());}
        if(found==0)small("Chưa có MP4 nào được lưu thành công trong thư mục này.");
    }
    /**
     * Runs on the real Android UI thread, using the ACTUAL Back buttons rendered
     * on each feature screen. This is an on-device programmatic click smoke-test,
     * not a substitute for finger-touch testing or Android instrumentation.
     */
    private void runToolbarBackSelfTest(){
        if(working){toast("Đang xuất MV, chưa thể kiểm tra điều hướng.");return;}
        String restore=screen;
        String[] features={"PAIRS","MUSIC","CHOICE","COLLECTION","SHORT",
            "TIMELINE","FILES","SETTINGS"};
        StringBuilder result=new StringBuilder();
        int passed=0;
        for(String feature:features){
            try{
                render(feature);
                Button tested=toolbarBackControl;
                boolean clicked=tested!=null&&tested.performClick();
                boolean ok=clicked&&"HOME".equals(screen);
                if(ok)passed++;
                else result.append(feature).append(": KHÔNG quay về HOME\n");
            }catch(Exception ex){
                result.append(feature).append(": ").append(ex.getClass().getSimpleName())
                    .append(" - ").append(ex.getMessage()).append("\n");
            }
        }
        render(restore);
        String details=result.length()==0?"8/8 lệnh điều hướng về Trang chủ xử lý được.":
            result.toString();
        new AlertDialog.Builder(this)
            .setTitle("Kiểm tra LỆNH Back: "+passed+"/8")
            .setMessage(details+"\n\nCHỈ KIỂM TRA LỆNH bằng performClick(). "
                +"KHÔNG đo cảm ứng/vùng bấm hoặc độ trễ. "
                +"Cần thử chạm tay ở từng menu để xác minh.")
            .setPositiveButton("Đóng",null).show();
    }
    private void showSettings(){
        label("Kiểm tra điều hướng");
        action("KIỂM TRA LỆNH BACK – 8 MENU",()->runToolbarBackSelfTest());
        label("Kiểm tra bộ xử lý");
        small("FFmpegKitNext 9.0.2 · ARM64 · libx264 · xfade/acrossfade.");
        action("KIỂM TRA FFmpeg TRÊN MÁY",()->{
            say("Đang kiểm tra codec / filter...");
            worker.execute(()->{try{String r=ff.preflight();toast(r);say(r);}
                catch(Exception e){toast("Thiếu bộ xử lý: "+e.getMessage());}});
        });
        action("XEM NHẬT KÝ LỖI XUẤT MV",()->showLastError());
        label("Nguyên tắc đầu ra");
        small("H.264 · 30 fps · yuv420p · video ~10 Mbps · AAC stereo 256 kbps. "+
             "Chỉ công khai video khi QA thành công và MediaStore đọc lại được file.");
        small("Lưu ý: libx264 dùng GPL. Phiên bản Android này đang ở mức alpha.");
    }

    private String elapsedLabel(long ms){
        long seconds=Math.max(0,ms/1000);
        return String.format(Locale.US,"%02d:%02d",seconds/60,seconds%60);
    }
    private void updateExportProgress(String stage,double finished,double total){
        if(total<=0)return;
        // Reserve the final 2 percent for file QA / persistent publication.
        int pct=(int)Math.floor(98*Math.max(0,Math.min(1,finished/total)));
        if(pct<progressPercent)pct=progressPercent;
        progressPercent=pct;
        long spent=SystemClock.elapsedRealtime()-exportBeganAt;
        String remaining="Đang ước tính...";
        if(pct>=3&&spent>2000){
            long eta=Math.max(0,(long)(spent*(100.0/pct-1.0)));
            remaining=elapsedLabel(eta);
        }
        progressState=stage+" · "+pct+"% · Đã chạy "+
            elapsedLabel(spent)+" · Còn khoảng "+remaining;
        runOnUiThread(()->{
            if(exportProgress!=null)exportProgress.setProgress(progressPercent);
            if(exportProgressText!=null)exportProgressText.setText(progressState);
            if(status!=null)status.setText(stage);
        });
    }
    private void runTracked(String[] command,String label,double duration,
                            double doneWork,double totalWork)throws Exception{
        runTracked(command,label,duration,duration,doneWork,totalWork);
    }
    private void runTracked(String[] command,String label,double duration,double stageWeight,
                            double doneWork,double totalWork)throws Exception{
        updateExportProgress(label,doneWork,totalWork);
        final long[] lastUpdate={0};
        ff.runWithProgress(command,seconds->{
            long now=SystemClock.elapsedRealtime();
            if(now-lastUpdate[0]<650&&seconds<duration) return;
            lastUpdate[0]=now;
            updateExportProgress(label,doneWork+
                stageWeight*Math.min(1,Math.max(0,seconds)/duration),totalWork);
        });
        updateExportProgress(label,doneWork+stageWeight,totalWork);
    }
    private void showLastError(){
        File log=new File(storage.privateDir(),"last_error.log");
        String message="Chưa có nhật ký lỗi.";
        if(log.isFile()){
            try{
                byte[] bytes=new byte[(int)Math.min(16000,log.length())];
                try(FileInputStream in=new FileInputStream(log)){in.read(bytes);}
                message=new String(bytes,java.nio.charset.StandardCharsets.UTF_8);
            }catch(IOException e){message=e.toString();}
        }
        new AlertDialog.Builder(this).setTitle("Chi tiết lỗi xuất MV")
            .setMessage(message).setPositiveButton("Đóng",null).show();
    }
    private static final class PairExport {
        final Song song;
        final Clip clip;
        PairExport(Song song,Clip clip){this.song=song;this.clip=clip;}
    }
    private void startExport(String kind){
        if(working){toast("Đang xuất.");return;}
        if(kind.equals("COLLECTION")&&collection.size()<2){toast("Cần ít nhất 2 MV.");return;}
        if(!kind.equals("COLLECTION") && (songs.isEmpty()||videos.isEmpty())){
            toast("Phải chọn MP3 và MP4.");return;
        }
        if(!kind.equals("COLLECTION")&&(logoPath.isEmpty()||!new File(logoPath).exists())){
            toast("Cần chọn logo Lakeside PNG gốc.");return;
        }
        if(kind.equals("BATCH")){
            String issue=checkPairs();
            if(issue!=null){toast(issue);return;}
        }else if(!kind.equals("COLLECTION")&&selectedVideos().isEmpty()){
            toast("Chưa chọn clip.");return;
        }
        // Capture checked pairs before the asynchronous export starts.
        // Reordering or editing an unrelated pair must not change a running job.
        ArrayList<PairExport> batchSnapshot=new ArrayList<>();
        if(kind.equals("BATCH")){
            for(PairingPolicy.SelectedPair pair:
                PairingPolicy.selectedPairs(songs,videos,songPairs,selectedPairSongs)){
                batchSnapshot.add(new PairExport(pair.song,pair.clip.copy()));
            }
        }
        working=true;ff.reset();
        exportBeganAt=SystemClock.elapsedRealtime();
        completedJobs=0;plannedJobs=0;progressPercent=0;
        progressState="Đang chuẩn bị xuất – 0%";
        render(screen);
        worker.execute(()->exportInternal(kind,batchSnapshot));
    }

    private MediaPlan.Job prepareFastMv(Song song,List<Clip>clips,int aspect,
                        File jobDir,double start,double duration,
                        Map<MediaPlan.Job,MediaPlan.Job> stages){
        String cycle=new File(jobDir,UUID.randomUUID()+".loop.mp4").getAbsolutePath();
        String output=new File(jobDir,UUID.randomUUID()+".part.mp4").getAbsolutePath();
        MediaPlan.Job first=FfmpegPlanner.seamlessCycle(clips,aspect,logoPath,cycle);
        double wanted=duration>0?Math.min(duration,song.duration-start):song.duration-start;
        if(wanted<=first.seconds){
            // No repeated visual cycle needed: one-pass rendering is faster and avoids
            // encoding a long cycle just to create a short output.
            return FfmpegPlanner.music(song,clips,aspect,logoPath,output,start,duration);
        }
        MediaPlan.Job result=FfmpegPlanner.muxSeamlessCycle(
            song,aspect,cycle,output,start,duration);
        stages.put(result,first);
        return result;
    }
    private void exportInternal(String kind,List<PairExport> batchSnapshot){
        File jobDir=null;int done=0;
        try{
            ff.preflight();
            jobDir=storage.sessionDir();
            ArrayList<MediaPlan.Job> queue=new ArrayList<>();
            Map<MediaPlan.Job,MediaPlan.Job> stages=new IdentityHashMap<>();
            ArrayList<Integer> aspects=new ArrayList<>();
            if(ratioMode==0||ratioMode==2)aspects.add(Aspect.H);
            if(ratioMode==1||ratioMode==2)aspects.add(Aspect.V);
            ArrayList<Clip> clipList=selectedVideos();
            if(kind.equals("COLLECTION")){
                Uri saved=exportCollectionStaged(jobDir);
                lastSavedUri=saved.toString();done=1;persist();
                runOnUiThread(()->new AlertDialog.Builder(this)
                    .setTitle("ĐÃ LƯU VÀ KIỂM TRA COLLECTION")
                    .setMessage("Đạt QA, đã ghi và đọc lại file trong Movies/Lakeside MV Studio")
                    .setPositiveButton("Mở thư viện",(d,w)->render("FILES"))
                    .setNegativeButton("Đóng",null).show());
                return;
            }else if(kind.equals("MUSIC")||kind.equals("SHORT")){
                Song s=songs.get(Math.min(songIndex,songs.size()-1));
                for(int asp:aspects){
                    boolean shorts=kind.equals("SHORT");
                    double start=shorts?shortStart:0;
                    double dur=shorts?shortSeconds:0;
                    MediaPlan.Job j=prepareFastMv(s,clipList,asp,jobDir,start,dur,stages);
                    j.name=safeName(s.displayName.replaceFirst("(?i)\\.mp3$",""))+
                        (shorts?"_Shorts_":"_MV_")+Aspect.tag(asp)+"_10Mbps";
                    queue.add(j);
                }
            }else if(kind.equals("CHOICE")){
                Song s=songs.get(Math.min(songIndex,songs.size()-1));
                for(Clip c:clipList){
                    for(int asp:aspects){
                        if(choiceWhat==0||choiceWhat==1){
                            MediaPlan.Job j=prepareFastMv(s,Collections.singletonList(c),
                                asp,jobDir,0,0,stages);
                            j.name=safeName(s.displayName.replaceFirst("(?i)\\.mp3$",""))+"_"+
                                safeName(c.displayName)+"_MV_"+Aspect.tag(asp)+"_10Mbps";
                            queue.add(j);
                        }
                        if(choiceWhat==0||choiceWhat==2){
                            MediaPlan.Job j=prepareFastMv(s,Collections.singletonList(c),
                                asp,jobDir,shortStart,shortSeconds,stages);
                            j.name=safeName(c.displayName)+"_Shorts_"+Aspect.tag(asp)+"_10Mbps";
                            queue.add(j);
                        }
                    }
                }
            }else if(kind.equals("BATCH")){
                for(PairExport pairing:batchSnapshot){
                    Song s=pairing.song;
                    Clip c=pairing.clip;
                    for(int asp:aspects){
                        MediaPlan.Job j=prepareFastMv(s,Collections.singletonList(c),
                            asp,jobDir,0,0,stages);
                        j.name=safeName(s.displayName)+"_MV_"+Aspect.tag(asp)+"_10Mbps";
                        queue.add(j);
                    }
                }
            }
            if(queue.isEmpty())throw new IOException("Không có tác vụ xuất.");
            double totalWork=0,doneWork=0;
            for(MediaPlan.Job queued:queue){
                MediaPlan.Job first=stages.get(queued);
                totalWork+=first==null?queued.seconds:
                    first.seconds+Math.max(1,queued.seconds*0.10);
            }
            plannedJobs=queue.size();
            int idx=0;
            for(MediaPlan.Job job:queue){
                if(ff.cancelled())throw new IOException("Đã hủy.");
                idx++;
                final int step=idx,total=queue.size();
                say("Đang xuất "+step+"/"+total+": "+job.name);
                String output=job.args.get(job.args.size()-1);
                long needed=(long)(job.seconds*(10_000_000+256_000)/8*1.15)+50_000_000;
                if(storage.freeBytes()<needed)
                    throw new IOException("Thiếu bộ nhớ: cần khoảng "+(needed/1_000_000)+" MB cho file này.");
                MediaPlan.Job cycle=stages.get(job);
                long cycleSpace=cycle==null?0L:(long)(cycle.seconds*10_256_000/8*1.2);
                if(storage.freeBytes()<needed*2+cycleSpace)
                    throw new IOException("Thiếu bộ nhớ để xuất, lưu tạm và công bố MP4.");
                if(cycle==null){
                    runTracked(job.args.toArray(new String[0]),
                        "Mã hóa MV một lượt "+step+"/"+total,
                        job.seconds,doneWork,totalWork);
                    doneWork+=job.seconds;
                }else{
                    runTracked(cycle.args.toArray(new String[0]),
                        "Mã hóa chu kỳ hình "+step+"/"+total,
                        cycle.seconds,cycle.seconds,doneWork,totalWork);
                    doneWork+=cycle.seconds;
                    double muxWeight=Math.max(1,job.seconds*0.10);
                    runTracked(job.args.toArray(new String[0]),
                        "Lặp hình & ghép MP3 "+step+"/"+total,
                        job.seconds,muxWeight,doneWork,totalWork);
                    doneWork+=muxWeight;
                }
                say("Đã mã hóa. Đang ffprobe QA "+step+"/"+total);
                String qa=ff.qa(output,job);
                say("ĐẠT QA, đang lưu vào Movies... "+step+"/"+total);
                Uri saved=storage.publish(new File(output),job.name+".mp4",job.seconds);
                lastSavedUri=saved.toString();done++;
                say("ĐÃ LƯU VÀ ĐỌC LẠI: "+qa+" · "+saved);
                new File(output).delete();
                if(cycle!=null)new File(cycle.args.get(cycle.args.size()-1)).delete();
                persist();
            }
            progressPercent=100;
            final int success=done;
            runOnUiThread(()->new AlertDialog.Builder(this)
                .setTitle("Đã hoàn thành và kiểm tra file")
                .setMessage("Đã xuất, đạt QA và lưu được "+success+" video vào Movies/Lakeside MV Studio")
                .setPositiveButton("Mở thư viện",(d,w)->render("FILES"))
                .setNegativeButton("Đóng",null).show());
        }catch(Exception ex){
            final String message=ex.getMessage();
            // Keep a diagnosable error log. Do not remove succeeded MediaStore files.
            try {
                File log=new File(storage.privateDir(),"last_error.log");
                try(FileOutputStream os=new FileOutputStream(log)){
                    os.write((kind+"\n"+message).getBytes(java.nio.charset.StandardCharsets.UTF_8));
                }
            }catch(Exception ignored){}
            final int savedCount=done;
            final String failure=(message==null?ex.toString():message);
            runOnUiThread(()->new AlertDialog.Builder(this)
                .setTitle("XUẤT MV THẤT BẠI")
                .setMessage("Đã lưu "+savedCount+" file.\nNguyên nhân:\n"+failure)
                .setPositiveButton("Xem nhật ký",(d,w)->showLastError())
                .setNegativeButton("Đóng",null).show());
        }finally{
            if(jobDir!=null)PhoneStorage.deleteTree(jobDir);
            working=false;
            runOnUiThread(()->render(screen));
        }
    }

    /**
     * Memory-safe Collection pipeline for 12+ videos:
     * only one original MV is decoded for normalization, and two for a transition.
     * Intermediate main segments are frame-accurate; the last sequential concat pass
     * regenerates CFR timestamps and AAC rather than stream-copying invalid timestamps.
     */
    private Uri exportCollectionStaged(File dir)throws Exception {
        final int count=collection.size();
        int aspect=collection.get(0).aspect();
        double expected=0;
        for(Entry e:collection){
            if(e.aspect()!=aspect)throw new IOException("Collection không được trộn 16:9 và 9:16.");
            if(e.duration<2.5)throw new IOException("MV quá ngắn cho chuyển cảnh hai đầu: "+e.name);
            expected+=e.duration;
        }
        double originalTotal=expected;
        expected-=count-1;
        // Processing units = durations of normalized videos + main/transition pieces + final pass.
        double collectionTotalWork=originalTotal+2*expected,collectionDone=0;
        // 1x normalized sources + 1x main pieces + 1x final MP4 + 1x MediaStore copy,
        // plus transitions and filesystem overhead. Reject early before filling phone storage.
        long projectedBytes=(long)(expected*10_256_000.0/8.0);
        long reserve=(long)(projectedBytes*4.8)+400_000_000L;
        if(storage.freeBytes()<reserve)
            throw new IOException("Điện thoại cần khoảng "+(reserve/1_000_000)+" MB trống để nối Collection và lưu bản cuối.");
        final String name="LAKESIDE_MV_COLLECTION_"+Aspect.tag(aspect)+"_10Mbps";
        final File output=new File(dir,"collection.final.part.mp4");
        List<File> sequence=new ArrayList<>();
        File prev=null;
        for(int i=0;i<count;i++){
            if(ff.cancelled())throw new IOException("Đã hủy Collection.");
            Entry current=collection.get(i);
            File title=TitleImage.create(current,aspect,dir,i);
            current.titlePng=title==null?"":title.getAbsolutePath();
            File norm=new File(dir,String.format(Locale.US,"norm_%03d.mp4",i));
            say("Chuẩn hóa MV "+(i+1)+"/"+count);
            runTracked(FfmpegPlanner.normalize(current,aspect,norm.getAbsolutePath())
                .args.toArray(new String[0]),"Chuẩn hóa MV "+(i+1)+"/"+count,
                current.duration,collectionDone,collectionTotalWork);
            collectionDone+=current.duration;
            if(i==0){
                prev=norm;continue;
            }
            Entry previous=collection.get(i-1);
            double head=i==1?0:1;
            double mainLength=previous.duration-head-1;
            if(mainLength<0.3)throw new IOException("MV quá ngắn ở vị trí "+i);
            File main=new File(dir,String.format(Locale.US,"main_%03d.mp4",i-1));
            say("Tạo phần hình chính "+i+"/"+count);
            runTracked(FfmpegPlanner.mainExact(prev.getAbsolutePath(),head,mainLength,
                aspect,main.getAbsolutePath()).args.toArray(new String[0]),
                "Tạo đoạn chính "+i+"/"+count,mainLength,collectionDone,collectionTotalWork);
            collectionDone+=mainLength;
            sequence.add(main);
            File cross=new File(dir,String.format(Locale.US,"cross_%03d.mp4",i-1));
            say("Chuyển cảnh hình + tiếng "+i+"/"+(count-1));
            runTracked(FfmpegPlanner.transition(prev.getAbsolutePath(),previous.duration,
                norm.getAbsolutePath(),aspect,cross.getAbsolutePath()).args.toArray(new String[0]),
                "Chuyển cảnh "+i+"/"+(count-1),1,collectionDone,collectionTotalWork);
            collectionDone+=1;
            sequence.add(cross);
            prev.delete();prev=norm;
        }
        Entry last=collection.get(count-1);
        File mainLast=new File(dir,String.format(Locale.US,"main_%03d.mp4",count-1));
        runTracked(FfmpegPlanner.mainExact(prev.getAbsolutePath(),1,last.duration-1,aspect,
            mainLast.getAbsolutePath()).args.toArray(new String[0]),
            "Tạo đoạn chính cuối",last.duration-1,collectionDone,collectionTotalWork);
        collectionDone+=last.duration-1;
        sequence.add(mainLast);prev.delete();
        File playlist=new File(dir,"playlist.txt");
        StringBuilder text=new StringBuilder();
        for(File part:sequence){
            // All paths are app-generated under /storage/emulated/0/Android/data/.../work/job_UUID
            text.append("file '").append(part.getAbsolutePath().replace("'","'\\''")).append("'\n");
        }
        try(FileOutputStream stream=new FileOutputStream(playlist)){
            stream.write(text.toString().getBytes(java.nio.charset.StandardCharsets.UTF_8));
        }
        say("Ráp các MV và chuẩn hóa lại 30fps / AAC...");
        Job finalJob=FfmpegPlanner.concatEncode(playlist.getAbsolutePath(),expected,aspect,output.getAbsolutePath());
        long needed=(long)(expected*(10_000_000+256_000)/8*1.3)+50_000_000;
        if(storage.freeBytes()<needed)throw new IOException("Không đủ bộ nhớ còn trống cho file Collection cuối.");
        runTracked(finalJob.args.toArray(new String[0]),
            "Mã hóa Collection cuối",expected,collectionDone,collectionTotalWork);
        say("Đã mã hóa toàn bộ. Đang kiểm tra ffprobe...");
        String qa=ff.qa(output.getAbsolutePath(),finalJob);
        say(qa+" · đang lưu vào thư viện điện thoại");
        Uri saved=storage.publish(output,name+".mp4",expected);
        say("ĐÃ LƯU, MỞ LẠI THÀNH CÔNG: "+saved);
        return saved;
    }

    private String safeName(String s){
        String x=s.replaceAll("[^\\p{L}\\p{N} _-]","_");
        return x.length()>70?x.substring(0,70):x;
    }
    private void persist(){
        try{
            JSONObject o=new JSONObject();
            o.put("screen",screen);o.put("logo",logoPath);o.put("songIndex",songIndex);
            o.put("ratioMode",ratioMode);o.put("choiceWhat",choiceWhat);
            o.put("shortSeconds",shortSeconds);o.put("shortStart",shortStart);
            o.put("lastSavedUri",lastSavedUri);
            JSONArray music=new JSONArray();
            for(Song s:songs){JSONObject z=new JSONObject();z.put("path",s.path);
                z.put("displayName",s.displayName);z.put("duration",s.duration);music.put(z);}
            o.put("songs",music);
            JSONObject pairMap=new JSONObject();
            for(Map.Entry<String,String> entry:songPairs.entrySet())
                pairMap.put(entry.getKey(),entry.getValue());
            o.put("songPairs",pairMap);
            JSONArray pairSelected=new JSONArray();
            for(Song song:songs)if(selectedPairSongs.contains(song.path))
                pairSelected.put(song.path);
            o.put("selectedPairSongs",pairSelected);
            JSONArray clips=new JSONArray();
            for(Clip c:videos){JSONObject z=new JSONObject();z.put("path",c.path);
                z.put("displayName",c.displayName);z.put("duration",c.duration);
                z.put("width",c.width);z.put("height",c.height);
                z.put("start",c.start);z.put("end",c.end);z.put("speed",c.speed);
                z.put("zoom",c.zoomPercent);z.put("cropX",c.cropX);
                z.put("cropY",c.cropY);
                z.put("logoPctH",c.logoPctH);z.put("logoPctV",c.logoPctV);
                z.put("logoXH",c.logoXH);z.put("logoYH",c.logoYH);
                z.put("logoXV",c.logoXV);z.put("logoYV",c.logoYV);
                z.put("selected",selectedPaths.contains(c.path));clips.put(z);}
            o.put("videos",clips);
            JSONArray coll=new JSONArray();
            for(Entry e:collection){JSONObject z=new JSONObject();z.put("path",e.path);
                z.put("name",e.name);z.put("duration",e.duration);z.put("width",e.width);
                z.put("height",e.height);z.put("singer",e.singer);z.put("song",e.song);
                z.put("poem",e.poem);z.put("showSeconds",e.showSeconds);coll.put(z);}
            o.put("collection",coll);
            storage.save(o);
        }catch(Exception e){android.util.Log.e("LKS","Lỗi lưu cấu hình",e);}
    }
    private void restore(){
        try{
            JSONObject o=storage.load();
            logoPath=o.optString("logo","");
            lastSavedUri=o.optString("lastSavedUri","");
            songIndex=o.optInt("songIndex",0);ratioMode=o.optInt("ratioMode",0);
            choiceWhat=o.optInt("choiceWhat",0);shortSeconds=o.optInt("shortSeconds",20);
            shortStart=o.optInt("shortStart",0);
            JSONArray music=o.optJSONArray("songs");
            if(music!=null)for(int i=0;i<music.length();i++){
                JSONObject x=music.getJSONObject(i);String path=x.getString("path");
                if(!new File(path).exists())continue;
                Song s=new Song(path,x.optDouble("duration",1));s.displayName=x.optString("displayName");
                songs.add(s);
            }
            JSONArray videosSaved=o.optJSONArray("videos");
            if(videosSaved!=null)for(int i=0;i<videosSaved.length();i++){
                JSONObject x=videosSaved.getJSONObject(i),unused=null;
                String path=x.getString("path");if(!new File(path).exists())continue;
                Clip c=new Clip(path,x.getDouble("duration"),x.getInt("width"),x.getInt("height"));
                c.displayName=x.optString("displayName");c.start=x.optDouble("start",0);
                c.end=x.optDouble("end",c.duration);c.speed=x.optDouble("speed",0.5);
                c.zoomPercent=x.optInt("zoom",100);c.cropX=x.optDouble("cropX",0.5);
                c.cropY=x.optDouble("cropY",0.5);
                c.logoPctH=x.optDouble("logoPctH",5.0);c.logoPctV=x.optDouble("logoPctV",9.6);
                c.logoXH=x.optInt("logoXH",1724);c.logoYH=x.optInt("logoYH",889);
                c.logoXV=x.optInt("logoXV",946);c.logoYV=x.optInt("logoYV",1766);
                videos.add(c);if(x.optBoolean("selected",true))selectedPaths.add(c.path);
            }
            JSONObject savedPairs=o.optJSONObject("songPairs");
            if(savedPairs!=null){
                Iterator<String> keys=savedPairs.keys();
                while(keys.hasNext()){String k=keys.next();songPairs.put(k,savedPairs.optString(k,""));}
            }
            ensureDefaultPairs();
            // Existing installations (before V2.4) default to all checked.
            // An empty saved array means the user deliberately unchecked all.
            JSONArray pairSelection=o.optJSONArray("selectedPairSongs");
            if(pairSelection==null) {
                for(Song song:songs)selectedPairSongs.add(song.path);
            }else{
                HashSet<String> known=new HashSet<>();
                for(Song song:songs)known.add(song.path);
                for(int i=0;i<pairSelection.length();i++){
                    String path=pairSelection.optString(i,"");
                    if(known.contains(path))selectedPairSongs.add(path);
                }
            }
            JSONArray col=o.optJSONArray("collection");
            if(col!=null)for(int i=0;i<col.length();i++){
                JSONObject x=col.getJSONObject(i);String path=x.getString("path");
                if(!new File(path).exists())continue;
                Entry e=new Entry(path,x.getDouble("duration"),x.getInt("width"),x.getInt("height"));
                e.name=x.optString("name");e.singer=x.optString("singer");
                e.song=x.optString("song");e.poem=x.optString("poem");
                e.showSeconds=x.optDouble("showSeconds",10);collection.add(e);
            }
        }catch(Exception ignored){}
    }
}
