# Build và kiểm thử Android V2.2

## Cách dễ nhất: GitHub Actions
Xem `GITHUB_ACTIONS_APK.md`. Repo hiện tại tự biên dịch khi anh `Push origin`, không cần Android Studio trên PC.

## Nếu dùng Android Studio
Mở chính **thư mục gốc chứa `settings.gradle` và `app/`**, không mở thêm một cấp thư mục. Yêu cầu AGP 8.9.2, SDK35, JDK17, Gradle8.11.1, Android10+/ARM64.
Gói nguồn **không kèm Gradle wrapper**; với Gradle đã cài: `gradle :app:assembleDebug`.
Chỉ sau build thành công mới có `app/build/outputs/apk/debug/app-debug.apk`.

## Kiểm thử trên Android bắt buộc
- Mở **Sửa clip**, cuộn phần thông số đến cuối: Preview đứng yên, nút Lưu luôn hiện.
- Đổi 16:9/9:16, mốc 0/25/50/75/100; xem ảnh có crop/zoom/logo đúng.
- Nhấn đúng lên logo rồi kéo; chạm nơi khác không làm logo nhảy.
- Sửa logo mà không sửa thời lượng: lưu không bị báo sai start/end.
- Một MP3 + một MP4 + một tỷ lệ: xuất file thật, đọc lại trong Gallery, nghe hình/tiếng đầu–giữa–cuối.
- Kiểm ffprobe: video H264/yuv420p/CFR30, bitrate đo thật khoảng 10Mbps, AAC stereo 256kbps, duration khớp MP3.
- Kiểm ghép từng cặp, nhiều MV, Shorts, Collection, Back và cử chỉ vuốt.
- Kiểm bộ nhớ, nhiệt máy, thông báo lỗi và dung lượng sau xuất.

**Host test ≠ Android UI QA ≠ xuất MP4 đạt QA.** Không kết luận hoàn thiện cho tới khi kiểm thực tế.
