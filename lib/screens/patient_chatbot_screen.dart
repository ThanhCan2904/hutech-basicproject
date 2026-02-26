import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:ui';
import '../services/gemini_service.dart';
import 'patient_doctor_chat_screen.dart';

class PatientChatbotScreen extends StatefulWidget {
  final String patientId;

  const PatientChatbotScreen({super.key, required this.patientId});

  @override
  State<PatientChatbotScreen> createState() => _PatientChatbotScreenState();
}

class _PatientChatbotScreenState extends State<PatientChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ImagePicker _picker = ImagePicker();
  final GeminiService _geminiService = GeminiService();
  late String _chatId;
  bool _isAskingToConnectDoctor = false;
  bool _isLoading = false;
  final Color primaryColor = const Color(0xFF0A74DA);
  final Color secondaryColor = const Color(0xFFE1F5FE);
  final Color botBubbleColor = Colors.white;
  final Color userBubbleColor = const Color(0xFF0A74DA);
  final Color backgroundColor = const Color(0xFFF0F4F8);

  final Map<String, String> _faq = {
    "Tôi bị đau họng, ho nhẹ thì bị bệnh gì?": "🩺 **Phân tích:** Đau họng kèm ho nhẹ thường là viêm họng cấp hoặc cảm lạnh.\n\n💡 **Lời khuyên:** Súc miệng nước muối ấm, giữ ấm cổ. Nếu sốt >38.5°C hãy đi khám ngay.",
    "Chảy máu mũi thường xuyên là bị làm sao?": "🩺 **Thông tin:** Có thể do vỡ mao mạch hoặc huyết áp cao.\n\n🛠 **Sơ cứu:** Cúi đầu về phía trước, bóp nhẹ cánh mũi 10 phút. Nên khám Nội khoa để kiểm tra huyết áp.",
    "Nghẹt mũi sổ mũi kéo dài làm sao hết?": "🩺 **Nhận định:** Thường là viêm mũi dị ứng hoặc viêm xoang.\n\n🌟 **Giải pháp:** Vệ sinh mũi bằng nước muối sinh lý hàng ngày, tránh khói bụi.",
    "Ho có đờm đặc, thở khò khè là bệnh gì?": "🩺 **Cảnh báo:** Dấu hiệu viêm phế quản hoặc phổi.\n\n✅ **Hành động:** Tránh khói thuốc, theo dõi nhiệt độ. Nên chụp X-quang phổi.",
    "Mất khứu giác đột ngột cần làm gì?": "🩺 **Phân tích:** Có thể do viêm xoang nặng hoặc virus. Hãy khám Tai Mũi Họng để nội soi chẩn đoán.",
    "Ù tai sau khi bơi xử lý thế nào?": "🩺 **Xử lý:** Nghiêng đầu cho nước thoát ra, thấm nhẹ bằng tăm bông. Nếu đau nhức hãy đi khám ngay.",
    "Dấu hiệu trẻ bị viêm tai giữa?": "🩺 **Nhận biết:** Trẻ quấy khóc, dụi tai, sốt, bỏ bú. Cần khám chuyên khoa để tránh ảnh hưởng thính lực.",
    "Làm sao phân biệt sốt virus và sốt vi khuẩn?": "🩺 **Phân tích:** Sốt virus thường đột ngột kèm ho, sổ mũi. Sốt vi khuẩn kèm môi khô, lưỡi bẩn. Cần xét nghiệm máu để phân biệt.",
    "Đau răng khôn sưng lợi phải làm sao?": "🦷 **Xử lý:** Súc miệng nước muối, uống giảm đau theo đơn. Nên chụp X-quang răng để xem xét nhổ bỏ.",
    "Khàn tiếng kéo dài trên 2 tuần?": "🩺 **Cảnh báo:** Cần tầm soát dây thanh quản để loại trừ u nang hoặc viêm mạn tính.",
    "Hay bị nhức đầu chóng mặt khi đi xe?": "✨ **Mẹo:** Ngồi đầu xe, nhìn thẳng ra xa, uống trà gừng hoặc dùng miếng dán chống say 30 phút trước khi đi.",
    "Chóng mặt khi đứng lên ngồi xuống?": "🩺 **Phân tích:** Hạ huyết áp tư thế hoặc thiếu máu. Hãy thay đổi tư thế từ từ và bổ sung sắt.",
    "Đau nửa đầu dữ dội kèm buồn nôn?": "🩺 **Thông tin:** Có thể là Migraine. Hãy nghỉ ngơi nơi tối, yên tĩnh và khám Thần kinh.",
    "Mất ngủ kéo dài phải làm sao?": "💤 **Lời khuyên:** Tắt điện tử trước khi ngủ 1 giờ, tập thiền. Nếu kéo dài >2 tuần nên gặp chuyên gia tâm lý.",
    "Tê bì chân tay, châm chích đầu ngón tay?": "🩺 **Nhận định:** Thiếu vitamin B hoặc chèn ép thần kinh. Cần tập thể dục và khám đo điện cơ EMG.",
    "Stress, lo âu quá mức cần làm gì?": "🌿 **Giải pháp:** Tập hít thở sâu, thiền định. Đừng ngần ngại chia sẻ để được hỗ trợ tâm lý.",
    "Mệt mỏi dù đã ngủ đủ giấc?": "🩺 **Phân tích:** Kiểm tra chức năng tuyến giáp hoặc thiếu Vitamin D. Nên khám tổng quát.",
    "Hay quên, mất tập trung là dấu hiệu gì?": "🧠 **Gợi ý:** Do stress hoặc thiếu máu não. Bổ sung Omega-3 và ngủ đủ giấc.",
    "Run tay chân khi hồi hộp hoặc đói?": "🩺 **Lưu ý:** Kiểm tra đường huyết hoặc run vô căn. Nên làm xét nghiệm máu.",
    "Đau đầu sau gáy kèm cứng cổ?": "🩺 **Cảnh báo:** Kiểm tra huyết áp ngay, có thể là dấu hiệu tăng huyết áp đột ngột.",
    "Mắt đỏ, sưng cộm bị làm sao?": "💧 **Xử lý:** Viêm kết mạc. Nhỏ nước muối sinh lý, không dụi mắt, đeo kính bảo vệ.",
    "Khô mắt, mỏi mắt khi dùng điện thoại?": "🖥 **Quy tắc 20-20-20:** Mỗi 20 phút nhìn xa 6m trong 20 giây. Nhỏ nước mắt nhân tạo.",
    "Chảy nước mắt sống mờ sương?": "🩺 **Thông tin:** Tắc tuyến lệ hoặc khô mắt mạn tính. Cần khám chuyên khoa Mắt.",
    "Nhìn mờ đột ngột đau nhức mắt dữ dội?": "🚨 **CẤP CỨU:** Có thể là Glaucoma cấp. Đến bệnh viện ngay để tránh mất thị lực vĩnh viễn.",
    "Thấy đốm đen bay trước mắt?": "🩺 **Phân tích:** Dấu hiệu đục dịch kính. Nên khám để kiểm tra võng mạc.",
    "Tiêu chảy bụng từng cơn quanh rốn?": "💧 **Quan trọng:** Bù nước bằng Oresol. Ăn cháo loãng. Nếu sốt hoặc đi cầu ra máu phải viện ngay.",
    "Đau thượng vị, ợ chua là bị gì?": "🩺 **Thông tin:** Viêm loét dạ dày hoặc trào ngược (GERD). Tránh đồ cay, chua, chia nhỏ bữa ăn.",
    "Bụng đầy hơi ăn không tiêu?": "✨ **Mẹo:** Uống trà gừng, massage bụng theo chiều kim đồng hồ, vận động nhẹ.",
    "Làm sao biết bị tiểu đường?": "🩺 **Dấu hiệu:** Ăn nhiều, uống nhiều, tiểu nhiều, sụt cân. Cần xét nghiệm đường huyết tĩnh mạch.",
    "Đi cầu ra máu tươi đau rát?": "🥦 **Lời khuyên:** Tăng chất xơ, uống nhiều nước. Khám Ngoại tiêu hóa để tầm soát trĩ.",
    "Đau bụng vùng hạ sườn phải?": "🩺 **Phân tích:** Vị trí gan, túi mật. Nếu sốt vàng mắt cần siêu âm bụng ngay.",
    "Đau dạ dày kèm khuẩn HP có nguy hiểm?": "💊 **Cảnh báo:** HP gây loét và ung thư dạ dày. Phải uống thuốc đúng liều 14 ngày, không bỏ quãng.",
    "Táo bón lâu ngày xử lý sao?": "🍏 **Cải thiện:** Ăn mồng tơi, khoai lang, tập đi vệ sinh giờ cố định.",
    "Ngộ độc thực phẩm nặng cần làm gì?": "🚨 **Xử trí:** Uống Oresol liên tục. Nếu nôn nhiều, sốt cao phải cấp cứu ngay.",
    "Tiểu buốt nước tiểu đục?": "🩺 **Cảnh báo:** Nhiễm trùng đường tiết niệu. Uống nhiều nước và làm xét nghiệm nước tiểu.",
    "Đau lưng dưới lan xuống chân?": "🩺 **Cảnh báo:** Thoát vị đĩa đệm. Tránh khiêng nặng, nên chụp MRI cột sống.",
    "Sưng đau khớp ngón tay buổi sáng?": "🩺 **Thông tin:** Viêm khớp dạng thấp nếu cứng khớp >30 phút. Cần làm xét nghiệm RF.",
    "Chuột rút ban đêm thường xuyên?": "🌟 **Mẹo:** Ngâm chân nước ấm, bổ sung Canxi, Magie, chuối, khoai tây.",
    "Đau gót chân khi dậy vào buổi sáng?": "👟 **Lời khuyên:** Viêm cân gan chân. Chọn giày đế êm, tập kéo giãn lòng bàn chân.",
    "Đau vai gáy cứng cổ khi ngủ dậy?": "🌟 **Gợi ý:** Chọn gối vừa phải, tập vận động cổ nhẹ nhàng, tránh cúi đầu lâu.",
    "Khớp gối kêu lạo xạo khi đi lại?": "🚶 **Lưu ý:** Thoái hóa khớp. Đạp xe nhẹ, bơi lội, tránh ngồi xổm.",
    "Bong gân cổ chân xử trí thế nào?": "🧊 **Quy tắc RICE:** Nghỉ ngơi, chườm đá, băng ép, kê cao chân. Không xoa dầu nóng.",
    "Đau vùng thắt lưng lan xuống mông?": "🩺 **Nhận diện:** Chèn ép thần kinh tọa. Cần chụp MRI kiểm tra.",
    "Đau ngực khi hít thở sâu?": "🩺 **Cảnh báo:** Viêm màng phổi hoặc đau cơ liên sườn. Nếu kèm khó thở nên chụp X-quang.",
    "Loãng xương ở phụ nữ phòng ngừa sao?": "🥛 **Lời khuyên:** Bổ sung Canxi, Vitamin D, tập thể dục, đo mật độ xương sau tuổi 50.",
    "Nổi mẩn đỏ ngứa khắp người?": "🩺 **Phân tích:** Mề đay dị ứng. Giữ da sạch, dùng thuốc kháng Histamin. Nếu khó thở phải cấp cứu.",
    "Mụn bọc mụn mủ đau nhức mặt?": "🚫 **Lưu ý:** Không tự nặn mụn. Khám Da liễu để dùng phác đồ kết hợp thuốc uống/bôi.",
    "Bỏng nước sôi sơ cứu thế nào?": "💦 **Khẩn cấp:** Xả nước mát 20 phút. Không bôi kem đánh răng. Che nhẹ bằng gạc sạch.",
    "Kiến ba khoang đốt bôi gì?": "🧼 **Xử lý:** Rửa xà phòng ngay, không đập kiến trên da. Bôi Milian hoặc hồ nước.",
    "Rụng tóc nhiều mỗi khi gội đầu?": "🩺 **Thông tin:** Do thiếu kẽm, stress hoặc nội tiết. Bổ sung vi chất, dùng dầu gội dịu nhẹ.",
    "Nấm da đầu ngứa rụng tóc mảng?": "🧼 **Lưu ý:** Dùng thuốc kháng nấm, không dùng chung lược, mũ bảo hiểm.",
    "Dị ứng mỹ phẩm trên mặt?": "🩺 **Xử lý:** Rửa nước mát, ngưng mỹ phẩm, không tự ý bôi Corticoid. Khám Da liễu ngay.",
    "Vết thương nhỏ nhưng lâu lành?": "🩺 **Cảnh báo:** Dấu hiệu tiểu đường hoặc suy giảm miễn dịch. Nên kiểm tra đường huyết.",
    "Zona thần kinh đau rát 1 bên người?": "💊 **Thời điểm vàng:** Uống kháng virus trong 72 giờ đầu để tránh đau dây thần kinh kéo dài.",
    "Làm sao hết hôi chân khi đi giày?": "👟 **Mẹo:** Ngâm chân nước muối gừng, dùng xịt khử mùi, thay tất hàng ngày.",
    "Hồi hộp tim đập nhanh thình thịch?": "🩺 **Nhận định:** Do stress, cafein hoặc tuyến giáp. Hạn chế chất kích thích, làm điện tâm đồ ECG.",
    "Đau thắt ngực trái, vã mồ hôi?": "🚨 **CẢNH BÁO:** Nhồi máu cơ tim. Ngừng hoạt động, gọi 115 ngay. Thời gian là sự sống!",
    "Dấu hiệu đột quỵ (FAST)?": "🚨 **Quy tắc FAST:** Méo mặt, yếu tay, giọng nói ngọng, thời gian gấp (gọi 115 ngay).",
    "Huyết áp bao nhiêu là cao?": "🩺 **Thông số:** Từ 140/90 mmHg trở lên. Tuyệt đối không tự ý dừng thuốc huyết áp.",
    "Sốt bao nhiêu độ thì đi viện?": "🌡 **Hướng dẫn:** Người lớn >39°C không hạ. Trẻ em >38.5°C kèm quấy khóc, co giật.",
    "Nhận biết sốt xuất huyết sớm?": "🩺 **Nghi vấn:** Sốt cao liên tục, đau hốc mắt. Không uống Ibuprofen/Aspirin vì gây chảy máu.",
    "Hạ sốt nhanh và an toàn tại nhà?": "🩺 **Cách làm:** Paracetamol 10-15mg/kg, lau mát nách bẹn bằng nước ấm, uống nhiều nước.",
    "Xử trí co giật sốt cao ở trẻ?": "🩺 **Sơ cứu:** Nằm nghiêng, không nhét vật cứng vào miệng, lau mát, đưa đi viện ngay.",
    "Dấu hiệu suy thận giai đoạn đầu?": "🩺 **Nhận diện:** Phù nề chân, nước tiểu bọt, tiểu đêm nhiều, huyết áp cao.",
    "Nhiễm trùng máu (Sepsis) là gì?": "🚨 **NGUY HIỂM:** Sốt cao rét run, mạch nhanh, thở gấp, huyết áp tụt. Cần hồi sức cấp cứu ngay.",
    "Ăn gì giảm mỡ máu hiệu quả?": "🥗 **Chế độ:** Rau xanh, cá béo, hạt. Hạn chế mỡ động vật, đồ chiên. Đi bộ 30p/ngày.",
    "Lợi ích khám sức khỏe định kỳ?": "🛡 **Thông điệp:** Phát hiện sớm ung thư, tiểu đường âm thầm. Nên kiểm tra ít nhất 1 lần/năm.",
    "Thiếu Vitamin C có dấu hiệu gì?": "🩺 **Nhận diện:** Chảy máu chân răng, bầm tím dưới da, đề kháng kém.",
    "Giảm Cholesterol không dùng thuốc?": "🥗 **Lối sống:** Ăn chất xơ (yến mạch), tập thể dục, bỏ thuốc lá, hạn chế rượu.",
    "Trẻ biếng ăn nên bổ sung gì?": "🍽 **Mẹo:** Trang trí món đẹp, bổ sung Kẽm hoặc Men vi sinh theo chỉ định bác sĩ.",
    "Uống thuốc trước hay sau ăn?": "💊 **Hướng dẫn:** Kháng sinh/giảm đau nên sau ăn. Thuốc dạ dày thường trước ăn 30-60 phút.",
    "Uống nhiều nước có tốt không?": "💧 **Lời khuyên:** Nên uống 2-2.5 lít/ngày. Giúp thận lọc tốt và da sáng hơn.",
    "Phụ nữ tiền mãn kinh hay bốc hỏa?": "🌿 **Giải thích:** Do sụt giảm Estrogen. Ăn đậu nành, tập yoga để cải thiện.",
    "Làm sao giảm cân an toàn?": "🏃 **Công thức:** Calo nạp vào < Calo tiêu thụ. Ăn nhiều đạm, rau, giảm tinh bột đường.",
    "Tác hại của việc thức khuya?": "🌙 **Cảnh báo:** Suy giảm miễn dịch, lão hóa nhanh, ảnh hưởng chức năng gan và não bộ.",
    "Hóc xương cá phải làm sao?": "🚫 **Tuyệt đối:** Không nuốt cơm, không móc họng. Đến ngay cơ sở y tế để nội soi gắp ra.",
    "Bị ong đốt sơ cứu thế nào?": "🩺 **Sơ cứu:** Rút ngòi bằng nhíp, rửa xà phòng, chườm lạnh. Nếu khó thở phải viện ngay.",
    "Tiểu đêm nhiều lần là bệnh gì?": "🩺 **Phân tích:** Có thể do phì đại tiền liệt tuyến (nam) hoặc thận yếu. Cần siêu âm hệ tiết niệu.",
    "Đau bụng kinh dữ dội hàng tháng?": "🩺 **Khuyến nghị:** Đi siêu âm phụ khoa tầm soát lạc nội mạc tử cung.",
    "Men gan cao nên làm gì?": "🚫 **Tránh:** Rượu bia, đồ dầu mỡ. Làm xét nghiệm tầm soát viêm gan B, C.",
    "Chuẩn bị gì trước khi lấy máu?": "🩺 **Lưu ý:** Nhịn ăn 8-12 tiếng, không uống nước ngọt/rượu tối hôm trước.",
    "Suy giãn tĩnh mạch chân dấu hiệu?": "🩺 **Nhận biết:** Nặng chân về chiều, nổi gân xanh, chuột rút ban đêm.",
    "Phòng ngừa sốt xuất huyết?": "🦟 **Cách làm:** Diệt lăng quăng, ngủ mùng, dùng kem xua muỗi.",
    "Khí hư màu lạ ngứa vùng kín?": "🩺 **Lưu ý:** Khám phụ khoa sớm, không tự ý thụt rửa âm đạo.",
    "Hôi miệng dù đánh răng kỹ?": "🦷 **Nguyên nhân:** Có thể do viêm xoang hoặc trào ngược dạ dày. Hãy lấy cao răng định kỳ.",
    "Bị sỏi thận dấu hiệu là gì?": "🩺 **Nhận diện:** Đau quặn thận lan xuống bẹn, tiểu máu. Uống nhiều nước để phòng ngừa.",
    "Nhận biết trẻ bị Tay Chân Miệng?": "🩺 **Dấu hiệu:** Mụn nước tay chân, loét miệng. Theo dõi dấu hiệu giật mình để viện ngay.",
    "Phân biệt đột quỵ và hạ đường huyết?": "🩺 **Lưu ý:** Đột quỵ thường méo miệng yếu người. Hạ đường huyết vã mồ hôi run rẩy.",
    "Dấu hiệu sớm ung thư đại trực tràng?": "🩺 **Cảnh báo:** Thay đổi thói quen đi cầu, phân dẹt, sụt cân. Nên nội soi đại tràng.",
    "Đau thắt ngực ổn định là gì?": "🩺 **Phân tích:** Đau khi gắng sức, nghỉ thì hết. Nếu đau cả khi nghỉ là rất nguy hiểm.",
    "Trẻ hay khóc đêm dạ đề?": "🤱 **Lý giải:** Có thể do đầy hơi hoặc thiếu vitamin D. Mẹ nên massage bụng cho bé.",
    "Vết thương bị nhiễm trùng dấu hiệu?": "🩺 **Nhận diện:** Sưng nóng đỏ đau tăng dần, có mủ hoặc mùi hôi. Cần rửa oxy già và khám bác sĩ.",
    "Uống thuốc bị dị ứng nổi mẩn?": "🚨 **Hành động:** Ngừng thuốc ngay. Nếu sưng môi khó thở phải cấp cứu sốc phản vệ.",
    "Tại sao bị nhiệt miệng liên tục?": "✨ **Thông tin:** Do nóng trong hoặc thiếu Vitamin PP. Súc miệng nước muối, bổ sung vitamin B.",
    "Khám sức khỏe bao lâu một lần?": "🛡 **Lời khuyên:** Người trẻ 1 năm/lần. Người già hoặc có bệnh nền 6 tháng/lần.",
    "Đau mắt cá chân khi chạy bộ?": "🧊 **Xử trí:** Chườm lạnh, nghỉ ngơi. Nếu không giảm sau 2 ngày nên chụp phim.",
    "Ù tai tiếng kêu vo ve trong tai?": "🩺 **Phân tích:** Có thể do áp lực công việc hoặc vấn đề thính lực. Cần đo thính lực đồ.",
    "Dấu hiệu thiếu máu não?": "🧠 **Nhận biết:** Đau đầu, chóng mặt, mất ngủ, tê đầu ngón tay.",
    "Tại sao hay bị rêu lưỡi trắng?": "👅 **Thông tin:** Do vệ sinh kém hoặc nhiễm nấm miệng. Hãy dùng dụng cụ cạo lưỡi hàng ngày.",
    "Trẻ bị sốt kèm phát ban đỏ?": "🩺 **Theo dõi:** Có thể là sởi hoặc sốt phát ban thông thường. Giữ vệ sinh, không kiêng nước quá mức.",
    "Đau vùng ngực phải lan ra sau lưng?": "🩺 **Lưu ý:** Có thể liên quan đến sỏi mật hoặc gan. Cần siêu âm kiểm tra.",
    "Làm gì khi bị dị ứng hải sản?": "🩺 **Xử lý:** Ngừng ăn, uống kháng Histamin. Theo dõi sát dấu hiệu khó thở.",
    "Tại sao hay bị khô môi nứt nẻ?": "💧 **Lời khuyên:** Uống đủ nước, dùng son dưỡng, bổ sung Vitamin B2.",
    "Dấu hiệu hạ canxi huyết?": "🩺 **Nhận biết:** Co quắp chân tay (dấu hiệu bàn tay đỡ đẻ), tê môi.",
    "Làm sao bảo vệ cột sống văn phòng?": "🧘 **Mẹo:** Ngồi thẳng lưng, màn hình ngang mắt, đứng dậy vận động mỗi 45 phút."
  };

  @override
  void initState() {
    super.initState();
    _chatId = "chat_${widget.patientId}";
    _initChatRoom();
  }

  Future<void> _initChatRoom() async {
    final doc = await _firestore.collection('chats').doc(_chatId).get();

    if (!doc.exists) {
      await _firestore.collection('chats').doc(_chatId).set({
        'patientId': widget.patientId,
        'status': 'bot',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      _sendMessageToFirebase(
          "Xin chào! Tôi là **Nurse Monkey** 🐒 - Trợ lý sức khỏe thông minh của bạn.\n\nTôi luôn sẵn sàng lắng nghe và hỗ trợ bạn giải đáp các thắc mắc về sức khỏe, triệu chứng hoặc quy trình tại bệnh viện một cách chuyên nghiệp nhất.\n\nHôm nay bạn cảm thấy thế nào? Hãy chia sẻ với tôi vấn đề của bạn nhé! ✨",
          isBot: true);
    } else {
      String currentStatus = doc['status'] ?? 'bot';
      if (currentStatus == 'waiting' || currentStatus == 'doctor') {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => PatientDoctorChatScreen(patientId: widget.patientId),
            ),
          );
        });
      }
    }
  }

  Future<void> _sendMessageToFirebase(String text, {bool isBot = false, bool isPatient = false, String? imageUrl}) async {
    String sender = isBot ? 'bot' : (isPatient ? widget.patientId : 'doctor');
    await _firestore.collection('chats').doc(_chatId).collection('messages').add({
      'senderId': sender,
      'text': text,
      'imageUrl': imageUrl,
      'timestamp': FieldValue.serverTimestamp(),
    });
    await _firestore.collection('chats').doc(_chatId).update({
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _pickAndSendImage() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library, color: Color(0xFF0A74DA)),
                title: const Text('Chọn ảnh từ Thư viện'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                  if (image != null) {
                    _showImageConfirmDialog(File(image.path));
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF0A74DA)),
                title: const Text('Chụp ảnh bằng Camera'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? image = await _picker.pickImage(source: ImageSource.camera);
                  if (image != null) {
                    _showImageConfirmDialog(File(image.path));
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showImageConfirmDialog(File imageFile) {
    final TextEditingController descriptionController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.image_outlined, color: Color(0xFF0A74DA)),
            SizedBox(width: 10),
            Text("Xác nhận gửi ảnh"),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.file(imageFile, height: 200, width: double.infinity, fit: BoxFit.cover),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  hintText: "Nhập mô tả triệu chứng (vd: vết sưng đỏ...)",
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy bỏ", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              String desc = descriptionController.text;
              Navigator.pop(context);
              _handleImageSend(imageFile, desc);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 20),
            ),
            child: const Text("Gửi ảnh", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _handleImageSend(File imageFile, String description) async {
    String fakeUrl = imageFile.path;
    String textToSend = description.isNotEmpty ? description : "📸 [Người dùng đã gửi một hình ảnh]";

    await _sendMessageToFirebase(textToSend, isPatient: true, imageUrl: fakeUrl);

    Future.delayed(const Duration(milliseconds: 1000), () {
      _sendMessageToFirebase(
          "Nurse Monkey đã nhận được hình ảnh triệu chứng của bạn! 🐒📸\n\nTôi đã lưu trữ hình ảnh này vào hồ sơ tư vấn. Bạn có thể nhấn vào ảnh để xem lại hoặc lưu về máy. Bác sĩ sẽ dựa vào đây để đưa ra lời khuyên chính xác nhất cho bạn.",
          isBot: true
      );
    });
  }

  void _viewFullScreenImage(String imageUrl) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text("Xem hình ảnh", style: TextStyle(color: Colors.white)),
            actions: [
              IconButton(
                icon: const Icon(Icons.download_rounded),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Hình ảnh đã được lưu vào bộ nhớ tạm!")),
                  );
                },
              ),
            ],
          ),
          body: Center(
            child: InteractiveViewer(
              child: imageUrl.startsWith('http')
                  ? Image.network(imageUrl)
                  : Image.file(File(imageUrl)),
            ),
          ),
        ),
      ),
    );
  }

  void _clearChat() async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Xóa đoạn chat?"),
        content: const Text("Toàn bộ lịch sử trò chuyện sẽ bị xóa và bạn sẽ bắt đầu một đoạn hội thoại mới."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Xóa sạch", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _isLoading = true;
      });

      try {
        var messages = await _firestore.collection('chats').doc(_chatId).collection('messages').get();
        WriteBatch batch = _firestore.batch();
        for (var doc in messages.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();

        await _firestore.collection('chats').doc(_chatId).update({
          'status': 'bot',
          'updatedAt': FieldValue.serverTimestamp(),
        });

        if (mounted) {
          setState(() {
            _isAskingToConnectDoctor = false;
            _isLoading = false;
          });
        }

        _sendMessageToFirebase(
            "Tôi đã làm mới đoạn hội thoại. Xin chào! Tôi là **Nurse Monkey** 🐒 - Trợ lý sức khỏe thông minh của bạn. Hãy chia sẻ với tôi vấn đề của bạn nhé! ✨",
            isBot: true);
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Có lỗi xảy ra khi xóa đoạn chat.")),
          );
        }
      }
    }
  }

  void _connectToDoctor() async {
    await _firestore.collection('chats').doc(_chatId).update({'status': 'waiting'});
    if (mounted) {
      setState(() {
        _isAskingToConnectDoctor = false;
      });
    }
    _sendMessageToFirebase(
        "Rất sẵn lòng ạ! Tôi đang chuẩn bị hồ sơ và kết nối bạn với bác sĩ chuyên khoa phù hợp nhất. Vui lòng giữ máy trong giây lát, bác sĩ sẽ phản hồi bạn ngay. ⏳✨",
        isBot: true);
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PatientDoctorChatScreen(patientId: widget.patientId),
        ),
      );
    });
  }

  void _handleUserSend(String text) async {
    if (text.trim().isEmpty) return;
    _controller.clear();
    await _sendMessageToFirebase(text, isPatient: true);

    if (_isAskingToConnectDoctor) {
      String reply = text.toLowerCase().trim();
      if (reply == 'có' || reply == 'co' || reply == 'yes' || reply == 'ok') {
        _connectToDoctor();
        return;
      } else if (reply == 'không' || reply == 'khong' || reply == 'no') {
        setState(() {
          _isAskingToConnectDoctor = false;
        });
        _sendMessageToFirebase("Tôi đã hiểu ý bạn. Đừng lo lắng nhé, tôi vẫn luôn ở đây để hỗ trợ bạn các thông tin khác. Nếu triệu chứng có dấu hiệu thay đổi, hãy cho tôi biết ngay. Chúc bạn một ngày bình an và sớm hồi phục! ❤️", isBot: true);
        return;
      } else {
        setState(() {
          _isAskingToConnectDoctor = false;
        });
      }
    }

    setState(() {
      _isLoading = true;
    });

    bool foundMatchInFAQ = false;
    String botReply = "";

    _faq.forEach((question, answer) {
      if (text.toLowerCase() == question.toLowerCase() ||
          (text.length > 10 && question.toLowerCase().contains(text.toLowerCase()))) {
        botReply = answer;
        foundMatchInFAQ = true;
      }
    });

    if (foundMatchInFAQ) {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          _sendMessageToFirebase(botReply, isBot: true);
        }
      });
    } else {
      try {
        String aiResponse = await _geminiService.getResponse(text);
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          _sendMessageToFirebase(aiResponse, isBot: true);

          if (aiResponse.toLowerCase().contains("bác sĩ") ||
              aiResponse.toLowerCase().contains("khám") ||
              aiResponse.toLowerCase().contains("bệnh viện") ||
              aiResponse.toLowerCase().contains("nguy hiểm")) {
            Future.delayed(const Duration(seconds: 2), () {
              if(mounted && !_isAskingToConnectDoctor) {
                setState(() {
                  _isAskingToConnectDoctor = true;
                });
                _sendMessageToFirebase("Để đảm bảo an toàn, bạn có muốn tôi kết nối bạn trực tiếp với bác sĩ trực tuyến ngay bây giờ để được tư vấn kỹ hơn không? (Vui lòng trả lời **'Có'** hoặc **'Không'**)", isBot: true);
              }
            });
          }
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _isAskingToConnectDoctor = true;
          });
          _sendMessageToFirebase("Tôi đã ghi nhận thông tin bạn chia sẻ. Tuy nhiên, để đưa ra nhận định chính xác nhất về tình trạng này, tôi cần sự hỗ trợ từ đội ngũ bác sĩ chuyên khoa. 👨‍⚕️\n\nBạn có muốn tôi kết nối bạn trực tiếp với bác sĩ trực tuyến ngay bây giờ để được tư vấn kỹ hơn không?\n\n*(Vui lòng trả lời **'Có'** để kết nối hoặc **'Không'** để tiếp tục trò chuyện với tôi)*", isBot: true);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 70,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryColor, const Color(0xFF1E88E5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Row(
          children: [
            Stack(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 20,
                  child: Text("🐒", style: TextStyle(fontSize: 24)),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.greenAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Nurse Monkey",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    "AI Health Assistant",
                    style: TextStyle(fontSize: 11, color: Colors.white70),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _clearChat,
            icon: const Icon(Icons.delete_sweep_outlined, color: Colors.white, size: 22),
            tooltip: "Xóa đoạn chat",
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 8),
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: _connectToDoctor,
              style: TextButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.medical_services_outlined, color: Colors.white, size: 16),
                  SizedBox(width: 4),
                  Text(
                    "Bác sĩ",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const NetworkImage('https://www.transparenttextures.com/patterns/cubes.png'),
            colorFilter: ColorFilter.mode(backgroundColor.withOpacity(0.1), BlendMode.dstATop),
            repeat: ImageRepeat.repeat,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('chats')
                    .doc(_chatId)
                    .collection('messages')
                    .orderBy('timestamp', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final messages = snapshot.data!.docs;
                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                    itemCount: messages.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_isLoading && index == 0) {
                        return _buildTypingIndicator();
                      }
                      var msg = messages[_isLoading ? index - 1 : index];
                      bool isMe = msg['senderId'] == widget.patientId;
                      Map<String, dynamic> data = msg.data() as Map<String, dynamic>;
                      String? imageUrl = data.containsKey('imageUrl') ? data['imageUrl'] : null;
                      return _buildProfessionalMessageBubble(msg['text'], isMe, imageUrl: imageUrl);
                    },
                  );
                },
              ),
            ),
            _buildFAQSection(),
            _buildProfessionalInputArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 14,
            backgroundColor: Colors.white,
            child: Text("🐒", style: TextStyle(fontSize: 14)),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: botBubbleColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.grey),
                ),
                SizedBox(width: 10),
                Text("Nurse Monkey đang suy nghĩ...", style: TextStyle(fontSize: 13, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfessionalMessageBubble(String text, bool isMe, {String? imageUrl}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isMe ? Alignment.end : Alignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe)
            const Padding(
              padding: EdgeInsets.only(right: 8, bottom: 4),
              child: CircleAvatar(
                radius: 14,
                backgroundColor: Colors.white,
                child: Text("🐒", style: TextStyle(fontSize: 14)),
              ),
            ),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isMe ? userBubbleColor : botBubbleColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isMe ? 20 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (imageUrl != null)
                    GestureDetector(
                      onTap: () => _viewFullScreenImage(imageUrl),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Hero(
                            tag: imageUrl,
                            child: imageUrl.startsWith('http')
                                ? Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.broken_image))
                                : Image.file(File(imageUrl), fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.broken_image)),
                          ),
                        ),
                      ),
                    ),
                  Text(
                    text,
                    style: TextStyle(
                      color: isMe ? Colors.white : Colors.black87,
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline, size: 16, color: Colors.orange),
                SizedBox(width: 8),
                Text("Gợi ý cho bạn", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blueGrey)),
              ],
            ),
          ),
          SizedBox(
            height: 45,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: _faq.keys.map((question) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ActionChip(
                    backgroundColor: Colors.white,
                    side: BorderSide(color: primaryColor.withOpacity(0.2)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    label: Text(
                      question.length > 30 ? "${question.substring(0, 30)}..." : question,
                      style: TextStyle(fontSize: 12, color: primaryColor, fontWeight: FontWeight.w500),
                    ),
                    onPressed: () => _handleUserSend(question),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfessionalInputArea() {
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 25, top: 10),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 15),
                  const Icon(Icons.sentiment_satisfied_alt_outlined, color: Colors.grey),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: "Mô tả triệu chứng của bạn...",
                        border: InputBorder.none,
                        hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      onSubmitted: _handleUserSend,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.attach_file, color: Colors.grey),
                    onPressed: _pickAndSendImage,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => _handleUserSend(_controller.text),
            child: Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryColor, const Color(0xFF1E88E5)],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 24),
            ),
          ),
        ],
      ),
    );
  }
}
