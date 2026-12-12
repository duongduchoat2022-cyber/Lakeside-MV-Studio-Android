# LAKESIDE MV STUDIO – ANDROID V2.5.1 (SỬA LỖI BIÊN DỊCH)

Ngày: 12/12/2026.

## Lỗi xác nhận từ GitHub Actions
Workflow `Revised version V2.5`, task `:app:compileDebugJavaWithJavac`:
`MainActivity.java:1084: error: variable v is already defined in method clipDialog(Clip)`.

## Nguyên nhân và cách sửa
Trong `clipDialog`, nút 9:16 đã mang tên local `v`:
`Button h=btn("16:9",...),v=btn("9:16",...);`

Đoạn mới của V2.5 khai báo lambda cùng tên:
`field.setOnFocusChangeListener((v,hasFocus)->{` (sai vì trùng biến `v`).

Đã đổi chính xác một tham số thành:
`field.setOnFocusChangeListener((focusedView,hasFocus)->{`

Không đổi cách hoạt động của bàn phím, di chuyển logo, Preview, ghép từng cặp hay xuất MV.
Đổi `versionCode` 7 → 8 và `versionName` sang 2.5.1-alpha-build-fix để phân biệt hotfix.

## Vì sao test V2.5 trước đây lọt lỗi?
Kiểm tra cú pháp `JavacTask.parse()` không thực hiện phân giải tên biến, vì vậy không phát hiện
định nghĩa trùng trong cùng phương thức. Lỗi chỉ xuất hiện ở bước biên dịch
`compileDebugJavaWithJavac`. Đã bổ sung `tests/test_v25_java_compile_regression.py`:
trích tên lambda thực trong MainActivity rồi biên dịch một mẫu Java với
biến `v` bên ngoài, buộc lỗi trùng tên phải được phát hiện trước bước Gradle.

## Kiểm thử
- Chạy lại toàn bộ host checks và các kiểm tra UI: xem `KET_QUA_KIEM_THU_V2_5_1.md`.
- Chưa có Android SDK/Gradle trong môi trường này, nên chưa biên dịch APK V2.5.1 tại đây.
- Phải kiểm tra GitHub Actions thành công và thử thật trên Xiaomi trước khi coi đã đạt QA.
- Windows V5.3.2 được giữ nguyên.

## Cập nhật bằng GitHub Desktop
Copy toàn bộ nội dung ZIP vào thư mục repo, giữ nguyên `.git`; Commit
`Fix Android V2.5.1 compile error`; Push origin. Vào Actions, khi Success tải artifact
`Lakeside-MV-Studio-Android-V2-5-1-debug-APK`, giải nén lấy `app-debug.apk`.
