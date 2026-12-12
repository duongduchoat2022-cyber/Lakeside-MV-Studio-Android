# LAKESIDE MV STUDIO – Android V2.5.4: Nút Back và chữ bị cắt

Ngày sửa: 12/12/2026. Xuất phát từ phản hồi người dùng về màn hình "Ghép theo lựa chọn" của bản V2.5.3.

## Quan sát và nguyên nhân có cơ sở

- Ảnh người dùng cho thấy đồng hồ/thanh trạng thái Android lấn phía sau nút Quay lại. `targetSdk=35` nhưng mã V2.5.3 không xử lý `WindowInsets` vùng status/nav bar, nên **một phần thanh đầu trang nằm trong vùng hệ thống**. Đây là lỗi bố cục được xác định. Việc chỉ một menu nhận Back ngay còn menu khác phải chạm nhiều lần **chưa xác định được nguyên nhân duy nhất** nếu không ghi dấu ACTION_DOWN, ACTION_UP, CLICK khi chạm thật.
- `addHalf()` ép chiều cao **48dp cố định**, ngay cả khi ba nút cùng hàng buộc chữ "MV + Shorts" xuống hai dòng. Chữ bị cắt trong ảnh.
- Cùng nguy cơ cắt chữ: hàng ba nút **Sửa hình / logo + Lên + Xuống** trong Ghép từng cặp; ba nút **16:9, 9:16, Chỉnh hình** trong Preview; tên MV dài kẹp cạnh ba nút điều khiển trong Collection. Các nút hành động dùng chiều cao cố định 52dp cũng có nguy cơ khi người dùng tăng cỡ chữ Android.

## Bản sửa V2.5.4

1. Với Android 15+ (SDK 35+), đặt padding theo system bar insets trên root, tách nút Back ra khỏi thanh trạng thái hệ thống. Giữ nguyên điều hướng vuốt đang tốt.
2. Nút Back riêng cao tối thiểu 60dp, không đặt listener trùng lên toàn thanh tiêu đề. Ghi log **Back TOUCH DOWN / UP**, **Toolbar Back tapped**, và thời lượng `render` theo ms để phân biệt touch bị mất với UI đang bận; việc đánh giá cần log thiết bị.
3. `addHalf`/`action` dùng `WRAP_CONTENT`, tối thiểu 52dp, cho phép hiện nhiều dòng thay vì cắt.
4. Màn **Một MP3 – Nhiều MV**: "MV + Shorts" thành nút nguyên hàng; "Chỉ MV" và "Chỉ Shorts" một hàng bên dưới.
5. Ghép từng cặp: "Sửa hình / logo" nguyên hàng; Lên và Xuống bên dưới.
6. Collection: tên file MV nguyên hàng; nút Lên/Xuống/Xóa bên dưới.
7. Preview: nút 16:9 / 9:16 / Chỉnh hình trong hàng có chiều cao tự giãn, chữ không bị cắt.
8. Đổi nhãn kiểm tra nội bộ Back để nói rõ `performClick()` **chỉ kiểm tra luồng lệnh**, không xác nhận cảm ứng. Sửa kiểm thử theo nguyên tắc này.
9. Không thay đổi **FfmpegExecutor**, **PhoneStorage**, xử lý X/Y, Scale, Logo, chọn cặp, quản lý nguồn; giữ Windows V5.3.2 nguyên trạng.

## Kết quả và giới hạn

- Chạy bộ test Java + tests Python của V2.5.3; bổ sung `tests/test_v254_statusbar_labels_ui.py` kiểm tra cả hai lỗi.
- Kiểm tra bố cục dạng mô hình với màn 320/360/393/420 dp và font scale 1.0/1.15/1.35/1.5; **không phải ảnh render Android thật**.
- Chưa có Android SDK/emulator trong phiên này. **Chưa build APK V2.5.4 và chưa chạy kiểm thử cảm ứng trên Xiaomi.**
- Cần kiểm tra thật: bấm Back một lần trên cả 8 menu, thử chạm nửa trên/nửa dưới nút; không bấm nhiều lần; các nhãn đều đọc được khi chọn font mặc định và font to. Tự kiểm tra Back 8/8 trên máy **không đủ** chứng minh vùng chạm tốt.
