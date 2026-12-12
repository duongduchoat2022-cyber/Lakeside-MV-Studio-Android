# KIỂM THỬ ANDROID V2.5.3 – CHẨN ĐOÁN NÚT BACK

## Nguồn và lỗi thực tế
- Tiếp tục từ bản V2.5.2 mà người dùng đã thử trên Xiaomi.
- Thực tế: chỉ menu **Ghép MP3–MP4 theo từng cặp** nhận nút Back; các menu khác không nhận; vuốt Back vẫn hoạt động.
- Mã V2.5.2 dùng `back.setOnClickListener(clicked -> navigateBack())` chung cho các trang, không có cơ sở xác định chỉ menu PAIRS chạy là do bản đồ NavigationPolicy. Lỗi có thể nằm ở đường nhận thao tác hoặc trạng thái runtime; CHƯA xác định nguyên nhân gốc trên thiết bị.
- Kiểm thử cũ chỉ kiểm chuỗi mã nguồn và quy tắc đích, **không giả lập click View Android**, nên kết luận "đã sửa" trước đây chưa được chứng minh.

## Sửa đổi
- Thêm `onToolbarBack(visibleScreen)` với trang hiển thị được bắt trực tiếp khi tạo nút, và `ToolbarNavigationPolicy.destination()` độc lập trạng thái `screen`.
- Toàn bộ thanh tiêu đề và nút Back đều có listener để tăng vùng chạm; đưa thanh tiêu đề lên trước phần cuộn.
- Từ 8 màn hình đầu: PAIRS, MUSIC, CHOICE, COLLECTION, SHORT, TIMELINE, FILES, SETTINGS => HOME.
- `onBackInvoked()`/`onBackPressed()` cùng `navigateBack()` được GIỮ NGUYÊN (vuốt không thay đổi).
- `Cài đặt → TỰ KIỂM TRA NÚT BACK CỦA 8 MENU`: dựng từng View trên máy Android, gọi `performClick()` nút thật, xác nhận kết quả về HOME; hiển thị bảng đạt/chưa đạt. Thử programmatic click trên máy thật vẫn khác thao tác tay nên phải thử cả hai.
- Trước khi xuất hiện lỗi, V2.5.1 đã được người dùng xác nhận xuất MV 2:18 trong ~30 giây, 175 MB, hình/tiếng/logo đúng. Không tự suy rằng V2.5.3 đã đạt QA video.

## Kết quả kiểm tra tại máy phát triển
- `bash tests/run_host_checks.sh` – PASS: cú pháp Java 14 tệp, Core 21, FastCycle 37, Readback 5, Crop 11, Pair 17, SourceManagement 13, Navigation policy 9, ToolbarBack destination 10.
- `python3 -S tests/test_fixed_preview_ui.py` – PASS 46.
- `python3 -S tests/test_xy_scale_ui.py` – PASS 22.
- `python3 -S tests/test_pair_selection_ui.py` – PASS 15.
- `python3 -S tests/test_logo_keyboard_ui.py` – PASS 28.
- `python3 -S tests/test_v25_java_compile_regression.py` – PASS.
- `python3 -S tests/test_v253_toolbar_back_ui.py` – PASS 22.
- `FfmpegExecutor.java`, `FfmpegPlanner.java`, `PhoneStorage.java`, `PairingPolicy.java`, `NavigationPolicy.java` có SHA-256 y hệt bản V2.5.2.

## Chưa thực hiện – không được gọi "đã đạt"
- Chưa có Android SDK/Gradle trong môi trường này nên chưa thể xác nhận APK V2.5.3 build.
- Chưa chạy Android test bằng sự kiện Touch thật trên Xiaomi.
- Chưa xác minh ngón tay bấm Back ở 8 menu, từng nút có nhận `onClick` không.
- Chưa kiểm đầu ra MV sau cập nhật.

## Nghiệm thu bắt buộc trên Xiaomi
1. Cài APK V2.5.3, vào Cài đặt → Tự kiểm tra nút Back của 8 menu; yêu cầu 8/8.
2. Quay về màn hình chính. Lần lượt vào cả 8 menu rồi BẤM TAY ❮ Quay lại, yêu cầu về HOME ở mỗi menu.
3. Vuốt Back vẫn hoạt động như V2.5.2.
4. Xóa MP3 / MP4 từng file & xóa toàn bộ, không xóa file gốc.
5. Dựng một cặp 16:9, đảm bảo file lưu/đọc lại & QA hình tiếng.

Nếu 8/8 self-test đạt nhưng bấm bằng tay còn lỗi: lỗi liên quan hit-test / chồng lớp / thiết bị, cần ảnh/quay màn hình và logcat, không được tuyên bố đã hoàn tất.
