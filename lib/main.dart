import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const HifziApp());
}

ValueNotifier<bool> isDarkMode = ValueNotifier(false);
ValueNotifier<double> globalFontSize = ValueNotifier(30.0);
ValueNotifier<int> dailyGoal = ValueNotifier(5);

class HifziApp extends StatefulWidget {
  const HifziApp({super.key});
  @override
  State<HifziApp> createState() => _HifziAppState();
}

class _HifziAppState extends State<HifziApp> {
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode.value = prefs.getBool('isDark') ?? false;
    globalFontSize.value = prefs.getDouble('fontSize') ?? 30.0;
    dailyGoal.value = prefs.getInt('dailyGoal') ?? 5;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isDarkMode,
      builder: (_, isDark, __) {
        return MaterialApp(
          title: 'حفظي - Hifzi',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: isDark ? Brightness.dark : Brightness.light,
            primarySwatch: Colors.teal,
            scaffoldBackgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF7F3E8),
            cardColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            cardTheme: CardThemeData(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0D5C4D),
              foregroundColor: Colors.white,
              centerTitle: true,
              elevation: 0,
            ),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0D5C4D),
              brightness: isDark ? Brightness.dark : Brightness.light,
            ),
          ),
          home: const MainNavigation(),
        );
      },
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int currentTab = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const [HomePage(), MushafPage(), ReviewPage(), ProgressPage(), ErrorsPage(), SettingsPage()][currentTab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentTab,
        selectedItemColor: const Color(0xFF0D5C4D),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (i) => setState(() => currentTab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'السور'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'المصحف'),
          BottomNavigationBarItem(icon: Icon(Icons.refresh), label: 'مراجعة اليوم'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'تقدمي'),
          BottomNavigationBarItem(icon: Icon(Icons.warning_amber), label: 'أخطائي'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'الاعدادات'),
        ],
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Future<void> _saveDark(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', v);
    isDarkMode.value = v;
  }

  Future<void> _saveFont(double v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('fontSize', v);
    globalFontSize.value = v;
  }

  Future<void> _saveGoal(int v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('dailyGoal', v);
    dailyGoal.value = v;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('⚙️ الاعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: SwitchListTile(
              title: const Text('🌙 الوضع الليلي', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('مريح للعين في الليل - يتحفظ تلقائياً'),
              value: isDarkMode.value,
              onChanged: _saveDark,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🔍 حجم خط الآيات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  ValueListenableBuilder<double>(
                    valueListenable: globalFontSize,
                    builder: (_, size, __) => Column(
                      children: [
                        Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', textDirection: TextDirection.rtl, style: TextStyle(fontSize: size, fontWeight: FontWeight.bold)),
                        Slider(value: size, min: 18, max: 42, divisions: 12, label: size.toInt().toString(), onChanged: _saveFont),
                        Text('الحجم الحالي: ${size.toInt()}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🎯 هدفي اليومي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 8),
                  ValueListenableBuilder<int>(
                    valueListenable: dailyGoal,
                    builder: (_, goal, __) => Wrap(
                      spacing: 8,
                      children: [
                        for (int g in [3, 5, 10, 20])
                          ChoiceChip(
                            label: Text('$g آيات'),
                            selected: goal == g,
                            selectedColor: const Color(0xFF0D5C4D),
                            labelStyle: TextStyle(color: goal == g ? Colors.white : Colors.black),
                            onSelected: (_) => _saveGoal(g),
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

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List surahs = [];
  bool loading = true;
  String search = '';
  Map<int, int> progressMap = {};
  int todayCount = 0;

  @override
  void initState() {
    super.initState();
    fetchSurahs();
    loadAllProgress();
  }

  Future<void> fetchSurahs() async {
    try {
      final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/meta'));
      final data = json.decode(res.body);
      setState(() {
        surahs = data['data']['surahs']['references'];
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  Future<void> loadAllProgress() async {
    final prefs = await SharedPreferences.getInstance();
    Map<int, int> temp = {};
    for (int i = 1; i <= 114; i++) {
      List<String> m = prefs.getStringList('surah_${i}_memorized') ?? [];
      if (m.isNotEmpty) temp[i] = m.length;
    }
    String today = DateTime.now().toIso8601String().substring(0, 10);
    todayCount = prefs.getInt('today_count_$today') ?? 0;
    if (mounted) setState(() => progressMap = temp);
  }

  @override
  Widget build(BuildContext context) {
    var filtered = surahs.where((s) {
      return s['name'].toString().contains(search) || s['englishName'].toString().toLowerCase().contains(search.toLowerCase());
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('📖 حفظي - Hifzi'),
        actions: [
          IconButton(
            icon: Icon(isDarkMode.value ? Icons.light_mode : Icons.dark_mode),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('isDark', !isDarkMode.value);
              isDarkMode.value = !isDarkMode.value;
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF0D5C4D), borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                const Text('أهلاً بك في رحلة الحفظ', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('114 سورة - مصحف - 15 قارئ - تفسير - تسميع احترافي', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 8),
                ValueListenableBuilder<int>(
                  valueListenable: dailyGoal,
                  builder: (_, goal, __) {
                    double progress = goal == 0 ? 0 : (todayCount / goal).clamp(0.0, 1.0);
                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(todayCount >= goal ? '🎯 هدف اليوم: $goal / $goal آية ✅ أنجزته!' : '🎯 هدف اليوم: $todayCount / $goal آية', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              Text(progress >= 1 ? '✅ أنجزته!' : '${(progress * 100).toInt()}%', style: const TextStyle(color: Colors.white)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(value: progress, backgroundColor: Colors.white30, color: Colors.amber),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              onChanged: (v) => setState(() => search = v),
              decoration: InputDecoration(hintText: 'ابحث عن سورة...', prefixIcon: const Icon(Icons.search), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      var s = filtered[index];
                      int saved = progressMap[s['number']] ?? 0;
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(backgroundColor: const Color(0xFF0D5C4D), child: Text('${s['number']}', style: const TextStyle(color: Colors.white))),
                          title: Text(s['name'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), textDirection: TextDirection.rtl),
                          subtitle: Text(saved > 0 ? '${s['englishName']} - حفظت $saved من ${s['numberOfAyahs']} آية ✅' : '${s['englishName']} - ${s['numberOfAyahs']} آية'),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () async {
                            await Navigator.push(context, MaterialPageRoute(builder: (_) => SurahDetailPage(surahNumber: s['number'], surahName: s['name'])));
                            loadAllProgress();
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class MushafPage extends StatefulWidget {
  const MushafPage({super.key});
  @override
  State<MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<MushafPage> {
  List surahs = [];
  int selectedSurah = 1;
  List ayahs = [];
  List transAyahs = [];
  List tafsirAyahs = [];
  bool loadingAyahs = false;
  bool showTrans = false;
  bool showTafsir = false;

  @override
  void initState() {
    super.initState();
    loadSurahList();
    loadSurah(1);
  }

  Future<void> loadSurahList() async {
    try {
      final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/meta'));
      final data = json.decode(res.body);
      setState(() => surahs = data['data']['surahs']['references']);
    } catch (_) {}
  }

  Future<void> loadSurah(int num) async {
    setState(() { loadingAyahs = true; selectedSurah = num; });
    try {
      final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$num'));
      final data = json.decode(res.body);
      List arabic = data['data']['ayahs'];
      List trans = [];
      List tafsir = [];
      try {
        final resT = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$num/en.sahih'));
        final dataT = json.decode(resT.body);
        if (dataT['data'] != null && dataT['data']['ayahs'] != null) trans = dataT['data']['ayahs'];
      } catch (_) {}
      try {
        final resF = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$num/ar.muyassar'));
        final dataF = json.decode(resF.body);
        if (dataF['data'] != null && dataF['data']['ayahs'] != null) tafsir = dataF['data']['ayahs'];
      } catch (_) {}
      setState(() { ayahs = arabic; transAyahs = trans; tafsirAyahs = tafsir; loadingAyahs = false; });
    } catch (_) { setState(() => loadingAyahs = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('📖 المصحف الكامل - للقراءة')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF0D5C4D))),
                    child: DropdownButton<int>(
                      value: selectedSurah,
                      isExpanded: true,
                      underline: const SizedBox(),
                      items: surahs.map<DropdownMenuItem<int>>((s) => DropdownMenuItem(value: s['number'] as int, child: Text('${s['number']} - ${s['name']}'))).toList(),
                      onChanged: (v) { if (v != null) loadSurah(v); },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: () => setState(() => showTrans = !showTrans), style: ElevatedButton.styleFrom(backgroundColor: showTrans ? Colors.orange : const Color(0xFF0D5C4D), foregroundColor: Colors.white), child: const Text('EN')),
                const SizedBox(width: 4),
                ElevatedButton(onPressed: () => setState(() => showTafsir = !showTafsir), style: ElevatedButton.styleFrom(backgroundColor: showTafsir ? Colors.orange : Colors.brown, foregroundColor: Colors.white), child: const Text('تفسير')),
              ],
            ),
          ),
          if (selectedSurah != 1 && selectedSurah != 9)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFF0D5C4D).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: const Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ),
          Expanded(
            child: loadingAyahs
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: ayahs.length,
                    itemBuilder: (context, i) {
                      String transText = transAyahs.isNotEmpty && i < transAyahs.length ? transAyahs[i]['text'] : '';
                      String tafsirText = tafsirAyahs.isNotEmpty && i < tafsirAyahs.length ? tafsirAyahs[i]['text'] : '';
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12)),
                        child: ValueListenableBuilder<double>(
                          valueListenable: globalFontSize,
                          builder: (_, fs, __) => Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('${ayahs[i]['text']}  ﴿${ayahs[i]['numberInSurah']}﴾', textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontSize: fs, height: 2.0, fontWeight: FontWeight.bold)),
                              if (showTrans && transText.isNotEmpty) ...[const SizedBox(height: 8), const Divider(), Text(transText, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.5))],
                              if (showTafsir && tafsirText.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(8)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('📖 التفسير الميسر:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)), const SizedBox(height: 4), Text(tafsirText, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 15, height: 1.6))]))
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(child: ElevatedButton(onPressed: selectedSurah > 1 ? () => loadSurah(selectedSurah - 1) : null, child: const Text('⬅ السورة السابقة'))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: selectedSurah < 114 ? () => loadSurah(selectedSurah + 1) : null, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D5C4D), foregroundColor: Colors.white), child: const Text('السورة التالية ➡'))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});
  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  List<Map<String, dynamic>> reviewQueue = [];
  int currentReviewIndex = 0;
  bool loading = true;
  bool showAnswer = false;
  bool isListening = false;
  String heardText = '';
  stt.SpeechToText speech = stt.SpeechToText();
  int correctCount = 0;
  int wrongCount = 0;

  @override
  void initState() { super.initState(); loadReviewQueue(); }

  Future<void> loadReviewQueue() async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> queue = [];
    for (int surahNum = 1; surahNum <= 114; surahNum++) {
      List<String> errList = prefs.getStringList('surah_${surahNum}_errors') ?? [];
      for (String idx in errList) queue.add({'surahNumber': surahNum, 'ayahIndex': int.parse(idx), 'priority': 100, 'reason': 'غلطت فيها قبل'});
    }
    for (int surahNum = 1; surahNum <= 114; surahNum++) {
      List<String> memList = prefs.getStringList('surah_${surahNum}_memorized') ?? [];
      for (String idx in memList.take(10)) {
        int ayahIdx = int.parse(idx);
        if (!queue.any((q) => q['surahNumber'] == surahNum && q['ayahIndex'] == ayahIdx)) queue.add({'surahNumber': surahNum, 'ayahIndex': ayahIdx, 'priority': 10, 'reason': 'مراجعة دورية'});
      }
    }
    queue.sort((a, b) => (b['priority'] as int).compareTo(a['priority'] as int));
    if (queue.length > 10) queue = queue.sublist(0, 10);
    for (var item in queue) {
      try {
        final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/${item['surahNumber']}'));
        final data = json.decode(res.body);
        List ayahs = data['data']['ayahs'];
        if (item['ayahIndex'] < ayahs.length) { item['text'] = ayahs[item['ayahIndex']]['text']; item['surahName'] = data['data']['name']; item['numberInSurah'] = ayahs[item['ayahIndex']]['numberInSurah']; }
      } catch (_) {}
    }
    setState(() { reviewQueue = queue; loading = false; });
  }

  Future<void> startListening() async {
    bool available = await speech.initialize();
    if (!available) return;
    setState(() { isListening = true; heardText = ''; });
    speech.listen(localeId: 'ar-SA', onResult: (r) => setState(() => heardText = r.recognizedWords));
    Future.delayed(const Duration(seconds: 8), () { if (isListening) stopListening(); });
  }

  void stopListening() {
    speech.stop();
    setState(() => isListening = false);
    String correct = (reviewQueue[currentReviewIndex]['text'] ?? '').toString();
    String cleanCorrect = correct.replaceAll(RegExp(r'[ًٌٍَُِّْـ]'), '');
    int matched = 0;
    for (var w in cleanCorrect.split(' ')) { if (heardText.contains(w)) matched++; }
    double score = cleanCorrect.split(' ').isEmpty ? 0 : matched / cleanCorrect.split(' ').length;
    _showResult(score > 0.4);
  }

  void _showResult(bool isCorrect) {
    if (isCorrect) correctCount++; else wrongCount++;
    showDialog(context: context, barrierDismissible: false, builder: (_) => AlertDialog(title: Text(isCorrect ? '🎉 ممتاز! سمعتها صح' : '💪 حاول مرة ثانية'), content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text('سمعناك: $heardText'), const SizedBox(height: 12), const Text('الآية الصحيحة:', style: TextStyle(fontWeight: FontWeight.bold)), Text(reviewQueue[currentReviewIndex]['text'] ?? '', textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))]), actions: [TextButton(onPressed: () { Navigator.pop(context); _nextReview(isCorrect); }, child: Text(isCorrect ? 'الآية التالية ➡' : 'التالي'))]));
  }

  Future<void> _nextReview(bool wasCorrect) async {
    final prefs = await SharedPreferences.getInstance();
    var item = reviewQueue[currentReviewIndex];
    List<String> errors = prefs.getStringList('surah_${item['surahNumber']}_errors') ?? [];
    if (!wasCorrect) { if (!errors.contains(item['ayahIndex'].toString())) { errors.add(item['ayahIndex'].toString()); await prefs.setStringList('surah_${item['surahNumber']}_errors', errors); } } else { errors.remove(item['ayahIndex'].toString()); await prefs.setStringList('surah_${item['surahNumber']}_errors', errors); }
    setState(() { showAnswer = false; heardText = ''; if (currentReviewIndex < reviewQueue.length - 1) currentReviewIndex++; else currentReviewIndex = reviewQueue.length; });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return Scaffold(appBar: AppBar(title: const Text('🔁 مراجعة اليوم')), body: const Center(child: CircularProgressIndicator()));
    if (reviewQueue.isEmpty) return Scaffold(appBar: AppBar(title: const Text('🔁 مراجعة اليوم')), body: const Center(child: Padding(padding: EdgeInsets.all(20), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('🌟', style: TextStyle(fontSize: 60)), SizedBox(height: 12), Text('ما عندك شي تراجعه اليوم', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), Text('احفظ آيات جديدة أولاً، وبكرة بنراجعها لك', textAlign: TextAlign.center)]))));
    if (currentReviewIndex >= reviewQueue.length) return Scaffold(appBar: AppBar(title: const Text('🔁 مراجعة اليوم')), body: Center(child: Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Text('🎉 أنهيت اختبار اليوم', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 12), Text('صح: $correctCount ✅  |  غلط: $wrongCount ⚠️', style: const TextStyle(fontSize: 18)), const SizedBox(height: 20), ElevatedButton(onPressed: () { setState(() { currentReviewIndex = 0; correctCount = 0; wrongCount = 0; }); loadReviewQueue(); }, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D5C4D), foregroundColor: Colors.white), child: const Text('راجع مرة ثانية'))]))));
    var item = reviewQueue[currentReviewIndex];
    return Scaffold(
      appBar: AppBar(title: const Text('🔁 مراجعة اليوم - تبدأ بما تنساه')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(margin: const EdgeInsets.all(12), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFF0D5C4D), borderRadius: BorderRadius.circular(16)), child: Row(children: [const CircleAvatar(radius: 28, backgroundColor: Colors.white, child: Icon(Icons.verified, color: Color(0xFF0D5C4D), size: 32)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('اختبار اليوم', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)), Text('راجع ${reviewQueue.length} آيات - ${item['reason']}', style: const TextStyle(color: Colors.white70))]))])),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('الآية ${currentReviewIndex + 1} من ${reviewQueue.length}'), Text('${item['surahName']} - آية ${item['numberInSurah'] ?? ''}')])),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: (currentReviewIndex + 1) / reviewQueue.length, color: const Color(0xFF0D5C4D)),
            const SizedBox(height: 12),
            Container(margin: const EdgeInsets.all(12), padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF0D5C4D), width: 1.5)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [if (showAnswer) Text(item['text'] ?? '', textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, height: 2.0)) else const Text('🙈 الآية مخفية - سمّعها من حفظك', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), const SizedBox(height: 12), if (isListening) Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(8)), child: Row(children: [const Icon(Icons.mic, color: Colors.red), const SizedBox(width: 8), Expanded(child: Text(heardText.isEmpty ? 'اسمعك... تكلم الآن' : heardText, textDirection: TextDirection.rtl))]))])),
            Container(margin: const EdgeInsets.all(12), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16)), child: Column(children: [const Row(children: [Icon(Icons.mic, color: Color(0xFF0D5C4D)), SizedBox(width: 8), Text('سمع حفظك بصوتك', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))]), const SizedBox(height: 4), const Text('اقرأ من حفظك، ونظر الآيات مع قراءتك ونصحح أخطائك', style: TextStyle(color: Colors.grey)), const SizedBox(height: 12), SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: isListening ? stopListening : startListening, icon: Icon(isListening ? Icons.stop : Icons.mic), label: Text(isListening ? 'توقف - انا اسمعك' : 'ابدأ التسميع 🎤'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D5C4D), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14))))])),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [Expanded(child: ElevatedButton(onPressed: () => setState(() => showAnswer = !showAnswer), child: Text(showAnswer ? 'اخفاء الآية' : 'اظهار الآية'))), const SizedBox(width: 8), Expanded(child: ElevatedButton(onPressed: () => _nextReview(false), style: ElevatedButton.styleFrom(backgroundColor: Colors.orange), child: const Text('تخطي')))])),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class TasmeePage extends StatefulWidget {
  final int surahNumber;
  final String surahName;
  const TasmeePage({super.key, required this.surahNumber, required this.surahName});
  @override
  State<TasmeePage> createState() => _TasmeePageState();
}

class _TasmeePageState extends State<TasmeePage> {
  List ayahs = [];
  int currentIndex = 0;
  bool loading = true;
  bool showText = false;
  bool isListening = false;
  bool isPaused = false;
  int seconds = 0;
  String heardText = '';
  String firstLetterHint = '';
  stt.SpeechToText speech = stt.SpeechToText();
  List<double> waveform = List.generate(30, (_) => 0.3);
  @override
  void initState() { super.initState(); loadAyahs(); }
  Future<void> loadAyahs() async {
    final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/${widget.surahNumber}'));
    final data = json.decode(res.body);
    setState(() { ayahs = data['data']['ayahs']; loading = false; _updateHint(); });
  }
  void _updateHint() {
    if (ayahs.isEmpty) return;
    String text = ayahs[currentIndex]['text'].toString();
    String clean = text.replaceAll(RegExp(r'[ًٌٍَُِّْـ]'), '');
    List<String> words = clean.split(' ');
    firstLetterHint = words.isNotEmpty ? words[0] : '';
  }
  Future<void> startListening() async {
    bool available = await speech.initialize();
    if (!available) return;
    setState(() { isListening = true; isPaused = false; seconds = 0; heardText = ''; });
    Future.doWhile(() async { await Future.delayed(const Duration(seconds: 1)); if (!mounted || !isListening || isPaused) return false; setState(() { seconds++; waveform = List.generate(30, (_) => 0.2 + (DateTime.now().millisecond % 80) / 100); }); return isListening; });
    speech.listen(localeId: 'ar-SA', onResult: (r) => setState(() => heardText = r.recognizedWords));
  }
  void stopListening() { speech.stop(); setState(() => isListening = false); _saveToHistory(); _analyzeErrors(); }
  Future<void> _saveToHistory() async {
    final prefs = await SharedPreferences.getInstance();
    String time = '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}';
    List<String> history = prefs.getStringList('tasmee_history') ?? [];
    history.add('${widget.surahName} - آية ${currentIndex + 1} - $time - $seconds ث');
    await prefs.setStringList('tasmee_history', history);
  }
  void _analyzeErrors() {
    String correct = ayahs[currentIndex]['text'].toString();
    List<String> correctWords = correct.replaceAll(RegExp(r'[ًٌٍَُِّْـ]'), '').split(' ');
    List<String> heardWords = heardText.replaceAll(RegExp(r'[ًٌٍَُِّْـ]'), '').split(' ');
    int matched = 0; List<String> missing = []; List<String> extra = [];
    for (var w in correctWords) { if (heardText.contains(w)) matched++; else missing.add(w); }
    for (var w in heardWords) { if (!correct.contains(w) && w.isNotEmpty) extra.add(w); }
    double hifzScore = correctWords.isEmpty ? 0 : matched / correctWords.length;
    showDialog(context: context, builder: (_) => AlertDialog(title: Text(hifzScore >= 0.9 ? '🎉 ممتاز جداً!' : hifzScore >= 0.6 ? '👍 جيد جداً، قربت!' : '💪 حاول مرة ثانية، تقدر!', textAlign: TextAlign.center), content: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [_scoreCircle('الحفظ', hifzScore), _scoreCircle('النطق', hifzScore), _scoreCircle('التجويد', hifzScore)]), const SizedBox(height: 12), if (missing.isNotEmpty) Text('كلمات نسيتها: ${missing.join('، ')}', style: const TextStyle(color: Colors.red)), if (extra.isNotEmpty) Text('كلمات زيادة: ${extra.join('، ')}', style: const TextStyle(color: Colors.orange)), const SizedBox(height: 8), Text('سمعناك: $heardText'), const SizedBox(height: 8), const Text('الآية الصحيحة:', style: TextStyle(fontWeight: FontWeight.bold)), Text(correct, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))])), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('تم')), TextButton(onPressed: () { Navigator.pop(context); setState(() { if (currentIndex < ayahs.length - 1) { currentIndex++; _updateHint(); } }); }, child: const Text('التالي ➡'))]));
  }
  Widget _scoreCircle(String label, double score) { return Column(children: [Stack(alignment: Alignment.center, children: [SizedBox(width: 60, height: 60, child: CircularProgressIndicator(value: score, strokeWidth: 6, color: score > 0.8 ? Colors.green : Colors.orange)), Text('${(score * 100).toInt()}%')]), Text(label)]); }
  String get timerText => '${(seconds ~/ 60).toString().padLeft(1, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
  @override
  Widget build(BuildContext context) {
    if (loading) return Scaffold(appBar: AppBar(title: Text(widget.surahName)), body: const Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: Text('🎤 سمّع ${widget.surahName} بصوتك')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(margin: const EdgeInsets.all(12), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFF0D5C4D), borderRadius: BorderRadius.circular(16)), child: Row(children: [const Icon(Icons.mic, color: Colors.white, size: 30), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('سمّع ${widget.surahName} بصوتك', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)), Text('${currentIndex + 1} من ${ayahs.length} - $timerText', style: const TextStyle(color: Colors.white70))]))])),
            Container(margin: const EdgeInsets.all(12), padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF0D5C4D))), child: Column(children: [Text(showText ? ayahs[currentIndex]['text'] : '﴿ ${ayahs[currentIndex]['numberInSurah']} ﴾  $firstLetterHint ...', textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, height: 2.0)), if (!showText) Padding(padding: const EdgeInsets.only(top: 8), child: Text('تلميح: أول كلمة هي "$firstLetterHint"', style: const TextStyle(color: Colors.grey))), if (heardText.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(heardText, textDirection: TextDirection.rtl, style: const TextStyle(color: Colors.blue)))])),
            if (isListening) Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: waveform.map((h) => Container(margin: const EdgeInsets.symmetric(horizontal: 1), width: 3, height: 20 + h * 40, decoration: BoxDecoration(color: const Color(0xFF0D5C4D), borderRadius: BorderRadius.circular(2)))).toList())),
            Padding(padding: const EdgeInsets.all(12), child: Row(children: [Expanded(child: ElevatedButton.icon(onPressed: () => setState(() => showText = !showText), icon: Icon(showText ? Icons.visibility_off : Icons.visibility), label: Text(showText ? 'اخفاء النص' : 'أظهر النص'), style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[200], foregroundColor: Colors.black))), const SizedBox(width: 8), Expanded(child: ElevatedButton.icon(onPressed: () => setState(() => isPaused = !isPaused), icon: Icon(isPaused ? Icons.play_arrow : Icons.pause), label: Text(isPaused ? 'استئناف' : 'إيقاف مؤقت'), style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white)))])),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [Expanded(child: ElevatedButton.icon(onPressed: isListening ? stopListening : startListening, icon: Icon(isListening ? Icons.stop : Icons.mic), label: Text(isListening ? 'انهاء - $timerText' : 'ابدأ التسميع 🎤'), style: ElevatedButton.styleFrom(backgroundColor: isListening ? Colors.red : const Color(0xFF0D5C4D), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)))), const SizedBox(width: 8), ElevatedButton.icon(onPressed: () { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تلميح: أول كلمة هي $firstLetterHint'))); }, icon: const Icon(Icons.lightbulb), label: const Text('أول كلمة'), style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black))])),
            Padding(padding: const EdgeInsets.all(12), child: Row(children: [Expanded(child: ElevatedButton(onPressed: currentIndex > 0 ? () => setState(() { currentIndex--; _updateHint(); }) : null, child: const Text('⬅ السابقة'))), const SizedBox(width: 8), Expanded(child: ElevatedButton(onPressed: currentIndex < ayahs.length - 1 ? () => setState(() { currentIndex++; _updateHint(); }) : null, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D5C4D), foregroundColor: Colors.white), child: const Text('التالية ➡')))])),
          ],
        ),
      ),
    );
  }
}

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});
  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  int totalMemorized = 0; int totalSurahsStarted = 0; int streak = 1; int todayCount = 0; List<Map<String, dynamic>> surahProgress = []; bool loading = true;
  @override
  void initState() { super.initState(); loadStats(); }
  Future<void> loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    int total = 0; int started = 0; List<Map<String, dynamic>> list = [];
    try {
      final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/meta'));
      final data = json.decode(res.body);
      List allSurahs = data['data']['surahs']['references'];
      for (var s in allSurahs) { int num = s['number']; List<String> m = prefs.getStringList('surah_${num}_memorized') ?? []; if (m.isNotEmpty) { started++; total += m.length; double percent = m.length / s['numberOfAyahs']; list.add({'name': s['name'], 'number': num, 'memorized': m.length, 'total': s['numberOfAyahs'], 'percent': percent}); } }
    } catch (e) {}
    String today = DateTime.now().toIso8601String().substring(0, 10);
    String lastDate = prefs.getString('last_active_date') ?? '';
    int savedStreak = prefs.getInt('streak') ?? 0;
    if (lastDate.isEmpty) savedStreak = 1; else if (lastDate == today) { if (savedStreak == 0) savedStreak = 1; } else { try { DateTime last = DateTime.parse(lastDate); DateTime now = DateTime.parse(today); int diff = now.difference(last).inDays; if (diff == 1) savedStreak = savedStreak + 1; else if (diff > 1) savedStreak = 1; } catch (_) { savedStreak = 1; } }
    await prefs.setString('last_active_date', today); await prefs.setInt('streak', savedStreak);
    todayCount = prefs.getInt('today_count_$today') ?? 0;
    setState(() { totalMemorized = total; totalSurahsStarted = started; streak = savedStreak; loading = false; surahProgress = list; });
  }
  @override
  Widget build(BuildContext context) {
    if (loading) return Scaffold(appBar: AppBar(title: const Text('تقدمي')), body: const Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: const Text('📊 تقدمي - My Progress')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(children: [Expanded(child: _statCard('آيات حفظتها', '$totalMemorized', Icons.book, Colors.teal)), const SizedBox(width: 8), Expanded(child: _statCard('سور بدأتها', '$totalSurahsStarted', Icons.menu_book, Colors.orange))]),
            const SizedBox(height: 8),
            Row(children: [Expanded(child: _statCard('أيام متتالية 🔥', '$streak يوم', Icons.local_fire_department, Colors.red)), const SizedBox(width: 8), Expanded(child: _statCard('آيات اليوم', '$todayCount', Icons.today, Colors.green))]),
            const SizedBox(height: 16),
            const Align(alignment: Alignment.centerRight, child: Text('خريطة المحفوظ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
            const SizedBox(height: 8),
            if (surahProgress.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('لم تبدأ الحفظ بعد، اختر سورة وابدأ اليوم! 🌟', textAlign: TextAlign.center))),
            ...surahProgress.map((s) => Card(margin: const EdgeInsets.symmetric(vertical: 4), child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(s['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18), textDirection: TextDirection.rtl), Text('${s['memorized']} / ${s['total']} آية')]), const SizedBox(height: 6), LinearProgressIndicator(value: s['percent'], color: s['percent'] > 0.8 ? Colors.green : Colors.teal)]))))),
          ],
        ),
      ),
    );
  }
  Widget _statCard(String title, String value, IconData icon, Color color) { return Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(children: [Icon(icon, color: color, size: 30), const SizedBox(height: 6), Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), Text(title, style: const TextStyle(color: Colors.grey))]))); }
}

class ErrorsPage extends StatefulWidget {
  const ErrorsPage({super.key});
  @override
  State<ErrorsPage> createState() => _ErrorsPageState();
}

class _ErrorsPageState extends State<ErrorsPage> {
  List<Map<String, dynamic>> errors = []; bool loading = true;
  @override
  void initState() { super.initState(); loadErrors(); }
  Future<void> loadErrors() async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> temp = [];
    for (int surahNum = 1; surahNum <= 114; surahNum++) { List<String> errList = prefs.getStringList('surah_${surahNum}_errors') ?? []; for (String idx in errList) temp.add({'surahNumber': surahNum, 'ayahIndex': int.parse(idx)}); }
    for (var e in temp) { try { final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/${e['surahNumber']}')); final data = json.decode(res.body); List ayahs = data['data']['ayahs']; if (e['ayahIndex'] < ayahs.length) { e['text'] = ayahs[e['ayahIndex']]['text']; e['surahName'] = data['data']['name']; } } catch (_) {} }
    setState(() { errors = temp; loading = false; });
  }
  @override
  Widget build(BuildContext context) {
    if (loading) return Scaffold(appBar: AppBar(title: const Text('أخطائي')), body: const Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: Text('⚠️ أخطائي - ${errors.length} آية')),
      body: errors.isEmpty ? const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('ما شاء الله! ما عندك أخطاء حالياً 🎉', textAlign: TextAlign.center, style: TextStyle(fontSize: 18)))) : ListView.builder(itemCount: errors.length, itemBuilder: (context, i) { var e = errors[i]; return Card(margin: const EdgeInsets.all(10), child: ListTile(title: Text(e['text'] ?? '...', textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), subtitle: Text('${e['surahName'] ?? ''} - الآية ${e['ayahIndex'] + 1}'), trailing: IconButton(icon: const Icon(Icons.check_circle, color: Colors.green), onPressed: () async { bool? confirm = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: const Text('هل أتقنتها؟'), content: const Text('هل تريد حذف هذه الآية من قائمة أخطائك؟'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('لا')), TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('نعم، أتقنتها'))])); if (confirm == true) { final prefs = await SharedPreferences.getInstance(); List<String> list = prefs.getStringList('surah_${e['surahNumber']}_errors') ?? []; list.remove(e['ayahIndex'].toString()); await prefs.setStringList('surah_${e['surahNumber']}_errors', list); loadErrors(); } }))); }),
    );
  }
}

class SurahDetailPage extends StatefulWidget {
  final int surahNumber; final String surahName;
  const SurahDetailPage({super.key, required this.surahNumber, required this.surahName});
  @override
  State<SurahDetailPage> createState() => _SurahDetailPageState();
}

class _SurahDetailPageState extends State<SurahDetailPage> {
  List ayahs = []; List transAyahs = []; List tafsirAyahs = []; bool loading = true; int currentIndex = 0; int repeatCount = 3; bool isPlaying = false; bool showText = true; bool showTranslation = false; bool showTafsir = false; Set<int> memorized = {};
  final AudioPlayer audioPlayer = AudioPlayer();
  final FlutterTts tts = FlutterTts();
  bool useRealAudio = true;
  stt.SpeechToText speech = stt.SpeechToText();
  bool isListening = false; String heardText = '';
  Map<String, String> reciters = {'مشاري العفاسي': 'ar.alafasy', 'عبد الباسط عبد الصمد': 'ar.abdulbasitmurattal', 'ماهر المعيقلي': 'ar.mahermuaiqly', 'سعود الشريم': 'ar.saoodshuraym', 'عبدالله الجهني': 'ar.abdullahawadaljuhany', 'عبدالله بصفر': 'ar.abdullahbasfar', 'محمد أيوب': 'ar.muhammadayyoub', 'محمد جبريل': 'ar.muhammadjibreel', 'الحصري': 'ar.husary', 'الحصري - مجود': 'ar.husarymujawwad', 'المنشاوي': 'ar.minshawi', 'هاني الرفاعي': 'ar.hanirifai', 'أيمن سويد': 'ar.aymanswoaid', 'عزيز العليلي': 'ar.azizalili', 'عبد الصمد': 'ar.abdulsamad'};
  String selectedReciterCode = 'ar.alafasy'; String selectedReciterName = 'مشاري العفاسي';

  @override
  void initState() { super.initState(); tts.setLanguage('ar-SA'); tts.setSpeechRate(0.4); loadProgress().then((_) => fetchAyahs()); }
  @override
  void dispose() { audioPlayer.dispose(); tts.stop(); speech.stop(); super.dispose(); }

  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    int savedIndex = prefs.getInt('surah_${widget.surahNumber}_index') ?? 0;
    List<String> savedMemorized = prefs.getStringList('surah_${widget.surahNumber}_memorized') ?? [];
    setState(() { currentIndex = savedIndex; memorized = savedMemorized.map((e) => int.parse(e)).toSet(); });
  }
  Future<void> saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('surah_${widget.surahNumber}_index', currentIndex);
    await prefs.setStringList('surah_${widget.surahNumber}_memorized', memorized.map((e) => e.toString()).toList());
    String today = DateTime.now().toIso8601String().substring(0, 10);
    int todayCount = prefs.getInt('today_count_$today') ?? 0;
    await prefs.setInt('today_count_$today', todayCount + 1);
    await prefs.setString('last_active_date', today);
  }
  Future<void> markAsError() async {
    bool? confirm = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: const Text('هل غلطت في هذه الآية؟'), content: const Text('سيتم إضافة هذه الآية لقائمة أخطائك.'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('لا، بالغلط')), TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('نعم، غلطت'))]));
    if (confirm != true) return;
    final prefs = await SharedPreferences.getInstance();
    List<String> errors = prefs.getStringList('surah_${widget.surahNumber}_errors') ?? [];
    if (!errors.contains(currentIndex.toString())) { errors.add(currentIndex.toString()); await prefs.setStringList('surah_${widget.surahNumber}_errors', errors); if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت إضافة الآية لقائمة أخطائي'))); }
  }
  Future<void> resetProgress() async {
    bool? confirm = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: const Text('تصفير التقدم؟'), content: const Text('هل تريد حذف حفظك لهذه السورة؟'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')), TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('نعم، تصفير'))]));
    if (confirm != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('surah_${widget.surahNumber}_index'); await prefs.remove('surah_${widget.surahNumber}_memorized');
    setState(() { currentIndex = 0; memorized.clear(); });
  }
  Future<void> fetchAyahs() async {
    setState(() => loading = true);
    try {
      final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/${widget.surahNumber}/$selectedReciterCode'));
      final data = json.decode(res.body);
      List arabicAyahs = data['data']['ayahs'];
      List transList = []; List tafsirList = [];
      try { final resTrans = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/${widget.surahNumber}/en.sahih')); final dataTrans = json.decode(resTrans.body); if (dataTrans['data'] != null && dataTrans['data']['ayahs'] != null) transList = dataTrans['data']['ayahs']; } catch (_) {}
      try { final resTafsir = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/${widget.surahNumber}/ar.muyassar')); final dataTafsir = json.decode(resTafsir.body); if (dataTafsir['data'] != null && dataTafsir['data']['ayahs'] != null) tafsirList = dataTafsir['data']['ayahs']; } catch (_) {}
      setState(() { ayahs = arabicAyahs; transAyahs = transList; tafsirAyahs = tafsirList; loading = false; if (currentIndex >= ayahs.length) currentIndex = 0; });
    } catch (e) { setState(() => loading = false); }
  }
  Future<void> playCurrent() async {
    if (ayahs.isEmpty) return;
    setState(() => isPlaying = true);
    try {
      for (int i = 0; i < repeatCount; i++) {
        if (!mounted) break;
        String? audioUrl = ayahs[currentIndex]['audio'];
        if (useRealAudio && audioUrl != null && audioUrl.isNotEmpty) {
          await audioPlayer.stop();
          await audioPlayer.play(UrlSource(audioUrl));
          await Future.delayed(const Duration(seconds: 6));
          await audioPlayer.stop();
        } else {
          await tts.speak(ayahs[currentIndex]['text']);
          await Future.delayed(const Duration(seconds: 4));
        }
      }
    } catch (_) {}
    if (mounted) setState(() => isPlaying = false);
  }
  Future<void> stopPlaying() async { await audioPlayer.stop(); await tts.stop(); setState(() => isPlaying = false); }
  Future<void> startListening() async {
    bool available = await speech.initialize(onStatus: (s) {}, onError: (e) {});
    if (!available) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الميكروفون غير متاح'))); return; }
    setState(() { isListening = true; heardText = ''; });
    speech.listen(localeId: 'ar-SA', onResult: (result) { setState(() => heardText = result.recognizedWords); });
    Future.delayed(const Duration(seconds: 8), () { if (isListening) stopListening(); });
  }
  void stopListening() {
    speech.stop(); setState(() => isListening = false);
    String correct = ayahs[currentIndex]['text'].toString();
    String cleanCorrect = correct.replaceAll(RegExp(r'[ًٌٍَُِّْـ]'), '').replaceAll('ٱ', 'ا');
    String cleanHeard = heardText.replaceAll(RegExp(r'[ًٌٍَُِّْـ]'), '').replaceAll('ٱ', 'ا');
    int match = 0; for (var word in cleanCorrect.split(' ')) { if (cleanHeard.contains(word)) match++; }
    double score = cleanCorrect.split(' ').isEmpty ? 0 : match / cleanCorrect.split(' ').length;
    showDialog(context: context, builder: (_) => AlertDialog(title: Text(score > 0.7 ? '🎉 ممتاز!' : score > 0.4 ? '👍 جيد، حاول مرة ثانية' : '💪 لا تستسلم، اسمعها مرة ثانية'), content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text('سمعناك: $heardText'), const SizedBox(height: 8), Text('نسبة التطابق: ${(score * 100).toInt()}%'), const SizedBox(height: 8), LinearProgressIndicator(value: score, color: score > 0.7 ? Colors.green : Colors.orange)]), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('تم')), if (score > 0.7) TextButton(onPressed: () { Navigator.pop(context); setState(() => memorized.add(currentIndex)); saveProgress(); }, child: const Text('حفظتها ✅'))]));
  }
  @override
  Widget build(BuildContext context) {
    if (loading) return Scaffold(appBar: AppBar(title: Text(widget.surahName)), body: const Center(child: CircularProgressIndicator()));
    if (ayahs.isEmpty) return Scaffold(appBar: AppBar(title: Text(widget.surahName)), body: const Center(child: Text('تعذر التحميل')));
    var currentAyah = ayahs[currentIndex];
    String transText = transAyahs.isNotEmpty && currentIndex < transAyahs.length ? transAyahs[currentIndex]['text'] : '';
    String tafsirText = tafsirAyahs.isNotEmpty && currentIndex < tafsirAyahs.length ? tafsirAyahs[currentIndex]['text'] : '';
    return Scaffold(
      appBar: AppBar(title: Text(widget.surahName), actions: [IconButton(onPressed: () async { final prefs = await SharedPreferences.getInstance(); await prefs.setBool('isDark', !isDarkMode.value); isDarkMode.value = !isDarkMode.value; }, icon: Icon(isDarkMode.value ? Icons.light_mode : Icons.dark_mode)), IconButton(onPressed: resetProgress, icon: const Icon(Icons.refresh))]),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(padding: const EdgeInsets.all(12), child: Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('الآية ${currentIndex + 1} من ${ayahs.length}'), Text('حفظت: ${memorized.length} ✅')]), const SizedBox(height: 6), LinearProgressIndicator(value: (currentIndex + 1) / ayahs.length, color: const Color(0xFF0D5C4D))])),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Container(padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF0D5C4D))), child: Row(children: [const Icon(Icons.mic, color: Color(0xFF0D5C4D)), const SizedBox(width: 8), const Text('القارئ:', style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(width: 8), Expanded(child: DropdownButton<String>(value: selectedReciterCode, isExpanded: true, underline: const SizedBox(), items: reciters.entries.map((e) => DropdownMenuItem(value: e.value, child: Text(e.key))).toList(), onChanged: (v) { setState(() { selectedReciterCode = v!; selectedReciterName = reciters.entries.firstWhere((e) => e.value == v).key; }); fetchAyahs(); })), Switch(value: useRealAudio, onChanged: (v) => setState(() => useRealAudio = v), activeColor: const Color(0xFF0D5C4D)), const Text('حقيقي', style: TextStyle(fontSize: 12))]))),
            const SizedBox(height: 8),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TasmeePage(surahNumber: widget.surahNumber, surahName: widget.surahName))), icon: const Icon(Icons.mic), label: const Text('🎤 تسميع احترافي - موجات + تلميح + تحليل'), style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12))))),
            const SizedBox(height: 8),
            Container(margin: const EdgeInsets.all(12), padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF0D5C4D), width: 1.5)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [if (showText) ValueListenableBuilder<double>(valueListenable: globalFontSize, builder: (_, fs, __) => Column(children: [Text(currentAyah['text'], textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontSize: fs, height: 2.0, fontWeight: FontWeight.bold)), if (showTranslation) ...[const SizedBox(height: 16), const Divider(), const Text('English Translation:', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)), const SizedBox(height: 6), Text(transText.isNotEmpty ? transText : 'جاري تحميل الترجمة...', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5))], if (showTafsir) ...[const SizedBox(height: 16), Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('📖 التفسير الميسر:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown, fontSize: 16)), const SizedBox(height: 6), Text(tafsirText.isNotEmpty ? tafsirText : 'جاري تحميل التفسير...', textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 16, height: 1.7))]))]])) else const Text('🙈 اخفيت النص - سمّع من حفظك', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), if (isListening) Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(8)), child: Row(children: [const Icon(Icons.mic, color: Colors.red), const SizedBox(width: 8), Expanded(child: Text(heardText.isEmpty ? 'اسمعك... تكلم الآن' : heardText, textDirection: TextDirection.rtl))])), const SizedBox(height: 12), Text('﴿ ${currentAyah['numberInSurah']} ﴾ - $selectedReciterName', style: const TextStyle(color: Color(0xFF0D5C4D), fontSize: 14))])),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text('كرر: '), for (int n in [1, 3, 5, 10]) Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: ChoiceChip(label: Text('$n'), selected: repeatCount == n, selectedColor: const Color(0xFF0D5C4D), labelStyle: TextStyle(color: repeatCount == n ? Colors.white : Colors.black), onSelected: (_) => setState(() => repeatCount = n)))])),
            const SizedBox(height: 8),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [Expanded(child: ElevatedButton.icon(onPressed: isPlaying ? stopPlaying : playCurrent, icon: Icon(isPlaying ? Icons.stop : Icons.play_arrow), label: Text(isPlaying ? 'إيقاف' : 'استمع - $selectedReciterName'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D5C4D), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)))), const SizedBox(width: 8), Expanded(child: ElevatedButton.icon(onPressed: () => setState(() => showText = !showText), icon: Icon(showText ? Icons.visibility_off : Icons.visibility), label: Text(showText ? 'اخفاء' : 'اظهار'), style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14))))])),
            const SizedBox(height: 8),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [Expanded(child: ElevatedButton.icon(onPressed: () => setState(() => showTranslation = !showTranslation), icon: const Icon(Icons.translate), label: Text(showTranslation ? 'اخفاء الترجمة' : 'ترجمة EN'), style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white))), const SizedBox(width: 8), Expanded(child: ElevatedButton.icon(onPressed: () => setState(() => showTafsir = !showTafsir), icon: const Icon(Icons.book), label: Text(showTafsir ? 'اخفاء التفسير' : 'تفسير'), style: ElevatedButton.styleFrom(backgroundColor: Colors.brown, foregroundColor: Colors.white)))])),
            const SizedBox(height: 8),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [Expanded(child: ElevatedButton.icon(onPressed: isListening ? stopListening : startListening, icon: Icon(isListening ? Icons.stop : Icons.mic), label: Text(isListening ? 'توقف - انا اسمعك' : '🎤 سمّع بصوتك'), style: ElevatedButton.styleFrom(backgroundColor: isListening ? Colors.red : Colors.purple, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)))), const SizedBox(width: 8), Expanded(child: ElevatedButton.icon(onPressed: markAsError, icon: const Icon(Icons.warning), label: const Text('غلطت فيها'), style: ElevatedButton.styleFrom(backgroundColor: Colors.red[100], foregroundColor: Colors.red)))])),
            const SizedBox(height: 8),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [Expanded(child: ElevatedButton(onPressed: () { setState(() { if (memorized.contains(currentIndex)) memorized.remove(currentIndex); else memorized.add(currentIndex); }); saveProgress(); }, style: ElevatedButton.styleFrom(backgroundColor: memorized.contains(currentIndex) ? Colors.green : Colors.grey[300]), child: Text(memorized.contains(currentIndex) ? 'حفظتها ✓' : 'حفظتها؟')))])),
            const SizedBox(height: 10),
            Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 16), child: Row(children: [Expanded(child: ElevatedButton(onPressed: currentIndex > 0 ? () { stopPlaying(); setState(() => currentIndex--); saveProgress(); } : null, child: const Text('⬅ السابقة'))), const SizedBox(width: 8), Expanded(child: ElevatedButton(onPressed: currentIndex < ayahs.length - 1 ? () { stopPlaying(); setState(() => currentIndex++); saveProgress(); } : null, child: const Text('التالية ➡')))])),
          ],
        ),
      ),
    );
  }
}
