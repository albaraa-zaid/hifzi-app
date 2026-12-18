import 'package:flutter/material.dart';
import '../models/reciter_model.dart';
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
  late bool _remindersEnabled;
  late TimeOfDay _reminderTime;

  @override
  void initState() {
    super.initState();
    _isDark = StorageService.isDark;
    _fontSize = StorageService.fontSize.clamp(18.0, 40.0);
    _reciterCode = StorageService.reciterCode;
    _remindersEnabled = StorageService.remindersEnabled;
    final parts = StorageService.reminderTime.split(':');
    final h = int.tryParse(parts.first) ?? 20;
    final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    _reminderTime = TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked == null) return;
    setState(() => _reminderTime = picked);
    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    await StorageService.setReminderTime(formatted);
    widget.onSettingsChanged?.call();
  }

  Future<void> _confirmResetData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مسح جميع البيانات'),
        content: const Text(
          'سيتم حذف سجل الحفظ والنقاط والمفضلة والملاحظات والعودة إلى الصفر. هل أنت متأكد؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('تأكيد المسح'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await StorageService.resetAllData();
    if (!mounted) return;

    setState(() {
      _isDark = StorageService.isDark;
      _fontSize = StorageService.fontSize.clamp(18.0, 40.0);
      _reciterCode = StorageService.reciterCode;
      _remindersEnabled = StorageService.remindersEnabled;
      final parts = StorageService.reminderTime.split(':');
      final h = int.tryParse(parts.first) ?? 20;
      final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
      _reminderTime = TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
    });
    widget.onSettingsChanged?.call();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم مسح جميع البيانات وإعادة التعيين')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentReciter = kReciters.firstWhere(
      (r) => r.code == _reciterCode,
      orElse: () => kReciters.first,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: SwitchListTile(
              title: const Text(
                'الوضع الليلي',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('التبديل بين النهاري والليلي الزمردي'),
              value: _isDark,
              activeThumbColor: AppTheme.gold,
              onChanged: (v) async {
                setState(() => _isDark = v);
                await StorageService.setIsDark(v);
                widget.onSettingsChanged?.call();
              },
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'حجم خط المصحف',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    Text(
                      '${_fontSize.round()}',
                      style: const TextStyle(
                        color: AppTheme.gold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Slider(
                  min: 18,
                  max: 40,
                  value: _fontSize,
                  activeColor: AppTheme.gold,
                  onChanged: (v) => setState(() => _fontSize = v),
                  onChangeEnd: (v) async {
                    await StorageService.setFontSize(v);
                    widget.onSettingsChanged?.call();
                  },
                ),
                Text(
                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: _fontSize, height: 1.8),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'القارئ الافتراضي',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: currentReciter.code,
                  isExpanded: true,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: kReciters
                      .map(
                        (Reciter r) => DropdownMenuItem<String>(
                          value: r.code,
                          child: Text('${r.name} • ${r.narration}'),
                        ),
                      )
                      .toList(),
                  onChanged: (code) async {
                    if (code == null) return;
                    setState(() => _reciterCode = code);
                    await StorageService.setReciterCode(code);
                    widget.onSettingsChanged?.call();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text(
                    'تذكير الحفظ اليومي',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  value: _remindersEnabled,
                  activeThumbColor: AppTheme.gold,
                  onChanged: (v) async {
                    setState(() => _remindersEnabled = v);
                    await StorageService.setRemindersEnabled(v);
                    widget.onSettingsChanged?.call();
                  },
                ),
                ListTile(
                  enabled: _remindersEnabled,
                  title: const Text('وقت التذكير'),
                  subtitle: Text(_reminderTime.format(context)),
                  trailing: const Icon(Icons.access_time, color: AppTheme.gold),
                  onTap: _remindersEnabled ? _pickReminderTime : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _confirmResetData,
              icon: const Icon(Icons.delete_forever),
              label: const Text('مسح جميع البيانات وإعادة التعيين'),
            ),
          ),
        ],
      ),
    );
  }
}
