# LAKESIDE MV STUDIO – Android V2.5.1 (sửa lỗi biên dịch)

**Bản V2.5.1 sửa lỗi GitHub Actions `variable v is already defined` trong `MainActivity.java:1084`.**
Không thay đổi chức năng logo, bàn phím, Preview, chọn cặp hay mã Windows V5.3.2.
Xem `HOTFIX_ANDROID_V2_5_1.md` và `KET_QUA_KIEM_THU_V2_5_1.md`.

**Trạng thái:** Nguồn đã sửa và kiểm tra trên máy host; **chưa có APK V2.5.1 được xác minh**.
Để tạo APK, copy nội dung gói này vào repo GitHub (giữ `.git`), Commit/Push,
GitHub Actions chạy và tải artifact `Lakeside-MV-Studio-Android-V2-5-1-debug-APK`.

---
## Nội dung/ lịch sử V2.5 giữ nguyên

# LAKESIDE MV STUDIO – Android V2.5 (MÃ NGUỒN THỬ NGHIỆM)

Ngày cập nhật: 12/12/2026. Tiếp tục trực tiếp từ mã Android V2.4, KHÔNG thay đổi Windows V5.3.2.

## Sửa trực tiếp theo phản hồi trên Xiaomi

1. **Chạm vào logo trong Preview**: logo được chọn (viền vàng) và kéo bằng ngón tay; không cần mở bảng số.
2. **Chế độ CHỈNH LOGO**: cho phép kéo trên bất kỳ điểm nào trong Preview để điều khiển logo nhỏ/ở góc. Khi đặt ngón tay xuống logo KHÔNG nhảy; chỉ di chuyển theo độ dịch khi kéo.
3. **Ba ô logo dễ nhìn**: kích thước, X, Y nằm trên ba dòng có nhãn.
4. **Khi bật bàn phím số**: cửa sổ chỉnh sửa đổi chiều cao theo IME, Preview thu nhỏ tạm nhưng vẫn ở phía trên; phần công cụ tự cuộn đưa ô đang nhập lên vùng nhìn thấy. Khi tắt bàn phím Preview trở về kích cỡ bình thường.
5. **Giữ Preview cố định khi cuộn bình thường**, giữ X/Y/Scale cho hình gốc và cặp MP3–MP4 được chọn như các phiên bản trước.
6. Workflow GitHub Actions chạy thêm `tests/test_logo_keyboard_ui.py`, xuất artifact `Lakeside-MV-Studio-Android-V2-5-debug-APK`.

## Trạng thái kiểm chứng

Đã kiểm thử cú pháp và logic trên máy host cùng mô hình kéo logo/cửa sổ bàn phím, xem `KET_QUA_KIEM_THU_ANDROID_V2_5.md`. **Chưa có APK V2.5 build hoặc kiểm thử trực tiếp trên Xiaomi tại thời điểm giao source.** Các kiểm tra cấu trúc KHÔNG chứng minh bàn phím Xiaomi hiện đúng; phải cài APK rồi chạm/kéo và nhập số thật.

## Cách tạo APK mới

Giải nén file ZIP, sao chép nội dung vào root repository `Lakeside-MV-Studio-Android` (không chạm `.git`), GitHub Desktop Commit `Android V2.5 - Logo drag and keyboard` rồi Push origin; vào Actions, đợi build Success, tải `Lakeside-MV-Studio-Android-V2-5-debug-APK`, giải nén ZIP để lấy `app-debug.apk`.

## Lịch sử bản V2.4 trở về trước

# LAKESIDE MV STUDIO – ANDROID V2.4 (MÃ NGUỒN THỬ NGHIỆM)

**Yêu cầu bắt buộc người dùng đã chốt từ đầu:** Chọn xuất **một cặp, vài cặp hoặc tất cả** trong chế độ ghép MP3–MP4 hàng loạt. V2.3 còn thiếu; V2.4 sửa giao diện, bước xác nhận và tác vụ FFmpeg.

## Sử dụng chức năng chọn cặp V2.4

1. Vào **① GHÉP MP3 – MP4 THEO TỪNG CẶP**, nạp MP3/MP4.
2. Tích **XUẤT CẶP 01**; bỏ tích các cặp không muốn xuất. Có **CHỌN TẤT CẢ** và **BỎ CHỌN TẤT CẢ**.
3. Xem ngay **Đã chọn x/n cặp · Dự kiến y MV**. Muốn 1 file: chọn 1 cặp và 1 tỷ lệ 16:9 **hoặc** 9:16.
4. Bấm **KIỂM TRA CẶP ĐÃ CHỌN & XUẤT MV**, kiểm lại tên chỉ các cặp đã tích và xác nhận.

Cặp bỏ chọn không tạo tác vụ FFmpeg. Chỉ kiểm tra tính hợp lệ và trùng MP4 giữa những cặp đã tích; cặp bỏ tích được phép chưa ghép xong. Lựa chọn được lưu theo MP3, nên đổi thứ tự không chọn nhầm. Bản nâng cấp từ V2.3 mặc định tích mọi cặp như trước.

## Chức năng giữ nguyên

- Preview cố định khi cuộn; nút Back/vuốt Back; crop X/Y, Scale 50–180%, zoom mặc định 100%, kéo hình/logo.
- Tốc độ hình 0,5× mặc định; âm thanh từ MP3 gốc; 16:9/9:16; dựng một MV, nhiều MV, Shorts, Collection.
- Có tiến độ/ETA, nhật ký; QA file và MediaStore (cần kiểm chứng trên điện thoại thật).
- **Windows V5.3.2 không thay đổi**, file tham chiếu ở `reference/` giữ nguyên.

## Kết quả và giới hạn

Đã chạy kiểm thử lõi/cú pháp Java, kiểm tra logic 3 cặp → chọn 1/2/3 và không chọn cặp; kiểm tra wiring UI → chọn cặp → vòng lặp xuất; kiểm tra giao diện Preview và crop X/Y/Scale. Chi tiết ở `KET_QUA_KIEM_THU_ANDROID_V2_4.md`.

**Chưa chạy APK V2.4 trên Xiaomi và chưa xác nhận xuất MP4 thật.** GitHub Actions và QA điện thoại bắt buộc trước khi coi là hoàn thành.

## Lịch sử chức năng V2.3


Mở phần **Sửa** của clip → Preview ở trên không cuộn đi.
Ở dưới có:
- **X** và **Y**: thanh kéo 0–100% + ô nhập %.
- **Scale hình video gốc**: 50–180%; mặc định **100% như cũ**.
- Nút **Căn giữa X/Y**.
- Trong vùng Preview có nút chọn **KÉO HÌNH / KÉO LOGO**. Chỉ thao tác kéo mới thay đổi vị trí.
- Chọn mốc khung hình và tỷ lệ 16:9 / 9:16 để xem lại bố cục.
- Nhấn **LƯU CHỈNH SỬA**. Tọa độ crop tĩnh, không pan theo thời gian.

**Chú ý:** Nguồn 16:9 vào khung 9:16 với Scale 100% đã vừa khít chiều cao, nên Y sẽ không dịch cho tới khi tăng Scale trên 100% (hoặc giảm xuống dưới 100% với nền mờ).

## Trạng thái QA
- Kiểm thử cú pháp/lõi Java + UI cấu trúc và FFmpeg ảnh thử đã đạt theo báo cáo V2.3.
- **Chưa có APK V2.3 được build trong môi trường phiên này và chưa kiểm thử trên Android thực.**
- Phải xuất thành công MP4 có hình/tiếng/bitrate đúng và lưu được trên Xiaomi trước khi coi tính năng đạt QA.
- Ghi nhận lỗi cũ: APK V2.0 thất bại ở MediaStore; V2.1 sửa kiểm tra đọc lại, V2.2 giữ Preview cố định, V2.3 thêm X/Y và Scale. Các sửa này cần xác minh trên máy thật.

Hướng dẫn kỹ thuật: `SUA_GIAO_DIEN_ANDROID_V2_3.md`.
Build qua GitHub Actions: xem `GITHUB_ACTIONS_APK.md`.
