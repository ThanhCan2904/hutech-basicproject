import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/notification_service.dart';

class DoctorReviewListScreen extends StatefulWidget {
  final String doctorName;

  const DoctorReviewListScreen({super.key, required this.doctorName});

  @override
  State<DoctorReviewListScreen> createState() =>
      _DoctorReviewListScreenState();
}

class _DoctorReviewListScreenState extends State<DoctorReviewListScreen> {
  int? selectedStar;
  int _lastReviewCount = -1;

  @override
  void initState() {
    super.initState();
  }
  Stream<QuerySnapshot> _getReviewStream() {
    Query query = FirebaseFirestore.instance
        .collection('doctor_reviews')
        .where('bac_si', isEqualTo: widget.doctorName);

    if (selectedStar != null) {
      query = query.where('sao', isEqualTo: selectedStar);
    }

    return query.snapshots();
  }

  void _checkNewReview(int currentCount) {
    if (_lastReviewCount != -1 && currentCount > _lastReviewCount) {
      NotificationService.showInstantNotification(
        id: 100,
        title: "Đánh giá mới!",
        body: "Bác sĩ ${widget.doctorName} vừa nhận được một đánh giá mới từ bệnh nhân.",
      );
    }
    _lastReviewCount = currentCount;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: Text("Đánh giá của ${widget.doctorName}"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getReviewStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Đã xảy ra lỗi"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          
          WidgetsBinding.instance.addPostFrameCallback((_) {
             _checkNewReview(docs.length);
          });

          double avgRating = 0;
          Map<int, int> starCounts = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
          
          if (docs.isNotEmpty) {
            double totalStars = 0;
            for (var doc in docs) {
              int star = (doc['sao'] as num).toInt();
              totalStars += star;
              starCounts[star] = (starCounts[star] ?? 0) + 1;
            }
            avgRating = totalStars / docs.length;
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                _dashboard(avgRating, docs.length, starCounts),
                _starFilterBar(),
                const SizedBox(height: 10),

                docs.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(40),
                        child: Text(
                          "Không có đánh giá phù hợp",
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: docs.length,
                        itemBuilder: (_, i) {
                          final data = docs[i].data() as Map<String, dynamic>;
                          final docId = docs[i].id;
                          return _reviewItem(docId, data);
                        },
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _dashboard(double avg, int total, Map<int, int> starCounts) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(blurRadius: 10, color: Colors.black12, offset: Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Tổng quan đánh giá",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Column(
                children: [
                  Text(
                    avg.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  _starRow(avg.round()),
                  const SizedBox(height: 4),
                  Text("$total đánh giá", style: const TextStyle(color: Colors.grey)),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: List.generate(5, (i) {
                    final star = 5 - i;
                    final count = starCounts[star] ?? 0;
                    final double percent = total == 0 ? 0.0 : count / total;

                    return Row(
                      children: [
                        Text("$star", style: const TextStyle(fontSize: 12)),
                        const Icon(Icons.star, size: 12, color: Colors.orange),
                        const SizedBox(width: 6),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: percent,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: const AlwaysStoppedAnimation(Colors.orange),
                              minHeight: 6,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text("$count", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _starFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _filterChip(null, "Tất cả"),
          const SizedBox(width: 8),
          ...List.generate(5, (i) {
            final star = 5 - i;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _filterChip(star, "$star Sao"),
            );
          }),
        ],
      ),
    );
  }

  Widget _filterChip(int? star, String label) {
    final isSelected = selectedStar == star;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          selectedStar = selected ? star : null;
        });
      },
      selectedColor: Colors.orange.shade100,
      checkmarkColor: Colors.orange,
      labelStyle: TextStyle(
        color: isSelected ? Colors.orange.shade900 : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? Colors.orange : Colors.grey.shade300,
        ),
      ),
    );
  }

  Widget _reviewItem(String docId, Map<String, dynamic> r) {
    final bool likedByDoctor = r['likedByDoctor'] ?? false;
    final int likeCount = r['likeCount'] ?? 0;
    final String? doctorReply = r['doctorReply'];

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFE3F2FD),
                  child: Icon(Icons.person, color: Colors.blue),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Bệnh nhân",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Text(
                        r['nhom'] ?? "",
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                if (r['importedAt'] != null)
                  Text(
                    _formatDate(r['importedAt']),
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            _starRow((r['sao'] as num).toInt()),
            const SizedBox(height: 8),
            Text(
              r['binh_luan'] ?? "",
              style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.4),
            ),
            
            if (doctorReply != null && doctorReply.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.admin_panel_settings, size: 16, color: Colors.blue.shade700),
                        const SizedBox(width: 4),
                        Text(
                          "Bác sĩ phản hồi:",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      doctorReply,
                      style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _toggleLike(docId, likedByDoctor, likeCount),
                  icon: Icon(
                    likedByDoctor ? Icons.favorite : Icons.favorite_border,
                    color: likedByDoctor ? Colors.red : Colors.grey,
                    size: 20,
                  ),
                  label: Text(
                    likedByDoctor ? "Đã thích ($likeCount)" : "Thích ($likeCount)",
                    style: TextStyle(
                      color: likedByDoctor ? Colors.red : Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showReplyDialog(docId, doctorReply),
                  icon: const Icon(Icons.reply, color: Colors.blue, size: 20),
                  label: Text(
                    doctorReply != null && doctorReply.isNotEmpty ? "Sửa phản hồi" : "Phản hồi",
                    style: const TextStyle(color: Colors.blue, fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showReplyDialog(String docId, String? currentReply) {
    final TextEditingController controller = TextEditingController(text: currentReply);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Phản hồi đánh giá"),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: "Nhập nội dung phản hồi cho bệnh nhân...",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('doctor_reviews').doc(docId).update({
                'doctorReply': controller.text.trim(),
                'doctorReplyAt': FieldValue.serverTimestamp(),
              });
              if (mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text("Gửi phản hồi", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _toggleLike(String docId, bool currentLiked, int currentCount) {
    FirebaseFirestore.instance.collection('doctor_reviews').doc(docId).update({
      'likedByDoctor': !currentLiked,
      'likeCount': currentLiked ? (currentCount > 0 ? currentCount - 1 : 0) : (currentCount + 1),
    });
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp is Timestamp) {
      DateTime dt = timestamp.toDate();
      return "${dt.day}/${dt.month}/${dt.year}";
    }
    return "";
  }

  Widget _starRow(int count) {
    return Row(
      children: List.generate(
        5,
        (i) => Icon(
          i < count ? Icons.star : Icons.star_border,
          color: Colors.orange,
          size: 16,
        ),
      ),
    );
  }
}
