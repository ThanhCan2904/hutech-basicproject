import 'package:flutter/material.dart';

class SendEmailScreen extends StatefulWidget {
  final String toEmail;
  final String patientName;
  final String reason;

  const SendEmailScreen({
    super.key,
    required this.toEmail,
    required this.patientName,
    required this.reason,
  });

  @override
  State<SendEmailScreen> createState() => _SendEmailScreenState();
}

class _SendEmailScreenState extends State<SendEmailScreen> {
  final TextEditingController contentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    contentCtrl.text =
    "Xin chào ${widget.patientName},\n\n"
        "Lịch khám của bạn đã bị hủy.\n"
        "Lý do: ${widget.reason}\n\n"
        "Vui lòng đặt lại lịch nếu cần.\n\n"
        "Trân trọng.";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gửi email cho bệnh nhân"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text("📧 Gửi tới: ${widget.toEmail}"),
            const SizedBox(height: 12),
            TextField(
              controller: contentCtrl,
              maxLines: 8,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Nội dung email",
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.send),
              label: const Text("Gửi email"),
              onPressed: () async {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("📨 Đã gửi email"),
                  ),
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
