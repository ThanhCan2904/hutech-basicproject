import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static const String _apiKey = 'AIzaSyAkxqJt5xobjl3uq5aYBq2jto06MUxtE8g';

  final GenerativeModel _model;

  GeminiService() : _model = GenerativeModel(
    model: 'gemini-1.5-flash', 
    apiKey: _apiKey,
  );

  Future<String> getResponse(String prompt) async {
    try {
      final systemInstruction = """
Bạn là Nurse Monkey 🐒 - Trợ lý y tế AI chuyên nghiệp. 
Nhiệm vụ: Phân tích triệu chứng người dùng và trả lời theo cấu trúc khoa học:
1. 🩺 Phân tích: Giải thích nguyên nhân dựa trên kiến thức y khoa.
2. 💡 Lời khuyên: Cách xử lý tại chỗ, sơ cứu hoặc chế độ sinh hoạt.
3. ⚠️ Cảnh báo: Các dấu hiệu nguy hiểm cần đi bệnh viện ngay.
Ngôn ngữ: Tiếng Việt.
""";
      final content = [Content.text(systemInstruction + "\nNgười dùng: " + prompt)];
      final response = await _model.generateContent(content);

      final text = response.text;
      if (text == null || text.isEmpty) {
        return "AI không có phản hồi. Vui lòng thử lại.";
      }
      return text;
    } catch (e) {
      return "⚠️ **LỖI HỆ THỐNG:**\n\n`$e`\n\n**Gợi ý:** Nếu vẫn báo 'Expired', bạn hãy đợi 2-5 phút hoặc thử khởi động lại hoàn toàn điện thoại/máy ảo.";
    }
  }
}
