# Viễn Đông Băng: bản chơi được đầu tiên (26/12/2026)

Chạy: nhấp đúp `Choi game.bat`. Phím điều khiển ghi ở màn hình đầu. Phím M tắt/bật tiếng.

## Đã có
- Bản đồ thị trấn tuyết 192 × 192 m: 4 chung cư, 19 nhà gỗ, xe, cây, hàng rào, 3 điểm chiếm A/B/C.
- Nhà ghép từ ô tường: thủng từng ô, sập khi một tầng mất khoảng 30% tường; mở mái nhìn vào trong.
- Mặt đất giữ hố đạn, vết xích, dấu chân, máu trong suốt trận.
- Lính: tìm chỗ nấp, bị áp chế, nằm bò, ném lựu đạn, bắn RPG, kéo và băng bó thương binh; giao diện ghi lý do đang làm gì.
- Xe tăng và thiết giáp; tướng AI chiếm điểm và gọi tiếp viện.
- Khói lửa từ mô phỏng chất lưu tự viết; âm thanh tổng hợp bằng code.

## Mã nguồn
- `tools/gen/*.py` sinh tài sản vào `project/assets` (soldier, tex, vehicles, fluid, audio).
- `project/scripts`: main (điều khiển), sim (chiến đấu, AI), town + building (bản đồ, phá hủy), ground, fx, hud, rig (camera, ánh sáng).

## Thử nghiệm
- `tools/play.sh ai|me|inp "giây|x,z,cỡ|tên;..."` và `tools/shot.sh`: câm tiếng, cửa sổ ngoài màn hình, chuột ảo.
- `tools/testproj` chứa liên kết (junction) tới thư mục thật trong `project`: đừng xóa bằng lệnh xóa đệ quy đi theo liên kết. Đổi `project.godot` thì chép lại sang đó.

## Còn thiếu
- Một bản đồ, một chế độ, chưa có lưu game, chưa có chỉnh độ khó.
- Animation lính làm bằng tay trong code, chưa mềm như mocap.
- Tòa nhà sập nguyên khối, chưa sập từng phần.
- Xe chưa chở lính; chưa có pháo binh, drone, nhạc nền, tiếng người.
- Âm thanh tổng hợp chưa được nghe kiểm tra bằng tai.

## Hiệu ứng và trailer (cập nhật)
- Hiệu ứng: cầu lửa nhiều lớp, lửa đổi màu theo nhiệt, mảnh văng kéo khói, tia lửa, lưỡi lửa đầu nòng, vỏ đạn, đạn nảy, vệt khói tên lửa, cháy trong nhà, tối góc nhẹ (`fx.gd`, `puff/glow/grade.gdshader`).
- Trailer: `trailer/Vien-Dong-Bang-trailer.mp4`. Cảnh dàn dựng trong `project/scripts/trailer.gd`. Làm lại: `tools/gen/music.py`, rồi `tools/rec.sh 1` tới `11`, rồi `tools/cut.py final`.
