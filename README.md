# LAKESIDE MV STUDIO – ANDROID V2.5.2 (SOURCE / THỬ NGHIỆM)

Phiên bản này kế thừa nguyên vẹn phần dựng MV/FFmpeg đã chạy thực tế ở V2.5.1.
**Không chỉnh sửa phần mềm Windows V5.3.2.**

## V2.5.2 – Hai nhóm lỗi đã sửa trong mã

**A. Nút ❮ Quay lại:** Nút điều hướng riêng, lớn, được đặt ở thanh tiêu đề
cố định ngoài vùng cuộn, áp dụng cho mọi màn hình: Ghép từng cặp, Dựng một MV,
Một MP3 – Nhiều MV, Nối Collection, Shorts, Chỉnh sửa clip, Thư viện, Cài đặt.
Nút gọi cùng `navigateBack()` với cử chỉ Back của Android. Cử chỉ vuốt đang
hoạt động ở V2.5.1 được giữ nguyên; không thay đổi callback `onBackInvoked()`.

**B. Xóa file nguồn MP3/MP4:** Ở ngay dưới các nút NẠP/THÊM, có nút
**QUẢN LÝ / XÓA MP3, MP4**. Mở danh sách để xóa từng MP3, từng MP4,
xóa toàn bộ MP3, toàn bộ MP4 hoặc xóa cả hai danh sách. Từng thao tác có hộp
xác nhận. Khi xóa bài MP3, cặp ghép và trạng thái tích chọn liên quan được
xóa; khi xóa clip MP4, các cặp dùng clip đó chuyển thành "CHƯA GHÉP MP4",
**không tự gán clip khác để tránh nhầm**. Các chế độ dùng chung nguồn đều có
nút quản lý; không cần quay sang "Dựng một MV" mới xóa được.

**An toàn:** Chỉ xóa bản sao đã nhập trong thư mục `getExternalFilesDir(...)/work/source`
mà ứng dụng sở hữu. Không xóa MP3/MP4 gốc trong máy, không xóa MV đã xuất
và không xóa logo. Không được xóa nguồn trong khi đang xuất MV.

## Chức năng giữ nguyên
- Chọn xuất 1/vài/tất cả cặp, bảng xác nhận trước khi xuất.
- Preview cố định, X/Y/Scale 50–180%, tốc độ mặc định 0,5×, kéo hình/logo.
- Bàn phím không che ô tọa độ, nút lưu chỉnh sửa.
- Video H.264 1920×1080/1080×1920, 30fps, video ~10Mbps, AAC stereo 256kbps.
- Dựng một MV, Một MP3–Nhiều MV, Shorts, Collection; tiến độ/ETA và MediaStore.

## Kiểm thử và giới hạn
Mô phỏng trên máy host: Java core, logic chọn cặp, xóa nguồn, các đích
Back, cấu trúc UI, cuộn Preview và bàn phím, và kiểm tra cú pháp.
**Chưa biên dịch APK V2.5.2 bằng Android SDK trong phiên này và chưa
kiểm tra nút Back/xóa file trên Xiaomi thật.** Chỉ xác nhận đạt sau khi
GitHub Actions tạo APK và thử trên điện thoại anh.

Trạng thái thực nghiệm đã biết từ người dùng: **V2.5.1 đã xuất thành công
1 MV dài 2:18, mất khoảng 30 giây, file 175MB**, hình/tiếng/logo đủ
theo xác nhận. Không coi điều này là QA cho V2.5.2.

## Cách biên dịch APK
Giải nén ZIP vào thư mục repository `Lakeside-MV-Studio-Android`
(giữ nguyên `.git`), dùng GitHub Desktop **Commit to main → Push origin**.
GitHub Actions workflow **Android debug APK (Android 10+, ARM64)** tạo
artifact `Lakeside-MV-Studio-Android-V2-5-2-debug-APK` khi build thành công.
Giải nén artifact để lấy `app-debug.apk`.

Đọc `KET_QUA_KIEM_THU_ANDROID_V2_5_2.md` và `PROJECT_HISTORY_AND_QA.md`
trước khi nâng cấp tiếp.
