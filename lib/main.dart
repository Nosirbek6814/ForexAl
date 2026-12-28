import 'package:flutter/material.dart';
import 'market_data.dart';
import 'technical_analysis.dart';

void main() => runApp(const ForexAnalyzerApp());

const bg = Color(0xFF101318);
const panel = Color(0xFF1B222C);
const muted = Color(0xFF9AA7B5);
const green = Color(0xFF20C997);
const red = Color(0xFFFF626D);
const yellow = Color(0xFFFFC857);
const blue = Color(0xFF62A8FF);

class ForexAnalyzerApp extends StatelessWidget {
  const ForexAnalyzerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Forex AI Analyzer',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: blue, surface: panel, secondary: green,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: bg, elevation: 0,
          titleTextStyle: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: panel,
          indicatorColor: blue.withOpacity(.18),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 10, color: Colors.white70),
          ),
        ),
      ),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  final pages = const [
    AssetsPage(), ScannerPage(), TopPage(), ChartPage(), SettingsPage(),
  ];
  final titles = const ['Aktivlar', 'Skaner', 'TOP 5 AI', 'Grafik', 'Sozlamalar'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          const Icon(Icons.auto_graph, color: blue),
          const SizedBox(width: 9),
          Text(titles[index]),
          const Spacer(),
          index == 3
              ? const _LiveBadge()
              : const _DemoBadge(),
        ]),
      ),
      body: SafeArea(child: pages[index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (v) => setState(() => index = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.currency_exchange), label: 'Aktivlar'),
          NavigationDestination(icon: Icon(Icons.radar), label: 'Skaner'),
          NavigationDestination(icon: Icon(Icons.workspace_premium), label: 'TOP 5'),
          NavigationDestination(icon: Icon(Icons.candlestick_chart), label: 'Grafik'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Sozlamalar'),
        ],
      ),
    );
  }
}

class _DemoBadge extends StatelessWidget {
  const _DemoBadge();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: yellow.withOpacity(.13), borderRadius: BorderRadius.circular(20),
      border: Border.all(color: yellow.withOpacity(.45)),
    ),
    child: const Text('DEMO', style: TextStyle(color: yellow, fontSize: 10, fontWeight: FontWeight.bold)),
  );
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.green.withOpacity(.13),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.green.withOpacity(.45)),
    ),
    child: const Text(
      'LIVE DATA',
      style: TextStyle(
        color: Colors.green,
        fontSize: 10,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  final Widget child;
  const Panel({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15)),
    child: child,
  );
}

class AssetsPage extends StatelessWidget {
  const AssetsPage({super.key});
  static const rows = [
    ['XAUUSD', 'Gold / US Dollar', 'Biquote API'],
  ];
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text('Bozor aktivlari', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 5),
      const Text('Faqat XAUUSD kuzatiladi. Jonli narx grafik ma’lumotlaridan olinadi.', style: TextStyle(color: muted, fontSize: 12)),
      const SizedBox(height: 14),
      ...rows.map((r) => Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Panel(child: Row(children: [
          const CircleAvatar(backgroundColor: Color(0xFF29384A), child: Icon(Icons.show_chart, color: blue, size: 19)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r[0], style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(r[1], style: const TextStyle(color: muted, fontSize: 11)),
          ])),
          Text(r[2], style: const TextStyle(fontWeight: FontWeight.w600)),
        ])),
      )),
    ],
  );
}


class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  static const timeframes = {
    'M5': '5m',
    'M15': '15m',
    'H1': '1h',
    'H4': '4h',
    'D1': '1d',
  };

  late Future<Map<String, Map<String, double>>> analysisFuture;

  @override
  void initState() {
    super.initState();
    analysisFuture = loadAnalysis();
  }

  Future<Map<String, Map<String, double>>> loadAnalysis() async {
    final result = <String, Map<String, double>>{};

    for (final entry in timeframes.entries) {
      final candles = await MarketData.fetchCandles(
        symbol: 'XAUUSD',
        interval: entry.value,
        limit: 100,
      );

      result[entry.key] = TechnicalAnalysis.calculate(candles);
    }

    return result;
  }

  void refresh() {
    setState(() {
      analysisFuture = loadAnalysis();
    });
  }

  String trend(Map<String, double> values) {
    final ema20 = values['ema20'] ?? 0;
    final ema50 = values['ema50'] ?? 0;
    final rsi = values['rsi14'] ?? 50;

    if (ema20 == 0 || ema50 == 0) return 'Ma’lumot yetarli emas';
    if (ema20 > ema50 && rsi >= 50) return 'Ko‘tarilish holati';
    if (ema20 < ema50 && rsi <= 50) return 'Pasayish holati';
    return 'Aralash / noaniq holat';
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Row(children: [
        const Expanded(
          child: Text('XAUUSD skaneri',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        IconButton(
          onPressed: refresh,
          icon: const Icon(Icons.refresh, color: blue),
        ),
      ]),
      const Text(
        'Bir nechta vaqt oralig‘ida texnik indikatorlar tahlili.',
        style: TextStyle(color: muted, fontSize: 12),
      ),
      const SizedBox(height: 12),
      FutureBuilder<Map<String, Map<String, double>>>(
        future: analysisFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Panel(child: Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: CircularProgressIndicator(),
              ),
            ));
          }

          if (snapshot.hasError) {
            return Panel(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ma’lumot olishda xatolik',
                  style: TextStyle(color: red, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('${snapshot.error}',
                  style: const TextStyle(color: muted, fontSize: 12)),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: refresh,
                  child: const Text('Qayta urinish'),
                ),
              ],
            ));
          }

          final data = snapshot.data ?? {};
          return Column(
            children: timeframes.keys.map((tf) {
              final values = data[tf];
              if (values == null) return const SizedBox.shrink();

              final state = trend(values);
              final color = state == 'Ko‘tarilish holati'
                  ? green
                  : state == 'Pasayish holati'
                      ? red
                      : yellow;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Panel(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text(tf, style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text(state, style: TextStyle(
                        color: color, fontWeight: FontWeight.bold)),
                    ]),
                    const SizedBox(height: 10),
                    Text('EMA 20: ${(values['ema20'] ?? 0).toStringAsFixed(2)}'),
                    Text('EMA 50: ${(values['ema50'] ?? 0).toStringAsFixed(2)}'),
                    Text('RSI 14: ${(values['rsi14'] ?? 50).toStringAsFixed(2)}'),
                    Text('ATR 14: ${(values['atr14'] ?? 0).toStringAsFixed(2)}'),
                  ],
                )),
              );
            }).toList(),
          );
        },
      ),
      const SizedBox(height: 8),
      const Text(
        'Bu texnik indikatorlarga asoslangan ta’limiy kuzatuv. '
        'Natijalar savdo tavsiyasi yoki kelajak narxining kafolati emas.',
        style: TextStyle(color: muted, fontSize: 12, height: 1.5),
      ),
    ],
  );
}

class _Metric extends StatelessWidget {
  final String label, value;
  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: muted, fontSize: 11)),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(
          fontSize: 19, fontWeight: FontWeight.bold)),
      ],
    ),
  );
}

class TopPage extends StatefulWidget {
  const TopPage({super.key});

  @override
  State<TopPage> createState() => _TopPageState();
}

class _TopPageState extends State<TopPage> {
  static const timeframes = {
    'M5': '5m',
    'M15': '15m',
    'H1': '1h',
    'H4': '4h',
    'D1': '1d',
  };

  late Future<List<Map<String, dynamic>>> resultFuture;

  @override
  void initState() {
    super.initState();
    resultFuture = loadTop();
  }

  Future<List<Map<String, dynamic>>> loadTop() async {
    final results = <Map<String, dynamic>>[];

    for (final entry in timeframes.entries) {
      final candles = await MarketData.fetchCandles(
        symbol: 'XAUUSD',
        interval: entry.value,
        limit: 100,
      );

      final indicators = TechnicalAnalysis.calculate(candles);
      final ema20 = indicators['ema20'] ?? 0;
      final ema50 = indicators['ema50'] ?? 0;
      final rsi = indicators['rsi14'] ?? 50;

      double score = 0;
      if (ema20 > ema50) score += 1;
      if (ema20 < ema50) score -= 1;
      if (rsi > 50) score += 1;
      if (rsi < 50) score -= 1;

      results.add({
        'timeframe': entry.key,
        'indicators': indicators,
        'score': score,
      });
    }

    results.sort((a, b) =>
      (b['score'] as double).compareTo(a['score'] as double));

    return results;
  }

  void refresh() {
    setState(() {
      resultFuture = loadTop();
    });
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Row(children: [
        const Expanded(child: Text('XAUUSD AI tahlili',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
        IconButton(
          onPressed: refresh,
          icon: const Icon(Icons.refresh, color: blue),
        ),
      ]),
      const SizedBox(height: 8),
      const Text(
        'Vaqt oralig‘lari indikatorlar mosligiga ko‘ra tartiblanadi. '
        'Bu reyting bashorat aniqligi yoki foyda ehtimoli emas.',
        style: TextStyle(color: muted, fontSize: 12),
      ),
      const SizedBox(height: 12),
      FutureBuilder<List<Map<String, dynamic>>>(
        future: resultFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Panel(child: Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: CircularProgressIndicator(),
              ),
            ));
          }

          if (snapshot.hasError) {
            return Panel(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tahlilni yuklab bo‘lmadi',
                  style: TextStyle(color: red, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('${snapshot.error}',
                  style: const TextStyle(color: muted, fontSize: 12)),
                ElevatedButton(
                  onPressed: refresh,
                  child: const Text('Qayta urinish'),
                ),
              ],
            ));
          }

          final items = snapshot.data ?? [];
          return Column(
            children: [
              for (int i = 0; i < items.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Panel(child: Row(children: [
                    Text('${i + 1}.',
                      style: const TextStyle(
                        color: blue, fontSize: 18,
                        fontWeight: FontWeight.bold)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('XAUUSD · ${items[i]['timeframe']}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          'RSI: ${(items[i]['indicators']['rsi14'] as double).toStringAsFixed(2)}',
                          style: const TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    )),
                    Text(
                      (items[i]['score'] as double) > 0
                          ? 'Ijobiy moslik'
                          : (items[i]['score'] as double) < 0
                              ? 'Salbiy moslik'
                              : 'Aralash',
                      style: TextStyle(
                        color: (items[i]['score'] as double) > 0
                            ? green
                            : (items[i]['score'] as double) < 0
                                ? red
                                : yellow,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ])),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class ChartPage extends StatefulWidget {
  const ChartPage({super.key});

  @override
  State<ChartPage> createState() => _ChartPageState();
}

class _ChartPageState extends State<ChartPage> {
  String timeframe = 'H1';
  late Future<List<MarketCandle>> candlesFuture;

  String get apiInterval {
    const intervals = {
      'M1': '1m',
      'M5': '5m',
      'M15': '15m',
      'M30': '30m',
      'H1': '1h',
      'H4': '4h',
      'D1': '1d',
    };
    return intervals[timeframe]!;
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() {
    setState(() {
      candlesFuture = MarketData.fetchCandles(
        symbol: 'XAUUSD',
        interval: apiInterval,
        limit: 80,
      );
    });
  }

  String formatPrice(double value) => value.toStringAsFixed(2);

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Row(children: [
        const Expanded(
          child: Text('XAUUSD', style: TextStyle(
            fontSize: 20, fontWeight: FontWeight.bold,
          )),
        ),
        DropdownButton<String>(
          value: timeframe,
          dropdownColor: panel,
          items: ['M1','M5','M15','M30','H1','H4','D1']
              .map((v) => DropdownMenuItem(value: v, child: Text(v)))
              .toList(),
          onChanged: (v) {
            if (v == null) return;
            setState(() => timeframe = v);
            loadData();
          },
        ),
        IconButton(
          onPressed: loadData,
          icon: const Icon(Icons.refresh, color: blue),
          tooltip: 'Yangilash',
        ),
      ]),
      const Text(
        'Manba: Biquote API · XAUUSD',
        style: TextStyle(color: muted, fontSize: 12),
      ),
      const SizedBox(height: 12),
      FutureBuilder<List<MarketCandle>>(
        future: candlesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Panel(child: Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: CircularProgressIndicator()),
            ));
          }

          if (snapshot.hasError) {
            return Panel(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ma’lumotni olishda xatolik',
                    style: TextStyle(color: red, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('${snapshot.error}',
                    style: const TextStyle(color: muted, fontSize: 12)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: loadData,
                  child: const Text('Qayta urinish'),
                ),
              ],
            ));
          }

          final candles = snapshot.data ?? [];
          if (candles.isEmpty) {
            return const Panel(child: Text(
              'Hozircha sham ma’lumotlari mavjud emas.',
              style: TextStyle(color: muted),
            ));
          }

          final latest = candles.last;
          final indicators = TechnicalAnalysis.calculate(candles);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Panel(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Oxirgi yopilish qiymati',
                      style: TextStyle(color: muted, fontSize: 12)),
                  const SizedBox(height: 5),
                  Text(formatPrice(latest.close),
                      style: const TextStyle(
                        fontSize: 23, fontWeight: FontWeight.bold,
                      )),
                  const SizedBox(height: 4),
                  Text('Vaqt: ${latest.time.toLocal()}',
                      style: const TextStyle(color: muted, fontSize: 11)),
                ],
              )),
              const SizedBox(height: 12),
              Panel(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    _Legend(color: green, text: 'O‘suvchi sham'),
                    SizedBox(width: 12),
                    _Legend(color: red, text: 'Pasayuvchi sham'),
                  ]),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 250,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: LiveCandlesPainter(candles),
                    ),
                  ),
                ],
              )),
              const SizedBox(height: 12),
              Panel(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('TEXNIK INDIKATORLAR',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: blue,
                    )),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 2.1,
                    children: [
                      _Metric(label: 'EMA 20',
                        value: indicators['ema20']!.toStringAsFixed(2)),
                      _Metric(label: 'EMA 50',
                        value: indicators['ema50']!.toStringAsFixed(2)),
                      _Metric(label: 'RSI 14',
                        value: indicators['rsi14']!.toStringAsFixed(2)),
                      _Metric(label: 'ATR 14',
                        value: indicators['atr14']!.toStringAsFixed(2)),
                    ],
                  ),
                ],
              )),
              const SizedBox(height: 12),
              const Text(
                'Grafik Biquote API yuborgan OHLC ma’lumotlariga asoslangan. '
                'Narxlar kechikishi yoki provayderdagi farqlar bo‘lishi mumkin. '
                'Bu ta’limiy kuzatuv vositasi, savdo tavsiyasi emas.',
                style: TextStyle(color: muted, fontSize: 12, height: 1.5),
              ),
            ],
          );
        },
      ),
    ],
  );
}

class LiveCandlesPainter extends CustomPainter {
  final List<MarketCandle> candles;

  LiveCandlesPainter(this.candles);

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty || size.width <= 0 || size.height <= 0) return;

    final highest = candles.map((c) => c.high)
        .reduce((a, b) => a > b ? a : b);
    final lowest = candles.map((c) => c.low)
        .reduce((a, b) => a < b ? a : b);
    final range = highest - lowest;
    if (range <= 0) return;

    const horizontalPadding = 5.0;
    const verticalPadding = 10.0;
    final chartHeight = size.height - verticalPadding * 2;
    final chartWidth = size.width - horizontalPadding * 2;

    double y(double price) =>
        verticalPadding + (highest - price) / range * chartHeight;

    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(.10)
      ..strokeWidth = 1;

    for (int i = 0; i < 5; i++) {
      final gy = verticalPadding + chartHeight * i / 4;
      canvas.drawLine(
        Offset(horizontalPadding, gy),
        Offset(size.width - horizontalPadding, gy),
        gridPaint,
      );
    }

    final slot = chartWidth / candles.length;
    final bodyWidth = (slot * .58).clamp(2.0, 12.0).toDouble();

    for (int i = 0; i < candles.length; i++) {
      final c = candles[i];
      final x = horizontalPadding + slot * (i + .5);
      final color = c.close >= c.open ? green : red;
      final paint = Paint()
        ..color = color
        ..strokeWidth = 1.4;

      canvas.drawLine(
        Offset(x, y(c.high)),
        Offset(x, y(c.low)),
        paint,
      );

      final top = y(c.open < c.close ? c.close : c.open);
      final bottom = y(c.open > c.close ? c.open : c.close);
      final bodyHeight = (bottom - top).abs().clamp(2.0, chartHeight).toDouble();

      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(x, (top + bottom) / 2),
          width: bodyWidth,
          height: bodyHeight,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant LiveCandlesPainter oldDelegate) => true;
}

class _Legend extends StatelessWidget {
  final Color color; final String text;
  const _Legend({required this.color, required this.text});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
    const SizedBox(width: 5), Text(text, style: const TextStyle(fontSize: 10, color: muted)),
  ]);
}
class _Tag extends StatelessWidget {
  final String text; const _Tag({required this.text});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(9)),
    child: Text(text, style: const TextStyle(fontSize: 11)),
  );
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Ilova sozlamalari', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    const Panel(child: Column(children: [
      _SettingRow(icon: Icons.language, title: 'Til', value: 'O‘zbekcha'),
      Divider(color: Colors.white12),
      _SettingRow(icon: Icons.wifi, title: 'Ma’lumot manbasi', value: 'Biquote API'),
      Divider(color: Colors.white12),
      _SettingRow(icon: Icons.cloud_sync, title: 'Grafik yangilanishi', value: 'Qo‘lda yangilash'),
      Divider(color: Colors.white12),
      _SettingRow(icon: Icons.account_circle_outlined, title: 'Aktiv', value: 'XAUUSD'),
    ])),
    const SizedBox(height: 14),
    const Panel(child: Text(
      'Ilova XAUUSD bo‘yicha ta’limiy tahlil vositasi. Ma’lumotlar Biquote API’dan olinadi. Narxlar kechikishi mumkin. Ilova brokerga ulanmaydi va savdo buyurtmalarini yubormaydi.',
      style: TextStyle(color: muted, fontSize: 12, height: 1.5),
    )),
  ]);
}
class _SettingRow extends StatelessWidget {
  final IconData icon; final String title, value;
  const _SettingRow({required this.icon, required this.title, required this.value});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(children: [
      Icon(icon, color: blue, size: 19), const SizedBox(width: 10),
      Expanded(child: Text(title)),
      Text(value, style: const TextStyle(color: muted, fontSize: 11)),
    ]),
  );
}
