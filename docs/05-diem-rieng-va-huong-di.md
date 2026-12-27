# Điểm riêng từng phần và hướng đi

## Nguyên tắc

Mỗi phần có một bản đồ riêng và một điểm riêng. Điểm riêng phải là món đồ chơi mới, hoặc một sự kiện thấy trước và tránh được. Nó không được làm chậm lệnh, giấu giao diện, làm súng bắn kém đi hay phạt người chơi vì lý do họ không thấy.

## Đã làm

| Phần | Bản đồ | Điểm riêng |
|---|---|---|
| I.1 Đặt chân | Xóm nhỏ, đường chữ S | Địch đang ngủ, tự chọn lúc bấm Nổ súng |
| I.2 Giữ ngã tư | Quảng trường ngã sáu | Đợt tấn công đổi hướng bắc, đông, tây, báo trước 24 giây |
| I.3 Tiếng gầm phía bắc | Đèo núi, pháo sau dãy đá | Săn pháo theo vết đạn |
| I.4 Cắt đường tiếp tế | Hồ băng có đường xe chạy tắt | Phá băng cho xe chìm |
| I.5 Trạm số một | Khu trạm, đường chéo | Gió giật làm địch mù theo đợt |
| II.1 Mưa đầu mùa | Làng hai bên suối, ba cầu | Chiếm điểm nào được dân quân ở đó |
| II.2 Đoàn xe trong bùn | Sông, hai cầu | Chọn đường cho đoàn xe, trinh sát soi trước |
| II.3 Kho giữa rừng | Rừng sâu, khoảng trống nhỏ | Lẻn vào, kho nổ dây chuyền |
| II.4 Làng không ngủ | Làng vòng quanh ao | Đón dân lấy thêm điểm, bỏ qua cũng không sao |
| II.5 Cổng rừng | Rừng rậm chắn giữa | Châm lửa, gió thổi về phía địch |
| III.1 Vạch cát | Phố cổ ngõ hẹp | Tranh thùng tiếp tế thả dù |
| III.2 Săn thép | Hẻm núi đá | Giáp theo hướng: sườn ×1,5, đuôi ×2,3 |
| III.3 Trong lòng bão | Đường lữ hành uốn khúc | Bão đi theo che đoàn xe |
| III.4 Trạm số ba | Vòng đá ba lối vào | Ăng ten xong từng phần thì thêm lượt gọi pháo |
| III.5 Pháo đài cát | Pháo đài có tường | Phá tường ở chỗ tùy chọn |
| IV.1 Đổ bộ | Bờ sông lớn | Thuyền chở quân, tự chọn bến |
| IV.2 Hai đầu con đê | Đê và ruộng | Nước lên dồn địch vào đê giữa |
| IV.3 Pháo trong rặng dừa | Bãi dừa giữa khúc sông | Chiếm pháo địch rồi bắn trả |
| IV.4 Đường xe đêm | Sông, hai cầu lớn | Gài mìn cầu, kích nổ khi xe đang qua |
| IV.5 Trạm số bốn | Đập nước và hạ lưu | Chiếm cống, xả nước vào hào địch |
| V.1 Vào thành phố | Đại lộ chéo | Lính bị vây và áp chế sẽ đầu hàng |
| V.2 Từng căn nhà | Ô phố vuông, nhà cao | Đánh sập nhà đè lô cốt |
| V.3 Đường sống | Kênh qua phố, ba cầu | Hai cánh quân gặp nhau thì hồi sức |
| V.4 Kẻ săn sói | Ga hàng hóa | Trùm săn đội làm nó đau nhất, có báo |
| V.5 Tín hiệu cuối | Hào nước quanh sở chỉ huy | Bốn trạm cũ giúp: bão, dân quân, pháo, rút nước |

Đánh nhanh trên bốn vùng mới dùng bản đồ II.5, III.1, IV.4 và V.5. Vùng tuyết giữ thị trấn gốc, cũng là bản đồ của huấn luyện và chơi mạng.

## Đã bỏ vì gây khó chịu

Bùn làm xe sa lầy, nắng làm bắn trượt, mất bản đồ nhỏ, chỉ thấy trong đèn pha, công binh phải đứng yên, cấm mua quân, và nước ngập hào của người chơi. Riêng con đê đổi ngược lại: nước chặn đường của địch.

## Mã

`maps.gd` là số liệu 25 bản đồ, `town.gd` (`_map`) dựng chúng, `twist.gd` là các điểm riêng. Kiểm tra: `tools/bando.sh` (đường đi và sơ đồ), `tools/tw.sh "0 1 2"` (điểm riêng), `tools/tw.sh "0 1 2" nv` (điều kiện thắng), `tools/aiplay.sh` (máy tự đánh), `tools/anh.sh` (chụp trong màn).

## Hướng đi tiếp

- Đội sống sót lên cấp, có tên, đi cùng từ chương này sang chương khác.
- Mở các bản đồ mới cho chơi mạng, rồi hai người cùng phe chống máy.
- Trận ngẫu nhiên trên năm vùng.
- Chưa làm: bản web, nhiều phe, khai thác tài nguyên.
