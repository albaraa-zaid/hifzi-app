import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class OnboardingPage extends StatefulWidget {
  final VoidCallback onCompleted;

  const OnboardingPage({super.key, required this.onCompleted});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final TextEditingController _nameController = TextEditingController();
  int _dailyGoal = 5;
  String _reciterId = AudioService.reciters.first.id;
  int _step = 0;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final name = _nameController.text.trim();
      await StorageService.setUserName(name);
      await StorageService.setDailyGoal(_dailyGoal);
      await StorageService.setReciterId(_reciterId);
      await StorageService.setOnboardingDone(true);
      widget.onCompleted();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppTheme.paper,
        body: SafeArea(
          child: Column(
            children: [
              // رأس زمردي منحني
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.emeraldDark, AppTheme.emerald],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(32),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.gold, width: 2),
                        color: AppTheme.emeraldDark,
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        color: AppTheme.gold,
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'حفظي',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'رفيقك لحفظ القرآن الكريم',
                      style: TextStyle(color: AppTheme.gold, fontSize: 13),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: _step == 0 ? _buildNameStep() : _buildGoalStep(),
                ),
              ),

              // مؤشر الخطوات
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(2, (i) {
                  final active = i == _step;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active
                          ? AppTheme.gold
                          : AppTheme.gold.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNameStep() {
    return Column(
      children: [
        const SizedBox(height: 8),
        const Text(
          'أهلاً بك في حفظي،\nما اسمك؟',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.emerald,
            fontSize: 26,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'سيساعدنا اسمك على تخصيص تجربتك وتشجيعك في رحلة حفظ كتاب الله',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54, fontSize: 14),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppTheme.gold.withValues(alpha: 0.4)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ما اسمك؟',
                style: TextStyle(
                  color: AppTheme.emerald,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _nameController,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  hintText: 'اكتب اسمك هنا',
                  prefixIcon: const Icon(Icons.person_outline, color: AppTheme.emerald),
                  filled: true,
                  fillColor: AppTheme.paper,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: AppTheme.emerald.withValues(alpha: 0.3)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: AppTheme.emerald.withValues(alpha: 0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppTheme.emerald, width: 1.6),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'اسمك يظهر لك فقط لتخصيص تجربتك، ويمكنك تغييره لاحقاً.',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.emerald,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => setState(() => _step = 1),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('التالي', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGoalStep() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.gold.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'اضبط هدفك اليومي والقارئ',
            style: TextStyle(
              color: AppTheme.emerald,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'يبدأ تتبعك الحقيقي من الصفر ويزداد مع كل آية تحفظها فعلياً.',
            style: TextStyle(color: Colors.black54, fontSize: 13),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            initialValue: _dailyGoal,
            decoration: InputDecoration(
              labelText: 'الهدف اليومي (آيات)',
              filled: true,
              fillColor: AppTheme.paper,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
            items: const [3, 5, 10, 15, 20]
                .map((g) => DropdownMenuItem(value: g, child: Text('$g آيات يومياً')))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _dailyGoal = v);
            },
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _reciterId,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'القارئ المفضل',
              filled: true,
              fillColor: AppTheme.paper,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
            items: AudioService.reciters
                .map(
                  (r) => DropdownMenuItem(
                    value: r.id,
                    child: Text(
                      '${r.name} • ${r.riwaya}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _reciterId = v);
            },
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              TextButton(
                onPressed: () => setState(() => _step = 0),
                child: const Text('السابق'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.emerald,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _saving ? null : _finish,
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'ابدأ الحفظ',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
