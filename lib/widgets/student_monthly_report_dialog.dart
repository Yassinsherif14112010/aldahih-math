import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/attendance.dart';
import '../models/grade.dart';
import '../models/student.dart';
import '../providers/app_provider.dart';
import '../services/student_monthly_report_service.dart';
import '../theme/app_theme.dart';

/// Interactive End-of-Month Comprehensive Student Report dialog
/// with one-tap PDF export.
class StudentMonthlyReportDialog extends StatefulWidget {
  final Student student;

  const StudentMonthlyReportDialog({super.key, required this.student});

  static Future<void> show(BuildContext context, Student student) {
    return showDialog(
      context: context,
      builder: (_) => StudentMonthlyReportDialog(student: student),
    );
  }

  @override
  State<StudentMonthlyReportDialog> createState() =>
      _StudentMonthlyReportDialogState();
}

class _StudentMonthlyReportDialogState
    extends State<StudentMonthlyReportDialog> {
  late String _selectedMonth;
  List<Attendance> _attendance = [];
  bool _loading = true;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final app = context.read<AppProvider>();
    final recs =
        await app.getStudentMonthlyAttendance(widget.student.id!, _selectedMonth);
    if (mounted) {
      setState(() {
        _attendance = recs;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final theme = Theme.of(context);
    final student = widget.student;
    final matchedGroups = app.groups
        .where((g) => g.id == student.groupId)
        .map((g) => g.name);
    final groupName =
        matchedGroups.isNotEmpty ? matchedGroups.first : 'بدون مجموعة';

    final present = _attendance
        .where((a) => a.status == AttendanceStatus.present)
        .toList();
    final late =
        _attendance.where((a) => a.status == AttendanceStatus.late).toList();
    final absent =
        _attendance.where((a) => a.status == AttendanceStatus.absent).toList();
    final hwDone = _attendance.where((a) => a.homeworkDone).length;
    final hwPending = _attendance.length - hwDone;

    final monthPayments = app.payments
        .where((p) =>
            p.studentId == student.id &&
            ((p.month != null && p.month == _selectedMonth) ||
                p.paymentDate.startsWith(_selectedMonth)))
        .toList();
    final totalPaid =
        monthPayments.fold<double>(0, (sum, p) => sum + p.amount);

    final monthGrades = app.grades
        .where((g) =>
            g.studentId == student.id && g.examDate.startsWith(_selectedMonth))
        .toList();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.primary.withAlpha(35),
                    child: const Icon(Icons.assessment_outlined,
                        color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('التقرير الشهري: ${student.name}',
                            style: theme.textTheme.titleMedium),
                        Text(
                          'ID: ${student.barcodeNumber} • $groupName',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Month picker row
              Row(
                children: [
                  const Text('الشهر:',
                      style: TextStyle(
                          fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate:
                            DateTime.tryParse('$_selectedMonth-01') ?? now,
                        firstDate: DateTime(2022),
                        lastDate: DateTime(now.year + 1, 12),
                        locale: const Locale('ar', 'EG'),
                      );
                      if (picked != null) {
                        _selectedMonth =
                            '${picked.year}-${picked.month.toString().padLeft(2, '0')}';
                        await _load();
                      }
                    },
                    icon: const Icon(Icons.calendar_month, size: 16),
                    label: Text(_selectedMonth),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _exporting
                        ? null
                        : () async {
                            setState(() => _exporting = true);
                            try {
                              await StudentMonthlyReportService.shareOrPrintPdf(
                                student: student,
                                yearMonth: _selectedMonth,
                                groupName: groupName,
                                attendance: _attendance,
                                payments: app.payments,
                                grades: app.grades,
                              );
                            } finally {
                              if (mounted) setState(() => _exporting = false);
                            }
                          },
                    icon: const Icon(Icons.picture_as_pdf, size: 18),
                    label: Text(_exporting ? 'جاري التجهيز...' : 'تنزيل PDF'),
                  ),
                ],
              ),
              const Divider(height: 22),

              // Body
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Attendance summary
                            Text('الحضور والغياب والتأخير',
                                style: theme.textTheme.titleSmall),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _ReportChip(
                                  label: 'حضور: ${present.length}',
                                  color: AppColors.emerald,
                                ),
                                _ReportChip(
                                  label: 'تأخير: ${late.length}',
                                  color: AppColors.yellow,
                                ),
                                _ReportChip(
                                  label: 'غياب: ${absent.length}',
                                  color: AppColors.red,
                                ),
                              ],
                            ),
                            if (present.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'أيام الحضور: ${present.map((e) => e.attendanceDate).join(' ، ')}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                            if (absent.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'أيام الغياب: ${absent.map((e) => e.attendanceDate).join(' ، ')}',
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: AppColors.red),
                              ),
                            ],
                            const SizedBox(height: 14),

                            // Homework
                            Text('الواجبات', style: theme.textTheme.titleSmall),
                            const SizedBox(height: 6),
                            Text(
                              'مكتمل: $hwDone حصة  |  ناقص: $hwPending حصة',
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 14),

                            // Payments
                            Text('المصاريف', style: theme.textTheme.titleSmall),
                            const SizedBox(height: 6),
                            Text(
                              monthPayments.isNotEmpty || student.feePaid
                                  ? 'تم الدفع (${totalPaid.toStringAsFixed(0)} ج.م)'
                                  : 'لم يتم دفع مصاريف هذا الشهر',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.bold,
                                color: monthPayments.isNotEmpty ||
                                        student.feePaid
                                    ? AppColors.emerald
                                    : AppColors.red,
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Grades
                            Text('الدرجات والامتحانات',
                                style: theme.textTheme.titleSmall),
                            const SizedBox(height: 6),
                            if (monthGrades.isEmpty)
                              Text('لا توجد درجات مسجلة هذا الشهر',
                                  style: theme.textTheme.bodySmall)
                            else
                              ...monthGrades.map((g) => ListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(
                                        '${g.examType.label} — ${g.examDate}'),
                                    trailing: Text(
                                      '${g.score.toStringAsFixed(0)} / ${g.maxScore.toStringAsFixed(0)} (${g.percentage.toStringAsFixed(0)}%)',
                                      style: TextStyle(
                                        fontFamily: 'Cairo',
                                        fontWeight: FontWeight.bold,
                                        color: g.isPassing
                                            ? AppColors.emerald
                                            : AppColors.red,
                                      ),
                                    ),
                                  )),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportChip extends StatelessWidget {
  final String label;
  final Color color;

  const _ReportChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(90)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
