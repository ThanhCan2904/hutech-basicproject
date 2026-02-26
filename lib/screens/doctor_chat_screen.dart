import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class DoctorChatScreen extends StatefulWidget {
  final String patientId;

  const DoctorChatScreen({super.key, required this.patientId});

  @override
  State<DoctorChatScreen> createState() => _DoctorChatScreenState();
}

class _DoctorChatScreenState extends State<DoctorChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late String _chatId;
  
  Map<String, dynamic>? _patientData;
  Map<String, dynamic>? _replyMessage;
  StreamSubscription<DocumentSnapshot>? _patientSubscription;

  final Color primaryColor = const Color(0xFF007BFF);
  final Color bgColor = const Color(0xFFF7F9FC);

  @override
  void initState() {
    super.initState();
    _chatId = "chat_${widget.patientId}";
    _listenToPatientUpdates();
  }

  void _listenToPatientUpdates() {
    _patientSubscription?.cancel();
    _patientSubscription = _firestore.collection('users').doc(widget.patientId).snapshots().listen((doc) {
      if (doc.exists && mounted) {
        setState(() {
          _patientData = doc.data();
          _patientData!['id'] = doc.id;
        });
      } else {
         _firestore.collection('users').where('email', isEqualTo: widget.patientId).limit(1).get().then((query) {
           if (query.docs.isNotEmpty && mounted) {
             final doc = query.docs.first;
             setState(() {
                _patientData = doc.data();
                _patientData!['id'] = doc.id;
             });
           }
         });
      }
    });
  }

 @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _patientSubscription?.cancel();
    super.dispose();
  }

  void _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    String messageText = text.trim();
    _controller.clear();

    Map<String, dynamic> messageData = {
      'senderId': 'doctor',
      'text': messageText,
      'timestamp': FieldValue.serverTimestamp(),
    };

    if (_replyMessage != null) {
      messageData['replyTo'] = _replyMessage;
      setState(() {
        _replyMessage = null;
      });
    }

    await _firestore.collection('chats').doc(_chatId).collection('doctor_messages').add(messageData);
    await _firestore.collection('chats').doc(_chatId).update({
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  void _endConsultation() async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Kết thúc tư vấn?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Phiên chat này sẽ được đóng lại và chuyển về cho Bot tự động quản lý. Bạn có chắc chắn không?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
          ),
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
      await _firestore.collection('chats').doc(_chatId).update({
        'status': 'bot',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) Navigator.pop(context);
    }
  }

  String get _patientName => _patientData?['name'] ?? widget.patientId;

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
                  backgroundImage: _patientData?['imageUrl'] != null ? NetworkImage(_patientData!['imageUrl']) : null,
                  child: _patientData?['imageUrl'] == null ? Text(
                    _patientName.isNotEmpty ? _patientName[0].toUpperCase() : "?",
                    style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 20),
                  ) : null,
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
                    _patientName,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                     overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    _patientData?['gender'] != null ? "Bệnh nhân • ${_patientData!['gender']}" : "Bệnh nhân trực tuyến",
                    style: const TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            tooltip: "Kết thúc",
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
                stream: _firestore
                    .collection('chats')
                    .doc(_chatId)
                    .collection('doctor_messages')
                    .orderBy('timestamp', descending: true)
                    .snapshots(),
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

                      bool isDoctor = msg['senderId'] == 'doctor';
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
                          _buildMessageItem(msg, isDoctor),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
            if (_replyMessage != null) _buildReplyPreview(),
            _buildInputArea(),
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
                  _replyMessage!['senderId'] == 'doctor' ? "Bạn" : _patientName,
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

  Widget _buildMessageItem(DocumentSnapshot msgDoc, bool isDoctor) {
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
          mainAxisAlignment: isDoctor ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isDoctor) ...[
               CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: _patientData?['imageUrl'] != null ? NetworkImage(_patientData!['imageUrl']) : null,
                  child: _patientData?['imageUrl'] == null ? Text(
                    _patientName.isNotEmpty ? _patientName[0].toUpperCase() : "?",
                    style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.bold, fontSize: 16),
                  ) : null,
                ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: isDoctor ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (replyTo != null)
                    _buildReplyBubble(replyTo, isDoctor),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: isDoctor ? LinearGradient(
                        colors: [primaryColor, primaryColor.withOpacity(0.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ) : null,
                      color: isDoctor ? null : Colors.grey.shade100,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: Radius.circular(isDoctor ? 20 : 4),
                        bottomRight: Radius.circular(isDoctor ? 4 : 20),
                      ),
                       boxShadow: [
                        BoxShadow(
                          color: isDoctor ? primaryColor.withOpacity(0.2) : Colors.black.withOpacity(0.05),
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
                            color: isDoctor ? Colors.white : Colors.black87,
                            fontSize: 15,
                            height: 1.3,
                          ),
                        ),
                         const SizedBox(height: 4),
                        Text(
                          timeStr,
                          style: TextStyle(
                            color: isDoctor ? Colors.white70 : Colors.grey.shade500,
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

  Widget _buildReplyBubble(Map<String, dynamic> replyTo, bool isDoctor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDoctor ? primaryColor.withOpacity(0.1) : Colors.grey.shade200,
         borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            replyTo['senderId'] == 'doctor' ? "Bạn" : _patientName,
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
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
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
