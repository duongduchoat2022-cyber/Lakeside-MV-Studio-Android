# Tạo APK kiểm thử LAKESIDE MV STUDIO Android V2.2 qua GitHub Actions

**V2.2 là bản mã nguồn đã chạy test host. APK mới chưa được biên dịch trong phiên này.**

Anh dùng repository đã tạo: `duongduchoat2022-cyber/Lakeside-MV-Studio-Android`.

1. Giải nén ZIP V2.2, copy **nội dung** thư mục vào repo hiện có (chỉ giữ `.git` cũ; `.github` cần cập nhật).
2. GitHub Desktop → `Summary: Android V2.2 - Fixed Preview` → **Commit to main** → **Push origin**.
3. GitHub Actions tự chạy workflow `Android debug APK (Android 10+, ARM64)`.
4. Đợi dấu xanh **Success**; vào phần **Artifacts** để tải `Lakeside-MV-Studio-Android-V2-2-debug-APK`.
5. Giải nén để lấy `app-debug.apk`. Cài cập nhật trên Android; nếu xung đột chữ ký debug, cần gỡ bản cũ (có thể mất dữ liệu app).
6. Kiểm tra Preview đứng yên khi cuộn vùng chỉnh sửa, nút Lưu cố định, kéo logo, Back, rồi thử xuất **1 MV** và kiểm file ở Gallery.

Workflow chạy `tests/run_host_checks.sh` + `tests/test_fixed_preview_ui.py` trước bước Gradle build.
GitHub Actions xanh chỉ là **đạt biên dịch**, không xác nhận hành vi Android/QA video.
Nếu lỗi HTTP 429 khi tải Maven, có thể chạy `Re-run failed jobs` trước khi sửa code.

Công nghệ: Android 10/API29+, ARM64-v8a, Gradle 8.11.1, SDK35, JDK17, thư viện FFmpegKitNext 9.0.2 có thành phần GPLv3+.


## Android V2.3
Workflow artifact sẽ có tên `Lakeside-MV-Studio-Android-V2-3-debug-APK`.
Giữ nguyên thư mục `.git` cũ; copy/ghi đè `.github`, `app`, các file Gradle/tests, Commit/Push, vào GitHub Actions.
Lưu ý: GitHub build xanh chỉ chứng minh APK biên dịch xong, không chứng minh thao tác chạm hoặc xuất MV trên máy Xiaomi.
