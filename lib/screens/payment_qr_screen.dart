
import 'package:flutter/material.dart';

class PaymentQRScreen extends StatelessWidget {
  final String patientName;
  const PaymentQRScreen({super.key, required this.patientName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Thanh toán phí tạo sổ")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("PHÍ DỊCH VỤ: 5.000₫", style: TextStyle(fontSize: 22, color: Colors.red, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Container(
              width: 250, height: 250,
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
              child: const Icon(Icons.qr_code_2, size: 200),
            ),
            const SizedBox(height: 20),
            const Text("Nội dung chuyển khoản:"),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(8)),
              child: Text(
                "$patientName - Tien Tao Ho So",
                style: const TextStyle(fontSize: 16, color: Colors.black54, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Xác nhận đã thanh toán"),
            )
          ],
        ),
      ),
    );
  }
}