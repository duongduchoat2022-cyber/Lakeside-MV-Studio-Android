# V2.5.3 – LỖI BẮT BUỘC KIỂM CHỨNG TRÊN MÁY THẬT

- [x] Mã toolbar Back gọi listener theo từng màn hình thay vì trạng thái chung.
- [x] Thêm thao tác tự kiểm tra `performClick` trên điện thoại từ Cài đặt.
- [x] Giữ cử chỉ vuốt Back hiện hoạt động tốt (không sửa).
- [x] Giữ quản lý/xóa nguồn MP3 MP4 từ V2.5.2.
- [ ] GitHub Actions build APK V2.5.3.
- [ ] BẤM TAY Back ở cả 8 màn hình trên Xiaomi, mỗi màn hình phải về HOME.
- [ ] Chạy nút tự kiểm tra Back trong Cài đặt, đọc số đạt 8/8.
- [ ] Xóa MP3/MP4 theo từng file và toàn bộ, xác nhận file gốc không bị ảnh hưởng.
- [ ] Xuất 1 cặp, kiểm MP4 đã lưu mở được, đủ hình/tiếng/logo, bitrate.

**Bài kiểm tra trên máy host không thay thế được các ô chưa xác nhận trên Xiaomi.**

---

# BỔ SUNG BẮT BUỘC V2.5.2

- [x] Sửa mã nút ❮ Quay lại thành thanh cố định, có trên đủ các menu.
- [x] Giữ nguyên vuốt Back theo yêu cầu, không tự sửa callback hệ thống.
- [x] Quản lý / xóa MP3 và MP4 tại màn hình Ghép từng cặp và nơi nạp.
- [x] Xóa từng file, toàn MP3, toàn MP4, hoặc toàn bộ hai loại; có xác nhận.
- [x] Xóa MP4 không tự chuyển cặp sang MP4 khác.
- [x] Xóa chỉ bản sao trong app, không xóa nguồn thật / MV đã xuất.
- [ ] **Kiểm tra trên Xiaomi**: Back bấm được ở mọi menu, không mất dữ liệu.
- [ ] **Kiểm tra trên Xiaomi**: xóa từng/hết, nạp lại và ghép cặp chính xác.
- [ ] **QA MV thực tế sau nâng cấp**: xuất MP4, dung lượng, bitrate, hình,
      tiếng, logo (không được suy từ lần chạy của V2.5.1).

---

# DANH SÁCH YÊU CẦU CẦN GIỮ NHẤT QUÁN – ANDROID

Mức ưu tiên: **không được xuất APK chính thức cho anh trước khi xác nhận đủ QA**.

| STT | Yêu cầu anh đã nêu | Đã lập trình V2.2 | QA thực Android |
|---|---|---|---|
| 01 | GHÉP MP3↔MP4 từng cặp là tính năng **chính** | Có, mục đầu | Chưa |
| 02 | Nạp xong được đổi MP3/MP4 cho từng cặp | Có dropdown chọn MP4 cho từng hàng MP3, đổi thứ tự cặp | Chưa |
| 03 | Bảng đối chiếu đủ cặp trước khi xuất | Có | Chưa |
| 04 | Cấm ghép thiếu/trùng, không dùng lại clip cuối | Có | Chưa |
| 05 | Nút Back **to, rõ, dễ bấm** | Có, 124×56dp | Chưa |
| 06 | Vuốt Android Back phải quay về màn trước | Có callback API33+ và fallback | Chưa |
| 07 | Khi đang xuất không tự thoát/mất tiến trình nếu Back | Có hộp thoại xác nhận hủy | Chưa |
| 08 | Tốc độ clip mặc định 0,5×, MP3 không đổi tốc độ | Có | Chưa |
| 09 | Crop tĩnh cả MV, zoom, căn giữa, tọa độ | Có | Chưa |
| 10 | Khi chỉnh crop/logo xem PREVIEW thực, nhiều mốc | Có 5 mốc; kéo logo, **preview cố định khi cuộn** | Chưa |
| 11 | Chọn riêng preview ngang/dọc | Có | Chưa |
| 12 | Logo gốc tròn che kín Gemini, không che nhân vật | Chỉ có overlay PNG; cần xem trên nguồn thật | Chưa |
| 13 | Khi xuất thấy %, thời gian đã chạy/còn lại | Có lấy statistics FFmpeg, ETA ước tính | Chưa |
| 14 | Biết lỗi chính xác và đọc được log xuất | Có dialog lỗi và xem `last_error.log` | Chưa |
| 15 | Xuất MP4 thực ra Gallery, chạy được đầu–giữa–cuối | Có MediaStore từ bản cũ; host output đạt | Chưa |
| 16 | Xuất nhanh nhất có thể, không giảm chuẩn 10Mbps | Chu kỳ lặp + streamcopy, chỉ render 1 lượt khi ngắn | Chưa benchmark Xiaomi |
| 17 | Dựng một bài một/nhiều clip, nhiều MV, Shorts, Collection | Giữ đủ | Chưa |
| 18 | 12 MP3/12 MP4 chuẩn theo bản Windows V5.3.2 | Giữ nguồn BAT nguyên | Chưa nhập bộ 12 thực |
| 19 | Bộ nhớ, dọn file tạm, kiểm bitrate đo thực | Có; cần test | Chưa |
| 20 | Windows V5.3.2 để sửa sau, không động vào | Đã giữ nguyên | Đã kiểm SHA-256 |
| 21 | **Cuộn tham số, Preview luôn cố định, nút Lưu cố định** | Đã sửa trong V2.2 và chạy mô hình bố cục | **Chưa kiểm Xiaomi** |

**Phân biệt:** lập trình xong ≠ APK build xong ≠ QA hình/tiếng trên thiết bị ≠ lưu được MV.


## Bổ sung V2.3
- [x] Có thanh X/Y, ô nhập % và chức năng kéo HÌNH trong Preview.
- [x] Có SCALE video gốc 50–180%, mặc định 100% không đổi.
- [x] Khi chọn chế độ KÉO LOGO không nhầm với kéo HÌNH; ACTION_DOWN không đổi tọa độ.
- [x] Preview cố định; các công cụ có vùng cuộn; nút Lưu/Hủy vẫn bên dưới.
- [x] Crop X/Y/Scale dùng phép tính chung Preview / FFmpeg; Y lưu/khôi phục cấu hình.
- [ ] Thử thật trên Android Xiaomi: thao tác kéo, Scale, save, restore sau khởi động.
- [ ] Xuất MV 1 cặp, đo video 9.5–10.5 Mbps, tiếng đủ, logo che watermark, thời lượng đầy đủ, Gallery đọc lại.

## V2.4 – BỔ SUNG YÊU CẦU CHƯA TỪNG ĐƯỢC HOÀN THÀNH Ở V2.3

[ ] **Trên màn hình GHÉP MP3–MP4**, tích một cặp → chỉ cặp này xuất, không chạy tất cả.
[ ] 3 cặp chọn 1 với một tỷ lệ → chỉ 1 MV; chọn 2 → 2 MV; chọn cả 3 → 3 MV.
[ ] Nếu chọn cả hai tỷ lệ, số file = 2 × số cặp tích; giao diện báo đúng.
[ ] Bỏ chọn hết phải chặn xuất, báo rõ.
[ ] Cặp bỏ chọn có thể chưa ghép đúng mà không ngăn xuất cặp đã chọn; cặp đã chọn thiếu/trùng MP4 phải chặn.
[ ] Đổi thứ tự cặp, chuyển màn hình và mở lại app không làm đổi lựa chọn.
[ ] Sau xuất, chỉ có tên và MP3/MP4 của cặp đã chọn, không lẫn file khác.
[ ] Đã xuất MV thật trên Xiaomi, QA 10Mbps/AAC, logo/crop, Gallery đọc lại được.
Tình trạng: **đã lập trình, đạt mô phỏng; chưa QA Android**.

## Bổ sung phải kiểm tra trên Android V2.5
- [ ] Chạm logo chọn (viền vàng) và kéo; tọa độ không nhảy khi `ACTION_DOWN`.
- [ ] Bật CHỈNH LOGO, vuốt ở mọi vị trí Preview đều di chuyển logo theo ngón tay.
- [ ] Bấm X/Y logo ở cuối danh sách, bàn phím bật không che ô nhập; cuộn lên đúng ô; đóng bàn phím Preview trở lại.
- [ ] Kiểm cả 16:9 và 9:16, nút Back, Lưu chỉnh sửa, và mở lại thông số vẫn còn.
- [ ] Xuất thực tế ít nhất 1 MP4, phát được đầu/giữa/cuối và lưu Gallery; test host không thay thế.


## Hai lỗi bổ sung từ ảnh Xiaomi 12/12/2026 – V2.5.4
- [ ] Bấm nút Back **một lần** ở 8 màn hình, không cần thử 5–7 lần; vùng bấm không nằm dưới đồng hồ/status bar. Đã sửa bố cục trong mã, CHƯA kiểm trên máy thật.
- [ ] Chữ **MV + Shorts**, **Sửa hình / logo**, **Chỉnh hình**, tên MV dài, và các nút Chỉ MV/Chỉ Shorts hiển thị đủ trên màn 320–420dp và font to. Host mô phỏng đạt, CHƯA kiểm trên máy thật.
