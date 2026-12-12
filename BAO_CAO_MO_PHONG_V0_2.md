# KẾT QUẢ MÔ PHỎNG ANDROID V0.2 – 11/12/2026

**Phân biệt:** Đây là mã nguồn đã chỉnh và kiểm thử trên máy Linux với Java/FFmpeg; **CHƯA phải APK đã biên dịch/cài/chạy trên Xiaomi**. Không có Android SDK và thiết bị Android trong môi trường kiểm thử này.

## Các nguồn đối chiếu
- Windows V5.3.2 nguyên bản: SHA-256 `51e13918d53993e983ebba6f20c5530164b09cf860b092e01af81d527b40b7d0`, lưu trong `reference/`.
- Android V0.1 Alpha đã cài trên máy người dùng, ảnh chụp và các lỗi người dùng phản ánh.
- Logo PNG gốc Lakeside được giữ nguyên; không tạo logo thay thế.

## Kiểm thử mã
- `CoreTests`: **21/21** đạt.
- `FastCycleTests`: **37/37** đạt. Nội dung: 0,5×, kích thước 16:9/9:16, xfade chu kỳ đầu/cuối, nguồn MP3 gốc, video stream copy, Shorts, logo, cặp không trùng/không thiếu, hành vi Back dự kiến.
- Phân tích cú pháp Java: **9/9 file** đạt.
- **CHƯA kiểm tra biên dịch Gradle/Android SDK, Android gesture thực, Java API linking, MediaStore thực**.

## Mô phỏng xuất MP4 thật bằng FFmpeg trên Linux
Nguồn kiểm thử: video tổng hợp 320×180 và nhạc sine tổng hợp 440/880Hz, không phải 12 MP4/MP3 thực của anh. Video kết quả xuất thật Full HD và kiểm `ffprobe`.

| Chế độ | Độ phân giải | Dài (giây) | Video Mbps | QA cơ bản |
|---|---:|---:|---:|---|
| Dựng 1 MV ngang | 1920×1080 | 16.067 | 9.7 | PASS |
| Dựng 1 MV dọc | 1080×1920 | 16.067 | 9.742 | PASS |
| Một MP3 + 2 MP4 | 1920×1080 | 16.067 | 9.765 | PASS |
| Ghép cặp 02 (MP3 riêng) | 1920×1080 | 16.067 | 9.765 | PASS |
| Tạo Shorts dọc | 1080×1920 | 5.067 | 9.773 | PASS |
| Collection 2 MV | 1920×1080 | 7.0 | 9.765 | PASS |
| Shorts dựng trực tiếp 1 lượt | 1080×1920 | 5.0 | 9.742 | PASS |

- Cả **7/7** tệp MP4 mô phỏng đạt kiểm tra cơ bản: H.264, yuv420p, 30fps CFR, AAC 2 kênh, video bitrate 9,5–10,5 Mbps.
- **18/18** điểm kiểm tra hình/tiếng tại đầu–giữa–cuối của 6 tệp ở lần kiểm tra đầu tiên giải mã được; tệp Shorts trực tiếp thêm sau đó đã được kiểm tra bằng ffprobe.
- Ghép cặp âm thanh: cặp thử 01 dùng tone **440 Hz**, cặp 02 dùng tone **880 Hz**; phép phân tích đầu ra xác minh đúng tần số từng cặp.
- Collection 2 MV: chạy đúng chuỗi chuẩn hóa → cắt đoạn → xfade/acrossfade → ráp Collection cuối, thời lượng 7,00 giây, H.264/AAC, 9,765 Mbps.
- Phần render nhanh thử ở 1920×1080: tạo chu kỳ hình khoảng **2,33 giây**, ghép/lặp với nhạc 16 giây khoảng **0,47 giây** trên máy kiểm thử; đây **không phải thời gian dự kiến trên Xiaomi**.

## Ma trận từng chức năng
| Chức năng người dùng | Trong mã V0.2 | Mô phỏng xác nhận | Việc còn phải kiểm trên Android |
|---|---|---|---|
| Ghép cặp nhiều MP3↔MP4 (mục đầu) | Bảng từng hàng, đổi MP4, đổi thứ tự, xác nhận, chặn sai số/trùng | PairingPolicy 37 test có phần ghép cặp; 2 bài nhạc thử khác nhau xuất được | Picker thực, bảng trên màn hình, xuất 12/24 file và MediaStore |
| Dựng một MV từ 1 MP3 + N clip | Có | Đã xuất 1+1 và 1+2 clip, H264/AAC đạt | Chuỗi video 10s thực, crop nhân vật, khớp nhạc |
| Một MP3 → nhiều MV độc lập | Có | Cùng MP3 thử dùng cho nhiều file xuất | Thao tác chọn nhiều clip và lưu nhiều file |
| Shorts tự động | Có cả cũ và đường mã hóa 1 lượt khi clip đủ dài | Đã xuất Shorts 5s có và không dùng loop, đạt ffprobe | Kiểm tìm đoạn nổi bật, chọn 15/20/30s |
| Collection nối nhiều MV | Còn nguyên chức năng staged | Đã nối 2 MV kèm hình overlay, H264/AAC đạt | Nối 12 MV thực, âm thanh/cảnh, thời gian dự kiến |
| Cắt clip, tốc độ 0,5×, zoom, crop | Có | Test planner: 0,5×, vị trí crop tĩnh/khung ngang dọc | Preview nhân vật thực đầu–giữa–cuối, chỉnh cảm ứng |
| Preview logo/crop | Có 5 mốc thời gian, đổi 2 tỷ lệ, kéo logo trên hình | Kiểm cú pháp mã và logo PNG gốc; video host có overlay | Xác minh hiển thị Android, logo che kín watermark Gemini |
| Back nút và vuốt | Nút 124×56dp, onBackPressed cũ và OnBackInvokedCallback API 33+ | Test logic quay lại 4/4 | Phải bấm và vuốt thật trên Xiaomi |
| % tiến độ, ETA, hủy | Mã đọc thời gian thống kê FFmpeg, ETA ước lượng, nút hủy | Kiểm cú pháp; host chứng minh FFmpeg xử lý đầu ra | Cần quan sát cập nhật %, ETA, hủy tác vụ thực |
| Thư viện/MediaStore | Giữ mô-đun cũ | Kiểm cú pháp; **chưa thử Android** | Chính là lỗi hai lần xuất thất bại ở V0.1, chưa xác nhận đã hết |

## Lưu ý nghiêm ngặt
- Không được gọi bản V0.2 là “hoàn thành”, “APK chạy được” hoặc “đã sửa dứt điểm lỗi xuất” trước khi **build APK + chạy trên Xiaomi + xuất file thật + kiểm QA và xem video Gallery**.
- Tối ưu chu kỳ là giải pháp giữ H.264 10Mbps và giảm số lần mã hóa. Với đoạn Shorts ngắn hơn chu kỳ, mã tự chọn dựng trực tiếp một lượt để tránh xử lý thừa.
- Bản Windows V5.3.2 không bị thay đổi.
