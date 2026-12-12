# LAKESIDE MV STUDIO – ANDROID V2.5.4 (mã nguồn chưa thử trên máy)

Kế thừa bản V2.5.3. **Sửa nút Back ở vùng thanh trạng thái và chữ bị cắt** trên các menu. Không thay đổi thuật toán xuất MV đã chạy tốt. Chi tiết `SUA_LOI_ANDROID_V2_5_4.md`.

**Lưu ý: mô phỏng ≠ thao tác chạm trên Xiaomi.** Cần build GitHub Actions và QA thật.

# LAKESIDE MV STUDIO – Android V2.5.3 (BẢN SỬA NÚT BACK)

**Ngày 12/12/2026.** Kế thừa chính xác mã nguồn V2.5.2 và giữ lại toàn bộ chức năng xóa nguồn MP3/MP4. **Không sửa Windows V5.3.2.**

## Phản ánh từ điện thoại Xiaomi
- Người dùng xác nhận V2.5.2: **nút Back chỉ hoạt động ở GHÉP MP3 – MP4 THEO TỪNG CẶP**; các menu khác bấm nút không quay lại.
- **Vuốt Back của hệ thống Android vẫn hoạt động tốt: KHÔNG thay đổi cơ chế vuốt.**
- Các kiểm thử V2.5.2 chỉ kiểm tra chuỗi mã Java và đích NavigationPolicy; không phát sự kiện click lên Android View thực tế. Vì thế câu khẳng định "Back hoạt động mọi menu" là **chưa được xác minh**, và kết quả thực tế đã phủ định nó.
- Mã V2.5.2 có cùng listener `navigateBack()` ở mọi nút; **chưa chứng minh được nguyên nhân chính xác vì sao chỉ PAIRS nhận lần bấm** từ báo cáo hiện có. Không được đoán là máy yếu hay người dùng bấm sai.

## Sửa mã V2.5.3
- Nút Back trên thanh tiêu đề được gắn **listener theo đúng tên màn hình đang hiển thị** (closure `target`), không phụ thuộc vào trường `screen` có thể bị cập nhật bởi tiến trình bất đồng bộ.
- Vùng chạm gồm cả nút Back và thanh tiêu đề cố định, không bị `ScrollView` cuộn đi; đặt elevation để thanh điều hướng nằm trước nội dung.
- Từ **cả tám màn hình chức năng**: PAIRS, MUSIC, CHOICE, COLLECTION, SHORT, TIMELINE, FILES, SETTINGS, nút Back chuyển trực tiếp về HOME.
- **System Back / vuốt Back không thay đổi:** vẫn gọi `navigateBack()` và chính sách `NavigationPolicy` cũ.
- Có thêm tùy chọn **Cài đặt → TỰ KIỂM TRA NÚT BACK CỦA 8 MENU**: trên điện thoại thực, tạo từng màn hình, gọi `performClick()` trên nút Back thật và kiểm tra trạng thái HOME. Chú ý: `performClick()` vẫn không chứng minh ngón tay chạm đúng hay không, cần thử thêm thao tác tay.
- Nhật ký nội bộ `Log.i("LKS_NAV", ...)` ghi nhận sự kiện nút Back đã nhận.
- Không thay đổi FfmpegExecutor, FfmpegPlanner, PhoneStorage, cơ chế xuất 0,5×/10Mbps hay logic xóa nguồn.

## Kết quả kiểm thử và giới hạn
- Kiểm tra lõi Java và nguồn giao diện đã đạt, xem `KET_QUA_KIEM_THU_ANDROID_V2_5_3.md`.
- **CHƯA BIÊN DỊCH APK V2.5.3 TRÊN GITHUB ACTIONS; CHƯA CHẠY TƯƠNG TÁC BẤM TAY TRÊN XIAOMI.**
- Không kết luận nút đã hoạt động trên điện thoại trước khi anh xác nhận đủ 8 menu.
- Tiêu chí nghiệm thu: bấm nút Back bằng ngón tay trong cả 8 menu phải về HOME; vuốt Back vẫn như V2.5.2; quản lý/xóa MP3 MP4 không bị ảnh hưởng; xuất 1 cặp phải đạt QA file thật.


---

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
