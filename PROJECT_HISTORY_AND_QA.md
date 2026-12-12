# NHẬT KÝ KỸ THUẬT – LAKESIDE MV STUDIO
### Mốc mã nguồn tham chiếu
**Windows V5.3.2**: `reference/LAKESIDE_MV_STUDIO_V5_3_2_WINDOWS_REFERENCE.bat`; SHA-256 `51e13918d53993e983ebba6f20c5530164b09cf860b092e01af81d527b40b7d0`.
Nguồn này được sao chép nguyên byte, **không chỉnh sửa BAT đã chạy tốt trên PC**.

## Quyết định chốt trong các chat dự án
- V1/V2: 12 MP3 + 12 video, ngang/dọc, logo Lakeside che Gemini, giảm tốc hình, không tiếng clip, nhạc đủ, bitrate video ~10 Mbps H264/AAC, QA.
- V3/V4: phát triển giao diện Windows, nạp file hàng loạt, quản lý cặp MP3/MP4.
- V5: Timeline cắt/ghép, tốc độ, crop tĩnh từng clip, Shorts tìm hook bằng phân tích tín hiệu.
- V5.1: sửa nhập thời gian Start/End thập phân; người dùng xác nhận hoạt động ổn định.
- V5.2: thêm tab 1 bài nhạc × N clip (mỗi clip là MV/Shorts riêng, không ghép nhiều clip thành 1 MV trong tab này), không sửa phần V5.1.
- V5.3: thêm tab **Nối nhiều MV**, thứ tự kéo/di chuyển được, 16:9 hoặc 9:16, xfade + acrossfade 1 giây, giữ tiếng từng MV; chèn chữ màu vàng 3 dòng, singer/poet áp dụng tất cả, title riêng, mặc định 10 giây.
- V5.3.1: tự ghi Collection vào thư mục đầu ra hiện có, lưu log FFmpeg.
- V5.3.2: sửa lỗi FFmpeg 9 `Unrecognized option filter_complex_script` bằng `-/filter_complex`. Người dùng xác nhận bản Windows V5.3.2 đã chạy.
- **Android 0.1 alpha**: xây dựng project Android native Java, khai báo FFmpegKitNext Android9.0.2; chưa biên dịch/cài APK.

## Android 0.1 alpha – những gì đã viết
1. Giao diện tiếng Việt gọn, chọn nguồn, Timeline, Shorts, 1 MP3 × N clip, Collection, lưu cấu hình, thư viện MP4.
2. MediaPlan và FfmpegPlanner độc lập Android, chuyển lõi xử lý video, chọn codec, crop tĩnh, tăng giảm tốc, loop, overlay logo.
3. Sinh PNG chữ tiếng Việt (thay vì `drawtext`) rồi chèn vào từng MV trước khi nối; tránh phụ thuộc fontfilter.
4. Collection 12 bài **không mở 12 video cùng lúc**: chuẩn hóa từng clip, tách phần chính và 1 giây giao nhau, mã hóa riêng, cuối cùng nối tuần tự + mã hóa đích.
5. MediaStore kiểm tra byte-size, metadata duration, frame đầu trước khi công khai.
6. Preflight kiểm codec libx264 và filter; QA 30fps, AAC, thời lượng, đúng bitrate. Dự trữ 4.8× dung lượng Collection ước tính trước khi xuất, vì lưu đoạn trung gian và file đầu ra cần nhiều chỗ trống.
7. Lưu đúng nguồn BAT đã dùng để tạo Android và PNG logo gốc.

## Bằng chứng kiểm thử trong môi trường Linux của phiên này
| Nhóm | Kết quả | Diễn giải |
|---|---|---|
| Java core | **ĐẠT: 21/21** | javac + assertions |
| Cú pháp Java Android | **ĐẠT: 7/7 tệp** | JavacTask.parse; **không phải compile Android SDK** |
| FFmpeg MV ngang/dọc | **ĐẠT mẫu thử ngắn** | 1920×1080, 1080×1920, H264/30fps/AAC; tiếng MP3, bỏ tiếng clip |
| FFmpeg Shorts dọc | **ĐẠT** | 3s test start2s; H264/30fps/AAC; video ~9.70 Mbps |
| Collection 2 MV ngang/dọc | **ĐẠT mẫu thử** | xfade/acrossfade, thứ tự tiếng của 2 clip |
| Collection 12 MV ngang | **ĐẠT mẫu mô phỏng** | 31.0s, 1920×1080, 30fps, video ~9.79 Mbps sau điều chỉnh VBV |
| Collection 12 MV dọc | **ĐẠT mẫu mô phỏng** | 31.0s, 1080×1920,30fps, video ~9.86 Mbps (trước điều chỉnh VBV 3M) |
| Trộn tỷ lệ Collection | **ĐẠT test từ chối** | không xuất 16:9 lẫn 9:16 |
| Lưu tệp mô phỏng | **ĐẠT qua hệ tệp Linux** | chép file vào Movies/Lakeside MV Studio giả lập, đọc lại SHA, dung lượng và giải mã khung đầu/giữa/cuối |
| Build Android APK | **CHƯA THỬ** | không có Android SDK/Gradle/JNI/AAR |
| Cài app trên Android | **CHƯA THỬ** | không có thiết bị/emulator |
| Android MediaStore thực tế | **CHƯA THỬ** | mô phỏng thư mục Linux không chứng minh quyền MediaStore |
| Vận hành MV dài trên điện thoại | **CHƯA THỬ** | memory, storage, overheating, foreground service |

### Lỗi kỹ thuật đã phát hiện và xử lý khi thử
- Bitrate clip ngắn dùng VBV buffer 20M/10M có thể vượt 10.5 hoặc thấp hơn 9.5 Mbps. Chốt `libx264 -b:v 9.8M -minrate 9.8M -maxrate 9.8M -bufsize 3M -x264-params nal-hrd=cbr:filler=1:force-cfr=1`. Cần vẫn QA bitrate thật từng file.
- `xfade` báo `current rate 1/0` nếu lấy đầu ra sau overlay chưa chuẩn hóa; thêm `fps=30, setpts=N/(30*TB)` sau lớp tạo chữ.
- 12 video cùng lúc gây OOM/FFmpeg bị SIGKILL; đổi sang pipeline từng MV và từng chuyển cảnh; thử chuỗi 12 ngang/dọc đạt.
- Trên Android, tập hợp file nguồn/đoạn tạm/file xuất có thể lớn gấp nhiều lần file cuối: thêm kiểm tra dung lượng ước tính ngay trước job Collection.

### Điều kiện bàn giao bản chính thức
Chỉ đổi trạng thái sang **HOÀN THIỆN** sau khi build APK, cài và thử trên máy Android thật, kiểm đầy đủ các chức năng đầu vào→đầu ra, ffprobe từng file, mở lại MP4 trong thư viện điện thoại, test lỗi, nhiệt/pin/các việc gián đoạn. Hiện trạng **ALPHA / CHƯA ĐẠT QA SẢN PHẨM**.

### Quy tắc ghi lịch sử từ phiên bản sau
Mỗi thay đổi phải ghi thời điểm, hàm hoặc file được thay, lỗi/đầu vào tái hiện, bản sửa, kết quả mô phỏng, kết quả test máy thật, status công bố. Mã ổn định V5.3.2 gốc luôn để trong `reference/`. Không tuyên bố chạy xong FFmpeg = hoàn thành sản phẩm.


## CẬP NHẬT 09/12/2026 – MÔ PHỎNG MỞ RỘNG
Đã chạy lại 21 unit test, 7 phân tích cú pháp, 5 đầu ra MV/Timeline/Choice, 2 Collection 12 MV (encode cuối từ các đoạn chuẩn hóa cũ), 2 đầu ra từ MP3/MP4 gốc anh cung cấp; tất cả xuất đạt H.264/AAC 30fps và bitrate 9,5–10,5 Mbps trên FFmpeg Linux 7.1.5. KHÔNG có APK, SDK/Gradle/Emulator, MediaStore Android chưa kiểm chứng. Đã xác định rủi ro 15 video input đồng thời khi lặp MV gốc 10s đến bài 274s và giới hạn 120 phân cảnh.
Chi tiết: SIMULATION_EXTENDED_2026-12-09.md.


## 2026-12-09 – Chuẩn bị build APK kiểm thử Android 10
- `minSdk 29` đã xác nhận từ `app/build.gradle` (Android 10), ABI `arm64-v8a`.
- Kiểm chứng Maven Central có `io.github.pisces312:ffmpeg-kit-next:9.0.2` chứa libx264; phụ thuộc Android chưa được biên dịch/cài tại môi trường này.
- Thêm GitHub Actions workflow để có đường biên dịch Gradle trong môi trường có SDK.
- Thử tại đây: `java` và `ffmpeg` có, `gradle`, `sdkmanager`, `adb`, `android.jar` không có. **Chưa sinh APK, chưa kiểm thử điện thoại**.


## Android V2.2 – 12/12/2026
- Kế thừa toàn bộ bản sửa V2.1.
- Chỉ thay đổi layout của cửa sổ Sửa clip: Preview cố định, công cụ cuộn riêng, nút Lưu/Hủy cố định; kích thước Preview thích ứng chiều cao điện thoại.
- Đưa test cấu trúc UI/bố cục 5 cỡ máy và 4 vị trí cuộn vào GitHub Actions.
- Chưa biên dịch APK V2.2 trong phiên, chưa chạy mô phỏng Android có màn hình, chưa đạt QA trên Xiaomi.


## Android V2.3 – 12/12/2026 – X/Y + Scale video nguồn
- Nguồn: Android V2.2, không làm lại từ đầu; `reference/` Windows V5.3.2 không thay đổi.
- Phản hồi: Preview cố định tốt nhưng chưa thể dịch crop Y; muốn điều chỉnh kích thước (Scale) video gốc mà vẫn giữ mặc định hiện nay.
- Sửa: thêm Crop X/Y thanh kéo + nhập %, KÉO HÌNH / KÉO LOGO có chế độ riêng, SCALE 50–180% mặc định 100%, CĂN GIỮA X/Y, nhãn chỉ trục đang vừa khít.
- Thống nhất geometry chung cho Preview và FFmpeg (trực tiếp / chu kỳ nhanh); nhớ Y vào cấu hình, copy Clip; video ảnh preview dọc giữ đúng tỷ lệ nguồn.
- Giữ sticky preview/scroll controls, nút Lưu/Hủy, Back, bitrate cấu hình ~10Mbps, FFmpeg, logo gốc; Windows không chỉnh.
- Đã kiểm thử: `run_host_checks.sh`, `test_fixed_preview_ui.py`, `test_xy_scale_ui.py`, ảnh FFmpeg 9:16 & 16:9 X/Y khác nhau.
- Chưa kiểm thử: Android SDK APK build, kéo tay trên Xiaomi, xuất MV/âm thanh/bitrate/MediaStore.
- Việc tiếp theo: GitHub Actions build APK V2.3, cài máy thật, thử X/Y/Scale trên clip nguồn, thử xuất 1 MP4 kiểm đầu/giữa/cuối.
