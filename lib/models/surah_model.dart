class Ayah {
  final int number;
  final String text;
  final String tafsir;
  final String translation;

  Ayah({
    required this.number,
    required this.text,
    this.tafsir = '',
    this.translation = '',
  });

  factory Ayah.fromJson(Map<String, dynamic> json) {
    final rawNumber = json['numberInSurah'] ?? json['number'] ?? 0;
    final parsedNumber =
        rawNumber is int ? rawNumber : int.tryParse(rawNumber.toString()) ?? 0;

    return Ayah(
      number: parsedNumber,
      text: (json['text'] ?? '').toString(),
      tafsir: (json['tafsir'] ??
              'التفسير الميسر غير مضمن في ملف quran-uthmani.json الأساسي؛ يُعرض النص العثماني محلياً بالكامل.')
          .toString(),
      translation: (json['translation'] ??
              'Sahih International translation is not bundled inside quran-uthmani.json.')
          .toString(),
    );
  }
}

class Surah {
  final int number;
  final String name;
  final String englishName;
  final String revelationType;
  final List<Ayah> ayahs;

  Surah({
    required this.number,
    required this.name,
    required this.englishName,
    required this.revelationType,
    required this.ayahs,
  });

  factory Surah.fromJson(Map<String, dynamic> json) {
    final rawNumber = json['number'] ?? 0;
    final parsedNumber =
        rawNumber is int ? rawNumber : int.tryParse(rawNumber.toString()) ?? 0;
    final rawAyahs = (json['ayahs'] as List?) ?? const [];

    return Surah(
      number: parsedNumber,
      name: (json['name'] ?? '').toString(),
      englishName: (json['englishName'] ?? '').toString(),
      revelationType: (json['revelationType'] ?? 'Meccan').toString(),
      ayahs: rawAyahs
          .map((e) => Ayah.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}
