# KẾT QUẢ KIỂM THỬ NGUỒN ANDROID V2.2

Ngày: 12/12/2026.

## Kiểm thử thực hiện trong phiên

Lệnh `bash tests/run_host_checks.sh` → exit 0.

```text
JAVA_SYNTAX_OK=10 source files.
CORE_TESTS_PASSED=21
FAST_CYCLE_PAIR_AND_NAV_TESTS_PASSED=37
MEDIASTORE_READBACK_TESTS_PASSED=5
LƯU Ý: đây chỉ là kiểm tra cú pháp/lõi Java ở máy host, chưa build APK.
```

Lệnh `python3 -S tests/test_fixed_preview_ui.py` → exit 0.

```text
PASS Root vertical layout
PASS Dedicated sticky preview panel
PASS Preview is a direct fixed-height root child
PASS Video image belongs to sticky panel
PASS Frame selector stays with preview
PASS Aspect-ratio controls stay with preview
PASS Edit controls belong to scroll content
PASS Only scroll area consumes remaining height
PASS Preview image is NOT in scrolling content
PASS Crop and zoom move in scrolling area
PASS Logo controls and speed move in scrolling area
PASS Dialog uses new two-zone layout
PASS Native Save button stays in dialog footer
PASS Dialog viewport has explicit height
PASS Keyboard resizes the scroll viewport
PASS Logo retains drag-only touch handling
PASS Existing editing and save behavior retained
PASS Five real source frames still loaded asynchronously
PASS Preview adapts to phone height
PASS Compact phone: scroll controls have at least 90dp visible (102dp)
PASS Compact phone: scroll offset 0 does not displace preview
PASS Compact phone: scroll offset 80 does not displace preview
PASS Compact phone: scroll offset 300 does not displace preview
PASS Compact phone: scroll offset 1000 does not displace preview
PASS Small phone: scroll controls have at least 90dp visible (108dp)
PASS Small phone: scroll offset 0 does not displace preview
PASS Small phone: scroll offset 80 does not displace preview
PASS Small phone: scroll offset 300 does not displace preview
PASS Small phone: scroll offset 1000 does not displace preview
PASS Typical phone: scroll controls have at least 90dp visible (173dp)
PASS Typical phone: scroll offset 0 does not displace preview
PASS Typical phone: scroll offset 80 does not displace preview
PASS Typical phone: scroll offset 300 does not displace preview
PASS Typical phone: scroll offset 1000 does not displace preview
PASS Tall phone: scroll controls have at least 90dp visible (238dp)
PASS Tall phone: scroll offset 0 does not displace preview
PASS Tall phone: scroll offset 80 does not displace preview
PASS Tall phone: scroll offset 300 does not displace preview
PASS Tall phone: scroll offset 1000 does not displace preview
PASS Large phone: scroll controls have at least 90dp visible (303dp)
PASS Large phone: scroll offset 0 does not displace preview
PASS Large phone: scroll offset 80 does not displace preview
PASS Large phone: scroll offset 300 does not displace preview
PASS Large phone: scroll offset 1000 does not displace preview
PASS V2.2 versionCode increased
PASS Artifact named V2.2
PREVIEW_UI_HOST_CHECKS_PASSED=46
NOT VERIFIED: real touch/scroll/IME rendering on an Android device.
```

Đối chiếu byte nguồn V2.1/V2.2:
- Bộ lập kế hoạch/lõi FFmpeg: **không sửa đổi**.
- FfmpegExecutor.java: **không sửa đổi**.
- PhoneStorage.java: **không sửa đổi**, giữ bản sửa lưu/đọc lại của V2.1.
- File BAT Windows V5.3.2 làm mẫu: **không sửa đổi**.

## Phạm vi kiểm được

- Cấu trúc hai vùng layout trong source, Preview nằm ngoài ScrollView.
- Giới hạn chiều cao cửa sổ, kích thước tương ứng 640/700/800/900/1000dp (mô hình).
- Mô phỏng 4 vị trí cuộn phần công cụ; tọa độ Preview trong mô hình không đổi.
- Có nút Lưu ở footer; có xử lý sự kiện kéo logo và nạp 5 khung hình.
- Các phép kiểm tra lõi/ghép cặp/navigation, media storage mô phỏng thuộc bộ V2.1 vẫn chạy đạt.

## Chưa làm được trong phiên

- Chưa có môi trường Android SDK/Gradle và emulator để dựng, chạm, cuộn, bật bàn phím trên máy Android.
- Chưa biên dịch APK V2.2; chưa chạy và xuất MV trên điện thoại Xiaomi của anh.
- Chưa chứng minh dữ liệu MediaStore/bitrate/đọc lại video hoạt động trên Xiaomi.

**Không được xem kết quả host là đã qua QA thiết bị Android.**
