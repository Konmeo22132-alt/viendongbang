# Chế độ cốt truyện

Bối cảnh hư cấu. Người chơi chỉ huy **Tiểu đoàn Sói**. Phe địch là **Quân đoàn Tro** của tướng **Korvin**, kẻ muốn chiếm năm trạm phát "Vành đai" để làm câm mọi liên lạc trên lục địa.
Giọng bộ đàm: **Vy** (trinh sát, bình tĩnh), **Đại tá Lâm** (sở chỉ huy), **Bách** (công binh, hay đùa), **Korvin** (chen vào sóng).

| Chương | Vùng | Thời tiết | Luật chơi nổi bật |
|---|---|---|---|
| I. Miền Băng | thị trấn tuyết | tuyết, bão tuyết | học chiếm điểm, đào hào, săn pháo, phục kích |
| II. Rừng Thu | làng gỗ, rừng lá vàng, bùn | mưa, sương | hộ tống, giữ làng, phá kho |
| III. Biển Cát | phố đất nung mái bằng | nắng gắt, bão cát | nhà dày, tầm bắn xa, thiết giáp |
| IV. Châu Thổ | ruộng nước, rặng dừa | mưa lớn, bình minh | di chuyển trên bờ đê, chống tăng, giữ hai đầu |
| V. Thành Phố Tro | đô thị đổ nát | tro rơi, tàn lửa | đánh từng nhà, trận cuối với Korvin |
| VI. Vòng Lửa | mỗi phần một vùng cũ | đủ loại | phá vây, săn xe chỉ huy, truyền tín hiệu, pháo binh của ta, hạ bốn tướng |

Mỗi chương 5 phần, phần cuối của năm chương đầu là trận phá sở chỉ huy; chương VI kết bằng trận hạ bốn tướng. Ai đã xong 25 phần cũ thì chương VI tự mở. Mỗi phần có bản đồ và điểm riêng (xem 05). Mỗi vùng có bảng màu đất, cây, vật liệu nhà, thời tiết, màu bụi và quân phục riêng.

Mã: `biome.gd` (vùng), `maps.gd` (30 bản đồ), `twist.gd` (điểm riêng), `story.gd` (chương, nhiệm vụ, lời dẫn), `hud_story.gd` (giao diện).

## Cây 3D

Mọi cây là khối thật: thân, cành, lõi tán và cụm lá xếp quanh khối, sinh từ `tools/gen/trees3.py` (mỗi vùng 8 loại). Vẽ gộp theo loại và ô 48 m trong `town.gd grove()`; tán dày đổ bóng bằng lưới gọn. Vị trí và va chạm không đổi.

Điểm riêng từng màn và hướng đi: xem `05-diem-rieng-va-huong-di.md`.
