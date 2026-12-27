class_name Tuong
# Chi huy dich: moi nguoi mot kieu danh, co mieng khoa va co cach tri. AI doc kieu o day
# i chan dung, d kieu danh, tip cach tri, say loi noi khi vao tran, act loi noi khi ra chieu, buy khuynh huong mua quan, alt doi quan thay the
const T:={
	radek={n="Radek",nick="Gọng Kìm",i=4,c=Color(.62,.84,1),d="Không bao giờ đánh thẳng. Quân ông ta tách làm hai cánh rồi ập vào cùng lúc.",tip="Canh cả hai sườn. Đặt ụ súng phía sau điểm bạn giữ.",
		say=["Nhìn thẳng đi, Sói. Ta sẽ tới từ hai bên.","Mặt trận nào cũng có hai cái sườn."],act=["Cánh trái, cánh phải. Khép lại!","Kẹp chúng lại."],buy={rifle=.8,apc=1.2,sph=-1.0},alt="rifle"},
	ilma={n="Ilma",nick="Thợ Săn",i=5,c=Color(1,.66,.24),d="Nấp kín, chờ bạn tới gần mới bắn. Mất điểm nào là dốc quân giành lại điểm đó.",tip="Thả drone soi trước khi tiến. Chiếm được điểm thì đào hào ngay.",
		say=["Rừng đang nhìn các người đấy.","Cứ đi tiếp đi. Thêm vài bước nữa thôi."],act=["Chỗ đó là của ta. Lấy lại đi.","Họ vừa đứng yên một chỗ. Đánh!"],buy={mg=1.2,at=.8,eng=.8,tank=-.8},alt="mg"},
	voss={n="Voss",nick="Búa Thép",i=6,c=Color(1,.80,.42),d="Gom xe thành một nắm đấm rồi húc thẳng vào một điểm.",tip="Mang đội chống tăng và gài mìn trên đường. Hết xe là ông ta hết bài.",
		say=["Bộ binh để giữ đất. Thép để lấy đất.","Nghe tiếng xích xe không? Tới lượt các người."],act=["Tất cả xe, theo ta!","Húc thẳng vào giữa!"],buy={tank=1.8,apc=1.0,drone=-.5,rifle=-.4},alt="at"},
	brandt={n="Brandt",nick="Nhạc Trưởng",i=7,c=Color(.46,.90,.62),d="Nã pháo vào chỗ bạn tụ quân rồi mới tiến. Vòng đỏ trên đất là chỗ đạn sắp rơi.",tip="Thấy vòng đỏ thì dời quân ngay. Đừng dồn nhiều đội vào một chỗ.",
		say=["Mỗi trận đánh là một bản nhạc. Trống vào trước.","Các người đứng gần nhau quá. Cảm ơn."],act=["Khai hỏa.","Chương hai. Mạnh hơn."],buy={sph=.5,drone=1.2,tank=-.8},alt="mg"},
	korvin={n="Korvin",nick="Kẻ Học Hỏi",i=3,c=Color(1,.42,.28),d="Xem bạn đánh rồi đổi cách đánh. Ông ta dùng được chiêu của cả bốn thuộc hạ.",tip="Đừng lặp lại một chiêu. Nghe bộ đàm để biết ông ta vừa đổi sang kiểu nào.",
		say=["Ta đã xem hết những trận trước của các người.","Đánh đi. Để ta học."],act=[],buy={},alt="rifle"}}
const CH:=["radek","ilma","voss","brandt","korvin"]
const SW:={radek="Đổi bài. Hai gọng kìm.",ilma="Đứng yên. Chờ chúng tới gần.",voss="Đủ rồi. Cho xe lên.",brandt="Lùi lại, để pháo nói chuyện."}
static func who(k:String)->Array: return [T[k].n,"\"%s\""%T[k].nick,T[k].c]
