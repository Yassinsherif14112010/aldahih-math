import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/student.dart';
import '../models/attendance.dart';
import '../models/payment.dart';
import '../models/grade.dart';

/// Generates and exports a comprehensive end-of-month PDF report for a student
/// (works 100% offline on Android tablets, phones, and Flutter Web).
class StudentMonthlyReportService {
  static Future<Uint8List> buildPdf({
    required Student student,
    required String yearMonth,
    required String groupName,
    required List<Attendance> attendance,
    required List<Payment> payments,
    required List<Grade> grades,
  }) async {
    final doc = pw.Document();

    final presentDays = attendance
        .where((a) => a.status == AttendanceStatus.present)
        .map((a) => a.attendanceDate)
        .toList();
    final lateDays = attendance
        .where((a) => a.status == AttendanceStatus.late)
        .map((a) => a.attendanceDate)
        .toList();
    final absentDays = attendance
        .where((a) => a.status == AttendanceStatus.absent)
        .map((a) => a.attendanceDate)
        .toList();

    final hwDoneCount = attendance.where((a) => a.homeworkDone).length;
    final hwMissingCount = attendance.length - hwDoneCount;
    final hwPhotosCount =
        attendance.where((a) => a.homeworkPhotoPath != null).length;

    final monthPayments = payments
        .where((p) =>
            p.studentId == student.id &&
            ((p.month != null && p.month == yearMonth) ||
                p.paymentDate.startsWith(yearMonth)))
        .toList();
    final totalPaid =
        monthPayments.fold<double>(0, (sum, p) => sum + p.amount);

    final monthGrades = grades
        .where((g) =>
            g.studentId == student.id && g.examDate.startsWith(yearMonth))
        .toList();

    pw.Font? arabicFont;
    try {
      arabicFont = await PdfGoogleFonts.cairoRegular();
    } catch (_) {
      // Fallback to built-in font if offline without cached Google font
      arabicFont = null;
    }

    final baseStyle = pw.TextStyle(
      font: arabicFont,
      fontSize: 11,
    );
    final boldStyle = pw.TextStyle(
      font: arabicFont,
      fontSize: 13,
      fontWeight: pw.FontWeight.bold,
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfColors.teal50,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: PdfColors.teal700),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'تقرير الطالب الشهري الشامل — منصة الدحيح في الرياضيات (أ. طه شاكر)',
                  style: boldStyle.copyWith(
                      fontSize: 16, color: PdfColors.teal900),
                ),
                pw.SizedBox(height: 6),
                pw.Text('الطالب: ${student.name}  |  ID: ${student.barcodeNumber}',
                    style: baseStyle),
                pw.Text(
                    'الصف: ${student.grade ?? "-"}  |  المجموعة: $groupName  |  الشهر: $yearMonth',
                    style: baseStyle),
              ],
            ),
          ),
          pw.SizedBox(height: 14),

          // Attendance Summary
          pw.Text('1. ملخص الحضور والغياب والتأخير', style: boldStyle),
          pw.SizedBox(height: 6),
          pw.Text(
            'حضور: ${presentDays.length}  |  تأخير: ${lateDays.length}  |  غياب: ${absentDays.length}',
            style: baseStyle,
          ),
          if (presentDays.isNotEmpty)
            pw.Text('أيام الحضور: ${presentDays.join(" ، ")}', style: baseStyle),
          if (lateDays.isNotEmpty)
            pw.Text('أيام التأخير: ${lateDays.join(" ، ")}', style: baseStyle),
          if (absentDays.isNotEmpty)
            pw.Text('أيام الغياب: ${absentDays.join(" ، ")}', style: baseStyle),
          pw.SizedBox(height: 12),

          // Homework Summary
          pw.Text('2. متابعة الواجبات', style: boldStyle),
          pw.SizedBox(height: 6),
          pw.Text(
            'واجبات مكتملة: $hwDoneCount  |  واجبات ناقصة: $hwMissingCount  |  موثقة بالصورة: $hwPhotosCount',
            style: baseStyle,
          ),
          pw.SizedBox(height: 12),

          // Fees Summary
          pw.Text('3. المصاريف الشهرية', style: boldStyle),
          pw.SizedBox(height: 6),
          pw.Text(
            monthPayments.isNotEmpty || student.feePaid
                ? 'الحالة: تم الدفع  |  الإجمالي المدفوع هذا الشهر: ${totalPaid.toStringAsFixed(0)} ج.م'
                : 'الحالة: لم يتم سداد مصاريف هذا الشهر بعد',
            style: baseStyle,
          ),
          pw.SizedBox(height: 12),

          // Grades Summary
          pw.Text('4. درجات الامتحانات والحصص', style: boldStyle),
          pw.SizedBox(height: 6),
          if (monthGrades.isEmpty)
            pw.Text('لا توجد درجات مسجلة خلال هذا الشهر.', style: baseStyle)
          else
            pw.TableHelper.fromTextArray(
              headers: ['التاريخ', 'النوع', 'الدرجة', 'النسبة'],
              data: monthGrades
                  .map((g) => [
                        g.examDate,
                        g.examType.label,
                        '${g.score.toStringAsFixed(0)} / ${g.maxScore.toStringAsFixed(0)}',
                        '${g.percentage.toStringAsFixed(0)}%',
                      ])
                  .toList(),
              headerStyle: boldStyle.copyWith(fontSize: 10),
              cellStyle: baseStyle.copyWith(fontSize: 10),
            ),
        ],
      ),
    );

    return doc.save();
  }

  static Future<void> shareOrPrintPdf({
    required Student student,
    required String yearMonth,
    required String groupName,
    required List<Attendance> attendance,
    required List<Payment> payments,
    required List<Grade> grades,
  }) async {
    final bytes = await buildPdf(
      student: student,
      yearMonth: yearMonth,
      groupName: groupName,
      attendance: attendance,
      payments: payments,
      grades: grades,
    );
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'report_${student.barcodeNumber}_$yearMonth.pdf',
    );
  }
}
