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
