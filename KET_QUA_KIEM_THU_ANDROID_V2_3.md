# Kiểm thử mô phỏng Android V2.3 – X/Y + Scale

- Phần mã: `CropGeometry.java` dùng chung giữa Preview và `FfmpegPlanner.java`.
- Logic/cú pháp: Java syntax **11/11 tệp**, Core **21/21**, Fast Cycle **37/37**, Readback Verifier unit **5/5**, Crop Geometry **11/11**.
- Kiểm tra cấu trúc sticky preview: **46/46**.
- Kiểm tra kết nối thanh X/Y, ô tọa độ, Scale, cảm ứng kéo, lưu khôi phục Y: **22/22**.
- Thử lọc ảnh FFmpeg: **6/6 ảnh xuất được** (`1080x1920`: X trái, X phải, Y trên, Y dưới; `1920x1080`: Y trên, Y dưới).
- So màu pixel: khác biệt hai vùng sau dịch X dọc 435 (tổng RGB tuyệt đối); dịch Y dọc 355; dịch Y ngang 395 — vị trí rõ ràng đã thay đổi.
- Không phải bản đã kiểm thử render/chạm trên emulator Android; **không thể coi là QA APK**.
- Chưa đo tốc độ mã hóa hoặc nghiệm thu MV đầy đủ.
