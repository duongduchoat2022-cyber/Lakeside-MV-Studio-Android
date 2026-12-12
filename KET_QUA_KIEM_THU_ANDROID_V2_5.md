# Báo cáo kiểm thử nguồn Android V2.5 – 12/12/2026

## Đã kiểm tra trên máy phát triển (không phải điện thoại)

- Chạy `bash tests/run_host_checks.sh` (Java cú pháp, logic lõi FFmpeg, CropGeometry, lựa chọn cặp, quy tắc lưu video).
- Chạy `python3 -S tests/test_fixed_preview_ui.py`: Preview cố định và vùng cuộn độc lập.
- Chạy `python3 -S tests/test_xy_scale_ui.py`: X, Y, Scale và dữ liệu lưu.
- Chạy `python3 -S tests/test_pair_selection_ui.py`: chọn cặp riêng và lệnh xuất chỉ các cặp đã chọn.
- Chạy `python3 -S tests/test_logo_keyboard_ui.py`: mô hình chọn/kéo logo, tọa độ X/Y theo độ dịch của ngón tay, điều khiển IME, tự cuộn ô nhập, khôi phục Preview. 28 hợp đồng kiểm tra đạt.

## Giới hạn bắt buộc phân biệt

Không có Android SDK/emulator và không có quyền điều khiển Xiaomi ở phiên này. Chưa biên dịch APK V2.5 trên GitHub Actions, chưa có kết quả thao tác bàn phím thật hoặc xác nhận xuất MP4 qua APK. Bản nguồn phải qua build GitHub và kiểm thử trực tiếp.

## Test Android cần thực hiện sau khi cài APK

1. Chọn logo PNG và clip nguồn, mở Sửa, xem đủ 5 mốc hình; thử chạm logo kéo đúng hướng và không nhảy.
2. Chọn CHỈNH LOGO, rê từ giữa Preview trong cả 16:9/9:16; nhìn tọa độ X/Y thay đổi.
3. Cuộn xuống logo X/Y, chạm ô Y (gần cuối danh sách), bàn phím số hiện, ô Y vẫn nhìn thấy và nhập được. Đóng bàn phím, Preview trở lại cỡ ban đầu.
4. Lưu và mở lại clip, thông số X/Y vẫn đúng.
5. Dựng thử một MV, xác minh có MP4 trong Gallery, kiểm bitrate video, audio và hình/tiếng. Nếu lỗi cần thu log chính xác.
