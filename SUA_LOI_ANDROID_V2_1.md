# LAKESIDE MV STUDIO – Android V2.1 (bản nguồn sửa lỗi)

Ngày cập nhật: 12/12/2026.

## Ba lỗi thực tế được sửa từ APK V2.0

1. **Xuất MV thất bại: “Đọc lại file: dung lượng không khớp!”**
   - V2.0 so sánh ngay `MediaStore.Video.Media.SIZE` với dung lượng MP4 tạm khi MediaStore vẫn `IS_PENDING=1`. Trên một số thiết bị giá trị có thể chưa cập nhật.
   - V2.1: Nếu SIZE không khớp, mở lại tệp đã lưu bằng `ContentResolver`, đọc số byte **thực**, đối chiếu SHA-256 của dữ liệu ghi/đọc, rồi mới kiểm tra thời lượng và khung hình đầu. Chỉ công khai ra Gallery khi các kiểm tra đạt.
   - Nếu thực sự thiếu hoặc sai byte, vẫn báo lỗi cụ thể, không bỏ qua lỗi QA.
2. **Đổi logo rồi bấm Lưu bị báo thời gian/tốc độ không hợp lệ**
   - V2.0 hiển thị thời gian clip làm tròn rồi so trực tiếp với thời lượng chính xác.
   - V2.1 cho phép sai số làm tròn <= 0,02 giây và chặn thời gian lớn hơn nguồn thực.
3. **Logo nhảy tới nơi chạm, không kéo được**
   - V2.1 chỉ bắt đầu kéo khi chạm vùng logo (vùng bấm tối thiểu 44dp), giữ nguyên độ lệch giữa ngón tay và logo.
   - Chạm nơi khác và chạm rồi nhấc tay không làm logo nhảy. Giữ-kéo mới thay đổi tọa độ.

## Test đã thực hiện trên máy kiểm thử (không phải trên Android)

- `JAVA_SYNTAX_OK=10 source files`
- `CORE_TESTS_PASSED=21`
- `FAST_CYCLE_PAIR_AND_NAV_TESTS_PASSED=37`
- `MEDIASTORE_READBACK_TESTS_PASSED=5`
- Các test đọc lại: chỉ mục SIZE=0, SIZE không xác định, thiếu dữ liệu thật, sai checksum và số byte mong đợi khác nhau.
- Bộ nguồn Windows V5.3.2 không bị chỉnh sửa.

**Chưa có APK V2.1 được GitHub biên dịch và chưa thử trên Xiaomi.** Những lỗi UI/touch/MediaStore cần xác nhận trên điện thoại. Không coi việc các test này đạt là QA đầy đủ.

## Tạo APK

1. Giải nén ZIP. Copy **toàn bộ nội dung** vào thư mục repo GitHub Desktop `Lakeside-MV-Studio-Android`; KHÔNG đụng đến `.git` của repo.
2. GitHub Desktop: `Summary=Fix V2.1 MediaStore/logo` → `Commit to main` → `Push origin`.
3. GitHub Actions: chỉ khi chạy `Success` mới tải artifact `Lakeside-MV-Studio-Android-V2-1-debug-APK` → giải nén → `app-debug.apk`.
4. Cài đè APK V2.0 nếu chữ ký cho phép. Nếu xung đột chữ ký, cần gỡ bản cũ (sẽ mất dữ liệu chọn trong app cũ).
5. Kiểm thử: (a) chọn một MP3 + một MP4, chỉ một tỷ lệ; (b) mở Sửa, kéo logo từ chính vùng logo và Lưu; (c) xuất MP4; (d) mở Thư viện video đã xuất, mở MP4 và kiểm hình/tiếng; (e) đo dung lượng, FPS, bitrate/codec. Chỉ khi kiểm tra (d)(e) đạt mới gọi là xuất thành công.

**Nếu lỗi khác, vào nút Xem nhật ký trên hộp thoại lỗi, giữ nội dung để sửa đúng nguyên nhân.**
