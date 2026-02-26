import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'doctor_chat_screen.dart';

class DoctorChatListScreen extends StatelessWidget {
  const DoctorChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Danh sách Bệnh nhân cần tư vấn"),
        backgroundColor: Colors.green.shade600,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('chats')
            .orderBy('updatedAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("Hiện tại chưa có tin nhắn nào từ bệnh nhân.",
                  style: TextStyle(fontSize: 16, color: Colors.grey)),
            );
          }

          final chatRooms = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 20),
            itemCount: chatRooms.length,
            itemBuilder: (context, index) {
              var room = chatRooms[index];
              String patientId = room['patientId'] ?? 'Không xác định';
              String status = room['status'] ?? 'bot';
              Color badgeColor;
              String badgeText;
              IconData statusIcon;

              if (status == 'waiting') {
                badgeColor = Colors.red;
                badgeText = "CẦN BÁC SĨ";
                statusIcon = Icons.notification_important;
              } else if (status == 'doctor') {
                badgeColor = Colors.green;
                badgeText = "Đang chat";
                statusIcon = Icons.check_circle;
              } else {
                badgeColor = Colors.grey;
                badgeText = "Bot đang xử lý";
                statusIcon = Icons.smart_toy;
              }

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                elevation: status == 'waiting' ? 4 : 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: status == 'waiting' ? Colors.red.shade400 : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor: badgeColor.withOpacity(0.15),
                    child: Icon(statusIcon, color: badgeColor, size: 26),
                  ),
                  title: Text(
                    "Bệnh nhân: $patientId",
                    style: TextStyle(
                        fontWeight: status == 'waiting' ? FontWeight.bold : FontWeight.w600,
                        fontSize: 16
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: Text(
                      status == 'waiting'
                          ? "🚨 Bệnh nhân đang chờ bạn vào tư vấn!"
                          : "Nhấn vào để xem chi tiết đoạn chat",
                      style: TextStyle(
                        color: status == 'waiting' ? Colors.red.shade600 : Colors.grey.shade600,
                        fontStyle: status == 'waiting' ? FontStyle.italic : FontStyle.normal,
                      ),
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      badgeText,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  onTap: () async {
                    if (status == 'waiting') {
                      await FirebaseFirestore.instance.collection('chats').doc(room.id).update({
                        'status': 'doctor',
                      });
                    }
                    if (!context.mounted) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DoctorChatScreen(patientId: patientId),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}