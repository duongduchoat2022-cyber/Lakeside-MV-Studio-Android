# Nhật ký V2.2 – Preview cố định

## Lỗi thực tế của V2.0/V2.1
Trong `MainActivity.clipDialog`, toàn bộ `ImageView` Preview cùng với các trường chỉnh sửa được đặt trong *cùng một* `ScrollView`. Khi cuộn xuống mục logo ở cuối, Preview biến mất khỏi màn hình.

## Sửa tận gốc
- Chuyển `ImageView`, chọn mốc 5 khung hình và nút 16:9/9:16 vào `previewPanel` cố định.
- Chuyển duy nhất phần tham số (`l`) vào `scroll`, với `LayoutParams(-1, 0, 1f)` để cuộn trong chiều cao còn lại.
- `AlertDialog.setView(root)`, giới hạn cửa sổ cao 92% màn hình, giữ nút Lưu/Hủy native của hộp thoại ở chân.
- Tính chiều cao Preview theo máy; trên điện thoại cao giữ tối đa 270dp; trên máy thấp 140dp để tránh che phần công cụ.
- Cho phép `SOFT_INPUT_ADJUST_RESIZE` khi bàn phím số mở.
- Giữ nguyên callback khung hình, logo drag-only và lưu clip của V2.1; giữ nguyên mọi bộ lập kế hoạch/mã hóa và Windows V5.3.2.

## Vì sao mô phỏng trước vẫn lọt lỗi?
Các kiểm tra cũ chạy mô hình dữ liệu, cú pháp và FFmpeg trên máy Linux; KHÔNG chạy hộp thoại Android, thao tác ngón tay hoặc MediaStore thật. Do đó không phát hiện lỗi bố cục khi cuộn hay các chênh lệch thư viện Android thực tế. Đợt này thêm test giám sát cấu trúc layout và nhiều kích cỡ màn hình vào GitHub Actions nhưng vẫn cần QA trực tiếp trên điện thoại.

## Tự kiểm tra
```bash
bash tests/run_host_checks.sh
python3 -S tests/test_fixed_preview_ui.py
```

## Giới hạn
Không có Android SDK/emulator tại môi trường thử nghiệm hiện tại; việc test UI là mô hình giả lập bố cục, không phải chạy Android. GitHub Success chỉ chứng minh APK biên dịch được, không chứng minh thao tác cuộn hoặc xuất MV trên Xiaomi đã đạt.
