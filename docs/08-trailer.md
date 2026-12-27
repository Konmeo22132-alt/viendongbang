# Trailer điện ảnh

`trailer/Vien-Dong-Bang-trailer-dien-anh.mp4` (không nằm trong git), 80,4 giây, 1080p60, viền 2.39:1, không chữ ngoài tên game.

- `project/scripts/phim.gd`: 25 cảnh, mỗi cảnh một hàm `k_TEN`, máy quay phối cảnh đặt trong trận thật. `project/shaders/phim.gdshader`: mờ ngoài tiêu cự, màu, hạt, viền.
- `tools/phim.sh thu "b1 e1"`: chụp nhanh vài khung, xem bằng `tools/phim_xem.py`. `tools/phim.sh quay "b1"`: quay bản đẹp ra `trailer/raw2/`, soi bằng `tools/phim_soi.py`.
- `tools/gen/nhac_phim.py`: nhạc, 100 nhịp/phút, tổng hợp bằng code.
- `tools/phim_kich.py`: thứ tự cảnh (`CUT`), bản đồ (`MAP`), chữ tên game, trộn tiếng. `phim_kich.py dung` ghép cả phim. Mọi độ dài là bội của 0,6 giây để khớp nhịp.
