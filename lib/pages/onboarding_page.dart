import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class OnboardingPage extends StatefulWidget {
  final VoidCallback onFinished;
  const OnboardingPage({super.key, required this.onFinished});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController =
      TextEditingController(text: StorageService.userName);

  int _step = 0;
  int _selectedGoal = StorageService.dailyGoal;
  String? _nameError;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _goToStep(int index) {
    setState(() => _step = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _onNext() async {
    if (_step == 0) {
      final name = _nameController.text.trim();
      if (name.isEmpty) {
        setState(() => _nameError = 'يرجى إدخال اسمك للمتابعة');
        return;
      }
      setState(() => _nameError = null);
      await StorageService.setUserName(name);
      _goToStep(1);
    } else if (_step == 1) {
      await StorageService.setDailyGoal(_selectedGoal);
      _goToStep(2);
    } else {
      final name = _nameController.text.trim();
      if (name.isNotEmpty) {
        await StorageService.setUserName(name);
      }
      await StorageService.setDailyGoal(_selectedGoal);
      await StorageService.setOnboardingCompleted(true);
      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkGreen : AppTheme.mushafPaper,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // مؤشر 3 خطوات
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Row(
                children: List.generate(3, (index) {
                  final active = index <= _step;
                  return Expanded(
                    child: Container(
                      margin: EdgeInsets.only(left: index < 2 ? 8 : 0),
                      height: 6,
                      decoration: BoxDecoration(
                        color: active
                            ? AppTheme.gold
                            : AppTheme.gold.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'الخطوة ${_step + 1} من 3',
              style: const TextStyle(
                color: AppTheme.gold,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildWelcomeAndNameStep(isDark),
                  _buildGoalStep(isDark),
                  _buildReadyStep(isDark),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Row(
                children: [
                  if (_step > 0) ...[
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.gold),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                      ),
                      onPressed: () => _goToStep(_step - 1),
                      child: const Text('السابق'),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: AppTheme.lightGold,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        side: const BorderSide(color: AppTheme.gold, width: 1.5),
                      ),
                      onPressed: _onNext,
                      child: Text(
                        _step < 2 ? 'التالي' : 'ابدأ رحلة الحفظ',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMosqueHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.gold, width: 2),
      ),
      child: Column(
        children: [
          CustomPaint(
            size: const Size(150, 74),
            painter: _GoldenMosquePainter(),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.darkGreen,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.gold),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.menu_book_rounded, color: AppTheme.lightGold, size: 20),
                SizedBox(width: 8),
                Text(
                  'حفظي • Hifzi',
                  style: TextStyle(
                    color: AppTheme.lightGold,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeAndNameStep(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildMosqueHeader(),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'أهلاً بك في حفظي، ما اسمك؟',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'سنستخدم اسمك في التحية بالصفحة الرئيسية وفي ملفك الشخصي.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _nameController,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _onNext(),
                  decoration: InputDecoration(
                    labelText: 'الاسم الكامل أو الاسم الأول',
                    hintText: 'مثال: براء',
                    errorText: _nameError,
                    prefixIcon: const Icon(
                      Icons.person_outline,
                      color: AppTheme.primaryGreen,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalStep(bool isDark) {
    final goals = [3, 5, 10, 20];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: AppTheme.ornateFrame(isDark: isDark),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.flag_rounded, color: AppTheme.gold, size: 44),
            const SizedBox(height: 10),
            const Text(
              'حدد هدفك اليومي من الحفظ',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'يمكنك تغييره في أي وقت من الإعدادات.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 18),
            ...goals.map((g) {
              final selected = _selectedGoal == g;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: selected ? AppTheme.gold : Colors.grey.shade400,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  tileColor: selected
                      ? AppTheme.primaryGreen.withValues(alpha: 0.12)
                      : null,
                  title: Text(
                    'حفظ $g آيات يومياً',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: AppTheme.gold,
                  ),
                  onTap: () => setState(() => _selectedGoal = g),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildReadyStep(bool isDark) {
    final name = _nameController.text.trim().isEmpty
        ? 'ضيفنا الكريم'
        : _nameController.text.trim();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: AppTheme.ornateFrame(isDark: isDark),
        child: Column(
          children: [
            const Icon(Icons.verified_rounded, color: AppTheme.gold, size: 52),
            const SizedBox(height: 12),
            Text(
              'أهلاً $name',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'هدفك اليومي: $_selectedGoal آيات • التقدم يبدأ من 0 ويعكس إنجازك الحقيقي فقط.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoldenMosquePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final goldPaint = Paint()
      ..color = AppTheme.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

    final fillGold = Paint()
      ..color = AppTheme.lightGold.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    final baseY = size.height - 6;
    // قاعدة المسجد
    canvas.drawLine(Offset(8, baseY), Offset(size.width - 8, baseY), goldPaint);

    // القبة الرئيسية
    final dome = Path()
      ..moveTo(size.width * 0.28, baseY)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.08,
        size.width * 0.72,
        baseY,
      )
      ..close();
    canvas.drawPath(dome, fillGold);
    canvas.drawPath(dome, goldPaint);

    // مئذنتان جانبيتان
    for (final x in [size.width * 0.16, size.width * 0.84]) {
      canvas.drawRect(
        Rect.fromLTWH(x - 6, size.height * 0.35, 12, baseY - size.height * 0.35),
        goldPaint,
      );
      canvas.drawCircle(Offset(x, size.height * 0.29), 6, goldPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
