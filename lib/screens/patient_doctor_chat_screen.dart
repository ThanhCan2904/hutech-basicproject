import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:intl/intl.dart';
import 'patient_chatbot_screen.dart';

class PatientDoctorChatScreen extends StatefulWidget {
  final String patientId;
  const PatientDoctorChatScreen({super.key, required this.patientId});
  @override
  State<PatientDoctorChatScreen> createState() => _PatientDoctorChatScreenState();
}

class _PatientDoctorChatScreenState extends State<PatientDoctorChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AudioPlayer _audioPlayer = AudioPlayer();
  late String _chatId;

  Map<String, dynamic>? _doctorData;
  Map<String, dynamic>? _replyMessage;
  StreamSubscription<DocumentSnapshot>? _chatSubscription;
  StreamSubscription<DocumentSnapshot>? _doctorSubscription;
  StreamSubscription<QuerySnapshot>? _messageSubscription;

  bool _isExiting = false;
  bool _isInitialLoad = true;

  final Color primaryColor = const Color(0xFF007BFF);
  final Color secondaryColor = const Color(0xFFE3F2FD);
  final Color bgColor = const Color(0xFFF7F9FC);

  @override
  void initState() {
    super.initState();
    _chatId = "chat_${widget.patientId}";
    _listenToChatUpdates();
    _listenToMessages();
  }

  void _listenToChatUpdates() {
    _chatSubscription = _firestore.collection('chats').doc(_chatId).snapshots().listen((doc) {
      if (!mounted) return;
      if (doc.exists) {
        if (doc['status'] == 'bot' && !_isExiting) {
          _isExiting = true;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("Phiên tư vấn đã kết thúc."),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.blueGrey.shade800,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => PatientChatbotScreen(patientId: widget.patientId),
            ),
          );
        }

        if (doc.data()!.containsKey('doctorId')) {
          final doctorId = doc.get('doctorId');
          if (doctorId != null && (_doctorData == null || _doctorData!['id'] != doctorId)) {
            _listenToDoctorUpdates(doctorId);
          }
        }
      }
    });
  }

  void _listenToDoctorUpdates(String doctorId) {
    _doctorSubscription?.cancel();
    _doctorSubscription = _firestore.collection('users').doc(doctorId).snapshots().listen((doc) {
      if (doc.exists && mounted) {
        setState(() {
          _doctorData = doc.data();
          _doctorData!['id'] = doc.id;
        });
      }
    });
  }

  void _listenToMessages() {
    _messageSubscription = _firestore
        .collection('chats')
        .doc(_chatId)
        .collection('doctor_messages')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .listen((snapshot) {
      if (_isInitialLoad) {
        _isInitialLoad = false;
        return;
      }
      if (snapshot.docs.isNotEmpty) {
        var lastMsg = snapshot.docs.first;
        if (lastMsg['senderId'] == 'doctor') {
          _playNotificationSound();
        }
      }
    });
  }

  Future<void> _playNotificationSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/ting.mp3'));
    } catch (e) {
      debugPrint("Lỗi phát âm thanh: $e");
    }
  }

  @override
  void dispose() {
    _chatSubscription?.cancel();
    _doctorSubscription?.cancel();
    _messageSubscription?.cancel();
    _audioPlayer.dispose();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _showDoctorProfile() {
    if (_doctorData == null) return;
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: primaryColor.withOpacity(0.1),
                backgroundImage: _doctorData?['imageUrl'] != null ? NetworkImage(_doctorData!['imageUrl']) : null,
                child: _doctorData?['imageUrl'] == null ? Icon(Icons.person, color: primaryColor, size: 50) : null,
              ),
              const SizedBox(height: 16),
              Text(
                _doctorData?['name'] ?? 'Bác sĩ',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _buildProfileInfoRow(Icons.cake_rounded, "Tuổi", _doctorData?['age']?.toString() ?? 'Chưa cập nhật'),
              _buildProfileInfoRow(Icons.person_outline_rounded, "Giới tính", _doctorData?['gender'] ?? 'Chưa cập nhật'),
              _buildProfileInfoRow(Icons.work_history_rounded, "Kinh nghiệm", "${_doctorData?['experience'] ?? '0'} năm"),
              const Divider(height: 30),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text("Mô tả kinh nghiệm:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 150),
                child: SingleChildScrollView(
                  child: Text(
                    _doctorData?['experienceDescription'] ?? 'Chưa có mô tả kinh nghiệm làm việc.',
                    style: TextStyle(color: Colors.grey.shade700, height: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text("Đóng", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: primaryColor),
          const SizedBox(width: 10),
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  void _endConsultation() async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Kết thúc tư vấn?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Bạn có muốn kết thúc phiên trò chuyện với Bác sĩ và quay lại hệ thống trợ lý tự động?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Hủy", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent.shade400,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Kết thúc", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() { _isExiting = true; });
      _firestore.collection('chats').doc(_chatId).update({
        'status': 'bot',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => PatientChatbotScreen(patientId: widget.patientId)),
        );
      }
    }
  }

  void _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    String messageText = text.trim();
    _controller.clear();

    Map<String, dynamic> messageData = {
      'senderId': widget.patientId,
      'text': messageText,
      'timestamp': FieldValue.serverTimestamp(),
    };

    if (_replyMessage != null) {
      messageData['replyTo'] = _replyMessage;
      setState(() { _replyMessage = null; });
    }

    await _firestore.collection('chats').doc(_chatId).collection('doctor_messages').add(messageData);
    await _firestore.collection('chats').doc(_chatId).update({
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: primaryColor.withOpacity(0.1),
                  backgroundImage: _doctorData?['imageUrl'] != null ? NetworkImage(_doctorData!['imageUrl']) : null,
                  child: _doctorData?['imageUrl'] == null ? Icon(Icons.person, color: primaryColor, size: 24) : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    height: 12,
                    width: 12,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _doctorData?['name'] ?? 'Bác sĩ tư vấn',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Text(
                    'Đang trực tuyến',
                    style: TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            tooltip: "Kết thúc tư vấn",
            onPressed: _endConsultation,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('chats').doc(_chatId).collection('doctor_messages').orderBy('timestamp', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final messages = snapshot.data!.docs;

                  return ListView.builder(
                    reverse: true,
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      var msg = messages[index];
                      var nextMsg = (index + 1 < messages.length) ? messages[index + 1] : null;

                      bool isMe = msg['senderId'] == widget.patientId;
                      Timestamp? ts = msg['timestamp'] as Timestamp?;

                      bool showTime = false;
                      if (ts != null && nextMsg != null) {
                        Timestamp? nextTs = nextMsg['timestamp'] as Timestamp?;
                        if (nextTs != null) {
                          if (ts.toDate().difference(nextTs.toDate()).inMinutes.abs() > 30) {
                            showTime = true;
                          }
                        }
                      } else if (ts != null && index == messages.length - 1) {
                        showTime = true;
                      }

                      return Column(
                        children: [
                          if (showTime && ts != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Text(
                                DateFormat('MMM d, HH:mm').format(ts.toDate()),
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.bold),
                              ),
                            ),
                          _buildMessageItem(msg, isMe),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
            if (_replyMessage != null) _buildReplyPreview(),
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildReplyPreview() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _replyMessage!['senderId'] == widget.patientId ? "Bạn" : (_doctorData?['name'] ?? "Bác sĩ"),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: primaryColor),
                ),
                Text(
                  _replyMessage!['text'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.cancel_rounded, size: 20, color: Colors.grey),
            onPressed: () => setState(() => _replyMessage = null),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageItem(DocumentSnapshot msgDoc, bool isMe) {
    Map<String, dynamic> msg = msgDoc.data() as Map<String, dynamic>;
    Timestamp? ts = msg['timestamp'] as Timestamp?;
    String timeStr = ts != null ? DateFormat('HH:mm').format(ts.toDate()) : "";
    Map<String, dynamic>? replyTo = msg['replyTo'];

    return GestureDetector(
      onLongPress: () {
        setState(() {
          _replyMessage = {
            'id': msgDoc.id,
            'text': msg['text'],
            'senderId': msg['senderId'],
          };
        });
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMe) ...[
              CircleAvatar(
                radius: 14,
                backgroundColor: primaryColor.withOpacity(0.1),
                backgroundImage: _doctorData?['imageUrl'] != null ? NetworkImage(_doctorData!['imageUrl']) : null,
                child: _doctorData?['imageUrl'] == null ? Icon(Icons.person, size: 16, color: primaryColor) : null,
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (replyTo != null)
                    _buildReplyBubble(replyTo, isMe),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: isMe ? LinearGradient(
                        colors: [primaryColor, primaryColor.withOpacity(0.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ) : null,
                      color: isMe ? null : Colors.grey.shade100,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: Radius.circular(isMe ? 20 : 4),
                        bottomRight: Radius.circular(isMe ? 4 : 20),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isMe ? primaryColor.withOpacity(0.2) : Colors.black.withOpacity(0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          msg['text'],
                          style: TextStyle(
                            color: isMe ? Colors.white : Colors.black87,
                            fontSize: 15,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          timeStr,
                          style: TextStyle(
                            color: isMe ? Colors.white70 : Colors.grey.shade500,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReplyBubble(Map<String, dynamic> replyTo, bool isMe) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isMe ? primaryColor.withOpacity(0.1) : Colors.grey.shade200,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            replyTo['senderId'] == widget.patientId ? "Bạn" : (_doctorData?['name'] ?? "Bác sĩ"),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 11,
              color: primaryColor,
            ),
          ),
          Text(
            replyTo['text'],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: TextField(
                controller: _controller,
                maxLines: null,
                style: const TextStyle(fontSize: 15),
                decoration: const InputDecoration(
                  hintText: "Nhập tin nhắn...",
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => _sendMessage(_controller.text),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primaryColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}
