import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Suppresses the warning about discarded lifecycle messages
  channelBuffers.allowOverflow('flutter/lifecycle', true);
  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '70JT Final Mastery',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        primaryColor: const Color(0xFFFFD700),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFFD700),
          secondary: Color(0xFF25D366),
        ),
        fontFamily: 'Segoe UI',
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _tabs = [const BisnisTab(), const IbadahTab()];

  @override
  Widget build(BuildContext context) {
    String curDate = DateFormat('EEEE, d MMMM', 'id_ID').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0A),
        elevation: 0,
        centerTitle: true,
        title: Column(
          children: [
            const Text(
              '70JT STRATEGY & SPIRITUAL',
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            Text(
              curDate,
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: Container(color: const Color(0xFFFFD700), height: 2.0),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Color(0xFFFFD700)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF161616),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFF333333)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _currentIndex = 0),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _currentIndex == 0 ? const Color(0xFFFFD700) : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '🚀 BISNIS & AFIRMASI',
                          style: TextStyle(
                            color: _currentIndex == 0 ? Colors.black : Colors.white70,
                            fontWeight: _currentIndex == 0 ? FontWeight.bold : FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _currentIndex = 1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _currentIndex == 1 ? const Color(0xFFFFD700) : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '✨ AMALAN LANGIT',
                          style: TextStyle(
                            color: _currentIndex == 1 ? Colors.black : Colors.white70,
                            fontWeight: _currentIndex == 1 ? FontWeight.bold : FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(index: _currentIndex, children: _tabs),
          ),
        ],
      ),
    );
  }
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  Map<String, List<Map<String, dynamic>>> _groupedBizLogs = {};
  Map<String, List<String>> _groupedIbaLogs = {};
  List<String> _sortedDates = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();

    // Load Business Logs
    final String? bizLogsString = prefs.getString('biz_logs_v10');
    final List<Map<String, dynamic>> allBizLogs = bizLogsString != null
        ? List<Map<String, dynamic>>.from(jsonDecode(bizLogsString))
        : [];

    // Load Ibadah Logs
    final String? ibaString = prefs.getString('iba_v10');
    final Map<String, dynamic> allIbaLogsRaw = ibaString != null
        ? Map<String, dynamic>.from(jsonDecode(ibaString))
        : {};

    // Group logs by date
    final Map<String, List<Map<String, dynamic>>> bizTemp = {};
    for (var log in allBizLogs) {
      final date = log['d'];
      if (bizTemp[date] == null) {
        bizTemp[date] = [];
      }
      bizTemp[date]!.add(log);
    }

    final Map<String, List<String>> ibaTemp = {};
    allIbaLogsRaw.forEach((date, logs) {
      ibaTemp[date] = List<String>.from(logs);
    });

    // Get all unique dates and sort them from newest to oldest
    final allDates = {...bizTemp.keys, ...ibaTemp.keys}.toList();
    allDates.sort((a, b) {
      try {
        DateFormat format = DateFormat('dd/MM/yyyy');
        DateTime dateA = format.parse(a);
        DateTime dateB = format.parse(b);
        return dateB.compareTo(dateA);
      } catch (e) {
        return 0; // Keep original order if parsing fails
      }
    });

    setState(() {
      _groupedBizLogs = bizTemp;
      _groupedIbaLogs = ibaTemp;
      _sortedDates = allDates;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Aktivitas'),
        backgroundColor: const Color(0xFF0A0A0A),
        foregroundColor: const Color(0xFFFFD700),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: Container(color: const Color(0xFFFFD700), height: 2.0),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _sortedDates.isEmpty
          ? const Center(
              child: Text(
                'Belum ada riwayat tercatat.',
                style: TextStyle(color: Colors.white60),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: _sortedDates.length,
              itemBuilder: (context, index) {
                final date = _sortedDates[index];
                final bizLogsForDate = _groupedBizLogs[date] ?? [];
                final ibaLogsForDate = _groupedIbaLogs[date] ?? [];

                // Sort business logs by hour
                bizLogsForDate.sort((a, b) => a['h'].compareTo(b['h']));

                return Card(
                  color: const Color(0xFF161616),
                  margin: const EdgeInsets.only(bottom: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Color(0xFF333333)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, color: Color(0xFFFFD700), size: 16),
                            const SizedBox(width: 8),
                            Text(
                              date,
                              style: const TextStyle(
                                color: Color(0xFFFFD700),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const Divider(color: Color(0xFF333333), height: 20),
                        if (bizLogsForDate.isNotEmpty) ...[
                          const Text(
                            '🚀 BISNIS & AFIRMASI:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...bizLogsForDate.map(
                            (log) => Padding(
                              padding: const EdgeInsets.only(bottom: 4.0),
                              child: Text('- ${log['h']}: ${log['a']}'),
                            ),
                          ),
                          const SizedBox(height: 15),
                        ],
                        if (ibaLogsForDate.isNotEmpty) ...[
                          const Text(
                            '✨ AMALAN LANGIT:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...ibaLogsForDate.map(
                            (ibadah) => Padding(
                              padding: const EdgeInsets.only(bottom: 4.0),
                              child: Text('✅ $ibadah'),
                            ),
                          ),
                        ],
                        if (bizLogsForDate.isEmpty && ibaLogsForDate.isEmpty)
                          const Text('Tidak ada data untuk tanggal ini.'),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class BisnisTab extends StatefulWidget {
  const BisnisTab({super.key});

  @override
  State<BisnisTab> createState() => _BisnisTabState();
}

class _BisnisTabState extends State<BisnisTab> {
  List<String> _affirmations = [
    "1. Untung 70jt/bln adalah standar baruku.",
    "2. Uang datang mudah & mengalir terus.",
    "3. Ide bisnisku jadi profit melimpah.",
    "4. Aku cerdas mengelola rezeki.",
    "5. Nilaiku besar, pelanggan sangat puas.",
    "6. Semesta mendukung pertumbuhanku.",
    "7. Angka 70jt adalah hal wajar & pasti.",
    "8. Tim & sistemku sangat produktif.",
    "9. Untung tumbuh meski aku istirahat.",
    "10. Fokus pada solusi & profit besar.",
  ];
  final List<String> hArr = [
    "05:00",
    "06:00",
    "07:00",
    "08:00",
    "09:00",
    "10:00",
    "11:00",
    "12:00",
    "13:00",
    "14:00",
    "15:00",
    "16:00",
    "17:00",
    "18:00",
    "19:00",
    "20:00",
    "21:00",
    "22:00",
  ];
  String selectedH = "";
  final TextEditingController _actController = TextEditingController();
  List<Map<String, dynamic>> _logs = [];

  @override
  void initState() {
    super.initState();
    _loadLogs();
    _loadAffirmations();
  }

  @override
  void dispose() {
    _actController.dispose();
    super.dispose();
  }

  Future<void> _loadAffirmations() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('affirmations_v1');
    if (saved != null && saved.isNotEmpty) {
      setState(() {
        _affirmations = saved;
      });
    }
  }

  void _showEditAffirmasi() {
    TextEditingController ctrl = TextEditingController(text: _affirmations.join('\n'));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF161616),
        title: const Text('Edit Afirmasi', style: TextStyle(color: Color(0xFFFFD700))),
        content: SingleChildScrollView(
          child: TextField(
            controller: ctrl,
            maxLines: null,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Satu baris untuk satu afirmasi',
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF444444))),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFFFD700))),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              List<String> newAffirmations = ctrl.text.split('\n').where((s) => s.trim().isNotEmpty).toList();
              final prefs = await SharedPreferences.getInstance();
              await prefs.setStringList('affirmations_v1', newAffirmations);
              setState(() {
                _affirmations = newAffirmations;
              });
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Simpan', style: TextStyle(color: Color(0xFFFFD700))),
          ),
        ],
      ),
    );
  }

  Future<void> _loadLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? logsString = prefs.getString('biz_logs_v10');
    if (logsString != null) {
      final List<dynamic> decoded = jsonDecode(logsString);
      setState(() {
        _logs = List<Map<String, dynamic>>.from(decoded);
      });
    }
  }

  Future<void> _saveBiz() async {
    if (selectedH.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Pilih jam dulu!")));
      return;
    }
    final String today = DateFormat('dd/MM/yyyy').format(DateTime.now());
    final data = {
      'd': today,
      'h': selectedH,
      'a': _actController.text.isNotEmpty
          ? _actController.text
          : "Meresapi Afirmasi",
    };

    setState(() {
      _logs.insert(0, data);
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('biz_logs_v10', jsonEncode(_logs));

    _actController.clear();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vibrasi & Progres Terkunci!")),
      );
    }
  }

  Future<void> _deleteBiz(Map<String, dynamic> logToRemove) async {
    setState(() {
      _logs.remove(logToRemove);
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('biz_logs_v10', jsonEncode(_logs));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Catatan berhasil dihapus!")),
      );
    }
  }

  Future<void> _shareWA() async {
    final String today = DateFormat('dd/MM/yyyy').format(DateTime.now());
    final dailyBiz = _logs.where((l) => l['d'] == today).toList();

    final prefs = await SharedPreferences.getInstance();
    final String? ibaString = prefs.getString('iba_v10');
    List<String> todayIba = [];
    if (ibaString != null) {
      final Map<String, dynamic> decoded = Map<String, dynamic>.from(
        jsonDecode(ibaString),
      );
      if (decoded.containsKey(today)) {
        todayIba = List<String>.from(decoded[today]);
      }
    }

    String msg = '*LAPORAN 70JT*\n_${today}_\n\n*🚀 BISNIS:*\n';
    if (dailyBiz.isEmpty) {
      msg += 'Belum ada\n';
    } else {
      msg += dailyBiz.map((l) => '- ${l['h']}: ${l['a']}').join('\n') + '\n';
    }

    msg += '\n*✨ IBADAH:*\n';
    if (todayIba.isEmpty) {
      msg += 'Belum ada';
    } else {
      msg += todayIba.map((i) => '✅ $i').join('\n');
    }

    final Uri appUrl = Uri.parse(
      'whatsapp://send?text=${Uri.encodeComponent(msg)}',
    );
    final Uri webUrl = Uri.parse(
      'https://wa.me/?text=${Uri.encodeComponent(msg)}',
    );

    try {
      // Coba buka aplikasi WhatsApp secara langsung
      bool launched = await launchUrl(
        appUrl,
        mode: LaunchMode.externalApplication,
      );

      // Jika gagal, coba gunakan browser web sebagai alternatif
      if (!launched) {
        launched = await launchUrl(
          webUrl,
          mode: LaunchMode.externalApplication,
        );
      }

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Tidak dapat membuka WhatsApp")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Tidak dapat membuka WhatsApp")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String today = DateFormat('dd/MM/yyyy').format(DateTime.now());
    final dailyLogs = _logs.where((l) => l['d'] == today).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 2.5,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemCount: hArr.length,
            itemBuilder: (context, index) {
              final h = hArr[index];
              final bool isDone = _logs.any(
                (l) => l['h'] == h && l['d'] == today,
              );
              final bool isActive = selectedH == h;

              Color bgColor = const Color(0xFF161616);
              Color borderColor = const Color(0xFF333333);
              Color textColor = Colors.white;

              if (isDone) {
                bgColor = const Color(0xFF001A05);
                borderColor = const Color(0xFF25D366);
                textColor = const Color(0xFF25D366);
              }
              if (isActive) {
                bgColor = const Color(0xFF2A2500);
                borderColor = const Color(0xFFFFD700);
              }

              return GestureDetector(
                onTap: () => setState(() => selectedH = h),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: bgColor,
                    border: Border.all(color: borderColor, width: isActive ? 2 : 1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    h,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: isActive || isDone ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFF161616),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFF333333)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  selectedH.isEmpty
                      ? "Pilih Jam Kerja"
                      : "Catat Jam $selectedH",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1500),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF4D3D00)),
                  ),
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      childrenPadding: const EdgeInsets.only(bottom: 10),
                      iconColor: const Color(0xFFFFD700),
                      collapsedIconColor: const Color(0xFFFFD700),
                      title: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "RESAPI AFIRMASI",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFFFD700),
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  "Buka untuk membaca",
                                  style: TextStyle(fontSize: 10, color: Colors.white54),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Color(0xFFFFD700), size: 18),
                            onPressed: _showEditAffirmasi,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      children: _affirmations.asMap().entries.map(
                        (e) => _buildManifesto(
                          e.value,
                          isLast: e.key == _affirmations.length - 1,
                        ),
                      ).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  "Kegiatan jam ini:",
                  style: TextStyle(fontSize: 12, color: Color(0xFFFFD700)),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _actController,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: "Apa tindakan nyata menuju 70jt?",
                    hintStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFF222222),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFF444444)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFFFD700)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _saveBiz,
                  icon: const Icon(Icons.lock, size: 18),
                  label: const Text(
                    "KUNCI VIBRASI & PROGRES",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFD700),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _shareWA,
                  icon: const Icon(Icons.share, size: 18),
                  label: const Text(
                    "LAPORAN WHATSAPP",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF25D366),
                    side: const BorderSide(color: Color(0xFF25D366)),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (dailyLogs.isNotEmpty) ...[
            const Text(
              "Catatan Hari Ini:",
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            ...dailyLogs.map(
              (l) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  borderRadius: BorderRadius.circular(10),
                  border: const Border(
                    left: BorderSide(color: Color(0xFFFFD700), width: 3),
                  ),
                ),
              child: Row(
                children: [
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontFamily: 'Segoe UI',
                        ),
                        children: [
                          TextSpan(
                            text: '${l['h']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(text: ': ${l['a']}'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _deleteBiz(l),
                    child: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                  ),
                ],
              ),
              ),
            ),
          ],
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildManifesto(String text, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Color(0xFF333333))),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: Colors.white),
      ),
    );
  }
}

class IbadahTab extends StatefulWidget {
  const IbadahTab({super.key});

  @override
  State<IbadahTab> createState() => _IbadahTabState();
}

class _IbadahTabState extends State<IbadahTab> {
  List<String> _amalan = [
    "Zikir Pagi Petang",
    "Yasin",
    "Al-Waqiah",
    "As-Sajdah",
    "Al-Mulk",
    "Ayat Kursi",
    "Al-Fatihah",
    "Bismillah 786x",
    "Sholawat Adrikni",
    "Duha",
    "Tahajud",
    "Zikir Nabi Yunus",
  ];
  List<String> _todayIbadah = [];

  @override
  void initState() {
    super.initState();
    _loadIbadah();
    _loadAmalan();
  }

  Future<void> _loadAmalan() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('amalan_v1');
    if (saved != null && saved.isNotEmpty) {
      setState(() {
        _amalan = saved;
      });
    }
  }

  void _showEditAmalan() {
    List<String> tempAmalan = List.from(_amalan);
    TextEditingController ctrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: const Color(0xFF161616),
              title: const Text('Edit Amalan Langit', style: TextStyle(color: Color(0xFFFFD700), fontSize: 16)),
              contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 10),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (tempAmalan.isNotEmpty)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.4,
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: tempAmalan.length,
                          itemBuilder: (context, index) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF222222),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFF333333)),
                              ),
                              child: ListTile(
                                dense: true,
                                visualDensity: VisualDensity.compact,
                                title: Text(tempAmalan[index], style: const TextStyle(color: Colors.white, fontSize: 13)),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                  onPressed: () {
                                    setStateDialog(() {
                                      tempAmalan.removeAt(index);
                                    });
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    if (tempAmalan.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 15.0),
                        child: Text("Belum ada amalan. Tambahkan di bawah.", style: TextStyle(color: Colors.white54, fontSize: 12)),
                      ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: ctrl,
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                            decoration: InputDecoration(
                              hintText: 'Tambah amalan baru...',
                              hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
                              filled: true,
                              fillColor: const Color(0xFF222222),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () {
                            if (ctrl.text.trim().isNotEmpty) {
                              setStateDialog(() {
                                tempAmalan.add(ctrl.text.trim());
                                ctrl.clear();
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD700),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.add, color: Colors.black, size: 20),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFD700),
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setStringList('amalan_v1', tempAmalan);
                    setState(() {
                      _amalan = tempAmalan;
                    });
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          }
        );
      },
    );
  }

  Future<void> _loadIbadah() async {
    final String today = DateFormat('dd/MM/yyyy').format(DateTime.now());
    final prefs = await SharedPreferences.getInstance();
    final String? ibaString = prefs.getString('iba_v10');
    if (ibaString != null) {
      final Map<String, dynamic> decoded = Map<String, dynamic>.from(
        jsonDecode(ibaString),
      );
      if (decoded.containsKey(today)) {
        setState(() {
          _todayIbadah = List<String>.from(decoded[today]);
        });
      }
    }
  }

  Future<void> _toggleIbadah(String item, bool? value) async {
    final String today = DateFormat('dd/MM/yyyy').format(DateTime.now());
    setState(() {
      if (value == true) {
        _todayIbadah.add(item);
      } else {
        _todayIbadah.remove(item);
      }
    });

    final prefs = await SharedPreferences.getInstance();
    final String? ibaString = prefs.getString('iba_v10');
    Map<String, dynamic> saved = {};
    if (ibaString != null) {
      saved = Map<String, dynamic>.from(jsonDecode(ibaString));
    }
    saved[today] = _todayIbadah;
    await prefs.setString('iba_v10', jsonEncode(saved));
  }

  @override
  Widget build(BuildContext context) {
    int doneCount = _todayIbadah.length;
    int totalCount = _amalan.length;
    double progress = totalCount > 0 ? doneCount / totalCount : 0.0;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 10.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Progres Hari Ini ($doneCount/$totalCount)",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: Color(0xFFFFD700), size: 20),
                    onPressed: _showEditAmalan,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: const Color(0xFF333333),
                  color: progress == 1.0 ? const Color(0xFFFFD700) : const Color(0xFF25D366),
                  minHeight: 10,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 5.0),
            itemCount: _amalan.length,
            itemBuilder: (context, index) {
              final item = _amalan[index];
              final isChecked = _todayIbadah.contains(item);

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF161616),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF333333)),
                ),
                child: CheckboxListTile(
                  title: Text(
                    item,
                    style: TextStyle(
                      fontSize: 14,
                      color: isChecked ? Colors.grey : Colors.white,
                      decoration: isChecked ? TextDecoration.lineThrough : null,
                      fontWeight: isChecked ? FontWeight.normal : FontWeight.w500,
                    ),
                  ),
                  value: isChecked,
                  onChanged: (val) => _toggleIbadah(item, val),
                  activeColor: const Color(0xFFFFD700),
                  checkColor: Colors.black,
                  controlAffinity: ListTileControlAffinity.trailing,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
