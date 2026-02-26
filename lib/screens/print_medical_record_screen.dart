import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/appointment.dart';
import '../models/examination.dart';
import '../models/prescription_medicine.dart';

class PrintMedicalRecordScreen extends StatelessWidget {
  final Appointment appointment;
  final Examination examination;
  final List<PrescriptionMedicine> medicines;
  final DateTime? reExaminationDate;
  final int patientIndex;
  const PrintMedicalRecordScreen({
    super.key,
    required this.appointment,
    required this.examination,
    required this.medicines,
    required this.reExaminationDate,
    required this.patientIndex,
  });
  int get totalPrice =>
      medicines.fold(0, (sum, m) => sum + m.total);
  String money(int value) =>
      "${NumberFormat('#,###', 'vi_VN').format(value)}₫";
  String formatDate(DateTime date) =>
      DateFormat('dd/MM/yyyy').format(date);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("📄 Đơn thuốc"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                "Ngày khám: ${formatDate(examination.createdAt)}",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(height: 32),
            const Text(
              "Triệu chứng",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              examination.symptoms.trim().isEmpty
                  ? "Không ghi nhận"
                  : examination.symptoms,
            ),

            const SizedBox(height: 20),
            const Text(
              "Đơn thuốc",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),

            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    color: Colors.grey.shade200,
                    child: Row(
                      children: const [
                        _Cell("Tên thuốc", flex: 3, bold: true),
                        _Cell("Hàm lượng", flex: 2, bold: true),
                        _Cell("Sáng", flex: 1, bold: true),
                        _Cell("Trưa", flex: 1, bold: true),
                        _Cell("Chiều", flex: 1, bold: true),
                        _Cell("Tối", flex: 1, bold: true),
                        _Cell("Ngày", flex: 1, bold: true),
                        _Cell("Giá", flex: 2, bold: true),
                        _Cell("Tổng", flex: 2, bold: true),
                      ],
                    ),
                  ),
                  medicines.isEmpty
                      ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text("Không có thuốc"),
                  )
                      : Column(
                    children: medicines.map((m) {
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Colors.black12),
                          ),
                        ),
                        child: Row(
                          children: [
                            _Cell(m.name, flex: 3),
                            _Cell(m.dosage, flex: 2),
                            _Cell("${m.morning}", flex: 1),
                            _Cell("${m.noon}", flex: 1),
                            _Cell("${m.afternoon}", flex: 1),
                            _Cell("${m.evening}", flex: 1),
                            _Cell("${m.days}", flex: 1),
                            _Cell(money(m.price), flex: 2),
                            _Cell(money(m.total), flex: 2),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            Text(
              "Tổng tiền: ${money(totalPrice)}",
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const Divider(height: 32),
            Text(
              "Thời gian tạo đơn: "
                  "${DateFormat('HH:mm dd/MM/yyyy').format(examination.createdAt)}",
            ),
            const SizedBox(height: 10),
            Text(
              "Thời gian tái khám: "
                  "${reExaminationDate != null ? formatDate(reExaminationDate!) : "Chưa hẹn"}",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const Divider(height: 32),
            Text(
              "Ghi chú của bác sĩ:",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              examination.note.trim().isEmpty
                  ? "Không có ghi chú"
                  : examination.note,
              style: const TextStyle(
                fontStyle: FontStyle.italic,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: QrImageView(
                data: "dti$patientIndex",
                size: 130,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Bệnh nhân ${appointment.patientName} vui lòng mang đơn này "
                  "đến nhà thuốc trong bệnh viện để nhận thuốc và thanh toán.",
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}
class _Cell extends StatelessWidget {
  final String text;
  final int flex;
  final bool bold;

  const _Cell(
      this.text, {
        required this.flex,
        this.bold = false,
      });
  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
