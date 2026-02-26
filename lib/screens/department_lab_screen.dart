import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/lab_request.dart';
import '../constants/lab_data.dart';

class DepartmentLabScreen extends StatefulWidget {
  final String department;
  final LabRequest? initialRequest;

  const DepartmentLabScreen({
    super.key,
    required this.department,
    this.initialRequest,
  });

  @override
  State<DepartmentLabScreen> createState() => _DepartmentLabScreenState();
}

class _DepartmentLabScreenState extends State<DepartmentLabScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();
  
  LabRequest? _selectedRequest;
  Map<String, dynamic>? _sampleData;
  final Map<String, TextEditingController> _inputControllers = {};
  
  bool _isLoadingData = false;
  List<Map<String, dynamic>> _allSpecialtyResults = [];
  String _currentDiagnosis = "";

  @override
  void initState() {
    super.initState();
    _selectedRequest = widget.initialRequest;
    _fetchSpecialtyResults();
  }
  bool _isWithinWorkingHours() {
    final now = DateTime.now();
    final currentTimeInMinutes = now.hour * 60 + now.minute;
    final morningStart = 6 * 60;
    final morningEnd = 12 * 60;
    final afternoonStart = 13 * 60;
    final afternoonEnd = 17 * 60 + 30;

    bool isMorning = currentTimeInMinutes >= morningStart && currentTimeInMinutes <= morningEnd;
    bool isAfternoon = currentTimeInMinutes >= afternoonStart && currentTimeInMinutes <= afternoonEnd;

    return isMorning || isAfternoon;
  }

  Future<void> _fetchSpecialtyResults() async {
    setState(() => _isLoadingData = true);
    try {
      final snapshot = await _firestore
          .collection('specialty_results')
          .where('specialty', isEqualTo: widget.department)
          .get();

      _allSpecialtyResults = snapshot.docs.map((doc) => doc.data()).toList();
      
      if (_selectedRequest != null) {
        _loadOrGenerateSample();
      }
    } catch (e) {
      debugPrint("Error fetching results: $e");
    } finally {
      setState(() => _isLoadingData = false);
    }
  }

  Future<void> _loadOrGenerateSample() async {
    if (_selectedRequest == null || _allSpecialtyResults.isEmpty) return;

    if (_selectedRequest!.sampleId != null) {
      final existingSample = _allSpecialtyResults.firstWhere(
        (s) => s['id'] == _selectedRequest!.sampleId,
        orElse: () => _allSpecialtyResults[0],
      );
      _setSample(existingSample);
    } else {
      final randomSample = _allSpecialtyResults[Random().nextInt(_allSpecialtyResults.length)];
      
      await _firestore.collection('lab_requests').doc(_selectedRequest!.id).update({
        'sampleId': randomSample['id'],
      });
      
      _setSample(randomSample);
    }
  }

  void _setSample(Map<String, dynamic> sample) {
    setState(() {
      _sampleData = sample;
      _inputControllers.clear();
      final chiSo = _sampleData!['chi_so'] as Map<String, dynamic>;
      chiSo.forEach((key, _) {
        final controller = TextEditingController();
        controller.addListener(_onFieldChanged);
        _inputControllers[key] = controller;
      });
      _currentDiagnosis = "";
    });
  }

  void _onFieldChanged() {
    Map<String, dynamic> currentValues = {};
    _inputControllers.forEach((key, controller) {
      currentValues[key] = controller.text.trim();
    });

    if (currentValues.values.any((v) => v.isNotEmpty)) {
      setState(() {
        _currentDiagnosis = LabData.diagnose(widget.department, currentValues);
      });
    } else {
      setState(() {
        _currentDiagnosis = "";
      });
    }
  }

  Future<void> _sendResultToDoctor() async {
    if (!_isWithinWorkingHours()) {
      _showOffWorkMessage();
      return;
    }
    
    if (_selectedRequest == null || _sampleData == null) return;
    if (!_formKey.currentState!.validate()) return;

    Map<String, dynamic> finalResults = {};
    _inputControllers.forEach((key, controller) {
      finalResults[key] = controller.text.trim();
    });

    try {
      await _firestore.collection('lab_requests').doc(_selectedRequest!.id).update({
        'status': 'completed',
        'resultData': finalResults,
        'diagnosis': _currentDiagnosis.isNotEmpty ? _currentDiagnosis : _sampleData!['chan_doan'],
        'completedAt': Timestamp.now(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Đã gửi kết quả về cho bác sĩ điều trị")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("❌ Lỗi: $e")));
      }
    }
  }

  void _showOffWorkMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("⚠️ Hiện tại ngoài giờ làm việc, không thể thực hiện xét nghiệm!"),
        backgroundColor: Colors.redAccent,
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    bool isWorking = _isWithinWorkingHours();

    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(
        title: Text(_selectedRequest == null 
          ? "Bệnh nhân Khoa ${widget.department}" 
          : "Khám bệnh: ${_selectedRequest!.patientName}"),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: !isWorking 
          ? _buildOffWorkUI()
          : (_isLoadingData 
              ? const Center(child: CircularProgressIndicator())
              : (_selectedRequest == null ? _buildPatientList() : _buildTestWorkflow())),
    );
  }

  Widget _buildOffWorkUI() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.timer_off_outlined, size: 100, color: Colors.orange),
            const SizedBox(height: 24),
            const Text(
              "NGOÀI GIỜ LÀM VIỆC",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: const Column(
                children: [
                  Text("Thời gian tiếp nhận xét nghiệm:", style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text("Sáng: 06:00 - 12:00"),
                  Text("Chiều: 13:00 - 17:30"),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              "Hệ thống xét nghiệm hiện đã đóng cửa.\nVui lòng quay lại trong khung giờ làm việc.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Quay lại trang chủ"),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPatientList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('lab_requests')
          .where('department', isEqualTo: widget.department)
          .where('status', isEqualTo: 'accepted')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.assignment_turned_in, size: 64, color: Colors.green.shade100),
                const SizedBox(height: 16),
                Text("Không có bệnh nhân chờ khám khoa ${widget.department}"),
                const Text("(Hãy 'Chấp nhận' yêu cầu ở màn hình chính)", style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final req = LabRequest.fromJson(docs[index].data() as Map<String, dynamic>, docs[index].id);
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(req.patientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("Lý do: ${req.reason}"),
                trailing: ElevatedButton(
                  onPressed: () {
                    if (!_isWithinWorkingHours()) {
                      setState(() {});
                      return;
                    }
                    setState(() {
                      _selectedRequest = req;
                    });
                    _loadOrGenerateSample();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white),
                  child: const Text("Khám bệnh"),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTestWorkflow() {
    if (_sampleData == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Không tìm thấy mẫu kết quả."),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: () => setState(() => _selectedRequest = null), child: const Text("Quay lại")),
          ],
        ),
      );
    }

    final chiSoMau = _sampleData!['chi_so'] as Map<String, dynamic>;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImageSimulator(chiSoMau),
          const SizedBox(height: 24),
          const Divider(thickness: 2),
          const SizedBox(height: 16),
          const Text("NHẬP CHỈ SỐ XÉT NGHIỆM THỰC TẾ", 
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue)),
          const SizedBox(height: 16),
          Form(
            key: _formKey,
            child: Column(
              children: [
                ..._inputControllers.entries.map((e) => _buildInputField(e.key, e.value)),
                if (_currentDiagnosis.isNotEmpty)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(vertical: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade100, width: 2),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.auto_awesome, color: Colors.orange, size: 20),
                            SizedBox(width: 8),
                            Text("TỰ CHẨN ĐOÁN HỆ THỐNG", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                          ],
                        ),
                        const Divider(height: 20),
                        Text(_currentDiagnosis, style: const TextStyle(fontSize: 15, height: 1.4)),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.send),
                    label: const Text("XÁC NHẬN & GỬI KẾT QUẢ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                    ),
                    onPressed: _sendResultToDoctor,
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => setState(() => _selectedRequest = null),
                  child: const Center(child: Text("Quay lại danh sách bệnh nhân")),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSimulator(Map<String, dynamic> data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xff1a237e), 
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("KẾT QUẢ TỪ MÁY PHÂN TÍCH", style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 12)),
              Text("ID: ${_sampleData!['id']}", style: const TextStyle(color: Colors.white54, fontSize: 10)),
            ],
          ),
          const Divider(color: Colors.white24),
          ...data.entries.map((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(e.key.replaceAll("_", " "), style: const TextStyle(color: Colors.white70, fontSize: 13)),
                Text(e.value.toString(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'monospace', fontSize: 15)),
              ],
            ),
          )),
          const Divider(color: Colors.white24),
          const Center(child: Text("--- HÌNH ẢNH CHỈ ĐỌC ---", style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label.replaceAll("_", " "), style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: controller,
              keyboardType: TextInputType.text,
              decoration: InputDecoration(
                hintText: "Nhập giá trị...",
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (v) => v == null || v.isEmpty ? "Bắt buộc" : null,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (var c in _inputControllers.values) {
      c.dispose();
    }
    super.dispose();
  }
}
