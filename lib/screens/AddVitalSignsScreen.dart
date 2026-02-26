import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/appointment.dart';
import '../models/user.dart';
import '../services/vital_signs_service.dart';
import '../services/appointment_service.dart';

class AddVitalSignsScreen extends StatefulWidget {
  final Appointment appointment;
  final User nurse;

  const AddVitalSignsScreen({
    super.key,
    required this.appointment,
    required this.nurse,
  });

  @override
  State<AddVitalSignsScreen> createState() => _AddVitalSignsScreenState();
}

class _AddVitalSignsScreenState extends State<AddVitalSignsScreen> {
  final _formKey = GlobalKey<FormState>();
  final VitalSignsService _service = VitalSignsService();
  final AppointmentService _appointmentService = AppointmentService();

  final bpCtrl = TextEditingController();
  final heartCtrl = TextEditingController();
  final tempCtrl = TextEditingController();
  final sugarCtrl = TextEditingController();
  final spo2Ctrl = TextEditingController();
  final weightCtrl = TextEditingController();
  final heightCtrl = TextEditingController();
  final noteCtrl = TextEditingController();

  bool _loading = true;
  bool _alreadyRecorded = false;
  bool _canEdit = true;
  double? _bmi;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    bpCtrl.dispose();
    heartCtrl.dispose();
    tempCtrl.dispose();
    sugarCtrl.dispose();
    spo2Ctrl.dispose();
    weightCtrl.dispose();
    heightCtrl.dispose();
    noteCtrl.dispose();
    super.dispose();
  }
  Future<void> _init() async {
    final exist =
    await _service.getVitalSignsByAppointment(widget.appointment.id);
    if (exist != null) {
      _fillOldData(exist);
    }
    if (!mounted) return;
    setState(() {
      _alreadyRecorded = exist != null;
      _loading = false;
    });
  }
  void _fillOldData(Map<String, dynamic> data) {
    bpCtrl.text = data['bloodPressure'] ?? '';
    heartCtrl.text = data['heartRate'] ?? '';
    tempCtrl.text = data['temperature'] ?? '';
    sugarCtrl.text = data['bloodSugar'] ?? '';
    spo2Ctrl.text = data['spo2'] ?? '';
    weightCtrl.text = data['weight'] ?? '';
    heightCtrl.text = data['height'] ?? '';
    noteCtrl.text = data['note'] ?? '';
    _calculateBMI();
  }
  void _calculateBMI() {
    final weight = double.tryParse(weightCtrl.text);
    final heightCm = double.tryParse(heightCtrl.text);
    if (weight != null && heightCm != null && heightCm > 0) {
      final h = heightCm / 100;
      _bmi = weight / (h * h);
    } else {
      _bmi = null;
    }
    setState(() {});
  }
  String get _bmiStatus {
    if (_bmi == null) return "";
    if (_bmi! < 18.5) return "⚠️ Gầy";
    if (_bmi! < 25) return "✅ Bình thường";
    if (_bmi! < 30) return "⚠️ Thừa cân";
    return "❗ Béo phì";
  }

  Color get _bmiColor {
    if (_bmi == null) return Colors.grey;
    if (_bmi! < 25) return Colors.green;
    return Colors.orange;
  }
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final now = Timestamp.now();
      final data = {
        "appointmentId": widget.appointment.id,
        "patientId": widget.appointment.patientId,
        "patientName": widget.appointment.patientName,
        "doctorId": widget.appointment.doctorId,
        "nurseId": widget.nurse.id,
        "nurseName": widget.nurse.name,

        "bloodPressure": bpCtrl.text,
        "heartRate": heartCtrl.text,
        "temperature": tempCtrl.text,
        "bloodSugar": sugarCtrl.text,
        "spo2": spo2Ctrl.text,
        "weight": weightCtrl.text,
        "height": heightCtrl.text,
        "bmi": _bmi?.toStringAsFixed(1),
        "note": noteCtrl.text,

        "sentToDoctor": true,
        "updatedAt": now,
        if (!_alreadyRecorded) "createdAt": now,
      };
      await _service.upsertVitalSigns(
        widget.appointment.id,
        data,
      );
      await _appointmentService.updateVitalSignsInfo(
        widget.appointment.id,
        widget.nurse.id,
        widget.nurse.name,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _alreadyRecorded
                ? "✅ Đã cập nhật chỉ số sinh tồn"
                : "✅ Đã lưu chỉ số sinh tồn",
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Lỗi: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fa),
      appBar: AppBar(
        title: Text(
          _alreadyRecorded
              ? "Cập nhật chỉ số sinh tồn"
              : "Ghi chỉ số sinh tồn",
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _infoCard(),
              _section("Chỉ số sinh tồn"),
              _card([
                _num("Huyết áp (mmHg)", bpCtrl),
                _num("Nhịp tim (bpm)", heartCtrl),
                _num("Nhiệt độ (°C)", tempCtrl),
                _num("Đường huyết (mg/dL)", sugarCtrl),
                _num("SpO₂ (%)", spo2Ctrl),
              ]),

              _section("BMI"),
              _card([
                _num("Cân nặng (kg)", weightCtrl,
                    onChanged: (_) => _calculateBMI()),
                _num("Chiều cao (cm)", heightCtrl,
                    onChanged: (_) => _calculateBMI()),
                if (_bmi != null) _bmiCard(),
              ]),

              _text("Ghi chú", noteCtrl),
              const SizedBox(height: 20),
              _submitButton(),
            ],
          ),
        ),
      ),
    );
  }
  Widget _submitButton() => SizedBox(
    width: double.infinity,
    height: 50,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: _canEdit ? _save : null,
      child: Text(
        _alreadyRecorded ? "CẬP NHẬT" : "LƯU & GỬI",
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    ),
  );

  Widget _section(String t) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(t,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue)),
    ),
  );

  Widget _card(List<Widget> c) => Card(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(children: c),
    ),
  );

  Widget _num(String l, TextEditingController c,
      {Function(String)? onChanged}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: c,
        onChanged: onChanged,
        keyboardType:
        const TextInputType.numberWithOptions(decimal: true),
        validator: (v) =>
        v == null || v.isEmpty ? "Vui lòng nhập" : null,
        decoration: InputDecoration(
          labelText: l,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _text(String l, TextEditingController c) =>
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: TextFormField(
          controller: c,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: l,
            border: const OutlineInputBorder(),
          ),
        ),
      );

  Widget _bmiCard() => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: _bmiColor.withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      "BMI: ${_bmi!.toStringAsFixed(1)} ($_bmiStatus)",
      style:
      TextStyle(color: _bmiColor, fontWeight: FontWeight.bold),
    ),
  );

  Widget _infoCard() => Card(
    color: Colors.blue.shade50,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: ListTile(
      leading: const CircleAvatar(child: Icon(Icons.person)),
      title: Text(widget.appointment.patientName, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(
        "Ngày: ${widget.appointment.date}\nGiờ: ${widget.appointment.timeSlot}",
      ),
    ),
  );
}
