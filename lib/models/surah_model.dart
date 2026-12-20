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
      tafsir: (json['tafsir'] ?? '').toString().trim(),
      translation: (json['translation'] ?? '').toString().trim(),
    );
  }

  Ayah copyWith({
    int? number,
    String? text,
    String? tafsir,
    String? translation,
  }) {
    return Ayah(
      number: number ?? this.number,
      text: text ?? this.text,
      tafsir: tafsir ?? this.tafsir,
      translation: translation ?? this.translation,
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

    final parsedAyahs = <Ayah>[];
    for (final item in rawAyahs) {
      if (item is Map) {
        parsedAyahs.add(Ayah.fromJson(Map<String, dynamic>.from(item)));
      }
    }

    return Surah(
      number: parsedNumber,
      name: (json['name'] ?? '').toString(),
      englishName: (json['englishName'] ?? '').toString(),
      revelationType: (json['revelationType'] ?? 'Meccan').toString(),
      ayahs: parsedAyahs,
    );
  }
}
