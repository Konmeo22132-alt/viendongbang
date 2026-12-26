# Defilade: hồ sơ nghiên cứu

Cập nhật 26/12/2026, theo bản game v0.1.275. Tôi chưa chơi game trực tiếp. Mọi thứ dưới đây đến từ nguồn công khai và từ việc xem ảnh, clip.

**Nhãn độ tin cậy**

| Nhãn | Nghĩa |
|---|---|
| [DEV] | Dev nói trực tiếp (phỏng vấn, trang Steam) |
| [PATCH] | Ghi chú cập nhật chính thức |
| [ẢNH] | Tôi tự thấy hoặc đo trên 10 ảnh và 7 clip chính thức trên Steam |
| [WIKI] | Wiki fan, có thể sai hoặc cũ |
| [SUY LUẬN] | Tôi suy ra, chưa ai xác nhận |

---

## 1. Bản chất của game

- RTS chiến tranh hiện đại, camera isometric kiểu cũ, một dev (RBGames), engine Godot. Early Access từ 15/12/2026, giá khoảng 19 USD. [PATCH]
- Cảm hứng: Red Alert 1, Sudden Strike 2, một số mod Arma về cứu thương. [DEV]
- **Trụ cột 1: chỉ huy, không điều khiển từng người.** Người chơi ra lệnh rộng cho tiểu đội, lính tự lo chi tiết. Vẫn can thiệp tay được khi muốn. [DEV]
- **Trụ cột 2: chiến trường nhớ mọi thứ.** Hố đạn, vết xích, dấu chân, máu, xác xe và gạch vụn đều ở lại. [ẢNH] [DEV]
- **Trụ cột 3: người lính có giá trị.** Bị thương, được cứu, lên cấp, có tên, có chân dung. [PATCH]
- **Trụ cột 4: hậu cần là vật thể thật trên bản đồ.** Xe tải chạy trên đường và có thể bị phục kích. [DEV]

### Bài học kỹ thuật quan trọng nhất

Bản đầu là 2D (nhà và địa hình là sprite, chỉ lính là 3D). Dev bỏ vì phải đặt khối vô hình giả làm vật che, phối cảnh không khớp. Game hiện tại là **3D thật, camera trực giao isometric**. Dev gọi đây là lựa chọn vì chức năng, không chỉ vì hoài niệm. [DEV]

=> Ta phải làm 3D trực giao ngay từ đầu. Cover, bắn xuyên cửa sổ, thủng tường và đổ nhà đều cần hình học thật.

---

## 2. Camera và cách trình bày

| Thuộc tính | Giá trị | Nguồn |
|---|---|---|
| Phép chiếu | Trực giao, cạnh song song không hội tụ | [DEV] [ẢNH] |
| Góc nghiêng | Khoảng 35°, tức isometric chuẩn 35,26°. Ô đất đo được khoảng 57 x 33 px, tỉ lệ 0,58 | [ẢNH] |
| Xoay | Q / E | [PATCH] |
| Zoom gần | Lính cao khoảng 1/10 màn hình, nền trước và sau mờ kiểu tilt-shift | [ẢNH] |
| Zoom xa | Cả bản đồ thành tấm bản đồ quân sự: khung giấy, lưới A-E / 1-5, vùng đỏ và xanh, đường tiền tuyến, đơn vị gộp thành biểu tượng | [ẢNH] [PATCH] |
| Rìa bản đồ | Địa hình và sông kéo dài vào sương mù cuộn | [PATCH] |

---

## 3. Phong cách hình ảnh

### 3.1 Ánh sáng

- Một mặt trời thấp, bóng đổ dài và sắc, thường dài hơn chiều cao vật. Đây là yếu tố số một tạo cảm giác "đắt tiền". [ẢNH]
- Tuyết: nắng vàng nhạt ấm, bóng xanh lam. Sa mạc: nắng cam, bóng nâu tím. Mùa thu: nắng vàng, bóng xanh ô liu. [ẢNH]
- Công trình lớn đổ bóng qua cả sân, chia khung hình thành mảng sáng và tối. [ẢNH]
- Chớp nổ cháy trắng hẳn, bloom mạnh, hắt sáng ra mặt đất. [ẢNH] [PATCH]

### 3.2 Bảng màu (ước lượng bằng mắt từ ảnh)

| Biome | Nền | Bóng | Điểm nhấn |
|---|---|---|---|
| Tuyết | `#E8E2DC` | `#7F86A0` | đất lộ `#4A3B30`, tường vàng `#C9AE77` |
| Sa mạc | `#D9A56A` | `#7A4A2C` | tường `#C99A5E`, nước `#3FC4C8`, bạt đỏ/hồng |
| Thu | `#C2A23A` | `#5A5524` | lá cam `#D98A1E`, tường xám `#B9B4A4` |

Nền luôn ít bão hòa. Màu rực chỉ dành cho lửa, đạn vạch đường, băng tay phe và bạt chợ. Nhờ vậy mắt tìm được trận đánh ngay. [SUY LUẬN]

### 3.3 Mặt đất là một lớp nội dung

- Tuyết: luống cày song song, vết bánh xe sâu có gờ, dấu chân từng bước, cỏ khô thưa. [ẢNH]
- Cát: gợn sóng gió, đường mòn, dấu chân, đá vụn trắng. [ẢNH]
- Hố đạn nhiều cỡ: lòng tối, mép đất văng không đều, chồng lên nhau. [ẢNH]
- Dev dùng shader địa hình nhiều lớp thay vì decal để giữ hố và vết xe lâu dài. [WIKI, dẫn phỏng vấn]

---

## 4. Thiết kế thành phố và bản đồ

### 4.1 Kiểu đô thị Đông Âu (tuyết, thu)

- **Khối chủ đạo**: chung cư panel 5 tầng (khrushchyovka), dài và mỏng. Thấy rõ đường ghép tấm bê tông, lưới cửa sổ đều, mái che ở mỗi cầu thang, ban công, vết nứt và ố nước. Mái có gờ, hộp thông gió, buồng thang, tuyết hoặc rêu. [ẢNH]
- **Nhà dân**: một tầng, mái dốc, cửa chớp, ống khói, kèm kho và hàng rào. Mỗi nhà một màu sơn và kiểu mái riêng. [ẢNH] [PATCH]
- **Khu công nghiệp**: nhiều nhà xưởng thép song song, mái tôn gỉ loang, toa tàu nằm giữa, giàn ống trên cao cắt chéo, silo, ống khói sọc. [ẢNH]
- **Chi tiết đời sống**: xe hơi cũ đậu lệch, cột điện gỗ, công viên có người tuyết, đống rơm. [ẢNH] [PATCH]

### 4.2 Kiểu sa mạc

- Nhà 1-2 tầng mái bằng có tường gờ (chỗ bắn tự nhiên), sân lát gạch, bồn nước, thùng, cầu thang lên mái. [ẢNH]
- Mỗi nhà nằm trong **sân có tường thấp**. Các sân nối nhau thành mê cung, nhiều tường đã sập một đoạn. [ẢNH]
- Quảng trường trống có giếng và sạp bạt màu. Kênh nước xanh ngọc và cọ ở rìa. Cụm chung cư cao làm mốc. [ẢNH]

### 4.3 Quy tắc bố cục rút ra

1. **Mọi khối bám hai trục isometric.** Mặt tường và đường phố luôn đọc được. [ẢNH]
2. **Xen kẽ đặc và rỗng.** Khối nhà lớn, rồi khoảng trống 1-2 bề rộng nhà. Khoảng trống là vùng chết phải vượt qua. [ẢNH]
3. **Ba tầng che chắn**: cao (tòa nhà), ngang ngực (tường sân, xe, rào), thấp (hố đạn, gạch vụn). [ẢNH] [SUY LUẬN]
4. **Ngoài thành phố là ruộng** ngăn bởi các hàng cây dài. Hàng cây là trục tiếp cận kín duy nhất. [ẢNH]
5. **Cứ điểm là nơi có tên và hình dáng riêng**: quảng trường làng, cụm chiến hào, nông trại. [PATCH]
6. **Đường nối mọi thứ**, vì xe tiếp tế phải chạy trên đường. [DEV]
7. Vật trang trí không xếp thẳng hàng tuyệt đối. Xe đậu lệch, bạt nghiêng. [ẢNH]

Bản đồ có bản cố định và bản sinh ngẫu nhiên (tuyết, thu, đồng cỏ, sông). Bản "Realistic Autumn V2" có ruộng, hồ, đồi, thị trấn và một thành phố. [PATCH]

---

## 5. Model và asset

### 5.1 Lính

- Tỉ lệ người thật, không phóng to đầu hay súng. Ở zoom thường chỉ cao khoảng 20-25 px trên khung 720p. [ẢNH]
- Đọc được nhờ: mũ khác màu áo, **mảng màu phe đỏ hoặc xanh ở tay và chân**, bóng dài tách khỏi nền. [ẢNH]
- Ngoại hình theo cấp: lính mới trang bị nhẹ, lính cũ đủ giáp, ống ngắm, đèn, laser. Mũ có thể văng ra. [PATCH]
- Ngụy trang theo biome: trắng cho tuyết, multicam cho phe Tây. [DEV]
- Súng nói lên vai trò: súng máy, RPG, bắn tỉa. [ẢNH]

### 5.2 Xe

- Tỉ lệ thật, chi tiết vừa phải: bánh, xích, hộp đồ, ăng-ten. Vạch màu phe nhỏ trên nóc và hông. [ẢNH]
- Có tuyết bám, lá ngụy trang. Khi nổ trở thành xác cháy đen, còn lửa và khói. [ẢNH] [PATCH]

### 5.3 Công trình

- Có **nội thất thật**: phòng, sàn gỗ, giường, cầu thang. Khi lính vào, mái và tầng trên ẩn đi, lộ mép tường đen như mặt cắt kiến trúc. [ẢNH]
- Chung cư chọn được từng tầng để xem. [PATCH]
- Nhà của phe: FOB có tường bao, xưởng thép lớn, trạm nghiên cứu có chảo quay, lều quân y. [PATCH]

### 5.4 Nguồn gốc asset của họ

Model lính và xe do người làm. Khoảng 99% animation là mocap. Một phần nhà, chữ và vài hiệu ứng có AI hỗ trợ. Nhạc do dev tự chơi. Tiếng súng thu thật. [DEV]

---

## 6. Animation

| Nhóm | Động tác | Nguồn |
|---|---|---|
| Di chuyển | chạy, đi khom, bò, lăn, lao mình, trèo tường thấp. Khi rẽ thì đầu quay trước | [PATCH] |
| Nấp | tựa tường, ló góc, nhô lên bắn, bắn mù, bắn từ thành hào | [PATCH] |
| Trúng đạn | ragdoll, văng vì nổ rồi nhặt lại súng, trúng chân thì cà nhắc | [PATCH] |
| Cứu nhau | kéo lê, vác vai, cáng hai người, ném dây kéo, băng bó, đỡ dậy | [PATCH] [ẢNH] |
| Phản xạ | né lựu đạn, ném trả lựu đạn, né drone, kẹt đạn | [PATCH] |

Lý do nó thuyết phục: **động tác luôn có nguyên nhân trong mô phỏng.** Lính ló ra vì có tường ở đó. Clip cứu bằng dây cho thấy rõ: bốn người dính góc nhà, một người ném dây, nạn nhân nằm giữa đường. [ẢNH]

---

## 7. Hiệu ứng (VFX)

Phần lớn vụ nổ và khói được **mô phỏng trước bằng công cụ hạt 3D riêng**, chỉnh theo phim nổ thật, rồi phát lại theo khung hình. [DEV] [PATCH: "explosions, smoke and fire pick each frame exactly"]

### Giải phẫu một vụ nổ lớn [ẢNH]

1. Chớp trắng cháy sáng, hắt sáng mặt đất.
2. Cầu lửa vàng cam, mép xoăn, lõi tối dần.
3. Tia đất nhọn bắn ra dạng nan quạt.
4. Mảnh vụn bay có vệt khói.
5. Cột khói nâu đen cuộn dạng súp lơ, có khối và bóng đổ riêng.
6. Vòng sóng xung kích trắng (cỡ lớn).
7. Để lại hố đạn, đất văng, bụi lơ lửng.

### Loại khác

- **Đạn vạch đường**: vệt cam đỏ ngắn, nảy khi chạm. **Rocket**: vệt khói trắng dài, đứt nhịp, lưu lại vài giây.
- **Khói màn**: trắng đặc, có hạt, mép nhìn xuyên được.
- **Đạn trúng**: tuyết bắn dạng tia trắng, cát ra bụi vàng, tường ra mảnh.
- **Nhà sập**: khói phụt ra theo từng tầng khi đổ. [PATCH]
- **Máu**: sương đỏ, vệt kéo lê dài trên tuyết. **Thời tiết**: tuyết rơi thưa.

---

## 8. Phá hủy

- RPG tạo lỗ trên tường và lính dùng lỗ đó làm lối vào. Mất đủ kết cấu đỡ thì nhà sập. [DEV]
- Cây đổ, cầu gãy rơi xuống sông và lính có thể chết đuối. [PATCH]
- Chiến hào sập khi trúng đạn lớn. [PATCH]
- Gạch vụn trở thành vật che mới. [DEV]

---

## 9. AI

### 9.1 Lính

Mỗi lính có tính hung hăng, kỷ luật, kiên nhẫn và thời gian phản ứng riêng. Đây là cây hành vi, không phải AI tạo sinh. [WIKI, dẫn bài của dev]

- Đọc hình dạng xung quanh: tường thấp thì quỳ rồi nhô lên, tường cao thì ra góc và ló ra.
- Dưới hỏa lực: **chạy tới chỗ nấp gần trước, không có mới nằm xuống**. [PATCH]
- Được lệnh đi: dùng vật che trên đường, xong đi tiếp tới đúng chỗ. [PATCH]
- Có thể từ chối chạy vào làn đạn. [DEV]
- Hết đạn dần thì bắn dè, rồi rút hoặc đầu hàng. [DEV]

### 9.2 Tiểu đội

- Chia Alpha / Bravo / Charlie, tổ này bắn cho tổ kia chạy. [ẢNH] [PATCH]
- Bài tập chiến thuật (drill): tự chọn hoặc người chơi chọn. Có đột nhập nhà, phá tường, rút lui có khói. [PATCH]
- Kế hoạch vẽ ra bằng mũi tên trên đất trước khi thực hiện. [ẢNH]

### 9.3 Tướng AI

- Chỉ biết những gì lính của nó thấy. Trinh sát, gom quân, đánh cùng lúc, đổi hướng khi thua, nhớ chỗ mất quân, bảo vệ và đánh phá xe tiếp tế, biết đầu hàng. [PATCH]
- Có nhiều "tướng" với tính cách riêng: ECHELON, DEM, GAMBIT. [PATCH]

### 9.4 Bài học từ lỗi của họ

Phần lớn bản vá sửa **chuyển trạng thái**: lính đứng kẹt, ra vào nhà liên tục, bò dậy rồi nằm xuống, chen nhau ở cầu, xe sinh ra bị kẹt. Người chơi cũng than khó hiểu vì sao đơn vị không bắn. Sau đó dev thêm chữ báo "out of range", "no line". [PATCH]

=> Mỗi quyết định của AI cần có thời gian giữ tối thiểu và một lý do hiển thị được.

---

## 10. Kinh tế, công trình, đơn vị

### 10.1 Ba nguồn lực [DEV]

- **Supply**: xe tải chở theo đường từ rìa bản đồ tới FOB. Dùng để mua mọi thứ.
- **Manpower**: hữu hạn, chiếm cờ thì hồi nhanh hơn.
- **Ammo**: cạn thì lính yếu dần.

FOB mới phải cách xa FOB cũ và tự nối đường. Càng tiến xa, đường tiếp tế càng dễ bị cắt.

### 10.2 Giá công trình [WIKI, phần lớn từ demo]

| Công trình | Supply | Vai trò |
|---|---|---|
| Outpost | 100 | 6 vị trí: chạy việc, tản thương, xạ thủ, quan sát, cối, drone |
| Lều quân y | 160 | chữa thương |
| Barracks | 170 | bộ binh |
| FOB | 210, mỗi cái sau +20% | mở vùng xây, thêm 3 xe tải |
| Research | 260 | radar, bắn tỉa, không kích |
| Helipad | 300 | máy bay |
| Factory | 340 | xe |

Các wiki lệch nhau ở một số giá, ví dụ FOB 175 hoặc 210.

### 10.3 Công sự [ẢNH, đọc trên bảng xây]

Hào 0 · dây thép gai 2 · tuyến phòng thủ 3 · mìn 4 · hầm 4 · chướng ngại chống tăng 7 · tường bê tông 11 · lưới ngụy trang 15 · C4 16 · bao cát 20 · hào xe tăng 26 · cửa hầm 26 · súng máy 34 · tháp 58 · kho 60 · IED 70 · bunker 72 · trạm xá hầm 120 · doanh trại hầm 130.

### 10.4 Bộ binh [ẢNH, đọc trên bảng tuyển quân trong clip]

| Đội | Supply | Người |
|---|---|---|
| Support | 150 | 3 |
| AT Team | 300 | 3 |
| Recon Squad | 300 | 2 |
| MANPADS Team | 320 | 2 |
| Recon Team | 350 | 4 |
| MG Team | 375 | 5 |
| Rifle Squad | 450 | 9 |
| Mortars | 450 | 4 |
| ATGM | 450 trong clip, 700 ở skirmish hiện tại | 3 |
| Sappers | 500 | 6 |
| MANPADS | 600 | 4 |
| Special Forces | 2700 | 5 |

### 10.5 Xe và máy bay [WIKI]

Gepard 274 · Bradley 808 · Leopard 2A4 1171 · Black Hawk 1236 · Apache 1490. Số chắc hơn từ bản vá: tăng chịu 3 đạn tăng phía trước hoặc 4 rocket, pháo tăng bắn bộ binh 115 m và xe 264 m, cối 250 m (trừ Frontlines). [PATCH]

### 10.6 Ba phe

| Phe | Bản sắc |
|---|---|
| West | NATO, không quân, xe cứu thương, thiết giáp tốt |
| East | Kiểu Liên Xô, T-90, BMP, Grad, KA-52, phòng không |
| Rebels | Hầm ngầm, IED, phục kích, lính RPG ngồi trên xe, bắt tù binh |

### 10.7 Chế độ chơi

Skirmish (điểm tinh thần giảm khi mất quân), Frontlines (tiền tuyến di động, khoảng một giờ), Defend (giữ HQ qua các đợt), Squads, Search and Destroy. Có sandbox. Chưa có chiến dịch. [PATCH] [WIKI]

---

## 11. Giao diện [ẢNH]

- Tấm đen trong mờ, bo góc nhẹ, chữ sans in hoa rất nhỏ giãn chữ, viền xám mảnh. Chỉ có xanh, đỏ, cam làm điểm nhấn.
- **Trên trái**: menu, hàng thẻ tiểu đội có số và thanh máu. **Trên giữa**: tinh thần hai bên và các cờ.
- **Phải**: supply và quân số, minimap hình thoi 3D, 4 thẻ (nhà, công sự, bộ binh, xe), lưới ô 3 cột có giá.
- **Dưới trái**: đội đang chọn, từng người, đạn, tư thế. **Dưới giữa**: khói, lựu đạn, rocket và hàng biểu tượng drill.
- **Trong thế giới**: đường kế hoạch bằng mũi tên đỏ, vòng elip đánh dấu mục tiêu, dải xanh lam khi vẽ hào, ô xanh lục khi đào hầm.

## 12. Âm thanh [PATCH]

Tiếng súng thật kèm vang, đạn rít qua, súng xa nghe trễ theo tốc độ âm thanh, zoom xa thì trận đánh nhỏ dần, lính hét khi zoom gần, mỗi phe giọng riêng.

---

## 13. Điểm yếu, cũng là cơ hội

- Nặng: tối thiểu GTX 1650 4 GB, trận lớn từng nghẽn CPU. [Steam] [PATCH]
- Tìm đường còn lỗi, cận chiến trong nhà "still very new". [DEV qua WIKI]
- Trận lớn rối mắt. Chưa có chiến dịch hay trình tạo bản đồ. [WIKI]

## 14. Điều chưa biết

- Công thức sát thương, áp chế, tinh thần; số đa giác và cỡ texture; cách họ cắt vỡ nhà bên trong.
- Tôi không chụp được video YouTube, nên phân tích chuyển động dựa vào khung hình tĩnh từ 7 clip Steam dài khoảng 10-12 giây.
- Tôi không đọc được trang namu.wiki, PCGames, ModDB (bị chặn) và không lấy được review Steam.

## 15. Nguồn

- Steam: https://store.steampowered.com/app/5246700/Defilade/ và toàn bộ thông báo cập nhật của game
- Phỏng vấn dev 50 phút (perafilozof): https://www.youtube.com/watch?v=XkLaJb5v6VE
- https://defiladewiki.org/units/ · https://defiladewiki.org/fortifications/ · https://defiladewiki.org/controls/
- https://defiladeguide.wiki/systems/ · https://defiladeguide.wiki/maps/ · https://defilade.app/engine/ · https://defiladeguides.wiki/mechanics/ai-commander/
- https://www.invenglobal.com/articles/30046/solo-dev-rts-defilade-hits-1-on-steam-top-sellers-despite-disclosing-ai-use
- https://wccftech.com/defilade-ai-steam-cliff-bleszinski-players-wont-care/
- https://www.notebookcheck.net/Steam-Promising-new-RTS-features-soldiers-that-think-for-themselves.1479705.0.html
- https://www.fixgamingchannel.com/defilade-modern-warfare-isometric-rts/
