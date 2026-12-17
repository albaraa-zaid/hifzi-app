import 'package:flutter/material.dart';
import '../services/reciters_data.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class SettingsPage extends StatefulWidget {
  final VoidCallback onChanged;
  const SettingsPage({super.key, required this.onChanged});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController _nameController;
  late String _reciterCode;
  late int _dailyGoal;
  late bool _isDark;
  late double _fontSize;
  bool _dailyReminder = false;
  String _language = 'العربية';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: StorageService.userName);
    _reciterCode = StorageService.reciterCode;
    _dailyGoal = StorageService.dailyGoal;
    _isDark = StorageService.isDark;
    _fontSize = StorageService.fontSize;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    final trimmed = _nameController.text.trim();
    if (trimmed.isEmpty) return;
    await StorageService.setUserName(trimmed);
    widget.onChanged();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تحديث الاسم بنجاح')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 46, 20, 22),
            decoration: const BoxDecoration(
              color: AppTheme.darkGreen,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
              border: Border(bottom: BorderSide(color: AppTheme.gold, width: 2)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الإعدادات',
                  style: TextStyle(
                    color: AppTheme.lightGold,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'تخصيص القارئ، الخط، المظهر، والهدف اليومي',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // تغيير الاسم
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.ornateFrame(isDark: isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'الاسم في التطبيق',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _nameController,
                              decoration: InputDecoration(
                                hintText: 'أدخل اسمك',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: _saveName,
                            child: const Text('حفظ'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // اختيار القارئ (30 قارئ)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.ornateFrame(isDark: isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'اختيار القارئ (30 قارئاً)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: kReciters.any((r) => r.code == _reciterCode)
                            ? _reciterCode
                            : kReciters.first.code,
                        isExpanded: true,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: kReciters
                            .map(
                              (r) => DropdownMenuItem<String>(
                                value: r.code,
                                child: Text(r.name),
                              ),
                            )
                            .toList(),
                        onChanged: (code) async {
                          if (code == null) return;
                          setState(() => _reciterCode = code);
                          await StorageService.setReciterCode(code);
                          widget.onChanged();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // هدف اليوم (3 / 5 / 10 / 20 آية)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.ornateFrame(isDark: isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'هدف اليوم (آيات)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [3, 5, 10, 20].map((goal) {
                          return ChoiceChip(
                            label: Text('$goal آيات'),
                            selected: _dailyGoal == goal,
                            selectedColor: AppTheme.gold,
                            onSelected: (_) async {
                              setState(() => _dailyGoal = goal);
                              await StorageService.setDailyGoal(goal);
                              widget.onChanged();
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // الوضع الليلي وحجم الخط مع معاينة
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.ornateFrame(isDark: isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'الوضع الليلي',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: const Text('مظهر داكن مريح للعين'),
                        value: _isDark,
                        activeColor: AppTheme.gold,
                        onChanged: (val) async {
                          setState(() => _isDark = val);
                          await StorageService.setIsDark(val);
                          widget.onChanged();
                        },
                      ),
                      const Divider(color: AppTheme.gold),
                      Text(
                        'حجم خط المصحف: ${_fontSize.round()}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Slider(
                        min: 18,
                        max: 38,
                        value: _fontSize,
                        activeColor: AppTheme.gold,
                        onChanged: (val) => setState(() => _fontSize = val),
                        onChangeEnd: (val) async {
                          await StorageService.setFontSize(val);
                          widget.onChanged();
                        },
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGreen,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.gold),
                        ),
                        child: Text(
                          'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.lightGold,
                            fontSize: _fontSize,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // التذكير اليومي واللغة
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.ornateFrame(isDark: isDark),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('تذكير يومي بالحفظ والمراجعة'),
                        value: _dailyReminder,
                        activeColor: AppTheme.gold,
                        onChanged: (v) => setState(() => _dailyReminder = v),
                      ),
                      const Divider(color: AppTheme.gold),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('اللغة'),
                        trailing: DropdownButton<String>(
                          value: _language,
                          items: const [
                            DropdownMenuItem(value: 'العربية', child: Text('العربية')),
                            DropdownMenuItem(value: 'English', child: Text('English')),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _language = v);
                          },
                        ),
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
