# Hướng làm game của ta

Dựa trên [hồ sơ nghiên cứu](01-nghien-cuu-defilade.md). Đây là đề xuất, chưa có code nào được viết.

## 1. Ràng buộc: máy đang dùng

| | Máy này | Defilade tối thiểu |
|---|---|---|
| CPU | i3-8145U, 2 nhân | i5-6500, 4 nhân |
| RAM | 8 GB | 8 GB |
| GPU | Intel UHD 620, dùng chung RAM | GTX 1650 4 GB |
| Ổ đĩa trống | 36 GB | 10 GB |

Máy yếu hơn mức tối thiểu của Defilade, nên không thể sao chép cách render của họ. Mục tiêu đề xuất: **720p, 30 FPS, 60 lính và 6 xe cùng lúc trên máy này**. Đây là mục tiêu cần đo ở mốc M0, chưa phải cam kết.

## 2. Giữ gì, đổi gì

**Giữ tinh thần**: isometric 3D trực giao, lính tự nấp và cứu nhau, đất nhớ mọi vết tích, hậu cần thật, nhà mở mái và phá được.

**Phải là của ta**: tên game, tên phe, bản đồ, model, giao diện, âm thanh, lời thoại. Phong cách và luật chơi thì học được, còn asset, tên và logo của Defilade thì không dùng.

## 3. Công nghệ

| Phần | Chọn | Lý do |
|---|---|---|
| Engine | Godot 4.8 bản thường | Nhẹ, miễn phí, cùng họ engine với Defilade |
| Renderer | So Compatibility với Mobile ở M0 | GPU tích hợp, cần đo mới biết |
| Logic nặng | GDScript trước, chuyển sang Rust chỗ nào đo thấy chậm | Máy đã có Rust |
| Model, animation | Blender 5.3 chạy bằng script Python | Đã cài, tôi làm được không cần thao tác tay |
| VFX | Mô phỏng và render trong Blender thành flipbook | Giống cách Defilade, lúc chơi rất rẻ |
| Âm thanh | Tổng hợp bằng Python | Không cần nguồn ngoài |

### Các quyết định để chạy được trên máy yếu

1. **Tách mô phỏng khỏi hình ảnh.** AI nghĩ 5-10 lần mỗi giây và chia lượt, hình ảnh nội suy ở giữa.
2. **Lính vẽ theo lô**, animation nướng vào texture thay vì xương chạy trên CPU.
3. **Một mặt trời, một bản đồ bóng.** Bóng dài là linh hồn của phong cách nên phải giữ, cắt thứ khác trước.
4. **Vết tích vẽ vào một texture mặt đất** (hố, vết xe, máu), không tạo hàng nghìn decal.
5. **Nhà làm từ module** (tấm tường, sàn, mái). Mỗi tấm có máu riêng. Trúng đạn thì đổi sang tấm vỡ. Mất đủ tấm đỡ thì tầng đó sập.
6. **Điểm nấp tính sẵn** từ tường, góc và cửa sổ. Khi tấm tường vỡ, chỉ tính lại quanh chỗ đó.
7. Hiệu ứng mờ tilt-shift để tùy chọn, mặc định tắt.

## 4. Mốc

Mỗi mốc phải chạy được và có tiêu chí đo.

| Mốc | Nội dung | Xong khi |
|---|---|---|
| **M0** Đo sức máy | Camera isometric, mặt đất, 60 lính khối đơn giản đi lại, bóng, một tòa nhà | Có số FPS thật và chọn được renderer |
| **M1** Lát cắt hình ảnh | Một góc phố tuyết đẹp hoàn chỉnh: 1 chung cư, 2 nhà, xe, cây, lính, một vụ nổ | Đặt cạnh ảnh tham chiếu thấy cùng họ phong cách, vẫn đủ FPS |
| **M2** Lính biết nấp | Chọn, ra lệnh, tìm đường, nấp, áp chế, bắn, chết | Hai tiểu đội tự đánh hợp lý, không ai đứng kẹt |
| **M3** Phá hủy và cứu thương | Lỗ tường, sập tầng, hố đạn, kéo và chữa đồng đội | Lính dùng lỗ tường mới làm lối vào |
| **M4** RTS đầy đủ | Supply bằng xe tải, FOB, nhà lính, xưởng, cờ, xe tăng, tướng AI | Chơi trọn một trận skirmish có thắng thua |
| **M5** Mở rộng | Phe thứ hai, hào tự vẽ, sa mạc, âm thanh, menu, lưu game | Có bản để người khác chơi thử |

**Để sau hoặc bỏ**: multiplayer, hầm ngầm, máy bay, nuke, sinh bản đồ ngẫu nhiên. Defilade đã làm những thứ này, nhưng chúng không quyết định game có hay hay không.

## 5. Chỗ tôi làm được và chỗ sẽ thua

| Phần | Đánh giá thẳng |
|---|---|
| Logic, AI, UI, công cụ | Làm được tốt |
| Nhà, xe, đạo cụ | Làm được. Góc nhìn xa che bớt chi tiết |
| Lính | Đủ đẹp ở zoom thường, kém khi zoom sát |
| Animation | **Rủi ro lớn nhất.** Họ dùng mocap, tôi dựng tay bằng script nên sẽ cứng hơn. Lối thoát: thêm dữ liệu mocap miễn phí, nếu bạn chấp nhận dùng nguồn ngoài |
| Vụ nổ | Làm được, nhưng mô phỏng trên CPU 2 nhân sẽ chậm |
| Âm thanh súng | Tổng hợp nghe kém bản thu thật |
| Giọng lính | Không có diễn viên. Dùng chữ nổi hoặc giọng máy |
| Cân bằng, độ vui | Cần bạn chơi thử và phản hồi |
