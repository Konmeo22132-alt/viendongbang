# Salient: tình trạng bản chơi được (cập nhật 30/12/2026)

Chạy: nhấp đúp `Choi game.bat`. Người mới nên vào **Huấn luyện** trước.

## Đã có
- **Chế độ**: huấn luyện 10 bước, cốt truyện 6 chương × 5 phần trên 5 vùng (tuyết, rừng thu, sa mạc, châu thổ, thành phố đổ nát; xem 04), 30 bản đồ và điểm riêng từng phần (xem 05); chiến dịch hai người 10 vùng (`cdich.gd`, `hud_cdich.gd`), giữ quân sống sót, thắng vùng thì chọn một phần thưởng, đánh nhanh 4 độ khó trên 5 vùng, chơi mạng 2 người, lưu/tải (F5, F9, hai ô ở menu Esc).
- **Quân**: bộ binh, hỏa lực, chống tăng, công binh; tăng, thiết giáp chở 8, xe tiếp tế chở 10, pháo tự hành, drone trinh sát, drone cảm tử.
- **Công sự**: chiến hào, bao cát, dây thép gai, răng rồng, mìn, ụ súng máy, lô cốt. Bấm, kéo, thả.
- **Căn cứ**: sở chỉ huy, hầm tiền phương (quân mới tới tại đây), kho tiếp tế (thêm xe chở điểm), trạm quân y, xưởng sửa xe.
- **Hậu cần**: lính và xe có đạn hữu hạn; bù quân, chữa thương, sửa xe, cấp đạn ở căn cứ hoặc cạnh xe tiếp tế.
- **Phá hủy**: tường thủng từng ô, nhà sập từng đoạn và từng tầng, đoạn yếu bên cạnh có thể sập theo.
- **Tướng máy** (`ai.gd`): gom quân, ghim mặt trước, vòng sườn, xe chờ bộ binh, rút về bù quân, co cụm rồi phản công khi yếu, đào hào, dùng pháo và drone.
- **Cài đặt**: 4 kênh âm lượng, bóng, hiệu ứng, khử răng cưa, độ phân giải 3D, tuyết, đồng bộ dọc, toàn màn hình, camera, đổi mọi phím.

- **Tiểu đoàn đi cùng**: đội sống sót giữ tên, lên bốn cấp, mỗi cấp một kỹ năng. Trước mỗi phần bạn chọn đội mang theo. Chi tiết ở `docs/05`.
- **Năm chỉ huy địch** có kiểu đánh riêng, báo trước khi ra chiêu. Đánh nhanh gặp ngẫu nhiên một người.

## Điều khiển và luật kết thúc (bản 1.2.2)
- **Chuột phải là vừa đi vừa bắn** (`Squad.mem`): đội dừng từng nhịp ngắn để bắn. Không dừng khi sắp tới nơi, khi đang lui, khi đang nín súng (`Sim.dung_ban`). Bấm hai lần, phím C hoặc nút Chạy thẳng thì chạy không dừng. Tướng máy ra lệnh thẳng qua `order_move` nên không đổi sức.
- **Số đội cố định** (`so` trên Squad và Vehicle, cấp trong `Main.roster()`): đội mất thì số trao cho đội mới.
- **Quân lực** chỉ có trong đánh nhanh và chơi mạng. Nhiệm vụ không hiện và không xử thua theo quân lực. Hơn 1, 2, 3 cờ thì địch mất 0,18 / 0,36 / 0,60 mỗi giây; hai chống hai nhân 0,6.
- **Tan vỡ** (`War._tan`): từ phút thứ 4, bên mất hết cờ và còn tối đa 8 người (người chơi đấu với máy thì 0 người), trong khi bên kia giữ từ 2 cờ, có từ 12 người và đông gấp 3, sẽ thua sau 40 giây có báo trước.
- **Lý do thua**: `War.end(phe, lý do, gợi ý)`.
- Đo tay chơi kiểu cũ và mới: `NGUOI=cu` hoặc `NGUOI=moi` (máy phe ta ra lệnh như người). Kiểm: `tools/probe.sh di,so,dau`.

## Chơi mạng
Máy chủ tính toàn bộ trận, máy khách gửi lệnh (`net.gd`, cổng UDP 24555). Cùng LAN thì nhập địa chỉ hiện ở máy chủ. Windows sẽ hỏi quyền tường lửa ở lần tạo phòng đầu tiên. Hai máy phải cùng phiên bản game. Không có mã hóa hay máy chủ trung gian.

- **Hai người chống hai máy** (`Net.coop`, map `hai0`..`hai3` theo độ khó): bản đồ riêng Bốn Cửa Ô (`Maps.HAI`), 5 cờ, mỗi bên 400 quân lực, mỗi ghế tối đa 30 quân.
  - **Ghế** (`seat`): 0 chủ phòng, 1 và 3 hai máy địch, 2 khách. Số chẵn là phe ta. `pts`, `inc`, `pop`, `buy`, `gate`, `base` nhận ghế; cờ, quân lực, tầm nhìn tính theo phe (`team = seat & 1`).
  - Khách rớt mạng thì trận chạy tiếp, `War.buddy` cho máy giữ quân ghế 2; khách vào lại thì trả quân.
  - **Độ khó riêng** (`War._coop`): Dễ/Thường/Khó/Rất khó khác nhau ở tiền, độ chính xác, số quân tối đa của mỗi máy địch (`Sim.caps`: 14/17/24/30, người chơi luôn 30) và thời gian địch đứng yên đầu trận (75/50/20/0 giây). Mức Dễ địch khởi đầu không có xe. Đo bằng `VUNG=25` (máy đóng vai người chơi ra lệnh rất chậm).
  - **Pháo địch khi đánh với máy** (`Sim.mild`, loại đạn `phao`): loạt 3 quả rồi nghỉ 40 giây, cả phe địch chỉ một khẩu, sát thương khoảng một nửa. Đấu người với người giữ pháo cũ (`arty`).
  - Lệnh thêm: `ping` (phím Z), `gift` (gửi 50 điểm). Một người vẫn chơi được bằng nút "Đồng đội là máy". Không lưu trận giữa chừng.
- **VPN kiểu LAN**: trang Chơi mạng liệt kê địa chỉ kèm tên mạng (Radmin VPN, Tailscale, ZeroTier, Hamachi, LAN), có nút Chép. Ô địa chỉ nhận cả `ip:cổng`. Phòng tự hiện nếu mạng cho quảng bá (UDP 24556); Tailscale thì phải nhập địa chỉ.
- **Rớt mạng (1 chọi 1)**: im lặng 8 giây thì hai bên cắt, chủ phòng tạm dừng tối đa 120 giây, khách tự gọi lại trong 90 giây rồi dựng lại toàn bộ trận từ đầu.
- **Gói tin**: trạng thái và tin cậy đều chia dưới khoảng 1000 byte; ENet vẫn có lúc gộp tới gần 1392 byte.

## Mã nguồn (`project/scripts`)
main (điều khiển) · war (luật, nhiệm vụ) · tutor (huấn luyện) · sim (chiến đấu, kinh tế) · ai · works (hào, căn cứ) · town + building (bản đồ, phá hủy) · store (lưu) · net · cfg (cài đặt) · hud + hud_story · story (nhiệm vụ, lời dẫn) · twist (điểm riêng) · biome (vùng) · maps (25 bản đồ) · fx · ground · rig. Tài sản sinh từ `tools/gen/*.py`.

## Kiểm thử (câm tiếng, không đụng chuột thật)
| Lệnh | Việc |
|---|---|
| `tools/check.sh` | cú pháp + `lint.py` dò lỗi `else` bám nhầm. `IMP=1` khi thêm class |
| `tools/probe.sh xay,hao,xe,phao,quan` | từng tính năng; thêm `CF='{"mode":"skirmish","diff":1}' ... luu` (không chạy hai lượt `luu` cùng lúc, chúng chung một tệp); `CF='{"mode":"mission","id":0}' ... nv` cho nhiệm vụ |
| `tools/bando.sh` | dựng 30 bản đồ, kiểm đường đi lính và xe, ghép sơ đồ |
| `tools/tw.sh "0 1 2" [nv]` | điểm riêng của từng phần; `nv` là điều kiện thắng |
| `tools/aiplay.sh "0 1 2"` | máy tự đánh cả hai bên trên từng phần |
| `tools/giai.sh "1 2 3"` | nhiều trận máy đấu máy. `REAL=1 D0=1 D1=3` để đo độ khó |
| `tools/play.sh inp ""` | bấm thử toàn bộ giao diện bằng chuột ảo |
| `tools/mang.sh` | hai bản game chơi mạng trên cùng máy |
| `KH=1 NG="60 40 3 10 11" tools/mang.sh` | như trên, giả lập trễ 60 ms, rung 40 ms, mất 3% gói, đứt 11 giây |
| `SV=ws://127.0.0.1:18090 tools/mang.sh` | như trên, đi qua máy chủ web |
| `node server/thu.js` | kiểm máy chủ web |
| `tools/dong_goi_web.sh` | dựng `server/web` và `dist/Salient-may-chu.tar.gz`; `NHANH=1` để thử nhanh |
| `node tools/web_thu.js URL "kế hoạch"` | bấm thử bản web trong Edge ẩn, giả điện thoại nằm ngang; `M=pc` giả máy tính, `GL=1` đo lệnh WebGL |
| `tools/web_app.sh "kế hoạch"` | bản app mở phòng, trình duyệt vào bằng link mời |
| `tools/play.sh hd ""`, `cu ""` | tự chơi huấn luyện, thử cảm ứng (`TOUCH=1`) |
| `tools/sach.sh "nhin chon"` | quay lại hình động cho sách hướng dẫn |
| `tools/dong_goi.sh` | đóng gói `dist/Salient.zip` (một file .exe và hướng dẫn) |
| `tools/phat_hanh.sh 1.2.0` | phát hành bản mới lên GitHub, người chơi tự nhận (`docs/09`) |

`tools/testproj` chứa liên kết (junction) tới thư mục thật trong `project`: đừng xóa đệ quy.

## Số đo
- Máy đấu máy cùng trình độ, 4 trận: sau 13 đến 14 phút cả bốn vẫn chưa ngã ngũ, cách nhau 4 đến 88 vé.
- Tướng "Thường" thắng mức Dễ 207–0, thua mức Rất khó 0–151 (mỗi mức một trận với luật hiện tại).
- UHD 620, 1280 × 720: khoảng 48 đến 57 khung/giây khi giao tranh.

## Còn thiếu

- Chữ báo vì sao một đội không bắn, và vòng tầm bắn. Đây là việc nên làm đầu tiên, xem `docs/06`.
- Chưa có người thật chơi trọn trận: độ khó mới đo bằng máy đấu máy.
- Chơi mạng mới thử hai bản trên cùng một máy, kể cả đường truyền xấu giả lập; chưa thử hai máy thật qua VPN thật, VPS thật hay điện thoại thật.
- File .exe dùng bản engine đầy đủ (184 MB) và chưa ký số, nên Windows sẽ cảnh báo khi mở lần đầu.
- Âm thanh chưa được nghe kiểm tra bằng tai; chưa có nhạc nền trong trận, chưa có tiếng người.
- Động tác lính làm bằng code, mềm hơn trước nhưng chưa bằng mocap.
- Trailer quay trước khi có hào, căn cứ, pháo, drone.
