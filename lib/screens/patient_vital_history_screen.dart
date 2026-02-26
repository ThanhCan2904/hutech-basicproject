import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/vital_signs_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/vital_signs_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PatientVitalHistoryScreen extends StatefulWidget {
  final String patientId;
  final String patientName;

  const PatientVitalHistoryScreen({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<PatientVitalHistoryScreen> createState() =>
      _PatientVitalHistoryScreenState();
}

class _PatientVitalHistoryScreenState
    extends State<PatientVitalHistoryScreen> {
  final VitalSignsService _service = VitalSignsService();

  bool _loading = true;
  List<Map<String, dynamic>> _vitals = [];
  @override
  void initState() {
    super.initState();
    _loadHistory();
  }
  Future<void> _loadHistory() async {
    try {
      setState(() => _loading = true);
      debugPrint("LOAD VITALS FOR: ${widget.patientId}");
      final rawData =
      await _service.getVitalSignsByPatient(widget.patientId);
      debugPrint("RAW DATA COUNT: ${rawData.length}");
      final mapped = rawData.map<Map<String, dynamic>>((v) {
        return {
          "date": v["updatedAt"] ?? v["createdAt"],
          "bloodPressure": v["bloodPressure"] ?? "---",
          "heartRate": v["heartRate"] ?? "---",
          "temperature": v["temperature"] ?? "---",
          "spo2": v["spo2"] ?? "---",
          "nurseName": v["nurseName"] ?? "---",
          "note": v["note"] ?? "",
        };
      }).toList();
      DateTime getDate(dynamic v) {
        if (v is Timestamp) return v.toDate();
        if (v is String) return DateTime.tryParse(v) ?? DateTime(1970);
        return DateTime(1970);
      }
      mapped.sort((a, b) {
        final da = getDate(a["date"]);
        final db = getDate(b["date"]);
        return db.compareTo(da);
      });
      setState(() {
        _vitals = mapped;
        _loading = false;
      });
    } catch (e) {
      debugPrint("❌ Lỗi tải tiền sử: $e");
      setState(() => _loading = false);
    }
  }
  String _formatDate(dynamic value) {
    if (value == null) return "---";
    try {
      if (value is Timestamp) {
        return DateFormat("dd/MM/yyyy HH:mm")
            .format(value.toDate());
      }
      if (value is String) {
        final dt = DateTime.tryParse(value);
        if (dt != null) {
          return DateFormat("dd/MM/yyyy HH:mm").format(dt);
        }
      }
      return "---";
    } catch (_) {
      return "---";
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Tiền sử chỉ số – ${widget.patientName}"),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _vitals.isEmpty
          ? const Center(child: Text("Chưa có dữ liệu tiền sử"))
          : RefreshIndicator(
        onRefresh: _loadHistory,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: _vitals.length,
          itemBuilder: (context, index) {
            final v = _vitals[index];

            return Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      "📅 ${_formatDate(v['date'])}",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold),
                    ),
                    const Divider(),
                    Text("❤️ Nhịp tim: ${v['heartRate']} bpm"),
                    Text("🌡 Nhiệt độ: ${v['temperature']} °C"),
                    Text("🩺 Huyết áp: ${v['bloodPressure']}"),
                    Text("🫁 SpO₂: ${v['spo2']} %"),
                    const SizedBox(height: 6),
                    Text(
                      "👩‍⚕️ Y tá: ${v['nurseName']}",
                      style: const TextStyle(
                          fontStyle: FontStyle.italic),
                    ),
                    if (v['note']
                        .toString()
                        .trim()
                        .isNotEmpty)
                      Padding(
                        padding:
                        const EdgeInsets.only(top: 6),
                        child: Text(
                            "📝 Ghi chú: ${v['note']}"),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
