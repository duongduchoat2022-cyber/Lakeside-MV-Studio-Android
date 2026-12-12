# Kiểm thử Android V2.5.4 – 12/12/2026

## Kết quả chạy trong phiên
- `bash tests/run_host_checks.sh`: PASS (các bài Java host/core/navigation).
- `python3 -S tests/test_fixed_preview_ui.py`: PASS 46 kiểm tra bố cục Preview mô hình.
- `python3 -S tests/test_xy_scale_ui.py`: PASS 22 kiểm tra mã và bố cục X/Y/Scale.
- `python3 -S tests/test_pair_selection_ui.py`: PASS 15 điều kiện cấu trúc chọn cặp.
- `python3 -S tests/test_logo_keyboard_ui.py`: PASS 28 kiểm tra logo và bàn phím mô hình.
- `python3 -S tests/test_v25_java_compile_regression.py`: PASS kiểm tra hồi quy lỗi trùng biến lambda.
- `python3 -S tests/test_v253_toolbar_back_ui.py`: PASS 22 điều kiện điều hướng/xóa nguồn, kiểm tra source.
- `python3 -S tests/test_v254_statusbar_labels_ui.py`: PASS 28 điều kiện hệ thống status bar, vùng chạm và nút tự giãn.
- Đã kiểm tra đường mã hóa video `FfmpegExecutor.java`, lưu `PhoneStorage.java` không thay đổi.

## Cái chưa được kiểm thử
Không có Android SDK, Android emulator hoặc thiết bị Xiaomi ở phiên này. **Không có APK V2.5.4 đã biên dịch; không thể xác nhận thật rằng bấm Back một lần nhận ngay.** Kiểm thử thực tế cần:
1. Chạm Back đúng 1 lần ở từng màn hình: Ghép cặp, Dựng một MV, Một MP3–N MV, Shorts, Chỉnh clip, Nối MV, Thư viện, Cài đặt. Vuốt Back phải giữ như V2.5.3.
2. Không còn đồng hồ, biểu tượng pin nằm phía sau nút Back.
3. Xem đủ chữ MV + Shorts, Chỉ MV, Chỉ Shorts; Sửa hình/logo; điều khiển Preview 16:9/9:16/Chỉnh hình; tên MV dài.
4. Thử tăng cỡ chữ Android; nếu chữ tràn, gửi ảnh kèm kích thước màn hình.
5. Đảm bảo xuất 1 cặp -> 1 MP4 vẫn nhanh và QA dung lượng/hình/tiếng như V2.5.1.
