import 'package:flutter/material.dart';
import '../services/vital_signs_service.dart';

class EditVitalSignsScreen extends StatefulWidget {
  final Map<String, dynamic> vitalData;

  const EditVitalSignsScreen({
    super.key,
    required this.vitalData,
  });
  @override
  State<EditVitalSignsScreen> createState() => _EditVitalSignsScreenState();
}
class _EditVitalSignsScreenState extends State<EditVitalSignsScreen> {
  final _formKey = GlobalKey<FormState>();
  final VitalSignsService _service = VitalSignsService();
  late TextEditingController bpCtrl;
  late TextEditingController heartCtrl;
  late TextEditingController tempCtrl;
  late TextEditingController sugarCtrl;
  late TextEditingController spo2Ctrl;
  late TextEditingController noteCtrl;
  late bool _canEdit;
  @override
  void initState() {
    super.initState();
    final v = widget.vitalData;
    bpCtrl = TextEditingController(text: v["bloodPressure"]);
    heartCtrl = TextEditingController(text: v["heartRate"]);
    tempCtrl = TextEditingController(text: v["temperature"]);
    sugarCtrl = TextEditingController(text: v["bloodSugar"]);
    spo2Ctrl = TextEditingController(text: v["spo2"]);
    noteCtrl = TextEditingController(text: v["note"]);=
    _canEdit = _checkCanEdit();
  }
  bool _checkCanEdit() {
    final now = DateTime.now();
    final dateStr = widget.vitalData["date"];
    final timeSlot = widget.vitalData["timeSlot"];
    if (dateStr == null || timeSlot == null) return false;
    final examDate = DateTime.parse(dateStr);
    final startTimeStr = timeSlot.split(' - ')[0];
    final timeParts = startTimeStr.split(':');
    final examStartTime = DateTime(
      examDate.year,
      examDate.month,
      examDate.day,
      int.parse(timeParts[0]),
      int.parse(timeParts[1]),
    );

    return now.isBefore(examStartTime);
  }

  Future<void> _saveEdit() async {
    if (!_formKey.currentState!.validate()) return;

    await _service.updateVitalSigns(
      widget.vitalData["id"],
      {
        "bloodPressure": bpCtrl.text,
        "heartRate": heartCtrl.text,
        "temperature": tempCtrl.text,
        "bloodSugar": sugarCtrl.text,
        "spo2": spo2Ctrl.text,
        "note": noteCtrl.text,
        "updatedAt": DateTime.now().toIso8601String(),
      },
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Đã cập nhật chỉ số sinh tồn")),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sửa chỉ số sinh tồn")),
      body: !_canEdit
          ? const Center(
        child: Text(
          "❌ Đã tới hoặc qua giờ khám – không thể chỉnh sửa",
          style: TextStyle(color: Colors.red, fontSize: 16),
        ),
      )
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _field("Huyết áp", bpCtrl),
              _field("Nhịp tim", heartCtrl),
              _field("Nhiệt độ", tempCtrl),
              _field("Đường huyết", sugarCtrl),
              _field("SpO₂", spo2Ctrl),
              _field("Ghi chú", noteCtrl, maxLines: 3),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text("LƯU CHỈNH SỬA"),
                onPressed: _saveEdit,
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
      String label,
      TextEditingController c, {
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        validator: (v) =>
        v == null || v.isEmpty ? "Không được bỏ trống" : null,
      ),
    );
  }
}
