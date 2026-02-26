import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/user.dart';
import 'login_screen.dart';
import 'Consultan_profile_screen.dart';
import 'doctor_chat_screen.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ConsultanHomeScreen extends StatefulWidget {
  final User currentUser;
  const ConsultanHomeScreen({super.key, required this.currentUser});

  @override
  State<ConsultanHomeScreen> createState() => _ConsultanHomeScreenState();
}

class _ConsultanHomeScreenState extends State<ConsultanHomeScreen> with SingleTickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  String _searchQuery = "";
  String _filterStatus = "all";
  int _waitingDoctorCount = 0;
  
  late AnimationController _bellController;

  @override
  void initState() {
    super.initState();
    _bellController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _listenToChatUpdates();
  }

  void _listenToChatUpdates() {
    _firestore.collection('chats').where('status', whereIn: ['waiting', 'doctor']).snapshots().listen((snapshot) {
      int newCount = snapshot.docs.length;
      if (newCount > _waitingDoctorCount) {
        _triggerNotification();
      }
      if (mounted) {
        setState(() {
          _waitingDoctorCount = newCount;
        });
      }
    });
  }

  Future<void> _triggerNotification() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/ting.mp3'));
    } catch (e) {
      debugPrint("Lỗi phát âm thanh: $e");
    }
    _bellController.forward(from: 0).then((_) => _bellController.reverse());
    HapticFeedback.vibrate();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _bellController.dispose();
    super.dispose();
  }

  void _logout() async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xác nhận đăng xuất"),
        content: const Text("Bạn có chắc chắn muốn đăng xuất không?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Hủy")),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Đăng xuất"),
          ),
        ],
      ),
    );
    if (confirm == true) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        title: const Text(
          "Tư vấn trực tuyến",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              RotationTransition(
                turns: Tween(begin: 0.0, end: 0.05)
                    .chain(CurveTween(curve: Curves.elasticIn))
                    .animate(_bellController),
                child: IconButton(
                  icon: const Icon(Icons.notifications_active_outlined, size: 26),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Có $_waitingDoctorCount bệnh nhân đang chờ bác sĩ hỗ trợ."))
                    );
                  },
                ),
              ),
              if (_waitingDoctorCount > 0)
                Positioned(
                  right: 8,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      '$_waitingDoctorCount',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, size: 26),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ConsultanProfileScreen(user: widget.currentUser),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_outlined, size: 24, color: Colors.redAccent),
            onPressed: _logout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('chats').orderBy('updatedAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmptyState();
                }
                var filteredDocs = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final status = data['status'] ?? 'bot';
                  final patientId = doc.id.replaceFirst('chat_', '').toLowerCase();
                  bool isDoctorStatus = (status == 'doctor' || status == 'waiting');
                  bool matchesFilter = _filterStatus == "all" || 
                                     (_filterStatus == "doctor" && isDoctorStatus) ||
                                     (_filterStatus == "bot" && status == "bot");
                  bool matchesSearch = patientId.contains(_searchQuery.toLowerCase());
                  return matchesFilter && matchesSearch;
                }).toList();
                if (filteredDocs.isEmpty) return _buildEmptyState(isSearch: true);
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) => _buildChatCard(filteredDocs[index]),
                ).animate().fadeIn(duration: 400.ms);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        children: [
          TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: "Tìm kiếm ID/Email bệnh nhân...",
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey.shade100,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip("Tất cả", "all", Icons.list),
                const SizedBox(width: 8),
                _filterChip("Cần hỗ trợ", "doctor", Icons.person_search, color: Colors.orange),
                const SizedBox(width: 8),
                _filterChip("Chatbot", "bot", Icons.smart_toy_outlined, color: Colors.blue),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value, IconData icon, {Color? color}) {
    bool isSelected = _filterStatus == value;
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: isSelected ? Colors.white : (color ?? Colors.grey)),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      selected: isSelected,
      selectedColor: color ?? Colors.blue.shade700,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      onSelected: (selected) {
        if (selected) setState(() => _filterStatus = value);
      },
      backgroundColor: Colors.grey.shade100,
      elevation: 0,
      pressElevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Widget _buildEmptyState({bool isSearch = false}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(isSearch ? Icons.search_off : Icons.chat_bubble_outline, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 20),
          Text(
            isSearch ? "Không tìm thấy bệnh nhân phù hợp" : "Chưa có cuộc hội thoại nào",
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildChatCard(DocumentSnapshot chat) {
    final data = chat.data() as Map<String, dynamic>;
    final String status = data['status'] ?? 'bot';
    final bool isWaiting = (status == 'doctor' || status == 'waiting');
    final String patientId = chat.id.replaceFirst('chat_', '');

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: isWaiting ? Colors.blue.shade200 : Colors.transparent, width: 1),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: isWaiting ? Colors.blue.shade50 : Colors.grey.shade50,
          child: Icon(
            isWaiting ? Icons.person : Icons.smart_toy_outlined, 
            color: isWaiting ? Colors.blue : Colors.grey
          ),
        ),
        title: FutureBuilder<DocumentSnapshot>(
          future: _firestore.collection('users').doc(patientId).get(),
          builder: (context, userSnapshot) {
            String displayResult = patientId;
            if (userSnapshot.hasData && userSnapshot.data!.exists) {
              displayResult = userSnapshot.data!.get('name') ?? patientId;
            }
            return Text(
              displayResult,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            );
          },
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isWaiting ? Colors.blue : Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  isWaiting ? "Đang chờ bác sĩ trả lời" : "AI đang xử lý tự động",
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
              ],
            ),
          ],
        ),
        trailing: isWaiting 
          ? ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => DoctorChatScreen(patientId: patientId)),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: const Text("Nhắn tin", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                "AI xử lý",
                style: TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ),
      ),
    );
  }
}
