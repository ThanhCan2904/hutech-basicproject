import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/appointment.dart';
import '../models/examination.dart';
import '../models/prescription_medicine.dart';
import '../models/medicine.dart';
import '../models/lab_request.dart';

import '../services/examination_service.dart';
import '../services/appointment_service.dart';
import '../services/medicine_service.dart';

import 'prescription_screen.dart';

class DoctorExaminationScreen extends StatefulWidget {
  final Appointment appointment;

  const DoctorExaminationScreen({
    super.key,
    required this.appointment,
  });

  @override
  State<DoctorExaminationScreen> createState() =>
      _DoctorExaminationScreenState();
}

class _DoctorExaminationScreenState extends State<DoctorExaminationScreen> {
  final symptomsCtrl = TextEditingController();
  final diagnosisCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  final labReasonCtrl = TextEditingController();
  List<String> selectedLabTypes = [];
  final List<String> availableLabTypes = ["Xét nghiệm Máu", "Xét nghiệm Nước tiểu", "X-Quang", "Siêu âm", "Nội soi", "CT-Scanner"];
  final tenThuocCtrl = TextEditingController();
  final dangCtrl = TextEditingController();
  final hamLuongCtrl = TextEditingController();
  final giaCtrl = TextEditingController();
  final moTaCtrl = TextEditingController();
  final daysCtrl = TextEditingController(text: '1');
  final medNoteCtrl = TextEditingController();
  final morningCtrl = TextEditingController(text: '0');
  final noonCtrl = TextEditingController(text: '0');
  final afternoonCtrl = TextEditingController(text: '0');
  final eveningCtrl = TextEditingController(text: '0');
  int morning = 0;
  int noon = 0;
  int afternoon = 0;
  int evening = 0;
  final examService = ExaminationService();
  final appointmentService = AppointmentService();
  final medicineService = MedicineService();
  Medicine? selectedMedicine;
  final List<PrescriptionMedicine> medicines = [];
  bool saving = false;
  int get days => int.tryParse(daysCtrl.text) ?? 1;
  int get quantityPerDay => morning + noon + afternoon + evening;
  int get totalQuantity => quantityPerDay * days;
  int get totalPrice =>
      totalQuantity * (selectedMedicine?.giaCa ?? 0);
  String formatMoney(int v) =>
      NumberFormat("#,###", "vi_VN").format(v) + "₫";
  void addMedicine() {
    if (selectedMedicine == null || quantityPerDay == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vui lòng chọn thuốc và nhập số lượng!")),
      );
      return;
    }
    setState(() {
      medicines.add(
        PrescriptionMedicine(
          medicineId: selectedMedicine!.id,
          name: selectedMedicine!.tenThuoc,
          dosage: selectedMedicine!.hamLuong,
          type: selectedMedicine!.dang,
          use: '',
          price: selectedMedicine!.giaCa,
          morning: morning,
          noon: noon,
          afternoon: afternoon,
          evening: evening,
          days: days,
          note: medNoteCtrl.text,
          total: totalPrice,
        ),
      );

      selectedMedicine = null;
      tenThuocCtrl.clear();
      dangCtrl.clear();
      hamLuongCtrl.clear();
      giaCtrl.clear();
      moTaCtrl.clear();
      medNoteCtrl.clear();
      daysCtrl.text = '1';
      
      morningCtrl.text = '0';
      noonCtrl.text = '0';
      afternoonCtrl.text = '0';
      eveningCtrl.text = '0';
      morning = noon = afternoon = evening = 0;
    });
  }

  void _showLabRequestDialog() {
    final now = DateTime.now();
    bool isLate = now.hour >= 17;
    DateTime scheduledDate = isLate ? now.add(const Duration(days: 1)) : now;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Tạo đơn yêu cầu xét nghiệm"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isLate)
                  Container(
                    padding: const EdgeInsets.all(8),
                    margin: const EdgeInsets.only(bottom: 12),
                    color: Colors.orange.shade50,
                    child: const Text(
                      "⚠️ Hiện tại đã sau 17h. Đơn xét nghiệm sẽ được hẹn vào ngày mai.",
                      style: TextStyle(color: Colors.orange, fontSize: 12),
                    ),
                  ),
                TextField(
                  controller: labReasonCtrl,
                  decoration: const InputDecoration(labelText: "Lý do cần xét nghiệm", border: OutlineInputBorder()),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                const Text("Chọn loại xét nghiệm:", style: TextStyle(fontWeight: FontWeight.bold)),
                ...availableLabTypes.map((type) => CheckboxListTile(
                  title: Text(type),
                  value: selectedLabTypes.contains(type),
                  onChanged: (val) {
                    setDialogState(() {
                      if (val == true) {
                        selectedLabTypes.add(type);
                      } else {
                        selectedLabTypes.remove(type);
                      }
                    });
                  },
                )),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
            ElevatedButton(
              onPressed: selectedLabTypes.isEmpty ? null : () async {
                final request = LabRequest(
                  appointmentId: widget.appointment.id,
                  patientId: widget.appointment.patientId,
                  patientName: widget.appointment.patientName,
                  doctorId: widget.appointment.doctorId,
                  doctorName: widget.appointment.doctorName,
                  department: widget.appointment.department,
                  reason: labReasonCtrl.text,
                  labTypes: selectedLabTypes,
                  createdAt: DateTime.now(),
                  scheduledDate: scheduledDate,
                );

                await FirebaseFirestore.instance.collection('lab_requests').add(request.toJson());
                
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("✅ Đã gửi đơn yêu cầu xét nghiệm"))
                  );
                }
              },
              child: const Text("Gửi yêu cầu"),
            ),
          ],
        ),
      ),
    );
  }

  void _viewLabResults() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('lab_requests')
              .where('appointmentId', isEqualTo: widget.appointment.id)
              .where('status', whereIn: ['completed', 'sent_to_patient'])
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Text("Chưa có kết quả xét nghiệm được gửi về."),
              ));
            }

            return ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final req = LabRequest.fromJson(
                  snapshot.data!.docs[index].data() as Map<String, dynamic>,
                  snapshot.data!.docs[index].id
                );
                
                bool isSent = req.status == 'sent_to_patient';

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Khoa XN: ${req.department}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue)),
                            if (isSent) const Icon(Icons.check_circle, color: Colors.green, size: 20),
                          ],
                        ),
                        const Divider(height: 20),
                        if (req.resultData != null)
                          ...req.resultData!.entries.map((e) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(e.key.replaceAll('_', ' ')),
                                Text(e.value.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          )),
                        const SizedBox(height: 12),
                        const Text("Chẩn đoán phòng XN:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                        Text(req.diagnosis ?? "N/A", style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isSent ? null : () async {
                              await FirebaseFirestore.instance
                                  .collection('lab_requests')
                                  .doc(req.id)
                                  .update({'status': 'sent_to_patient'});
                              
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("✅ Đã trả kết quả cho bệnh nhân thành công"))
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isSent ? Colors.grey : Colors.orange,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12)
                            ),
                            child: Text(isSent ? "ĐÃ TRẢ KẾT QUẢ" : "TRẢ KẾT QUẢ CHO BỆNH NHÂN"),
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> saveAndNext() async {
    if (symptomsCtrl.text.isEmpty || diagnosisCtrl.text.isEmpty) return;
    setState(() => saving = true);
    final exam = Examination(
      appointmentId: widget.appointment.id,
      patientId: widget.appointment.patientId,
      patientName: widget.appointment.patientName,
      doctorId: widget.appointment.doctorId,
      doctorName: widget.appointment.doctorName,
      department: widget.appointment.department,
      symptoms: symptomsCtrl.text,
      diagnosis: diagnosisCtrl.text,
      note: noteCtrl.text,
      createdAt: DateTime.now(),
      status: 'examined',
    );
    final examId = await examService.createAndReturnId(exam);
    if (examId != null) {
      final examWithId = exam.copyWith(examId: examId);
      await appointmentService.updateStatus(widget.appointment.id, 'examined');
      Navigator.push(context, MaterialPageRoute(builder: (_) => PrescriptionScreen(
        examination: examWithId, appointment: widget.appointment, medicines: medicines,
      )));
    }
    setState(() => saving = false);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🩺 Khám & kê đơn"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.blue),
            onPressed: () {
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("🔄 Đang cập nhật kết quả xét nghiệm mới nhất...")),
              );
            },
            tooltip: "Làm mới kết quả",
          ),
          IconButton(
            icon: const Icon(Icons.assignment_turned_in, color: Colors.green),
            onPressed: _viewLabResults,
            tooltip: "Xem kết quả XN",
          ),
          IconButton(
            icon: const Icon(Icons.biotech, color: Colors.blue),
            onPressed: _showLabRequestDialog,
            tooltip: "Yêu cầu xét nghiệm",
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _input("Triệu chứng", symptomsCtrl),
            const SizedBox(height: 12),
            _input("Chẩn đoán", diagnosisCtrl),
            const SizedBox(height: 12),
            _input("Ghi chú", noteCtrl),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: OutlinedButton.icon(onPressed: _showLabRequestDialog, icon: const Icon(Icons.add_chart), label: const Text("Yêu cầu XN"), style: OutlinedButton.styleFrom(foregroundColor: Colors.blue))),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton.icon(onPressed: _viewLabResults, icon: const Icon(Icons.remove_red_eye), label: const Text("Xem KQ XN"), style: OutlinedButton.styleFrom(foregroundColor: Colors.green))),
              ],
            ),
            const Divider(height: 32),
            _medicineForm(),
            const SizedBox(height: 20),
            _medicineList(),
            const SizedBox(height: 30),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: saving ? null : saveAndNext, child: Text(saving ? "Đang lưu..." : "Tiếp tục kê đơn"))),
          ],
        ),
      ),
    );
  }

  Widget _input(String label, TextEditingController ctrl) {
    return TextField(controller: ctrl, maxLines: 2, decoration: InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))));
  }

  Widget _medicineForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("💊 Thêm thuốc", style: TextStyle(fontSize: 16)),
        const SizedBox(height: 8),
        StreamBuilder<List<Medicine>>(
          stream: medicineService.getMedicines(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const CircularProgressIndicator();
            final list = snapshot.data!;
            return RawAutocomplete<Medicine>(
              textEditingController: tenThuocCtrl,
              focusNode: FocusNode(),
              displayStringForOption: (m) => m.tenThuoc,
              optionsBuilder: (value) {
                final text = value.text.toLowerCase();
                if (text.isEmpty) return list;
                return list.where((m) => m.tenThuoc.toLowerCase().contains(text));
              },
              onSelected: (m) {
                setState(() {
                  selectedMedicine = m;
                  dangCtrl.text = m.dang;
                  hamLuongCtrl.text = m.hamLuong;
                  giaCtrl.text = m.giaCa.toString();
                  moTaCtrl.text = m.moTa;
                });
              },
              fieldViewBuilder: (context, controller, focusNode, _) => TextField(controller: controller, focusNode: focusNode, decoration: const InputDecoration(labelText: "Tên thuốc", border: OutlineInputBorder())),
              optionsViewBuilder: (context, onSelected, options) => Material(elevation: 4, child: ListView(shrinkWrap: true, children: options.map((m) => ListTile(title: Text(m.tenThuoc), subtitle: Text("${m.hamLuong} • ${m.dang}"), onTap: () => onSelected(m))).toList())),
            );
          },
        ),
        const SizedBox(height: 8),
        _readonly("Dạng", dangCtrl),
        _readonly("Hàm lượng", hamLuongCtrl),
        _readonly("Giá", giaCtrl),
        _readonly("Mô tả", moTaCtrl, max: 2),
        Row(
          children: [
            _dose("Sáng", morningCtrl, (v) => morning = v),
            _dose("Trưa", noonCtrl, (v) => noon = v),
            _dose("Chiều", afternoonCtrl, (v) => afternoon = v),
            _dose("Tối", eveningCtrl, (v) => evening = v),
          ],
        ),
        TextField(controller: daysCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Số ngày uống")),
        TextField(controller: medNoteCtrl, decoration: const InputDecoration(labelText: "Ghi chú")),
        const SizedBox(height: 10),
        ElevatedButton(onPressed: selectedMedicine == null ? null : addMedicine, child: const Text("➕ Thêm thuốc")),
      ],
    );
  }

  Widget _readonly(String label, TextEditingController ctrl, {int max = 1}) {
    return TextField(controller: ctrl, readOnly: true, maxLines: max, decoration: InputDecoration(labelText: label));
  }

  Widget _dose(String label, TextEditingController ctrl, Function(int) onChanged) {
    return Expanded(
      child: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label),
        onChanged: (v) => onChanged(int.tryParse(v) ?? 0),
      ),
    );
  }

  Widget _medicineList() {
    if (medicines.isEmpty) return const Text("Chưa có thuốc");
    return Column(
      children: medicines.map((m) => Card(child: ListTile(title: Text(m.name), subtitle: Text("${m.morning}-${m.noon}-${m.afternoon}-${m.evening} • ${m.days} ngày"), trailing: Text(formatMoney(m.total), style: const TextStyle(fontWeight: FontWeight.bold))))).toList(),
    );
  }
}
