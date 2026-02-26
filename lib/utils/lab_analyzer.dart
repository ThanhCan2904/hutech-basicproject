import 'dart:math';
import 'package:flutter/material.dart';

enum RiskLevel { normal, warning, critical }
class IndicatorResult {
  final double value;
  final RiskLevel level;
  IndicatorResult({required this.value, required this.level});
}
class SmartAnalysisResult {
  final String diagnosis;
  final double confidence;
  final List<String> matches;
  final List<String> deviations;
  final List<String> alarms;
  final String reasoning;
  final String recommendation;
  final RiskLevel risk;
  final Map<String, dynamic>? sourceTemplate;

  SmartAnalysisResult({
    required this.diagnosis,
    required this.confidence,
    required this.matches,
    required this.deviations,
    required this.alarms,
    required this.reasoning,
    required this.recommendation,
    required this.risk,
    this.sourceTemplate,
  });
}

class LabAnalyzer {
  static IndicatorResult analyze(double val, double minNormal, double maxNormal, double minCritical, double maxCritical) {
    if (val < minCritical || val > maxCritical) {
      return IndicatorResult(value: val, level: RiskLevel.critical);
    } else if (val < minNormal || val > maxNormal) {
      return IndicatorResult(value: val, level: RiskLevel.warning);
    }
    return IndicatorResult(value: val, level: RiskLevel.normal);
  }
  static String getText(RiskLevel level) {
    switch (level) {
      case RiskLevel.normal: return "Bình thường";
      case RiskLevel.warning: return "Cảnh báo";
      case RiskLevel.critical: return "Nguy hiểm";
    }
  }
  static Color getColor(RiskLevel level) {
    switch (level) {
      case RiskLevel.normal: return Colors.green;
      case RiskLevel.warning: return Colors.orange;
      case RiskLevel.critical: return Colors.red;
    }
  }
  static double _calculateSimilarity(dynamic input, dynamic target) {
    if (input == null || target == null) return 0.0;

    if (input is String && target is String && input.contains('/') && target.contains('/')) {
      try {
        var pIn = input.split('/');
        var pTar = target.split('/');
        if (pIn.length == 2 && pTar.length == 2) {
          double sSim = _getNumericSim(_parseValue(pIn[0]), _parseValue(pTar[0]));
          double dSim = _getNumericSim(_parseValue(pIn[1]), _parseValue(pTar[1]));
          return (sSim + dSim) / 2;
        }
      } catch (_) {}
    }

    if (input is String && target is String) {
      String sInput = input.toLowerCase().trim();
      String sTarget = target.toLowerCase().trim();
      if (sInput == sTarget) return 1.0;

      if (!RegExp(r'[0-9]').hasMatch(sTarget)) {
        List<String> keywords = sTarget.split(RegExp(r'\s+')).where((w) => w.length > 1).toList();
        if (keywords.isEmpty) return 0.0;
        int matchCount = 0;
        for (var k in keywords) {
          if (sInput.contains(k)) matchCount++;
        }
        return matchCount / keywords.length;
      }
    }

    return _getNumericSim(_parseValue(input), _parseValue(target));
  }

  static double _getNumericSim(double input, double target) {
    if (target == 0) return (input == 0) ? 1.0 : 0.0;
    double diff = (input - target).abs() / target;
    return exp(-pow(diff * 3.5, 2));
  }

  static double _parseValue(dynamic val) {
    if (val is num) return val.toDouble();
    String s = val.toString().replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(s) ?? 0.0;
  }

  static double _getWeightForKey(String key) {
    const critical = {'Troponin_T', 'BNP', 'CK_MB', 'Nhan_Ap', 'Glucose_Doi', 'HbA1c', 'FT4', 'TSH'};
    const important = {'Huyet_Ap', 'Dien_Tam_Do', 'Phan_Suat_Tong_Mau', 'Thi_Luc_MP', 'Thi_Luc_MT'};

    if (critical.contains(key)) return 3.0;
    if (important.contains(key)) return 2.0;
    return 1.0;
  }

  static SmartAnalysisResult analyzeSmart(
      Map<String, dynamic> inputData,
      List<Map<String, dynamic>> templates,
      String departmentName,
      ) {
    Map<String, dynamic>? bestMatch;
    double maxConfidence = -1.0;

    List<String> finalMatches = [];
    List<String> finalDeviations = [];
    List<String> finalAlarms = [];

    for (var template in templates) {
      Map<String, dynamic> templateValues = template['chi_so'];
      double totalWeightedScore = 0;
      double totalWeights = 0;

      List<String> currentMatches = [];
      List<String> currentDeviations = [];
      List<String> currentAlarms = [];

      templateValues.forEach((key, targetVal) {
        if (key == "Ghi_Chu" || !inputData.containsKey(key) || inputData[key] == null) return;
        if (inputData[key].toString().trim().isEmpty) return;

        double sim = _calculateSimilarity(inputData[key], targetVal);
        double weight = _getWeightForKey(key);

        totalWeightedScore += sim * weight;
        totalWeights += weight;

        if (sim >= 0.85) {
          currentMatches.add(key);
        } else if (sim >= 0.4) {
          currentDeviations.add("$key (lệch ${( (1-sim)*100 ).toStringAsFixed(0)}%)");
        } else {
          currentAlarms.add(key);
        }
      });

      if (totalWeights > 0) {
        double avgConfidence = totalWeightedScore / totalWeights;
        if (avgConfidence > maxConfidence) {
          maxConfidence = avgConfidence;
          bestMatch = template;
          finalMatches = currentMatches;
          finalDeviations = currentDeviations;
          finalAlarms = currentAlarms;
        }
      }
    }

    if (bestMatch == null || maxConfidence < 0.25) {
      return _unknownResult();
    }

    String diagnosis = bestMatch['chan_doan'];

    String reasoning = "Dựa trên khoa $departmentName, hệ thống nhận diện cấu trúc dữ liệu tương đồng ${(maxConfidence * 100).toStringAsFixed(1)}% với mẫu bệnh lý [$diagnosis].";

    return SmartAnalysisResult(
      diagnosis: diagnosis,
      confidence: maxConfidence,
      matches: finalMatches,
      deviations: finalDeviations,
      alarms: finalAlarms,
      reasoning: reasoning,
      recommendation: "Theo dõi sát sao tình trạng $diagnosis và điều trị theo đơn thuốc chuyên khoa.",
      risk: maxConfidence > 0.8 ? RiskLevel.normal : RiskLevel.warning,
      sourceTemplate: bestMatch,
    );
  }

  static SmartAnalysisResult _unknownResult() {
    return SmartAnalysisResult(
      diagnosis: "Chưa thể kết luận",
      confidence: 0,
      matches: [],
      deviations: [],
      alarms: [],
      reasoning: "Dữ liệu xét nghiệm nằm ngoài vùng nhận diện an toàn của hệ thống mẫu.",
      recommendation: "Yêu cầu bác sĩ kiểm tra và đánh giá thủ công kết quả này.",
      risk: RiskLevel.critical,
    );
  }
}
