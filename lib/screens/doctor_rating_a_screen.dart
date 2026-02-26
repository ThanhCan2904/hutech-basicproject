import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class DoctorRatingAScreen extends StatefulWidget {
  final String doctorName;
  final String department;

  const DoctorRatingAScreen({
    super.key,
    required this.doctorName,
    required this.department,
  });

  @override
  State<DoctorRatingAScreen> createState() => _DoctorRatingAScreenState();
}

class _DoctorRatingAScreenState extends State<DoctorRatingAScreen> {
  int? selectedStar;
  bool isFavoriteDoctor = false;
  int? lastReviewCount;

  @override
  void initState() {
    super.initState();
    _listenToNewReviews();
  }

  void _listenToNewReviews() {
    FirebaseFirestore.instance
        .collection('doctor_reviews')
        .where('bac_si', isEqualTo: widget.doctorName)
        .snapshots()
        .listen((snapshot) {
      if (lastReviewCount != null && snapshot.docs.length > lastReviewCount!) {
        NotificationService.showInstantNotification(
          id: DateTime.now().millisecond,
          title: "Đánh giá mới!",
          body: "Bác sĩ ${widget.doctorName} vừa nhận được một đánh giá mới.",
        );
      }
      lastReviewCount = snapshot.docs.length;
    });
  }

  void _showReplyDialog(String docId, String? currentReply) {
    final TextEditingController replyController = TextEditingController(text: currentReply);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Phản hồi đánh giá", style: TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: replyController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: "Nhập phản hồi của bạn...",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
          ElevatedButton(
            onPressed: () {
              FirebaseFirestore.instance.collection('doctor_reviews').doc(docId).update({
                'doctor_response': replyController.text.trim().isEmpty ? null : replyController.text.trim(),
                'respondedAt': FieldValue.serverTimestamp(),
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Đã gửi phản hồi thành công!")),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white),
            child: const Text("Gửi phản hồi"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('doctor_reviews')
            .where('bac_si', isEqualTo: widget.doctorName)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final allReviews = snapshot.data?.docs ?? [];

          Map<int, int> starCounts = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
          double totalStars = 0;
          for (var doc in allReviews) {
            int s = (doc['sao'] as num).toInt();
            totalStars += s;
            if (starCounts.containsKey(s)) {
              starCounts[s] = starCounts[s]! + 1;
            }
          }

          double avg = allReviews.isEmpty ? 0 : totalStars / allReviews.length;
          final filteredReviews = selectedStar == null
              ? allReviews
              : allReviews.where((doc) => doc['sao'] == selectedStar).toList();

          return CustomScrollView(
            slivers: [
              _buildAppBar(),
              SliverToBoxAdapter(
                child: _buildRatingSummary(avg, allReviews.length, starCounts),
              ),
              SliverToBoxAdapter(
                child: _buildFilterSection(allReviews.length, starCounts),
              ),
              filteredReviews.isEmpty
                  ? const SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.rate_review_outlined, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text("Chưa có đánh giá nào", style: TextStyle(color: Colors.grey, fontSize: 16)),
                          ],
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final doc = filteredReviews[index];
                            final data = doc.data() as Map<String, dynamic>;
                            return _buildReviewCard(doc.id, data);
                          },
                          childCount: filteredReviews.length,
                        ),
                      ),
                    ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      floating: true,
      backgroundColor: Colors.white,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsetsDirectional.only(start: 56, bottom: 16),
        title: Text(
          "Đánh giá của khách hàng",
          style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.blue.shade50, Colors.white],
            ),
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: Icon(isFavoriteDoctor ? Icons.favorite : Icons.favorite_border,
              color: isFavoriteDoctor ? Colors.red : Colors.black87),
          onPressed: () {
            setState(() => isFavoriteDoctor = !isFavoriteDoctor);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(isFavoriteDoctor ? "Đã lưu bác sĩ" : "Đã bỏ lưu"),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRatingSummary(double avg, int total, Map<int, int> starCounts) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Text(
                  avg.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                      5,
                      (i) => Icon(
                            Icons.star_rounded,
                            color: i < avg.round() ? Colors.amber : Colors.grey.shade300,
                            size: 20,
                          )),
                ),
                const SizedBox(height: 8),
                Text(
                  "$total nhận xét",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Container(height: 80, width: 1, color: Colors.grey.shade100, margin: const EdgeInsets.symmetric(horizontal: 20)),
          Expanded(
            flex: 3,
            child: Column(
              children: List.generate(5, (index) {
                int star = 5 - index;
                double percent = total == 0 ? 0 : (starCounts[star] ?? 0) / total;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text("$star", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: percent,
                            backgroundColor: Colors.grey.shade100,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.amber.shade400),
                            minHeight: 6,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection(int total, Map<int, int> starCounts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Text("Lọc theo số sao", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ),
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildFilterChip(null, total),
              _buildFilterChip(5, starCounts[5]!),
              _buildFilterChip(4, starCounts[4]!),
              _buildFilterChip(3, starCounts[3]!),
              _buildFilterChip(2, starCounts[2]!),
              _buildFilterChip(1, starCounts[1]!),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(int? starValue, int count) {
    bool isSelected = selectedStar == starValue;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ChoiceChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (starValue != null) ...[
              const Icon(Icons.star, size: 14, color: Colors.amber),
              const SizedBox(width: 4),
            ],
            Text(
              starValue == null ? "Tất cả ($count)" : "$starValue ($count)",
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
        selected: isSelected,
        onSelected: (val) => setState(() => selectedStar = val ? starValue : null),
        selectedColor: Colors.blue.shade700,
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: isSelected ? Colors.blue.shade700 : Colors.grey.shade300),
        ),
        showCheckmark: false,
        elevation: isSelected ? 4 : 0,
      ),
    );
  }

  Widget _buildReviewCard(String docId, Map<String, dynamic> data) {
    int likes = data['likes'] ?? 0;
    bool isLikedByMe = data['liked_by_doctor'] ?? false;
    int stars = (data['sao'] ?? 0).toInt();
    String? doctorResponse = data['doctor_response'];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.blue.shade50,
                child: Text(
                  "BN",
                  style: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Bệnh nhân ẩn danh", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    if (data['importedAt'] != null)
                      Text(
                        (data['importedAt'] as Timestamp).toDate().toString().substring(0, 16),
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(6)),
                child: Row(
                  children: [
                    Icon(Icons.verified, size: 12, color: Colors.green.shade700),
                    const SizedBox(width: 4),
                    Text("Đã khám", style: TextStyle(color: Colors.green.shade700, fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(
              5,
              (i) => Icon(
                Icons.star_rounded,
                color: i < stars ? Colors.amber : Colors.grey.shade200,
                size: 18,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            data['binh_luan'] ?? "Người dùng không để lại bình luận.",
            style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
          ),
          if (doctorResponse != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.reply, size: 14, color: Colors.blue.shade800),
                      const SizedBox(width: 8),
                      Text("Phản hồi của bác sĩ",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue.shade800)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctorResponse,
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      FirebaseFirestore.instance.collection('doctor_reviews').doc(docId).update({
                        'likes': isLikedByMe ? (likes > 0 ? likes - 1 : 0) : likes + 1,
                        'liked_by_doctor': !isLikedByMe,
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isLikedByMe ? Colors.blue.shade50 : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: isLikedByMe ? Colors.blue.shade100 : Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isLikedByMe ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                            size: 16,
                            color: isLikedByMe ? Colors.blue.shade700 : Colors.grey,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            likes > 0 ? "$likes" : "Hữu ích",
                            style: TextStyle(
                              color: isLikedByMe ? Colors.blue.shade700 : Colors.grey,
                              fontSize: 12,
                              fontWeight: isLikedByMe ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: () => _showReplyDialog(docId, doctorResponse),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: doctorResponse != null ? Colors.orange.shade50 : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: doctorResponse != null ? Colors.orange.shade100 : Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.reply_all_rounded, size: 16, color: Colors.orange),
                          const SizedBox(width: 6),
                          Text(
                            doctorResponse != null ? "Sửa" : "Phản hồi",
                            style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                "BS: ${widget.doctorName}",
                style: TextStyle(fontSize: 11, color: Colors.grey.shade400, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
