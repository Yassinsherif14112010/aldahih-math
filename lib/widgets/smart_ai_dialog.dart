import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/gemini_service.dart';
import '../theme/app_theme.dart';

/// Smart AI & Offline Analytics dialog (Gemini API + unlimited offline fallback).
class SmartAiDialog extends StatefulWidget {
  const SmartAiDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => const SmartAiDialog(),
    );
  }

  @override
  State<SmartAiDialog> createState() => _SmartAiDialogState();
}

class _SmartAiDialogState extends State<SmartAiDialog> {
  final _keyCtrl = TextEditingController();
  final _questionCtrl = TextEditingController();
  String _result = '';
  bool _usedCloud = false;
  bool _loading = true;
  bool _showKeyField = false;

  @override
  void initState() {
    super.initState();
    _initAndRun();
  }

  @override
  void dispose() {
    _keyCtrl.dispose();
    _questionCtrl.dispose();
    super.dispose();
  }

  Future<void> _initAndRun() async {
    final saved = await GeminiService.getApiKey();
    if (saved != null) _keyCtrl.text = saved;
    await _runAnalysis();
  }

  Future<void> _runAnalysis() async {
    setState(() => _loading = true);
    final app = context.read<AppProvider>();
    final res = await GeminiService.analyzeClass(
      scopeLabel: app.selectedGrade ?? 'جميع الصفوف',
      students: app.filteredStudents,
      todayAttendance: app.todayAttendance,
      payments: app.payments,
      grades: app.grades,
      customQuestion: _questionCtrl.text,
    );
    if (mounted) {
      setState(() {
        _result = res.text;
        _usedCloud = res.usedCloud;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 620),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('المساعد الذكي للمدرس',
                            style: theme.textTheme.titleMedium),
                        Text(
                          _usedCloud
                              ? 'متصل بـ Gemini API'
                              : 'وضع التحليل المحلي الأوفلاين (غير محدود)',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 11,
                            color: _usedCloud
                                ? AppColors.emerald
                                : AppColors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'إعداد مفتاح Gemini API',
                    icon: const Icon(Icons.key),
                    onPressed: () =>
                        setState(() => _showKeyField = !_showKeyField),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              if (_showKeyField) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _keyCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'مفتاح Gemini API (اختياري)',
                          hintText: 'AIza...',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () async {
                        await GeminiService.setApiKey(_keyCtrl.text);
                        setState(() => _showKeyField = false);
                        await _runAnalysis();
                      },
                      child: const Text('حفظ'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _questionCtrl,
                      onSubmitted: (_) => _runAnalysis(),
                      decoration: const InputDecoration(
                        hintText: 'اسأل عن الحضور، المصاريف، أو مستوى الطلاب...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _loading ? null : _runAnalysis,
                    icon: const Icon(Icons.send, size: 16),
                    label: const Text('تحليل'),
                  ),
                ],
              ),
              const Divider(height: 22),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        child: SelectableText(
                          _result,
                          style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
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
