# LAKESIDE MV STUDIO – Android V2.3: X/Y & SCALE HÌNH GỐC

## Những thay đổi đã thực hiện trong mã nguồn
1. **X (ngang)**: thanh kéo 0–100%, ô nhập %, và kéo ngón tay ngay trên preview.
2. **Y (dọc)**: thanh kéo 0–100%, ô nhập %, và kéo ngón tay ngay trên preview.
3. **SCALE VIDEO GỐC**: thanh kéo và ô nhập 50–180%; **100% là mặc định cũ** (aspect-fill). Không đổi tốc độ video/MP3 do Scale.
4. **Căn giữa X/Y**: đưa cả hai về 50%.
5. **Chế độ kéo riêng biệt** trên vùng preview: `KÉO HÌNH` / `KÉO LOGO`. Thao tác chạm xuống không nhảy vị trí; chỉ di chuyển khi rê tay.
6. **Preview không cuộn mất**: giữ cấu trúc Preview cố định phía trên, chỉ công cụ ở dưới cuộn; Lưu/Hủy cố định.
7. **Preview và xuất cùng phép tính** `CropGeometry.calculate()`: tránh tình trạng thấy bố cục một kiểu nhưng MP4 ra kiểu khác. Cả FFmpeg dựng trực tiếp và bộ dựng chu kỳ nhanh sử dụng class mới.
8. **Nhớ tọa độ Y** trong cấu hình và lúc copy clip. Tệp cấu hình cũ không có Y sẽ mặc định ở giữa (50%).
9. **Giảm tạo Bitmap khi kéo Preview**: tái sử dụng bitmap cùng kích thước để giảm cấp phát bộ nhớ; đọc khung hình mẫu giữ đúng tỷ lệ nguồn, kể cả video dọc.
10. VersionCode 5; artifact GitHub `Lakeside-MV-Studio-Android-V2-3-debug-APK`.

## Hiểu đúng hành vi X/Y và Scale
- Scale 100%: hình lấp đầy khung (đúng mặc định trước đây). Với nguồn 16:9 xuất 9:16, hình **không dư chiều cao**, nên Y không dịch được. X vẫn dịch được.
- Scale >100%: phóng to hình; cả X và Y có vùng dịch (tùy nguồn). Có thể crop bằng cách kéo.
- Scale <100%: thu nhỏ hình trên **nền mờ**; hình có thể được dời trong vùng trống.
- Vị trí là **tĩnh trong toàn clip / mọi chu kỳ lặp**: không tracking, không tự pan.
- X/Y là phần trăm chuẩn hóa 0..100 của vùng dịch khả dụng, **không phải tọa độ pixel nguồn**.
- Nếu một trục đang khít thì nhãn báo `X/Y đang vừa khít`.

## Những gì đã kiểm thử trong môi trường phát triển
- `tests/run_host_checks.sh`: Java syntax 11 tệp, Core 21, Fast Cycle 37, MediaStore readback unit 5, geometry 11 (tổng logic 74).
- `tests/test_fixed_preview_ui.py`: 46 kiểm tra bố cục mô hình 5 cỡ màn hình.
- `tests/test_xy_scale_ui.py`: 22 kiểm tra cấu trúc/wiring (chưa phải test chạm thật).
- FFmpeg hệ thống xuất thử **6 ảnh PNG 1080x1920 / 1920x1080** từ nguồn tổng hợp ở các vị trí X/Y khác nhau. So sánh mẫu màu phát hiện hình đã chuyển đúng X/Y; chỉ là smoke test filter, **không phải QA một MV đầy đủ**.

## Chưa được xác minh
- Không có Android SDK trong môi trường phiên này => **chưa biên dịch được APK ở đây**.
- Chưa chạy tương tác chạm/kéo trên thiết bị Xiaomi, chưa kiểm tra thời gian phản hồi thực tế.
- Chưa xuất MV full-length với 10 Mbps, MP3, logo thực qua APK V2.3; chất lượng phải kiểm tra lại theo V1.
- Nền mờ trong Preview là minh họa gần đúng, bản video thật dùng `gblur`.
- Bản Windows V5.3.2 vẫn giữ nguyên, không chỉnh sửa.

## Cách build
Giải nén mã nguồn V2.3 vào repo GitHub Desktop **giữ nguyên `.git`**, Commit `Android V2.3 XY Scale` → Push origin → Actions → tải artifact khi xanh. Nếu gặp HTTP 429 trong quá trình tải thư viện, cần xem log và Re-run failed jobs; không mặc định lỗi mã nguồn.
