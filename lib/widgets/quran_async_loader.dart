import 'dart:async';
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
  List<Surah>? _surahs;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch({bool forceReload = false}) async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await QuranService.loadQuran(forceReload: forceReload)
          .timeout(const Duration(seconds: 35));
      if (!mounted) return;
      setState(() {
        _surahs = data;
        _loading = false;
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _error = 'انتهت مهلة تحميل المصحف. تحقق من الاتصال أو أضف assets/quran.json.';
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = QuranService.lastError ?? e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppTheme.gold),
            SizedBox(height: 12),
            Text('جاري تحميل بيانات المصحف...'),
          ],
        ),
      );
    }

    if (_error != null || _surahs == null || _surahs!.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: AppTheme.gold, size: 44),
              const SizedBox(height: 10),
              const Text(
                'تعذر تحميل المصحف',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _error ?? 'لا توجد بيانات متاحة.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _fetch(forceReload: true),
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    return widget.builder(context, _surahs!);
  }
}
