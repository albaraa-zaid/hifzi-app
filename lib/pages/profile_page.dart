import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class ProfilePage extends StatefulWidget {
  final VoidCallback? onSettingsChanged;
  const ProfilePage({super.key, this.onSettingsChanged});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController _nameController;
  late int _dailyGoal;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: StorageService.userName);
    _dailyGoal = StorageService.dailyGoal;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    await StorageService.setUserName(_nameController.text);
    await StorageService.setDailyGoal(_dailyGoal);
    widget.onSettingsChanged?.call();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ بيانات الملف الشخصي')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final memorized = StorageService.memorizedAyahs.length;
    final points = StorageService.points;
    final streak = StorageService.streakDays;
    final activeDays = StorageService.activeDaysCount;
    final openedCount = StorageService.openedSurahs.length;

    return Scaffold(
      appBar: AppBar(title: const Text('الملف الشخصي')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: AppTheme.primaryGreen,
                  child: Icon(Icons.person, size: 38, color: AppTheme.lightGold),
                ),
                const SizedBox(height: 12),
                Text(
                  StorageService.userName.isEmpty
                      ? 'حافظ القرآن'
                      : StorageService.userName,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'الاسم',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('الهدف اليومي (آيات)'),
                    Text(
                      _dailyGoal.toString(),
                      style: const TextStyle(
                        color: AppTheme.gold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Slider(
                  min: 1,
                  max: 50,
                  value: _dailyGoal.toDouble(),
                  activeColor: AppTheme.gold,
                  onChanged: (v) => setState(() => _dailyGoal = v.round()),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saveProfile,
                    icon: const Icon(Icons.save),
                    label: const Text('حفظ التغييرات'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              children: [
                _row('الآيات المحفوظة', memorized.toString()),
                _row('النقاط المكتسبة', points.toString()),
                _row('أيام المواظبة', streak.toString()),
                _row('إجمالي الأيام النشطة', activeDays.toString()),
                _row('السور المفتوحة', openedCount.toString()),
                _row('آخر نتيجة اختبار', StorageService.lastQuizScore.toString()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.gold),
          ),
        ],
      ),
    );
  }
}
