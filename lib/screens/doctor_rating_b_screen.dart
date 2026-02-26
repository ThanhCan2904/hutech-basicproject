import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class DoctorRatingBScreen extends StatefulWidget {
  final String doctorName;
  final String department;

  const DoctorRatingBScreen({
    super.key,
    required this.doctorName,
    required this.department,
  });

  @override
  State<DoctorRatingBScreen> createState() => _DoctorRatingBScreenState();
}

class _DoctorRatingBScreenState extends State<DoctorRatingBScreen> {
  int? selectedStar;
  bool isLikedDoctor = false;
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
      backgroundColor: const Color(0xFFF0F2F5),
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
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildAppBar(),
              SliverToBoxAdapter(
                child: _buildHeaderInfo(avg, allReviews.length),
              ),
              SliverToBoxAdapter(
                child: _buildRatingStats(avg, allReviews.length, starCounts),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _FilterHeaderDelegate(
                  child: Container(
                    color: const Color(0xFFF0F2F5),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: _buildFilterBar(allReviews.length, starCounts),
                  ),
                ),
              ),
              filteredReviews.isEmpty
                  ? const SliverFillRemaining(
                      child: Center(
                        child: Text("Không có đánh giá nào phù hợp", style: TextStyle(color: Colors.grey)),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final doc = filteredReviews[index];
                            final data = doc.data() as Map<String, dynamic>;
                            return _buildReviewItem(doc.id, data);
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
      expandedHeight: 0,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.white,
      centerTitle: true,
      title: const Text(
        "Phản hồi & Đánh giá",
        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
      ),
      leading: IconButton(
        icon: const Icon(Icons.close, color: Colors.black),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: Icon(isLikedDoctor ? Icons.favorite : Icons.favorite_border,
              color: isLikedDoctor ? Colors.red : Colors.black),
          onPressed: () {
            setState(() => isLikedDoctor = !isLikedDoctor);
          },
        ),
      ],
    );
  }

  Widget _buildHeaderInfo(double avg, int total) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: Column(
        children: [
          Text(
            widget.doctorName,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF1A1A1A)),
          ),
          const SizedBox(height: 4),
          Text(
            widget.department.toUpperCase(),
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.blue.shade700, letterSpacing: 1.2),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingStats(double avg, int total, Map<int, int> starCounts) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: Colors.blue.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10)),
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
                  style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w900, color: Color(0xFF2D3142)),
                ),
                Text(
                  "trên 5",
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    5,
                    (i) => Icon(
                      Icons.star_rounded,
                      color: i < avg.round() ? Colors.amber.shade600 : Colors.grey.shade200,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 100, color: Colors.grey.shade100, margin: const EdgeInsets.symmetric(horizontal: 20)),
          Expanded(
            flex: 3,
            child: Column(
              children: List.generate(5, (index) {
                int star = 5 - index;
                double percent = total == 0 ? 0 : (starCounts[star] ?? 0) / total;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Text("$star", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: percent,
                            backgroundColor: Colors.grey.shade50,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.amber.shade600),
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

  Widget _buildFilterBar(int total, Map<int, int> starCounts) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildFilterChip(null, total),
          ...[5, 4, 3, 2, 1].map((s) => _buildFilterChip(s, starCounts[s]!)),
        ],
      ),
    );
  }

  Widget _buildFilterChip(int? starValue, int count) {
    bool isSelected = selectedStar == starValue;
    return GestureDetector(
      onTap: () => setState(() => selectedStar = isSelected ? null : starValue),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isSelected ? Colors.black : Colors.grey.shade200),
          boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))] : null,
        ),
        child: Row(
          children: [
            if (starValue != null) ...[
              Icon(Icons.star_rounded, size: 16, color: isSelected ? Colors.amber : Colors.amber.shade700),
              const SizedBox(width: 4),
            ],
            Text(
              starValue == null ? "Tất cả ($count)" : "$starValue ($count)",
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewItem(String docId, Map<String, dynamic> data) {
    int likes = data['likes'] ?? 0;
    bool isLikedByMe = data['liked_by_doctor'] ?? false;
    int stars = (data['sao'] ?? 0).toInt();
    String? doctorResponse = data['doctor_response'];

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_outline, color: Colors.grey),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Bệnh nhân ẩn danh",
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    if (data['importedAt'] != null)
                      Text(
                        (data['importedAt'] as Timestamp).toDate().toString().substring(0, 10),
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                      ),
                  ],
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    Icons.star_rounded,
                    color: i < stars ? Colors.amber.shade600 : Colors.grey.shade200,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            data['binh_luan'] ?? "Đánh giá tuyệt vời!",
            style: const TextStyle(fontSize: 15, height: 1.6, color: Color(0xFF4A4A4A)),
          ),
          if (doctorResponse != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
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
          const SizedBox(height: 20),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  FirebaseFirestore.instance.collection('doctor_reviews').doc(docId).update({
                    'likes': isLikedByMe ? (likes > 0 ? likes - 1 : 0) : likes + 1,
                    'liked_by_doctor': !isLikedByMe,
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isLikedByMe ? Colors.blue.shade50 : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isLikedByMe ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                        size: 16,
                        color: isLikedByMe ? Colors.blue : Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        likes > 0 ? "$likes" : "Hữu ích",
                        style: TextStyle(
                          color: isLikedByMe ? Colors.blue : Colors.grey.shade700,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => _showReplyDialog(docId, doctorResponse),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: doctorResponse != null ? Colors.orange.shade50 : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.reply,
                        size: 16,
                        color: doctorResponse != null ? Colors.orange : Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        doctorResponse != null ? "Sửa" : "Phản hồi",
                        style: TextStyle(
                          color: doctorResponse != null ? Colors.orange : Colors.grey.shade700,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Text(
                "Đã xác minh",
                style: TextStyle(fontSize: 11, color: Colors.green.shade600, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _FilterHeaderDelegate({required this.child});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  double get maxExtent => 60;
  @override
  double get minExtent => 60;
  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => true;
}
