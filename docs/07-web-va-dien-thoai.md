# Bản web, điện thoại và chơi chung

## Cấu trúc
- `server/may_chu.js` (Node, không cần thư viện): phát file web và chuyển tin giữa hai người chơi, tất cả qua một cổng TCP. Trận do máy chủ phòng tính.
- `relay.gd` thay ENet bằng WebSocket khi chơi qua máy chủ web. Phần còn lại của `net.gd` dùng chung cho LAN, VPN và web.
- `touch.gd` lo thao tác ngón tay, `sach.gd` là sách hướng dẫn. Cách đưa lên VPS: `server/HUONG-DAN-VPS.md`.

## Vì sao từng đứng hình khi vào và ra trận
Đo bằng Edge trên UHD 620, trình duyệt chưa có bộ nhớ đệm:

| | Trước | Sau |
|---|---|---|
| Biên dịch shader lần mở đầu | khoảng 104 giây | khoảng 7 đến 11 giây |
| Vào trận ở bản đồ mới | không đo riêng, người chơi báo gần một phút | khoảng 3 giây |
| Về menu, hoặc vào lại bản đồ vừa chơi | như trên | khoảng 1 giây |

1. Godot biên dịch sẵn cho mỗi shader một bản có đủ mọi loại đèn. Trên Windows mỗi bản mất 5 đến 12 giây, và game không vẽ bằng bản nào trong số đó. Trang web (`server/khuon/index.html`) bỏ các loại đèn khỏi đúng những bản này trước khi trình duyệt biên dịch.
2. Đổi màn làm shader bị giải phóng rồi biên dịch lại. `MB.sh()` giữ chúng suốt phiên chơi. **Shader mới phải nạp qua `MB.sh()`.**
3. `Town.MEM` nhớ nhà, đường, nước của 4 bản đồ gần nhất (2 trên máy cảm ứng). Ảnh và âm thanh chỉ giải nén một lần.
4. Có màn chờ chuyển động bằng CSS, nên vẫn chạy khi luồng chính bận.

Đo lại: thêm `?do=1` vào địa chỉ rồi xem console.

## Mượt hơn trong trận (bản 1.2.1)
Đo bằng Edge trên UHD 620, cửa sổ 1600×820, màn 21: từ khoảng 15 đến 20 khung/giây lên khoảng 28 đến 30. Phần giao tranh nặng nhất chưa đo lại sau thay đổi cuối.

1. Giao diện tốn nhất, khoảng 25 ms mỗi khung. `Hud.tach()` tách nó làm hai lớp: bảng điều khiển vẽ vào một tấm ảnh, chỉ vẽ lại 8 lần mỗi giây hoặc khi có thao tác; phần bám theo quân vẽ mọi khung. Chỉ bật trên web và máy cảm ứng, thử trên máy tính bằng `TACH=1`.
2. Vòng tròn, đường nét vẽ từ một tấm mẫu chung (`cir`, `arc_`, `lin`, `pln`, `pol`, `rec`). Đừng gọi thẳng `draw_arc` hay `draw_polyline` trong giao diện.
3. Lưới đường xe tính lại rải ra nhiều khung khi nhà sập, trước đó dồn một khung gây khựng 0,2 đến 0,3 giây.
4. Khói lửa ngoài màn hình không vẽ. Lính ngoài màn hình cập nhật cách khung, thử trên máy tính bằng `NHE=1`.

Đo lại: `?do=1&thu=20` vào thẳng màn 21 và in số đo mỗi 4 giây.

## Riêng cho điện thoại
- Trang Cài đặt có bản nút to (`Hud._set_touch`), bỏ cột phím.
- Đường hầm tạm của Cloudflare (`cloudflared tunnel --url http://127.0.0.1:8080`) chạy được: tên miền mới có thể mất vài phút mới phân giải được, và đổi tên mỗi lần mở lại. Bản br bị bỏ, trình duyệt nhận bản gzip 9,6 MB.
- Chế độ hai người có nút "Chỉ chỗ" thay phím Z.
- Độ nét màn hình giới hạn 2x để nhẹ máy. Màn hình không tự tắt khi chơi (cần https). Trình duyệt thu hồi bộ nhớ đồ họa thì hiện nút tải lại.
- iPhone không cho trang web toàn màn hình: trang tải nhắc thêm vào màn hình chính.

## Còn thiếu
- Chưa thử trên điện thoại thật, iPhone, VPS thật và Cloudflare Tunnel thật.
- Lần đầu phải tải khoảng 23 MB. Hình động của sách (14 MB, `sach.pck`) chỉ tải khi mở sách.
