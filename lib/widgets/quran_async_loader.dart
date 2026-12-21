import 'package:flutter/material.dart';
import '../models/surah_model.dart';
import '../services/quran_service.dart';
import '../theme/app_theme.dart';

class QuranAsyncLoader extends StatefulWidget {
  final Widget Function(BuildContext context, List<Surah> surahs) builder;

  const QuranAsyncLoader({super.key, required this.builder});

  @override
  State<QuranAsyncLoader> createState() => _QuranAsyncLoaderState();
}

class _QuranAsyncLoaderState extends State<QuranAsyncLoader> {
  late Future<List<Surah>> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadSurahsSafe();
  }

  Future<List<Surah>> _loadSurahsSafe() async {
    final service = QuranService();
    final dynamic dynService = service;

    dynamic raw;
    try {
      raw = await dynService.loadSurahs();
    } catch (_) {
      try {
        raw = await dynService.getAllSurahs();
      } catch (_) {
        try {
          raw = await dynService.fetchSurahs();
        } catch (_) {
          raw = await QuranService.getSurahs();
        }
      }
    }

    if (raw is List<Surah>) return raw;
    if (raw is List) return List<Surah>.from(raw);
    throw StateError('تعذر قراءة قائمة السور من QuranService.');
  }

  void _retry() {
    setState(() {
      _future = _loadSurahsSafe();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Surah>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppTheme.emerald,
            body: Center(
              child: CircularProgressIndicator(color: AppTheme.gold),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wifi_off_rounded,
                        size: 48,
                        color: AppTheme.gold,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'تعذر تحميل بيانات المصحف',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${snapshot.error ?? 'بيانات غير متوفرة'}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.emerald,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _retry,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return widget.builder(context, snapshot.data!);
      },
    );
  }
}
