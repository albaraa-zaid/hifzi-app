import 'package:flutter/material.dart';
import '../services/reciters_data.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class SettingsPage extends StatefulWidget {
  final VoidCallback? onSettingsChanged;
  const SettingsPage({super.key, this.onSettingsChanged});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late bool _isDark;
  late double _fontSize;
  late String _reciterCode;
  late int _dailyGoal;

  @override
  void initState() {
    super.initState();
    _isDark = StorageService.isDark;
    _fontSize = StorageService.fontSize;
    _reciterCode = StorageService.reciterCode;
    _dailyGoal = StorageService.dailyGoalAyahs;
  }

  Future<void> _notify() async {
    if (mounted) setState(() {});
    widget.onSettingsChanged?.call();
  }

  Future<void> _resetData() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إعادة ضبط البيانات'),
        content: const Text('سيتم مسح سجل الحفظ والنقاط والملاحظات.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('تأكيد')),
        ],
      ),
    );
    if (ok != true) return;
    await StorageService.resetProgress();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تمت إعادة ضبط التقدم')),
    );
    await _notify();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          IslamicCurvedHeader(
            title: 'الإعدادات',
            subtitle: 'تخصيص المصحف والصوت والهدف اليومي',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.ornateFrame(isDark: _isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SwitchListTile(
                        title: const Text('الوضع الليلي'),
                        subtitle: const Text('تبديل بين الورقي والزمردي الداكن'),
                        activeThumbColor: AppTheme.gold,
                        value: _isDark,
                        onChanged: (v) async {
                          setState(() => _isDark = v);
                          await StorageService.setIsDark(v);
                          await _notify();
                        },
                      ),
                      const GoldOrnamentDivider(),
                      Text('حجم خط المصحف: ${_fontSize.round()}'),
                      Slider(
                        min: 20, max: 40, divisions: 10,
                        activeColor: AppTheme.gold,
                        value: _fontSize.clamp(20, 40),
                        onChanged: (v) => setState(() => _fontSize = v),
                        onChangeEnd: (v) async {
                          await StorageService.setFontSize(v);
                          await _notify();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.ornateFrame(isDark: _isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _reciterCode,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'القارئ المفضل',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: kReciters.map((r) => DropdownMenuItem(value: r.code, child: Text('${r.name} • ${r.narration}'))).toList(),
                        onChanged: (v) async {
                          if (v == null) return;
                          setState(() => _reciterCode = v);
                          await StorageService.setReciterCode(v);
                          await _notify();
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        initialValue: _dailyGoal,
                        decoration: InputDecoration(
                          labelText: 'الهدف اليومي (آيات)',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: [3, 5, 10, 15, 20, 30].map((g) => DropdownMenuItem(value: g, child: Text('$g آيات يومياً'))).toList(),
                        onChanged: (v) async {
                          if (v == null) return;
                          setState(() => _dailyGoal = v);
                          await StorageService.setDailyGoalAyahs(v);
                          await _notify();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.emeraldCardDecoration,
                  child: Row(
                    children: [
                      const Icon(Icons.restore, color: AppTheme.lightGold),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text('إعادة ضبط سجل الحفظ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      ElevatedButton(
                        onPressed: _resetData,
                        child: const Text('ضبط'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
