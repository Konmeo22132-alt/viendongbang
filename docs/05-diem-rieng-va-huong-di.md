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
| II.4 Làng không ngủ | Làng vòng quanh ao | Đón 5 trong 7 gia đình trước khi địch tới bắt |
| II.5 Cổng rừng | Rừng rậm chắn giữa | Châm lửa, gió thổi về phía địch |
| III.1 Vạch cát | Phố cổ ngõ hẹp | Đua lấy 5 thùng tiếp tế trước địch |
| III.2 Săn thép | Hẻm núi đá | Giáp theo hướng: sườn ×1,5, đuôi ×2,3 |
| III.3 Trong lòng bão | Đường lữ hành uốn khúc | Bão đi theo che đoàn xe |
| III.4 Trạm số ba | Vòng đá ba lối vào | Ăng ten xong từng phần thì thêm lượt gọi pháo |
| III.5 Pháo đài cát | Pháo đài có tường | Phá tường ở chỗ tùy chọn |
| IV.1 Đổ bộ | Bờ sông lớn | Thuyền chở quân, tự chọn bến |
| IV.2 Hai đầu con đê | Đê và ruộng | Nước lên dồn địch vào đê giữa |
| IV.3 Pháo trong rặng dừa | Bãi dừa giữa khúc sông | Chiếm pháo địch rồi bắn trả |
| IV.4 Đường xe đêm | Sông, hai cầu lớn | Gài mìn cầu, kích nổ khi xe đang qua |
| IV.5 Trạm số bốn | Đập nước và hạ lưu | Chiếm cống, xả nước vào hào địch |
| V.1 Vào thành phố | Đại lộ chéo | Lấy từng khối phố A, C, B, có tiếp viện tại chỗ; lính bị vây sẽ đầu hàng |
| V.2 Từng căn nhà | Ô phố vuông, nhà cao | Đánh sập nhà đè lô cốt |
| V.3 Đường sống | Kênh qua phố, ba cầu | Hai cánh quân gặp nhau thì hồi sức |
| V.4 Kẻ săn sói | Ga hàng hóa | Trùm săn đội làm nó đau nhất, có báo |
| V.5 Tín hiệu cuối | Hào nước quanh sở chỉ huy | Bốn trạm cũ giúp: bão, dân quân, pháo, rút nước |
| VI.1 Phá vây | Khe núi tuyết | Đưa 4 đội bất kỳ (lính hay xe) vào vòng bãi rút khi vòng vây khép dần; hai xe đón tự chạy tới |
| VI.2 Chặn xe chỉ huy | Rừng thu, hai cầu | Xe Ilma chạy từng chặng, gài mìn cầu và phục kích |
| VI.3 Đèn hiệu | Sa mạc, hai đường vòng | Điểm sáng đổi mỗi 45 giây, truyền đủ 120 giây |
| VI.4 Dàn pháo | Ruộng, sông, ba cầu | Hai pháo tự hành của ta chống sáu đợt |
| VI.5 Bốn tướng | Phố ô vuông | Hạ tướng nào được dùng bài của tướng đó |

Đánh nhanh trên bốn vùng mới dùng bản đồ II.5, III.1, IV.4 và V.5. Vùng tuyết giữ thị trấn gốc, cũng là bản đồ của huấn luyện và chơi mạng.

## Đã bỏ vì gây khó chịu

Bùn làm xe sa lầy, nắng làm bắn trượt, mất bản đồ nhỏ, chỉ thấy trong đèn pha, công binh phải đứng yên, cấm mua quân, và nước ngập hào của người chơi. Riêng con đê đổi ngược lại: nước chặn đường của địch.

## Mã

`maps.gd` là số liệu 30 bản đồ, `town.gd` (`_map`) dựng chúng, `twist.gd` là các điểm riêng. Kiểm tra: `tools/bando.sh` (đường đi và sơ đồ), `tools/tw.sh "0 1 2"` (điểm riêng), `tools/tw.sh "0 1 2" nv` (điều kiện thắng), `tools/aiplay.sh` (máy tự đánh), `tools/anh.sh` (chụp trong màn).

## Hướng đi tiếp

- Thứ tự việc nên làm và lý do: `docs/06-vi-sao-nguoi-ta-yeu-rts.md`.
- Mở các bản đồ mới cho chơi mạng, rồi hai người cùng phe chống máy.
- Trận ngẫu nhiên trên năm vùng.
- Chưa làm: bản web, nhiều phe, khai thác tài nguyên.

## Tiểu đoàn đi cùng (`doi.gd`)

- Thắng một phần thì mọi đội còn sống vào tiểu đoàn (tối đa 15), giữ tên, đội trưởng, số hạ và kinh nghiệm. Thua thì không đổi gì.
- Kinh nghiệm: hạ lính 6, hạ xe 5-30, chiếm điểm 10, cứu người 4, xây công sự, thắng trận 25. Đội mất nhiều người thì nhận ít hơn, tối thiểu một nửa.
- Bốn cấp: Tân binh, Quen trận (60), Dày dạn (200), Tinh nhuệ (450). Mỗi cấp mở một kỹ năng, xem `Doi.SK`.
- Đội mang theo mà mất sạch thì vào danh sách đã hy sinh.
- Chọn đội ở trang giữa bản tác chiến và trận đánh. Máy xếp sẵn. Muốn đổi thì bấm một chỗ bên trái, bên phải hiện đúng những đội vào được, bấm đội muốn dùng hoặc kéo thả. Đội đang ở chỗ khác thì hai chỗ đổi nhau. Chỗ trống nhận đội tân binh. Đánh nhanh và chơi mạng không dùng tiểu đoàn, để công bằng.

## Chỉ huy địch (`tuong.gd`, `ai.gd`)

| Chương | Chỉ huy | Kiểu đánh | Chiêu có báo trước |
|---|---|---|---|
| I | Radek, Gọng Kìm | Hai cánh cùng lúc | Báo điểm sắp bị vòng |
| II | Ilma, Thợ Săn | Nín bắn tới khoảng 30 m | Gom quân giành lại điểm vừa mất, 16 giây sau |
| III | Voss, Búa Thép | Gom xe húc một điểm | Báo hướng tiếng động cơ |
| IV | Brandt, Nhạc Trưởng | Pháo vào chỗ đông quân | Vòng đỏ và đồng hồ 7 giây |
| V | Korvin | Đổi giữa bốn kiểu theo quân bạn mang | Nói trên bộ đàm khi đổi |

Độ khó thấp nhất không dùng chiêu. Mỗi lần chơi, vị trí và vài đội địch đổi nhẹ, điểm địch ưu tiên cũng khác. Đánh nhanh chọn ngẫu nhiên một chỉ huy. Chơi mạng không có chỉ huy.

Kiểm tra: `tools/probe.sh doi` và `tools/tw.sh "4 9 14 19 24" tuong`.
