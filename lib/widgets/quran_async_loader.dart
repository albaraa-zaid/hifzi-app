import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    _future = _loadSurahs();
  }

  Future<List<Surah>> _loadSurahs() async {
    final dynamic serviceCls = QuranService;
    try {
      final cached = serviceCls._cachedSurahs;
      if (cached is List<Surah> && cached.isNotEmpty) {
        return cached;
      }
    } catch (_) {}

    final rawJson = await rootBundle.loadString('assets/quran.json');
    final decoded = json.decode(rawJson);

    List<dynamic> rawSurahs = const [];
    if (decoded is Map<String, dynamic>) {
      final data = decoded['data'];
      if (data is Map<String, dynamic> && data['surahs'] is List) {
        rawSurahs = data['surahs'] as List<dynamic>;
      } else if (decoded['surahs'] is List) {
        rawSurahs = decoded['surahs'] as List<dynamic>;
      }
    } else if (decoded is List) {
      rawSurahs = decoded;
    }

    final surahs = rawSurahs
        .map((e) => Surah.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    if (surahs.isEmpty) {
      throw StateError('ملف assets/quran.json فارغ أو غير صالح.');
    }
    return surahs;
  }

  void _retry() {
    setState(() {
      _future = _loadSurahs();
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
