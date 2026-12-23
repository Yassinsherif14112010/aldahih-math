import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../models/student.dart';
import '../models/attendance.dart';
import '../models/payment.dart';
import '../models/grade.dart';

/// Smart AI & Offline Rule Engine Service.
/// Uses Google Gemini API (gemini-2.5-flash) when online + API key is set,
/// and seamlessly falls back to an unlimited local offline analytics engine.
class GeminiService {
  static const String _kApiKeyPref = 'gemini_api_key';
  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static Future<String?> getApiKey() async {
    try {
      final key = (await _secureStorage.read(key: _kApiKeyPref))?.trim();
      return (key != null && key.isNotEmpty) ? key : null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> setApiKey(String key) async {
    final trimmed = key.trim();
    if (trimmed.isEmpty) {
      await _secureStorage.delete(key: _kApiKeyPref);
    } else {
      await _secureStorage.write(key: _kApiKeyPref, value: trimmed);
    }
  }

  /// Generates smart insights for the active grade/students.
  /// Automatically uses Gemini API when available, or local offline intelligence.
  static Future<({String text, bool usedCloud})> analyzeClass({
    required String scopeLabel,
    required List<Student> students,
    required List<Attendance> todayAttendance,
    required List<Payment> payments,
    required List<Grade> grades,
    String? customQuestion,
  }) async {
    final offlineSummary = _buildOfflineAnalysis(
      scopeLabel: scopeLabel,
      students: students,
      todayAttendance: todayAttendance,
      payments: payments,
      grades: grades,
    );

    final apiKey = await getApiKey();
    if (apiKey == null) {
      return (text: offlineSummary, usedCloud: false);
    }

    try {
      final prompt = '''
أنت مساعد ذكي لمنصة "الدحيح في الرياضيات" للأستاذ طه شاكر لإدارة الدروس الخصوصية.
النطاق الحالي: $scopeLabel
ملخص البيانات المحلية:
$offlineSummary
${customQuestion != null && customQuestion.trim().isNotEmpty ? '\nسؤال المدرس: $customQuestion' : ''}

أعطِ المدرس توصيات عملية مختصرة ومنظمة بالعربية (نقاط واضحة: الحضور، المصاريف، المستوى العلمي، ورسالة متابعة مقترحة لولي الأمر عند الحاجة).
''';

      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey',
      );
      final resp = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt}
                  ]
                }
              ],
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final candidates = data['candidates'] as List?;
        final firstCandidate =
            (candidates != null && candidates.isNotEmpty) ? candidates.first : null;
        final parts = firstCandidate?['content']?['parts'] as List?;
        final text = (parts != null && parts.isNotEmpty)
            ? parts.first['text'] as String?
            : null;
        if (text != null && text.trim().isNotEmpty) {
          return (text: text.trim(), usedCloud: true);
        }
      }
    } catch (_) {
      // Offline or API error → seamless offline fallback
    }

    return (text: offlineSummary, usedCloud: false);
  }

  static String _buildOfflineAnalysis({
    required String scopeLabel,
    required List<Student> students,
    required List<Attendance> todayAttendance,
    required List<Payment> payments,
    required List<Grade> grades,
  }) {
    final ids = students.map((s) => s.id).toSet();
    final unpaid = students.where((s) => !s.feePaid).toList();
    final presentIds = todayAttendance
        .where((a) => ids.contains(a.studentId) && a.status == AttendanceStatus.present)
        .map((a) => a.studentId)
        .toSet();
    final lateIds = todayAttendance
        .where((a) => ids.contains(a.studentId) && a.status == AttendanceStatus.late)
        .map((a) => a.studentId)
        .toSet();
    final absentToday =
        students.where((s) => !presentIds.contains(s.id) && !lateIds.contains(s.id)).toList();

    final scopedGrades = grades.where((g) => ids.contains(g.studentId)).toList();
    final lowGrades = scopedGrades.where((g) => !g.isPassing).toList();
    final avgScore = scopedGrades.isEmpty
        ? 0.0
        : scopedGrades.fold<double>(0, (s, g) => s + g.percentage) /
            scopedGrades.length;

    final buf = StringBuffer()
      ..writeln('📊 التحليل الذكي ($scopeLabel):')
      ..writeln('• إجمالي الطلاب: ${students.length}')
      ..writeln(
          '• حضور اليوم: ${presentIds.length} | متأخر: ${lateIds.length} | غير مسجل/غائب: ${absentToday.length}')
      ..writeln(
          '• المصاريف: ${students.length - unpaid.length} دافع | ${unpaid.length} لم يدفع بعد')
      ..writeln(
          '• متوسط درجات الامتحانات: ${avgScore.toStringAsFixed(1)}% (${lowGrades.length} درجة تحت 50%)');

    if (unpaid.isNotEmpty) {
      final names = unpaid.take(5).map((e) => e.name).join('، ');
      buf.writeln('\n💰 طلاب لم يسددوا المصاريف: $names${unpaid.length > 5 ? ' وغيرهم...' : ''}');
    }
    if (absentToday.isNotEmpty && students.isNotEmpty) {
      final names = absentToday.take(5).map((e) => e.name).join('، ');
      buf.writeln('\n📅 غياب اليوم: $names${absentToday.length > 5 ? ' وغيرهم...' : ''}');
    }
    return buf.toString();
  }
}
