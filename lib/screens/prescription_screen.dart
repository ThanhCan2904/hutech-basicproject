import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/appointment.dart';
import '../models/examination.dart';
import '../models/prescription_medicine.dart';
import '../services/prescription_service.dart';
import 'ReExaminationScreen.dart';

class PrescriptionScreen extends StatefulWidget {
  final Examination examination;
  final Appointment appointment;
  final List<PrescriptionMedicine> medicines;
  const PrescriptionScreen({
    super.key,
    required this.examination,
    required this.appointment,
    required this.medicines,
  });
  @override
  State<PrescriptionScreen> createState() => _PrescriptionScreenState();
}
class _PrescriptionScreenState extends State<PrescriptionScreen> {
  final PrescriptionService service = PrescriptionService();
  late List<PrescriptionMedicine> _medicines;
  bool saving = false;
  @override
  void initState() {
    super.initState();
    _medicines = List<PrescriptionMedicine>.from(widget.medicines);
  }
  int get totalPrice =>
      _medicines.fold(0, (sum, m) => sum + m.total);

  String formatMoney(int value) {
    final f = NumberFormat("#,###", "vi_VN");
    return "${f.format(value)}₫";
  }
  void deleteMedicine(int index) {
    setState(() {
      _medicines.removeAt(index);
    });
  }
  void editMedicine(int index) {
    final m = _medicines[index];
    final daysCtrl = TextEditingController(text: m.days.toString());
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("✏️ Sửa thuốc"),
        content: TextField(
          controller: daysCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Số ngày uống",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            onPressed: () {
              final days = int.tryParse(daysCtrl.text);
              if (days == null || days <= 0) return;

              final newTotal = days *
                  (m.morning + m.noon + m.afternoon + m.evening) *
                  m.price;

              setState(() {
                _medicines[index] = m.copyWith(
                  days: days,
                  total: newTotal,
                );
              });

              Navigator.pop(context);
            },
            child: const Text("Lưu"),
          ),
        ],
      ),
    );
  }
  Future<void> savePrescription() async {
    setState(() => saving = true);
    await service.createPrescription(
      appointment: widget.appointment,
      examination: widget.examination,
      medicines: _medicines,
      total: totalPrice,
    );
    setState(() => saving = false);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ReExaminationScreen(
          appointment: widget.appointment,
          examination: widget.examination,
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🧾 Đơn thuốc"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _infoCard(),
            const SizedBox(height: 12),
            Expanded(
              child: _medicines.isEmpty
                  ? const Center(child: Text("Chưa có thuốc"))
                  : ListView.builder(
                itemCount: _medicines.length,
                itemBuilder: (_, i) {
                  final m = _medicines[i];
                  return Card(
                    child: ListTile(
                      title: Text(
                        m.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        "Liều: ${m.dosage}\n"
                            "Uống: ${m.morning}-${m.noon}-${m.afternoon}-${m.evening} x ${m.days} ngày\n"
                            "Ghi chú: ${m.note}",
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            formatMoney(m.total),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, size: 18),
                                onPressed: () => editMedicine(i),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, size: 18),
                                onPressed: () => deleteMedicine(i),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Text(
              "Tổng tiền: ${formatMoney(totalPrice)}",
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saving ? null : savePrescription,
                child: Text(
                  saving ? "Đang lưu..." : "Lưu đơn & Hoàn tất",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _infoCard() {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.person),
        title: Text(widget.appointment.patientName),
        subtitle: Text(
          "Chẩn đoán: ${widget.examination.diagnosis}",
        ),
      ),
    );
  }
}
