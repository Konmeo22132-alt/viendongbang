# Đưa game lên VPS NAT

VPS NAT chạy được cả trang web lẫn phần chơi mạng. Máy chủ chỉ phát file và chuyển tin giữa hai người chơi, trận đấu do máy của chủ phòng tính. Vì vậy nó cần rất ít RAM và CPU. Mọi thứ đi qua **một cổng TCP**.

## Cần có

- VPS chạy Debian hoặc Ubuntu, Node.js 18 trở lên (`node -v` để xem).
- Tệp `VienDongBang-may-chu.zip`.

## Cài

1. Chép tệp zip lên VPS, giải nén, vào thư mục `viendongbang`.
2. Chọn cổng rồi chạy `sudo sh cai_dat.sh 20123`. Số cuối là cổng bên trong VPS.
3. Kiểm tra ngay trên VPS: `curl http://127.0.0.1:20123/tinh-trang`.

## Cho bạn bè vào: chọn một trong hai cách

### Cách 1: Cloudflare Tunnel (nên dùng)

VPS tự gọi ra Cloudflare, nên không cần cổng NAT nào và có sẵn https. https giúp nút chép, toàn màn hình và cài lên màn hình chính của điện thoại hoạt động đủ.

- **Thử nhanh, không cần tên miền:** cài `cloudflared`, rồi chạy `cloudflared tunnel --url http://localhost:20123`. Nó in ra một địa chỉ `https://....trycloudflare.com`. Địa chỉ này đổi mỗi lần chạy và Cloudflare chỉ dành nó để thử.
- **Dùng lâu dài:** cần một tên miền nằm trên Cloudflare. Vào Zero Trust > Networks > Tunnels, tạo tunnel, làm theo lệnh cài trang đó đưa ra, rồi trỏ tên miền phụ tới `http://localhost:20123`.

Khi đi qua tunnel, cài bằng `sudo DIA_CHI=127.0.0.1 SAU_PROXY=1 sh cai_dat.sh 20123` để cổng không mở ra ngoài và máy chủ đếm đúng IP từng người chơi.

### Cách 2: cổng NAT của nhà cung cấp

Trong trang quản lý VPS, chuyển một cổng TCP ngoài (ví dụ 31234) vào cổng 20123. Bạn bè mở `http://IP-CHUNG:31234`. Cách này là http thường, nên trình duyệt có thể chặn chép tự động và cài lên màn hình chính.

## Chơi từ bản exe

Chơi mạng > ô **Máy chủ web** > nhập cùng địa chỉ mà bạn bè mở trên trình duyệt. Người dùng exe và người dùng web vào chung phòng được. Hai bên phải cùng phiên bản game.

## Theo dõi

- `/tinh-trang` cho biết số phòng, số người nối và RAM đang dùng.
- `journalctl -u viendongbang -n 50` xem nhật ký.
- Băng thông: mỗi trận khoảng 13 KB/giây chiều lên và chừng đó chiều xuống ở máy chủ. Mỗi người mới tải game một lần, xem dung lượng khi đóng gói.
