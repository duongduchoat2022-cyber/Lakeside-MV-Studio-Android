# Tạo APK kiểm thử không cần cài Android Studio

**Trạng thái hiện tại:** cấu hình GitHub Actions đã được tạo nhưng CHƯA chạy và CHƯA biên dịch thành công trên runner. File APK chưa được xác nhận.

## Phần mềm yêu cầu
- Android 10 (API 29) trở lên; CPU ARM64-v8a.
- Maven Central: io.github.pisces312:ffmpeg-kit-next:9.0.2 (bản cộng đồng, chưa kiểm thử chạy trên điện thoại).
- Android Gradle Plugin 8.9.2; Gradle 8.11.1; SDK 35.

## Build qua GitHub
1. Tạo kho mã nguồn GitHub (nên chọn Private).
2. Đưa toàn bộ **nội dung thư mục dự án**, gồm `.github/workflows/build-debug-apk.yml`, vào thư mục gốc kho mã nguồn.
3. Chọn **Actions → Android debug APK (Android 10+, ARM64) → Run workflow**.
4. Đọc kết quả; chỉ khi xanh mới vào **Artifacts** tải gói `Lakeside-MV-Studio-Android10-ARM64-debug-APK`.
5. Giải nén gói để lấy `app-debug.apk`, cài trên Android 10+ ARM64 để thử.

Nếu workflow báo đỏ: lưu log và sửa lỗi theo log, đừng kết luận APK có thể cài. Sau khi cài cần thực hiện kiểm thử thực tế bộ chọn tệp, FFmpeg, giải mã, MediaStore, file Gallery, bitrate, âm thanh và Collection dài.

## Giới hạn & an toàn
- Đây là APK **debug**, chỉ thử nghiệm; không phải bản phát hành cuối cùng.
- Chưa có Foreground Service để bảo đảm tác vụ xuất video dài khi khóa màn hình.
- Bản FFmpeg tích hợp libx264 được gắn GPLv3+; cần xem xét nghĩa vụ mã nguồn/giấy phép khi phân phối.
- Giữ lại LAKESIDE MV STUDIO V5.3.2 Windows đang chạy tốt, không thay thế bằng Alpha.
- Ghi nhận Android minSdk=29 là điều kiện cài đặt **theo mã**, chưa phải kết quả kiểm thử thiết bị thật.
