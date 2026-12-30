class_name Story
# Cot truyen: 6 chuong x 5 phan. so thu tu nhiem vu chay lien tuc 0..29
# win: hold:<diem>:<giay> | defend:<diem>:<giay> | kill:sph | trucks:<n> | hq | boss | raze:<loai>:<n> | convoy:<diem hoac x,z>:<so xe>
const WHO:={vy=["Vy","trinh sát",Color(.45,.78,.95)],lam=["Đại tá Lâm","sở chỉ huy",Color(.95,.78,.42)],bach=["Bách","công binh",Color(.62,.86,.50)],kor=["Korvin","tần số lạ",Color(1,.36,.28)]}
const CH:=[
{n="Miền Băng",r="I",ac=Color(.62,.84,1),sub="Vùng băng tuyết",line="Trạm phát đầu tiên im tiếng giữa mùa đông.",
 lead="Quân đoàn Tro vượt biên giới trong đêm tuyết và chiếm trạm phát số một. Tiểu đoàn Sói là đơn vị duy nhất còn đủ gần để đánh lại.",out="Trạm số một phát sóng trở lại. Tín hiệu đầu tiên nhận được là tiếng cầu cứu từ vùng rừng phía tây."},
{n="Rừng Thu",r="II",ac=Color(1,.66,.24),sub="Làng gỗ và rừng lá vàng",line="Mưa không ngớt. Bùn nuốt cả xe lẫn người.",
 lead="Trạm số hai nằm sau những khu rừng đang đổ lá. Địch đã đến trước ba ngày, và dân trong làng vẫn chưa kịp rời đi.",out="Dân làng về nhà. Trong kho địch bỏ lại, Bách tìm thấy bản đồ của cả năm trạm Vành đai."},
{n="Biển Cát",r="III",ac=Color(1,.80,.42),sub="Phố đất nung giữa sa mạc",line="Nắng, cát, và thiết giáp của Korvin.",
 lead="Korvin biết tiểu đoàn đang đến. Ông ta đưa thiết giáp ra vùng cát trống, nơi không có chỗ nào để trốn ngoài những bức tường đất.",out="Trạm số ba sống lại. Korvin lần đầu tiên gọi thẳng vào tần số của Vy."},
{n="Châu Thổ",r="IV",ac=Color(.46,.90,.62),sub="Ruộng nước và rặng dừa",line="Trên bờ đê không có đường lùi.",
 lead="Trạm số bốn đứng giữa đồng lúa. Đường duy nhất là những con đê hẹp, và mùa mưa đã tới.",out="Bốn trạm đã sáng. Trạm cuối cùng nằm trong thành phố mà Korvin gọi là nhà."},
{n="Thành Phố Tro",r="V",ac=Color(1,.42,.28),sub="Đô thị đổ nát",line="Nơi mọi chuyện bắt đầu.",
 lead="Thành phố cháy đã ba tuần. Korvin ở đó cùng những gì còn lại của Quân đoàn Tro. Không còn trạm nào khác để rút về, cho cả hai bên.",out="Cả năm trạm cùng phát một bản tin. Lần đầu tiên sau nhiều tháng, lục địa lại nghe thấy nhau."},
{n="Vòng Lửa",r="VI",ac=Color(.84,.62,1),sub="Trở lại cả năm vùng đất",line="Đài đã phát. Bốn tướng thì chưa chịu thua.",
 lead="Korvin buông súng, nhưng bốn tướng của ông ta thì không. Họ khép vòng vây quanh tiểu đoàn, từ vùng băng đến thành phố tro.",out="Bốn tướng đã hạ súng. Đài Vành đai vẫn phát mỗi sáng, và lần này không ai cắt sóng nữa."}]
const M0:=[
# ---------------- I
{n="Đặt chân",d="Địch trong thị trấn còn đang ngủ. Đưa quân vào vị trí rồi tự chọn lúc bấm NỔ SÚNG, sau đó chiếm A và B.",sky="dawn",lv=0,post="hold",pts=[160,60],goal=["Chiếm điểm A","Chiếm điểm B","Giữ cả hai trong 20 giây"],win="hold:AB:20",inc=[1.0,.45],by="lam",par=300,
 talk=[[2,"vy","Sói Một vào vị trí. Họ ngủ cả rồi. Anh em đang giữ cò, chờ lệnh nổ súng."],[22,"lam","Chiếm hai cột cờ trước. Vào nhà mà bắn, đừng đứng giữa đường."]],end=["vy","Đã nghe thấy tiếng radio của họ. Họ đang gọi thêm quân."]},
{n="Giữ ngã tư",d="Địch đánh lần lượt từ bắc, đông, tây và mỗi đợt đều báo hướng trước. Dựng công sự quanh điểm A, cầm cự năm phút.",sky="day",lv=1,post="waves",pts=[330,150],goal=["Giữ điểm A trong 5 phút","Không để mất A quá 40 giây"],win="defend:A:300",own={A=0},inc=[1.1,1.0],by="bach",par=330,
 talk=[[2,"bach","Đất cứng như đá. Cho tôi năm phút và một cái xẻng tốt."],[60,"vy","Đợt đầu tới từ phía bắc. Đợt sau tôi sẽ báo hướng trước."]],end=["bach","Hào còn, người còn. Tôi gọi thế là một ngày đẹp."]},
{n="Tiếng gầm phía bắc",d="Hai khẩu pháo địch nấp sau dãy núi tây bắc. Pháo bắn là lộ vị trí: tìm vòng đỏ trên bản đồ rồi phá.",sky="dusk",lv=0,post="war",pts=[380,100],goal=["Phá hai khẩu pháo tự hành"],win="kill:sph",inc=[1.2,.35],by="vy",par=240,
 talk=[[2,"vy","Nghe tiếng rít không? Hai khẩu, sau núi tây bắc. Chúng bắn là tôi khoanh được ngay."]],end=["lam","Bầu trời yên rồi. Cho anh em ngủ hai tiếng."]},
{n="Cắt đường tiếp tế",d="Đoàn xe tải địch chạy tắt qua hồ băng. Chờ xe ra giữa hồ rồi bấm Phá băng, hoặc phá thẳng kho.",sky="night",lv=2,post="war",pts=[280,150],goal=["Diệt 4 xe tải tiếp tế, hoặc phá kho địch"],win="trucks:4",inc=[1.0,.8],by="vy",par=420,
 talk=[[2,"vy","Đèn pha tắt hết, nhưng động cơ diesel thì không giấu được."],[18,"bach","Xe họ chạy trên mặt hồ. Băng chịu được xe, nhưng không chịu được thuốc nổ."]],end=["vy","Không xe nào qua được. Ngày mai họ sẽ đói đạn."]},
{n="Trạm số một",d="Tổng tấn công trong bão. Mỗi đợt gió giật địch gần như mù: tiến lúc gió, giữ chỗ lúc lặng. Phá sở chỉ huy địch.",sky="storm",lv=2,post="war",pts=[520,280],goal=["Phá sở chỉ huy địch"],win="hq",inc=[1.25,.95],by="lam",par=720,
 talk=[[2,"lam","Gió giật là họ mù. Đi lúc gió, nằm lúc lặng. Xe tăng, RPG và công binh phá sở chỉ huy nhanh nhất."],[90,"kor","Tiểu đoàn Sói. Ta tưởng các người đông hơn thế này."]],end=["kor","Giữ lấy cái trạm của các người. Ta còn bốn cái."]},
# ---------------- II
{n="Mưa đầu mùa",d="Hai bên bờ suối là làng cũ của dân quân. Chiếm được điểm nào, dân ở đó cầm súng theo ta. Giữ A và C.",sky="rain",lv=0,post="hold",pts=[200,70],goal=["Chiếm điểm A","Chiếm điểm C","Giữ cả hai trong 25 giây"],win="hold:AC:25",inc=[1.0,.5],by="vy",par=330,
 talk=[[2,"vy","Mưa át tiếng chân mình. Cũng át luôn tiếng chân họ."],[25,"bach","Dân làng bảo giành lại bến nước thì họ đánh cùng."]],end=["vy","Có người trong hầm rượu. Dân làng. Ba mươi người."]},
{n="Đoàn xe trong bùn",d="Ba xe chở dân phải qua sông. Chọn cầu bắc xuyên rừng hoặc cầu nam qua làng, trinh sát sẽ soi trước đường bạn chọn.",sky="rain",lv=1,post="static",pts=[220,60],goal=["Đưa 2 xe tải tới điểm B","Không mất quá 1 xe"],win="convoy:B:2",inc=[1.0,.4],by="lam",par=360,
 talk=[[2,"lam","Trên xe là dân. Không ai được bắn trúng ba chiếc xe đó."],[20,"vy","Cầu bắc nhiều cây, cầu nam nhiều nhà. Chọn đi, tôi soi trước cho."]],end=["bach","Một bà cụ dúi cho tôi hũ mứt. Trận này đáng."]},
{n="Kho giữa rừng",d="Hai kho đạn giấu trong rừng sâu, lính gác đang ngủ. Lẻn vào sát rồi nổ súng. Kho nổ sẽ kéo theo cả bãi đạn quanh nó.",sky="night",lv=1,post="hold",pts=[260,110],goal=["Phá 2 kho đạn địch"],win="raze:depot:2",inc=[1.05,.6],by="bach",par=420,
 talk=[[2,"bach","Kho đạn, trời tối, và tôi có thuốc nổ. Đêm nay là đêm của tôi."],[30,"vy","Một kho phía tây, một kho phía đông. Lính gác ngủ gật cả. Đi nhẹ thôi."]],end=["bach","Thấy không? Cả chân trời sáng lên."]},
{n="Làng không ngủ",d="Bảy gia đình còn kẹt, họ thắp đèn cầu cứu từng nhà một và địch cũng nhìn thấy. Đưa một đội tới gõ cửa trong 5 giây để đón. Cứu ít nhất năm gia đình trước khi địch tới bắt.",sky="mist",lv=1,post="waves",pts=[340,160],goal=["Đón 5 gia đình"],win="rescue:5",own={A=0,C=0},inc=[1.15,1.0],by="lam",par=210,
 talk=[[2,"lam","Hai điểm, một tiểu đoàn. Đào hào ngay, và ghé gõ cửa mấy căn nhà còn sáng đèn."],[70,"kor","Các người chết vì một ngôi làng không có trên bản đồ."]],end=["vy","Từ hôm nay nó có trên bản đồ rồi."]},
{n="Cổng rừng",d="Khu rừng rậm chắn ngang đường tới sở chỉ huy. Gió đang thổi về phía địch: châm lửa và để rừng mở đường.",sky="dusk",lv=2,post="war",pts=[540,290],goal=["Phá sở chỉ huy địch"],win="hq",inc=[1.25,.95],by="vy",par=720,
 talk=[[2,"vy","Tôi thấy ăng ten rồi. Ở giữa là một boong ke và hai ụ súng."],[80,"lam","Gió đang thổi lên phía họ. Bách, đưa cho tôi cái bật lửa."]],end=["vy","Trạm số hai đã lên sóng. Bách, cái bản đồ đó là gì vậy?"]},
# ---------------- III
{n="Vạch cát",d="Dù tiếp tế rơi liên tục xuống khu phố cổ và địch cũng chạy ra giành. Bên nào lấy được năm thùng trước thì thắng. Mỗi thùng thêm 60 điểm.",sky="heat",lv=1,post="hold",pts=[220,90],goal=["Lấy 5 thùng tiếp tế trước địch"],win="crate:5",inc=[1.0,.55],by="vy",par=300,
 talk=[[2,"vy","Bốn mươi ba độ. Nòng súng nóng tới mức không cầm được."],[24,"bach","Máy bay sắp thả dù cho ta. Địch cũng nhìn thấy dù đấy."]],end=["lam","Tốt. Giờ thì họ biết ta ở đây."]},
{n="Săn thép",d="Ba xe Bọ Cạp giáp trước rất dày, sườn và đuôi rất mỏng. Dụ chúng vào hẻm núi rồi bắn từ bên hông.",sky="heat",lv=1,post="war",pts=[360,70],goal=["Diệt 3 xe tăng Bọ Cạp"],win="boss",inc=[1.2,.4],by="lam",par=420,
 talk=[[2,"lam","Ba chiếc tăng, vòng đỏ trên bản đồ. Đừng đứng trước mũi chúng, đánh từ hông."],[26,"bach","Mìn giữa hẻm, RPG sau vách đá. Công thức cũ mà vẫn ngon."]],end=["kor","Ba chiếc. Ta sẽ gửi ba mươi."]},
{n="Trong lòng bão",d="Cơn bão cát đi cùng đoàn xe và che cho nó. Trong bão, địch chỉ thấy ta khi đã ở sát. Đưa hai xe tới điểm C.",sky="sand",lv=1,post="static",pts=[260,70],goal=["Đưa 2 xe tới điểm C","Không mất quá 1 xe"],win="convoy:C:2",inc=[1.05,.45],by="vy",par=420,
 talk=[[2,"vy","Bão đi cùng đường với ta. Ở trong bão thì họ không thấy gì."],[40,"kor","Ta nghe thấy động cơ của các người. Cát mang âm thanh đi rất xa."]],end=["bach","Máy phát nổ máy rồi. Giờ chỉ cần giữ nó sống."]},
{n="Trạm số ba",d="Trạm nằm giữa vòng núi đá, chỉ có ba lối vào. Ăng ten dựng xong thêm phần nào, bạn được thêm một lượt gọi pháo.",sky="dusk",lv=2,post="waves",pts=[380,180],goal=["Giữ điểm B trong 5 phút","Không để mất B quá 40 giây"],win="defend:B:300",own={B=0},inc=[1.2,1.05],by="bach",par=330,
 talk=[[2,"bach","Năm phút. Đừng ai hỏi tôi có làm nhanh hơn được không."],[120,"bach","Xong một nửa. Ai đó giữ hộ cái đèn pin."]],end=["vy","Có sóng rồi! Tôi nghe thấy cả đất liền bên kia."]},
{n="Pháo đài cát",d="Sở chỉ huy nằm sau tường thành. Không cần đi cổng chính: phá tường ở bất cứ đâu bạn thích rồi tràn vào.",sky="heat",lv=2,post="war",pts=[560,310],goal=["Phá sở chỉ huy địch"],win="hq",inc=[1.3,1.0],by="lam",par=780,
 talk=[[2,"lam","Hai boong ke chờ ta ở cổng. Vậy thì đừng đi cổng."],[90,"kor","Vy, đúng không? Người ta vẫn dùng giọng nói để nhận ra kẻ sắp chết."]],end=["kor","Vùng nước thì khác. Ở đó không có tường cho các người nấp."]},
# ---------------- IV
{n="Đổ bộ lúc bình minh",d="Bốn thuyền chở quân đang qua sông. Chọn bến cho từng đợt, rồi chiếm B và C.",sky="dawn",lv=1,post="hold",pts=[240,90],goal=["Chiếm điểm B","Chiếm điểm C","Giữ cả hai trong 20 giây"],win="hold:BC:20",inc=[1.05,.55],by="vy",par=420,
 talk=[[2,"vy","Mùi lúa và mùi dầu máy. Thuyền đầu tiên sắp cập bến."],[25,"lam","Các thuyền sau cập đâu là do cậu chọn."]],end=["bach","Ủng tôi có cá."]},
{n="Hai đầu con đê",d="Nước lên làm ngập hai lối ngoài, dồn địch vào con đê giữa. Giữ B và C bốn phút, và chọn chỗ đón chúng.",sky="rain",lv=1,post="waves",pts=[360,170],goal=["Giữ B và C trong 4 phút","Không để mất điểm nào quá 40 giây"],win="defend:BC:240",own={B=0,C=0},inc=[1.2,1.0],by="lam",par=270,
 talk=[[2,"lam","Mất một đầu đê là mất cả con đường. Dựng ụ súng ở cả hai bên."],[60,"bach","Nước lên nhanh quá. Tốt. Họ chỉ còn mỗi con đê giữa để đi."]],end=["vy","Họ rút theo bờ đê. Để lại rất nhiều xe."]},
{n="Pháo trong rặng dừa",d="Hai khẩu pháo Voi trên bãi dừa ven sông. Phá cũng được, nhưng áp sát thì chiếm được và quay nòng bắn trả.",sky="dusk",lv=1,post="hold",shell=true,pts=[380,100],goal=["Phá hai khẩu pháo Voi"],win="boss",inc=[1.2,.4],by="vy",par=300,
 talk=[[2,"vy","Dừa thì không gầm. Tây bắc, hai khẩu."],[34,"lam","Đừng phá vội. Đuổi được pháo thủ thì khẩu đó là của ta."]],end=["vy","Rặng dừa yên rồi. Chỉ còn tiếng mưa."]},
{n="Đường xe đêm",d="Xe đạn của địch phải qua hai cây cầu. Gài mìn, chờ xe lên giữa cầu rồi bấm KÍCH NỔ. Diệt năm xe hoặc phá kho.",sky="night",lv=2,post="war",pts=[320,170],goal=["Diệt 5 xe tải tiếp tế, hoặc phá kho địch"],win="trucks:5",inc=[1.1,.9],by="bach",par=480,
 talk=[[2,"bach","Hai cây cầu, một đoàn xe. Cho tôi vài phút dưới gầm cầu."],[75,"kor","Mỗi chiếc xe các người đốt là một lý do nữa để ta không dừng lại."]],end=["lam","Trạm số bốn hết đạn. Sáng mai đánh luôn."]},
{n="Trạm số bốn",d="Chiến hào địch nằm sát bờ sông, dưới chân đập. Chiếm cửa cống ở điểm A, mở cống, rồi đánh sở chỉ huy.",sky="storm2",lv=2,post="war",pts=[580,320],goal=["Phá sở chỉ huy địch"],win="hq",inc=[1.3,1.0],by="lam",par=780,
 talk=[[2,"lam","Hào của họ nằm ngay dưới chân đập. Cửa cống ở điểm A."],[90,"kor","Qua hết những cánh đồng đó, các người sẽ thấy thành phố của ta. Hoặc những gì còn lại."]],end=["vy","Bốn trạm. Còn một."]},
# ---------------- V
{n="Vào thành phố",d="Đánh dọc đại lộ chéo, lấy từng khối phố một: A, rồi C, rồi B. Mỗi khối phải giữ 15 giây, quân tiếp viện sẽ ra tận nơi. Lính địch bị vây sẽ đầu hàng.",sky="ash",lv=1,post="hold",pts=[260,110],goal=["Chiếm điểm A","Chiếm điểm C","Chiếm điểm B"],win="push:ACB",inc=[1.05,.6],by="vy",par=330,
 talk=[[2,"vy","Tro rơi như tuyết. Giống hệt ngày đầu tiên."],[24,"lam","Họ mệt rồi. Ghìm được họ xuống thì nhiều người sẽ buông súng."]],end=["bach","Trên tường có vẽ một con sói. Ai đó đang chờ chúng ta."]},
{n="Từng căn nhà",d="Boong ke khóa chặt các ngã tư. Những toà nhà cao bên cạnh có thể đánh sập đè lên chúng: bấm Đánh sập nhà rồi bấm vào vòng cam. Phá ba boong ke.",sky="ember",lv=1,post="hold",pts=[430,110],goal=["Phá 3 boong ke địch"],win="raze:bunker:3",inc=[1.25,.6],by="bach",par=540,
 talk=[[2,"bach","Nhà cao, móng mục. Đổ về phía nào là do tôi quyết."],[60,"kor","Ta sinh ra trên con phố này. Các người đang giẫm lên nhà ta."]],end=["vy","Có tín hiệu dân thường ở phía bắc. Yếu lắm."]},
{n="Đường sống",d="Ba xe chở dân kẹt ở phía bắc kênh. Hai cánh quân đánh vào giữa: gặp nhau là cả đội hồi sức. Đưa hai xe về phía nam.",sky="ash",lv=1,post="static",pts=[280,80],goal=["Đưa 2 xe về phía nam","Không mất quá 1 xe"],win="convoy:40,72:2",inc=[1.1,.5],by="vy",par=480,
 talk=[[2,"vy","Tôi đang ở cùng đoàn xe. Đường chính bị chặn, nhưng vẫn phải đi."],[30,"lam","Tổ phía nam đánh lên đón họ. Gặp nhau ở mấy cây cầu."]],end=["lam","Vy, về nghỉ đi. Đó là lệnh."]},
{n="Kẻ săn sói",d="Bóng Tro luôn săn đội gây hại cho nó nhiều nhất, và bạn biết nó nhắm ai. Dụ nó vào mìn, rồi diệt cả hai xe hộ vệ.",sky="ember",lv=2,post="war",pts=[420,140],goal=["Diệt Bóng Tro và hai xe hộ vệ"],win="boss",inc=[1.25,.7],by="lam",par=480,
 talk=[[2,"lam","Nó nhớ mặt kẻ bắn nó đau nhất. Dùng điều đó mà dắt mũi nó."],[30,"bach","Dày gấp đôi thì tôi đặt mìn gấp đôi."],[90,"kor","Chạy đi. Sói chạy trông rất đẹp."]],end=["kor","... Các người giỏi hơn ta nghĩ. Lên đây. Kết thúc đi."]},
{n="Tín hiệu cuối",d="Bốn trạm đã cứu cùng giúp trận cuối: bão che mắt địch, dân quân, pháo, và rút cạn hào nước quanh sở chỉ huy Korvin.",sky="ember",lv=2,post="war",pts=[640,360],goal=["Phá sở chỉ huy của Korvin"],win="hq",inc=[1.35,1.05],by="vy",par=900,
 talk=[[2,"vy","Bốn trạm đang nghe ta. Cần gì cứ gọi. Mọi người, đây là lần cuối."],[60,"kor","Khi năm trạm im lặng, sẽ không ai còn ra lệnh cho ai chết nữa. Các người không hiểu sao?"],[130,"lam","Cho nó im đi. Tiến lên."]],end=["vy","Đây là Vy, Tiểu đoàn Sói. Gọi tất cả những ai còn nghe thấy: các bạn không còn một mình."]},
# ---------------- VI
{n="Phá vây",d="Bản tin vừa phát thì Radek khép vòng vây quanh tiểu đoàn. Mở đường qua khe núi, đưa bốn đội bất kỳ tới bãi rút phía đông nam, lính hay xe đều được. Hai xe đón sẽ tự chạy tới đó sau 1 phút 40 giây.",sky="storm",lv=1,post="hold",foe="radek",pts=[240,60],goal=["Đưa 4 đội bất kỳ vào vòng bãi rút"],win="out:84,67:4",inc=[.9,.6],by="lam",par=300,
 talk=[[2,"lam","Radek đánh cả hai cánh cùng lúc. Vậy thì đừng ở giữa. Đi về phía đông nam."],[36,"kor","Vy. Là ta, Korvin. Ta nghe bản tin rồi. Bốn tướng của ta thì chưa chịu nghe."]],end=["vy","Korvin vừa... giúp chúng ta à? Tôi không biết phải nghĩ gì nữa."]},
{n="Chặn xe chỉ huy",d="Ilma đang rút về phía nam bằng xe bọc thép, dừng lại từng chặng. Bạn có 60 giây để gài mìn cầu và bày trận phục kích. Để xe ra khỏi rừng là thua.",sky="mist",lv=1,post="static",foe="ilma",pts=[320,90],goal=["Diệt xe chỉ huy trước khi nó thoát về phía nam"],win="hunt:8,88",inc=[1.1,.5],by="vy",par=300,
 talk=[[2,"vy","Korvin gửi lộ trình của Ilma. Tôi kiểm tra rồi, là thật."],[20,"bach","Hai cây cầu đều nằm trên đường nó đi. Để tôi."]],end=["bach","Thợ săn sập bẫy. Tôi sẽ kể chuyện này ít nhất mười năm."]},
{n="Đèn hiệu",d="Ba ngọn đèn hiệu thay nhau sáng, mỗi lần 45 giây. Giữ điểm đang sáng để truyền tín hiệu. Bên nào truyền đủ 120 giây trước thì thắng.",sky="heat",lv=1,post="war",foe="voss",pts=[380,200],goal=["Truyền đủ 120 giây ở các điểm đang sáng"],win="sig:120",inc=[1.2,.6],by="bach",par=330,
 talk=[[2,"bach","Đèn nào sáng thì chạy tới đèn đó. Nghe đơn giản, trừ đoạn có xe tăng của Voss."],[30,"lam","Lần này ta cũng có xe tăng. Chạy thẳng tới đi."]],end=["lam","Voss hết xe. Cả sa mạc giờ nghe đài của ta."]},
{n="Dàn pháo",d="Lần này pháo ở phe bạn. Hai khẩu tự hành và một drone soi đường: chọn pháo, bấm Bắn vào rồi chỉ lên ba cây cầu. Đẩy lùi sáu đợt.",sky="rain",lv=1,post="waves",foe="brandt",pts=[330,0],goal=["Đẩy lùi 6 đợt tấn công","Không để mất A quá 40 giây"],win="wave:A:6",own={A=0},wv=[[-91,0],[-91,-50],[-91,50]],inc=[1.1,.4],by="lam",par=480,
 talk=[[2,"lam","Brandt thích nhạc. Cho ông ta nghe dàn trống của mình."],[40,"vy","Đợt nào tới cầu nào tôi báo trước. Ngắm sẵn đi."]],end=["bach","Tai tôi vẫn còn ù. Hay thật."]},
{n="Bốn tướng",d="Bốn tướng còn lại cố thủ ở bốn góc thành phố. Đánh ai trước là tùy bạn: hạ người nào, bạn dùng được bài của người đó.",sky="ash",lv=2,post="hold",foe="korvin",shell=true,pts=[560,240],goal=["Hạ cả bốn tướng"],win="boss",inc=[1.3,.9],by="vy",par=780,
 talk=[[2,"vy","Tây là Radek, đông là Ilma, giữa phố là Voss, góc đông bắc là Brandt với khẩu pháo."],[30,"kor","Hạ Brandt trước thì trời yên. Hạ Voss trước thì đường yên. Tùy các người."],[110,"lam","Trận cuối thật rồi đấy. Đừng ai chết ở phút chín mươi."]],end=["vy","Bản tin sáng nay: trời quang, đường thông, không có tiếng súng. Tiểu đoàn Sói, hết ca."]}]
static func who(k:String)->Array: return WHO[k] if WHO.has(k) else Tuong.who(k)
static var M:Array=_mk()
static func _mk()->Array: # ghep loi giao nhiem vu voi quan va cong trinh cua ban do
	var o:=[]
	for i in M0.size():
		var d:Dictionary=M0[i].duplicate()
		for k in ["me","en","works","zone"]: if Maps.L[i].has(k): d[k]=Maps.L[i][k]
		o.append(d)
	return o
static func ch(id:int)->int: return clampi(id/5,0,CH.size()-1)
static func open(c:int)->bool: return Cfg.v.camp>=c*5
static func stars(id:int)->int: return int(Cfg.v.star.get(id,1 if id<Cfg.v.camp else 0))
static func total()->int:
	var n:=0; for i in M.size(): n+=stars(i)
	return n
static func rate(id:int,time:float,lost:int,foe:int)->int: return 1+int(time<=M[id].par)+int(lost*2<=foe)
const SKYN:={dawn="Bình minh",day="Ban ngày",dusk="Hoàng hôn",night="Đêm",storm="Bão tuyết",rain="Mưa",mist="Sương mù",heat="Nắng gắt",sand="Bão cát",storm2="Mưa lớn",ash="Tro rơi",ember="Lửa cháy"}
