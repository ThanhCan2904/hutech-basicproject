import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/lab_request.dart';

class PatientLabHistoryScreen extends StatefulWidget {
  final String patientId;

  const PatientLabHistoryScreen({super.key, required this.patientId});

  @override
  State<PatientLabHistoryScreen> createState() => _PatientLabHistoryScreenState();
}

class _PatientLabHistoryScreenState extends State<PatientLabHistoryScreen> {
  DateTime? _startDate;
  DateTime? _endDate;

  Stream<List<LabRequest>> _getLabHistory() {
    Query query = FirebaseFirestore.instance
        .collection('lab_requests')
        .where('patientId', isEqualTo: widget.patientId)
        .where('status', isEqualTo: 'sent_to_patient')
        .orderBy('completedAt', descending: true);
    return query.snapshots().map((snapshot) {
      List<LabRequest> results = snapshot.docs
          .map((doc) => LabRequest.fromJson(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
      if (_startDate != null) {
        results = results.where((r) => r.completedAt!.isAfter(_startDate!)).toList();
      }
      if (_endDate != null) {
        results = results.where((r) => r.completedAt!.isBefore(_endDate!.add(const Duration(days: 1)))).toList();
      }
      return results;
    });
  }
  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lịch sử xét nghiệm"),
        backgroundColor: Colors.blue.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _selectDateRange,
          ),
          if (_startDate != null)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () => setState(() {
                _startDate = null;
                _endDate = null;
              }),
            ),
        ],
      ),
      body: StreamBuilder<List<LabRequest>>(
        stream: _getLabHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Chưa có lịch sử xét nghiệm nào."));
          }

          final history = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: history.length,
            itemBuilder: (context, index) {
              final req = history[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ExpansionTile(
                  title: Text(
                    "Xét nghiệm: ${req.department}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "Ngày: ${DateFormat('dd/MM/yyyy HH:mm').format(req.completedAt!)}",
                    style: const TextStyle(fontSize: 12),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Kết quả chi tiết:", style: TextStyle(fontWeight: FontWeight.bold)),
                          const Divider(),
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
                          const SizedBox(height: 10),
                          const Text("Chẩn đoán từ phòng XN:", style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(req.diagnosis ?? "Chưa có", style: const TextStyle(color: Colors.redAccent)),
                          const SizedBox(height: 10),
                          Text("Bác sĩ chỉ định: ${req.doctorName}", style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12)),
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
