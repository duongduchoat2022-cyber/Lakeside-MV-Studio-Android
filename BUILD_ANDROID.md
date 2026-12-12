# Hướng dẫn build/kiểm tra ứng dụng Android – chưa thực hiện trong phiên này

Yêu cầu: Android Studio mới hỗ trợ Android Gradle Plugin 8.9.2, Android SDK platform 35, JDK 17+, Gradle 8.11.1, Android NDK nếu tự build FFmpegKitNext.

1. Giải nén thư mục project, mở thư mục gốc `LAKESIDE_MV_STUDIO_ANDROID_V0_1_PROJECT` trong Android Studio.
2. Đây là project Gradle tối thiểu **không có Gradle wrapper JAR** trong môi trường sinh mã. Nếu Android Studio không tự cấu hình, cài Gradle 8.11.1 rồi chạy `gradle wrapper --gradle-version 8.11.1` ở thư mục gốc.
3. Gradle Sync, kiểm tra dependency Android FFmpeg9 từ Maven thực sự tải được và có `libx264`, `xfade`, `acrossfade` cho `arm64-v8a`; nếu không, build AAR FFmpegKitNext riêng và đặt trong `app/libs`, sửa `dependencies`.
4. Build APK debug: `./gradlew assembleDebug` (Windows `gradlew.bat assembleDebug`); đường dẫn kỳ vọng `app/build/outputs/apk/debug/app-debug.apk`. **Đường dẫn này chỉ là kết quả dự kiến, không tồn tại trong gói giao.**
5. Cài bằng Android Studio hoặc `adb install -r app-debug.apk` lên máy Android ARM64, Android 10+.
6. Mở Cài đặt → KIỂM TRA FFmpeg; yêu cầu nhận diện libx264/overlay/xfade/acrossfade.
7. Chạy toàn bộ CHECKLIST bên dưới trước khi đưa vào sử dụng thực tế.

## QA bắt buộc trên máy thật (chưa chạy)

[ ] Cài APK, khởi động/đóng mở/đổi hướng máy, tất cả trang hoạt động, tên tiếng Việt không lỗi
[ ] Nhập 1 MP3 và 1 MP4 bằng SAF, chọn LOGO PNG gốc; tự giữ quyền file sau khi mở lại
[ ] Chỉnh Start/End, speed 0.5x; crop dọc một vị trí duy nhất, không pan; logo che kín watermark
[ ] Xuất MV ngang đầy đủ MP3 và dọc đầy đủ MP3: kiểm đầu/giữa/cuối tiếng, chuyển đoạn, thời lượng
[ ] Tạo Shorts 15s/20s/30s, gợi ý hook và chỉnh tay
[ ] Ghép theo lựa chọn: 1 MP3 × 3 MP4 => 3 MV độc lập, không nối clip ngoài ý muốn
[ ] Nối 2 rồi 12 MV: xfade/acrossfade 1s; âm thanh đúng từng file, 16:9/9:16 riêng
[ ] Ca sỹ/Thơ áp dụng tất cả, tên bài riêng, thời gian chữ mặc định10s/chỉnh tay, tiếng Việt có dấu
[ ] Từng file H.264/30fps/yuv420p/AAC stereo, bitrate video 9,5–10,5Mbps
[ ] Sau khi FFmpeg chạy xong: file thực sự nằm trong Movies/Lakeside MV Studio, xuất hiện Gallery, phát được, đọc lại được, giữ file sau khi thoát app
[ ] Ngắt/huỷ tiến trình; trường hợp thiếu file/thiếu tiếng/trộn tỷ lệ/thiếu bộ nhớ/đang xuất
[ ] Kiểm thời lượng album dài 40–60 phút, nhiệt máy, pin, app bị Android dừng, yêu cầu Foreground Service
[ ] Lập log máy thật, gắn nhãn ĐẠT QA chỉ khi tất cả đạt

Khi chưa đánh dấu được những mục trên, không gọi mã nguồn này là bản Android hoàn thiện.


## Build online không có Android Studio
Xem `GITHUB_ACTIONS_APK.md`, workflow `.github/workflows/build-debug-apk.yml`.
