# CẬP NHẬT GITHUB ACTIONS – ANDROID V2.5.2

- Lấy **toàn bộ nội dung gói nguồn V2.5.2** chép vào thư mục repository
  `Lakeside-MV-Studio-Android`; **giữ nguyên `.git`**.
- GitHub Desktop: `Commit to main` → `Push origin`.
- GitHub → Actions → Workflow `Android debug APK (Android 10+, ARM64)`.
- Sau dấu tích xanh Success → mục Artifacts, tải
  `Lakeside-MV-Studio-Android-V2-5-2-debug-APK`; giải nén lấy `app-debug.apk`.
- Nếu lỗi biên dịch, đọc dòng `error:` tại bước Build.
- Nếu lỗi tải thư viện `HTTP 429`, có thể chạy lại failed jobs.
- **Không tự báo thành công khi chỉ có Source ZIP hoặc GitHub Success**.
  Phải cài và thử trên Xiaomi nút Back ở từng menu, xoá từng/hết, ghép lại,
  xuất và phát MP4 thực tế.

---

# GitHub Actions – tạo APK Android V2.4

Repository hiện có: `duongduchoat2022-cyber/Lakeside-MV-Studio-Android`.

1. Giải nén ZIP V2.4; copy **nội dung** (không copy nguyên thư mục vỏ) vào repository local, ghi đè nội dung cũ, **không xóa/thay thư mục `.git`**.
2. GitHub Desktop → Summary `Android V2.4 - Chon cap xuat` → **Commit to main** → **Push origin**.
3. Mở tab **Actions** → chọn workflow mới nhất; khi có dấu xanh **Success**, kéo đến **Artifacts**.
4. Tải `Lakeside-MV-Studio-Android-V2-4-debug-APK` (ZIP), giải nén để có `app-debug.apk`.
5. Thử cài cập nhật; nếu báo xung đột chữ ký debug, gỡ bản trước rồi cài mới (có thể mất lựa chọn trong app cũ, không xóa file nguồn riêng).
6. Trên điện thoại, nạp 3 cặp rồi chỉ tích cặp 02, chọn 16:9 và xác nhận thấy **1/3 cặp → 1 MV**. Kiểm tra xem chỉ 1 file được dựng và lưu được trong Gallery. Thử chọn 2/3 rồi 3/3; đổi thứ tự và khởi động lại để kiểm tính lưu lựa chọn.
7. Kiểm tra preview/logo/Back/X/Y/Scale, video H.264 30fps 10Mbps AAC256, âm thanh và MediaStore.

**Lưu ý:** mã nguồn đã kiểm thử host, chưa có APK V2.4 xác nhận trên Xiaomi; biên dịch Success không tương đương QA. Gặp lỗi 429 trong download Maven thì xem log trước khi chạy lại workflow.
