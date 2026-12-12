# LAKESIDE MV STUDIO – ANDROID V0.2 ALPHA (SOURCE / MÔ PHỎNG)

Ngày cập nhật: 11/12/2026.

## Mục tiêu
Chuyển đúng tính năng của **Windows V5.3.2** lên Android, giao diện tiếng Việt đơn giản:
1. **Ghép MP3 ↔ MP4 theo từng cặp** – chức năng chính, hiển thị từng cặp, đổi MP4, sắp thứ tự, xác nhận rồi mới xuất.
2. Dựng một MV với một bài MP3 và một/nhiều MP4.
3. Một MP3 tạo nhiều MV độc lập.
4. Nối MV Collection (chuyển cảnh cả hình lẫn tiếng).
5. Shorts; chỉnh clip (Start/End, 0.5× mặc định, crop cố định, zoom, logo).
6. Thư viện và kiểm tra FFmpeg.

### Sửa các lỗi đã được báo từ APK V0.1
- Nút **❮ Quay lại** tăng kích thước 124 × 56 dp, Android 13+ dùng `OnBackInvokedCallback` cho cử chỉ vuốt, Android 10–12 dùng `onBackPressed`.
- Ghép theo từng cặp giờ nằm đầu giao diện, không còn tự dùng clip cuối nếu số MP3/MP4 lệch.
- **Preview** dùng 5 khung hình từ clip thực; xem riêng 16:9/9:16, kéo trực tiếp logo, đổi crop và zoom trước khi áp dụng.
- Hiển thị tốc độ 0.5×; không giảm tốc âm thanh MP3.
- Tiến độ lấy từ **thống kê FFmpeg**, có ETA *ước tính*, trạng thái, hủy xuất có xác nhận, nhật ký lỗi dễ xem.
- Đường xuất MV mới: dựng **một chu kỳ chuyển cảnh khép kín** rồi lặp stream video H.264, ghép AAC từ MP3 gốc mà không mã hóa video lại hết chiều dài ca khúc. Khi MV ngắn hơn chu kỳ, chọn mã hóa trực tiếp một lượt.
- Chuẩn nguồn ngang/dọc Full HD, H264 yuv420p 30fps CBR ~10Mbps, AAC stereo 256kbps; QA và lưu MediaStore vẫn bắt buộc.

## Trạng thái thực tế
**ĐÂY LÀ BẢN NGUỒN, KHÔNG PHẢI APK ĐÃ KIỂM THỬ TRÊN ĐIỆN THOẠI.**

Đã chạy thử Java + FFmpeg trên Linux: 58/58 phép kiểm tra lõi/chính sách đạt, 9/9 file Java qua phân tích cú pháp, 7/7 MP4 mô phỏng đạt QA cơ bản. Chưa có Android SDK/Gradle builder và không có quyền truy cập máy Android ở môi trường này. Android Build qua GitHub Actions và thử trực tiếp trên Xiaomi vẫn là bước bắt buộc trước khi nói “hoàn thành”.

Chi tiết: `BAO_CAO_MO_PHONG_V0_2.md` và `TEST_RESULTS_HOST_V0_2.json`.

## Build APK bằng repo GitHub hiện có
Repo đã tạo trước đây: `Lakeside-MV-Studio-Android`.
- Thay mã trong repo bằng **nội dung** gói nguồn này ở root (giữ nguyên `.github`).
- Commit/Push trên GitHub Desktop; GitHub Actions chạy `Android debug APK`.
- Workflow đã đổi `android-actions/setup-android@v4` để sửa lỗi SDK action cũ.
- Chỉ sau khi build thành công mới có `app-debug.apk`; phải cài thử và kiểm tra mọi chức năng trước khi dùng thật.

Không được coi “GitHub Actions Success” là đã QA trên Android.

## Lưu ý
- File BAT Windows nằm trong `reference/` được giữ nguyên SHA-256 `51e13918d53993e983ebba6f20c5530164b09cf860b092e01af81d527b40b7d0`.
- Dùng đúng logo Lakeside PNG gốc trong `reference/`; không vẽ logo khác.
- Tốc độ mã hóa thử nghiệm không phải hiệu năng đo trên điện thoại.
- Nguồn video đầu vào thử nghiệm là clip tổng hợp, không phải 12 MP4 gốc; che watermark và bố cục nhân vật phải kiểm trên từng clip thật.
- Thư viện FFmpegKitNext 9.0.2 dùng GPL, xem xét nghĩa vụ cung cấp mã nguồn khi phát hành APK.

## Không sửa Windows
Windows V5.3.2 chưa chỉnh sửa hoặc ghi đè.
