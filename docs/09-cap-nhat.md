# Tự cập nhật và phát hành

## Người chơi thấy gì
Mở game có mạng, góc dưới phải menu báo bản mới, tự tải khoảng 41 MB ở nền rồi hiện nút "Mở lại để cập nhật". Không bấm thì lần mở sau game tự đổi. Tắt tự tải ở Cài đặt > Tự tải bản mới. Tiến trình chơi nằm ở `%APPDATA%`, không bị đụng tới. Không có mạng thì game chạy như thường.

Chỉ file `.exe` đã đóng gói mới tự cập nhật. Chạy từ mã nguồn (`Choi game.bat`) và bản web thì không.

## Phát hành bản mới
`bash tools/phat_hanh.sh 1.2.0` ghi số phiên bản vào `upd.gd`, lưu và đẩy tag `v1.2.0`. GitHub Actions (`.github/workflows/phat-hanh.yml`) đóng gói rồi đăng bốn file:

| File | Cho ai |
|---|---|
| `Salient.zip` | người mới tải lần đầu |
| `Salient.pck` | bộ tự cập nhật: dữ liệu và mã game |
| `Salient-may-chu.tar.gz` | máy chủ web trên VPS, tự tải về (`server/chay.js`) |
| `ban.json` | số phiên bản, phiên bản engine, dung lượng, mã băm SHA-256 |

**Kho phải để công khai** thì máy người chơi mới tải được. Không nhét khóa truy cập kho riêng vào game, vì ai có file `.exe` cũng lấy ra được.

## Cách hoạt động (`upd.gd`)
1. Hỏi `releases/latest/download/ban.json`, so số phiên bản với `Upd.N`.
2. Tải `Salient.pck` vào `user://`, kiểm SHA-256.
3. Ghép phần engine của file `.exe` đang chạy với gói mới thành `Salient.moi`.
4. Khi bấm nút hoặc mở lần sau: `Salient.exe` đổi tên thành `.cu`, `.moi` thành `Salient.exe`, mở bản mới, xóa `.cu`. Đường dẫn giữ nguyên nên Windows không hỏi lại tường lửa.

Hỏng ở bước nào thì bản cũ vẫn nguyên. Đổi phiên bản Godot thì `eng` khác nhau, game sẽ mời tải cả gói thay vì tự ghép.

Thử cục bộ: đặt `SALIENT_UPD=http://127.0.0.1:cổng/` trỏ tới thư mục có `ban.json` và `Salient.pck`.
