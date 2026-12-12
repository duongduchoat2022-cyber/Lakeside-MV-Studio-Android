# BÁO CÁO KIỂM THỬ HOST – ANDROID V2.4

**Mục tiêu:** Lệnh xuất theo cặp phải tuân thủ ô tích; sửa lỗi yêu cầu đã bị bỏ sót trong V2.3.

## Kết quả (12/12/2026)

| Kiểm thử | Kết quả |
|---|---:|
| Phân tích cú pháp Java (bao gồm MainActivity) | 11/11 tệp |
| CoreTests | 21/21 |
| FastCycleTests gồm các quy tắc cũ | 37/37 |
| ReadbackVerifierTests (mô phỏng MediaStore) | 5/5 |
| CropGeometryTests | 11/11 |
| **PairSelectionTests** (chọn 1/2/3, không chọn, thiếu/trùng MP4, đổi thứ tự) | **17/17** |
| Preview UI cấu trúc – 5 cỡ màn hình | 46/46 |
| X/Y + Scale UI cấu trúc | 22/22 |
| **Wiring UI–Selection–Batch snapshot–Export** | **15/15** |

Bộ kiểm tra chạy `bash tests/run_host_checks.sh`, `python3 -S tests/test_fixed_preview_ui.py`, `python3 -S tests/test_xy_scale_ui.py`, `python3 -S tests/test_pair_selection_ui.py`. Cả 4 lệnh trả exit code 0.

### Đối chiếu lệnh xuất với lựa chọn

- `PairingPolicy.selectedPairs(...)` được dùng **trực tiếp trong `startExport("BATCH")`**, tạo bản sao danh sách cặp đã chọn.
- `exportInternal("BATCH", snapshot)` chỉ tạo FFmpeg Job từ snapshot, không duyệt toàn bộ danh sách MP3.
- Confirm dialog hiển thị và đếm đúng cặp đã tích; chỉ kiểm hợp lệ những cặp này; người dùng có thể bỏ tích tất cả.
- Mặc định khi cập nhật V2.3 → V2.4 là chọn tất cả; lưu lựa chọn mới theo đường dẫn MP3.

### Chưa kiểm chứng

- Chưa build APK V2.4 với Gradle/Android SDK trong môi trường này.
- Chưa chạy thử thao tác Checkbox/UI thực trên Xiaomi; chưa đo tốc độ mã hóa.
- Chưa xuất MV full-length qua Android/MediaStore; chưa hậu kiểm bitrate/audio và logo với clip người dùng.

**Không được gọi V2.4 là bản đã đạt QA trên thiết bị.**
