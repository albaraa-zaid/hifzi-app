import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class StatsPage extends StatefulWidget {
  final VoidCallback? onSettingsChanged;
  const StatsPage({super.key, this.onSettingsChanged});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  List<dynamic> _week = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = StorageService.getLast7DaysActivity();
    if (!mounted) return;
    setState(() {
      _week = data;
      _loading = false;
    });
  }

  Widget _statCard(String label, String value, IconData icon, {bool dark = false}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: dark ? AppTheme.emeraldCardDecoration() : AppTheme.ornateFrame(isDark: false),
      child: Column(
        children: [
          Icon(icon, color: dark ? AppTheme.lightGold : AppTheme.gold, size: 26),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: dark ? Colors.white : AppTheme.primaryGreen,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: dark ? Colors.white70 : Colors.grey),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final memCount = StorageService.memorizedAyahs.length;
    final pct = ((memCount / 6236) * 100).clamp(0.0, 100.0);
    final entries = _week.map((item) {
      final row = item is Map ? Map<String, dynamic>.from(item) : <String, dynamic>{};
      final date = (row['date'] ?? '').toString();
      final val = (row['actions'] as int?) ?? 0;
      return MapEntry(date.length >= 10 ? date.substring(5) : date, val);
    }).toList();
    final maxVal = entries.fold<int>(1, (m, e) => e.value > m ? e.value : m);

    return Scaffold(
      body: Column(
        children: [
          IslamicCurvedHeader(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              child: Row(
                children: [
                  if (Navigator.of(context).canPop())
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.lightGold),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'الإحصائيات والإنجاز',
                          style: TextStyle(color: AppTheme.lightGold, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'تتبع حقيقي لحفظك واستماعك واختباراتك',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      padding: const EdgeInsets.all(14),
                      children: [
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 1.25,
                          children: [
                            _statCard('الآيات المحفوظة', '$memCount', Icons.verified, dark: true),
                            _statCard('نسبة المصحف', '${pct.toStringAsFixed(1)}%', Icons.pie_chart),
                            _statCard('النقاط', '${StorageService.points}', Icons.stars),
                            _statCard('آخر اختبار', '${StorageService.lastQuizScore}%', Icons.quiz),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: AppTheme.ornateFrame(isDark: isDark),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text('نشاط آخر 7 أيام', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const GoldOrnamentDivider(),
                              if (entries.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: Text('لا يوجد نشاط مسجّل بعد.', textAlign: TextAlign.center),
                                )
                              else
                                SizedBox(
                                  height: 150,
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: entries.map((e) {
                                      final ratio = (e.value / maxVal).clamp(0.08, 1.0);
                                      return Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 4),
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: [
                                              Text('${e.value}', style: const TextStyle(fontSize: 11)),
                                              const SizedBox(height: 4),
                                              Container(
                                                height: 95 * ratio,
                                                decoration: BoxDecoration(
                                                  color: AppTheme.primaryGreen,
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(color: AppTheme.gold),
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(e.key, style: const TextStyle(fontSize: 10)),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              const SizedBox(height: 10),
                              Text(
                                'أيام المواظبة: ${StorageService.streakDays} • دقائق الاستماع: ${StorageService.listeningMinutes}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
