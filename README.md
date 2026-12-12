# LAKESIDE MV STUDIO – ANDROID V2.3 (SOURCE)

Phiên bản Android thử nghiệm, tiếp tục từ V2.2 đã làm Preview cố định. **Windows V5.3.2 được giữ nguyên.**

## Cách dùng chức năng mới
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
