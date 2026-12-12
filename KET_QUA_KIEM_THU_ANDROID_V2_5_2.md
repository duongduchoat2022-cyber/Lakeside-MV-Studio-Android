# KIỂM THỬ ANDROID V2.5.2 – BACK + XÓA MP3/MP4

## Phạm vi
Mã nguồn phát triển từ gói **V2.5.1 đã xuất MV thành công trên Xiaomi của anh**.
Bản V2.5.2 chỉ sửa điều hướng nút Back và quản lý/xóa nguồn đầu vào;
không thay đổi đường dựng FFmpeg, logo, crop, bitrate hoặc âm thanh.

## Mô phỏng
- `bash tests/run_host_checks.sh`: cú pháp Java, Core, FastCycle,
  Readback, CropGeometry, PairSelection, SourceManagement và Navigation.
- `python3 -S tests/test_v252_back_source_ui.py`: có nút Back hoạt động
  qua `navigateBack()` tại mọi menu, thanh tiêu đề không bị cuộn,
  nút quản lý nguồn trên màn ghép cặp và các màn nhập nguồn, xác nhận
  từng/xóa hết, không đụng tệp gốc hoặc video đã xuất.
- Các bài kiểm thử V2.2–V2.5: Preview, X/Y/Scale, chọn cặp, logo/IME
  và hồi quy lỗi lambda trùng biến được chạy lại.

Bài kiểm thử Java dùng chính `SourceManagementPolicy` mà màn Android gọi:
1. Xóa MP3 thứ hai trong 3 bài không xóa MP4 thứ hai.
2. Các cặp còn lại vẫn đúng.
3. Xóa MP4 của một cặp làm cặp đó thiếu MP4, không âm thầm đổi clip.
4. Xóa hết MP3/MP4 làm trống lựa chọn và bảng ghép.
5. Điều hướng Back từ 8 màn hình về đích theo `NavigationPolicy`.

## Chưa thể xác nhận trên thiết bị thật
- Độ nhạy bấm nút Back trên Xiaomi, nhất là khi menu dài hoặc bàn phím mở.
- Khả năng xóa và ghi lại dữ liệu thực trong ứng dụng, khởi động lại vẫn đúng.
- Android SDK `:app:assembleDebug` chưa chạy ở môi trường hiện tại.
- Toàn bộ video xuất và QA bitrate/chuyển cảnh sau khi đổi nguồn.

**Không gắn nhãn APK đạt QA cho tới khi kiểm thử trên Xiaomi.**
