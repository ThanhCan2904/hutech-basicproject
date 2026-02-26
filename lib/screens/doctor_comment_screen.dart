import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../models/examination.dart';

class DoctorCommentScreen extends StatefulWidget {
  final String patientName;

  const DoctorCommentScreen({super.key, required this.patientName});

  @override
  State<DoctorCommentScreen> createState() => _DoctorCommentScreenState();
}

class _DoctorCommentScreenState extends State<DoctorCommentScreen> {
  List<Examination> allExams = [];
  List<String> departments = [];
  String? selectedDept;
  List<Examination> filteredExams = [];
  Examination? selectedExam;

  bool isLoading = true;
  int selectedStars = 5;
  final TextEditingController commentCtrl = TextEditingController();
  bool isSubmitting = false;

  Map<String, Map<String, dynamic>> reviewData = {};

  final Color primaryColor = const Color(0xFFEE4D2D);
  final Color accentColor = const Color(0xFF00BFA5);
  final Color backgroundColor = const Color(0xFFF8F9FA);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) {
      setState(() => isLoading = false);
      return;
    }

    try {
      final examSnapshot = await FirebaseFirestore.instance
          .collection('examinations')
          .where('patientId', isEqualTo: user.email)
          .where('status', isEqualTo: 'examined')
          .get();

      final exams = examSnapshot.docs
          .map((doc) => Examination.fromMap({...doc.data(), 'examId': doc.id}))
          .toList();

      final depts = exams.map((e) => e.department).toSet().toList();

      final reviewSnapshot = await FirebaseFirestore.instance
          .collection('doctor_reviews')
          .where('benh_nhan', isEqualTo: widget.patientName)
          .get();

      Map<String, Map<String, dynamic>> reviews = {};
      for (var doc in reviewSnapshot.docs) {
        final data = doc.data();
        if (data.containsKey('examId')) {
          reviews[data['examId']] = data;
        }
      }

      setState(() {
        allExams = exams;
        departments = depts;
        reviewData = reviews;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  String getStarLabel(int stars) {
    switch (stars) {
      case 1: return "Tệ";
      case 2: return "Không hài lòng";
      case 3: return "Bình thường";
      case 4: return "Hài lòng";
      case 5: return "Tuyệt vời";
      default: return "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text("Đánh giá dịch vụ",
            style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : SingleChildScrollView(
        child: Column(
          children: [
            _buildProgressSteps(),
            _buildSelectionFlow(),
            if (selectedExam != null) ...[
              const SizedBox(height: 12),
              reviewData.containsKey(selectedExam!.examId)
                  ? _buildViewReview()
                  : _buildReviewInput(),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSteps() {
    bool step1 = selectedDept != null;
    bool step2 = selectedExam != null;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 40),
      child: Row(
        children: [
          _buildStepCircle(1, "Chọn Khoa", true),
          _buildStepLine(step1),
          _buildStepCircle(2, "Chọn Bác sĩ", step1),
          _buildStepLine(step2),
          _buildStepCircle(3, "Đánh giá", step2),
        ],
      ),
    );
  }

  Widget _buildStepCircle(int step, String label, bool active) {
    return Column(
      children: [
        Container(
          width: 30, height: 30,
          decoration: BoxDecoration(
            color: active ? primaryColor : Colors.grey.shade300,
            shape: BoxShape.circle,
          ),
          child: Center(child: Text("$step", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10, color: active ? Colors.black : Colors.grey)),
      ],
    );
  }

  Widget _buildStepLine(bool active) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 15),
        color: active ? primaryColor : Colors.grey.shade300,
      ),
    );
  }

  Widget _buildSelectionFlow() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Thông tin lịch khám", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 20),

          _buildCustomSelector(
            icon: Icons.local_hospital_outlined,
            label: "Chuyên khoa",
            value: selectedDept ?? "Chọn khoa đã khám",
            onTap: _showDeptPicker,
          ),

          if (selectedDept != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1),
            ),
            _buildCustomSelector(
              icon: Icons.person_outline,
              label: "Bác sĩ",
              value: selectedExam != null
                  ? "BS. ${selectedExam!.doctorName} (${DateFormat('dd/MM/yyyy').format(selectedExam!.createdAt)})"
                  : "Chọn bác sĩ của bạn",
              onTap: _showDoctorPicker,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCustomSelector({required IconData icon, required String label, required String value, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: primaryColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  void _showDeptPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Chọn chuyên khoa", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...departments.map((d) => ListTile(
              title: Text(d),
              trailing: selectedDept == d ? Icon(Icons.check_circle, color: primaryColor) : null,
              onTap: () {
                setState(() {
                  selectedDept = d;
                  filteredExams = allExams.where((e) => e.department == d).toList();
                  selectedExam = null;
                });
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

  void _showDoctorPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Container(
        padding: const EdgeInsets.all(20),
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Chọn bác sĩ & ngày khám", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: filteredExams.map((e) => ListTile(
                  leading: CircleAvatar(backgroundColor: Colors.blue.shade50, child: const Icon(Icons.person, color: Colors.blue)),
                  title: Text("BS. ${e.doctorName}"),
                  subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(e.createdAt)),
                  trailing: selectedExam?.examId == e.examId ? Icon(Icons.check_circle, color: primaryColor) : null,
                  onTap: () {
                    setState(() {
                      selectedExam = e;
                      if (reviewData.containsKey(e.examId)) {
                        selectedStars = reviewData[e.examId]!['sao'];
                        commentCtrl.text = reviewData[e.examId]!['binh_luan'];
                      } else {
                        selectedStars = 5;
                        commentCtrl.clear();
                      }
                    });
                    Navigator.pop(context);
                  },
                )).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewInput() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  "https://cdn-icons-png.flaticon.com/512/3774/3774299.png",
                  width: 50, height: 50, fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("BS. ${selectedExam!.doctorName}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(selectedExam!.department, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Divider()),
          const Text("Chất lượng bác sĩ thế nào?", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return GestureDetector(
                onTap: () => setState(() => selectedStars = index + 1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    index < selectedStars ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: index < selectedStars ? const Color(0xFFFFB400) : Colors.grey.shade300,
                    size: 48,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Text(getStarLabel(selectedStars),
              style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 24),
          TextField(
            controller: commentCtrl,
            maxLines: 5,
            maxLength: 500,
            decoration: InputDecoration(
              hintText: "Hãy chia sẻ cảm nhận của bạn về bác sĩ nhé...",
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: isSubmitting ? null : submitReview,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: isSubmitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("GỬI ĐÁNH GIÁ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewReview() {
    final data = reviewData[selectedExam!.examId];
    int stars = data?['sao'] ?? 0;
    
    DateTime reviewDate = DateTime.now();
    if (data?['importedAt'] is Timestamp) {
      reviewDate = (data?['importedAt'] as Timestamp).toDate();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 20, backgroundImage: NetworkImage("https://i.pravatar.cc/150?u=patient")),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.patientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Row(
                      children: List.generate(5, (index) => Icon(
                          Icons.star_rounded,
                          color: index < stars ? const Color(0xFFFFB400) : Colors.grey.shade200,
                          size: 16
                      )),
                    ),
                  ],
                ),
              ),
              Text(
                DateFormat('dd/MM/yyyy').format(reviewDate),
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(data?['binh_luan'] ?? "", style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black87)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.chat_bubble_rounded, size: 18, color: Colors.blue.shade700),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    "Phản hồi từ bệnh viện: Cảm ơn bạn đã tin tưởng đội ngũ y bác sĩ. Chúc bạn sớm bình phục và có nhiều sức khỏe!",
                    style: TextStyle(fontSize: 13, color: Colors.blueGrey, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> submitReview() async {
    if (selectedExam == null) return;
    setState(() => isSubmitting = true);

    try {
      final Map<String, dynamic> dataToSave = {
        'bac_si': selectedExam!.doctorName,
        'nhom': selectedExam!.department,
        'sao': selectedStars,
        'binh_luan': commentCtrl.text.trim(),
        'benh_nhan': widget.patientName,
        'examId': selectedExam!.examId,
        'appointmentId': selectedExam!.appointmentId,
        'importedAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance.collection('doctor_reviews').add(dataToSave);

      setState(() {
        final localData = Map<String, dynamic>.from(dataToSave);
        localData['importedAt'] = Timestamp.now(); 
        reviewData[selectedExam!.examId!] = localData;
        isSubmitting = false;
      });

      if (!mounted) return;
      _showSuccessDialog();
    } catch (e) {
      setState(() => isSubmitting = false);
      _showSnack("Lỗi: $e");
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 64),
            const SizedBox(height: 16),
            const Text("Cảm ơn bạn!", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text("Đánh giá của bạn giúp chúng tôi nâng cao chất lượng dịch vụ.",
                textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text("HOÀN TẤT", style: TextStyle(color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }

  void _showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}
