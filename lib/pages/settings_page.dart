import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class SettingsPage extends StatefulWidget {
  final String userName;
  final bool isDark;
  final double fontSize;
  final int dailyGoal;
  final String reciterId;
  final VoidCallback onSettingsChanged;

  const SettingsPage({
    super.key,
    required this.userName,
    required this.isDark,
    required this.fontSize,
    required this.dailyGoal,
    required this.reciterId,
    required this.onSettingsChanged,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _nameCtrl;
  late bool _dark;
  late double _font;
  late int _goal;
  late String _reciter;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.userName);
    _dark = widget.isDark;
    _font = widget.fontSize;
    _goal = widget.dailyGoal;
    _reciter = widget.reciterId;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    await StorageService.setUserName(_nameCtrl.text);
    widget.onSettingsChanged();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ الاسم.')),
    );
  }

  Future<void> _resetProgress() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إعادة ضبط سجل الحفظ'),
          content: const Text(
            'سيتم تصفير الآيات المحفوظة والمفضلة والملاحظات ودقائق الاستماع والسلسلة إلى الصفر.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('تأكيد الضبط'),
            ),
          ],
        ),
      ),
    );

    if (confirm == true) {
      await StorageService.resetProgressOnly();
      widget.onSettingsChanged();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تصفير السجل الحقيقي بالكامل.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = _dark ? AppTheme.cardDark : Colors.white;
    final textColor = _dark ? AppTheme.inkDark : AppTheme.inkLight;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
        children: [
          // الاسم الشخصي
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.gold.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الاسم الشخصي',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          hintText: 'اكتب اسمك هنا',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.emerald,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _saveName,
                      child: const Text('حفظ'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // المظهر وحجم الخط
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  title: const Text('الوضع الليلي'),
                  subtitle: const Text('تبديل بين الورقي والزمردي الداكن'),
                  value: _dark,
                  onChanged: (v) async {
                    setState(() => _dark = v);
                    await StorageService.setDarkMode(v);
                    widget.onSettingsChanged();
                  },
                ),
                const SizedBox(height: 6),
                Text('حجم خط المصحف: ${_font.round()}'),
                Slider(
                  min: 20,
                  max: 40,
                  divisions: 10,
                  value: _font,
                  activeColor: AppTheme.gold,
                  onChanged: (v) => setState(() => _font = v),
                  onChangeEnd: (v) async {
                    await StorageService.setFontSize(v);
                    widget.onSettingsChanged();
                  },
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.emerald.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: _font, color: textColor),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // القارئ والهدف اليومي
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _reciter,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'القارئ المفضل',
                    border: OutlineInputBorder(),
                  ),
                  items: AudioService.reciters
                      .map(
                        (r) => DropdownMenuItem(
                          value: r.id,
                          child: Text('${r.name} • ${r.riwaya}'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) async {
                    if (v == null) return;
                    setState(() => _reciter = v);
                    await StorageService.setReciterId(v);
                    widget.onSettingsChanged();
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _goal,
                  decoration: const InputDecoration(
                    labelText: 'الهدف اليومي (آيات)',
                    border: OutlineInputBorder(),
                  ),
                  items: const [3, 5, 10, 15, 20]
                      .map((g) => DropdownMenuItem(value: g, child: Text('$g آيات يومياً')))
                      .toList(),
                  onChanged: (v) async {
                    if (v == null) return;
                    setState(() => _goal = v);
                    await StorageService.setDailyGoal(v);
                    widget.onSettingsChanged();
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // إعادة ضبط سجل الحفظ
          SizedBox(
            height: 50,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side: const BorderSide(color: Colors.redAccent),
              ),
              onPressed: _resetProgress,
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('إعادة ضبط سجل الحفظ'),
            ),
          ),
        ],
      ),
    );
  }
}
