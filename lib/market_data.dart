import 'dart:convert';
import 'package:http/http.dart' as http;

class MarketCandle {
  final DateTime time;
  final double open;
  final double high;
  final double low;
  final double close;
  final bool isOpen;

  MarketCandle({
    required this.time,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.isOpen,
  });

  factory MarketCandle.fromJson(Map<String, dynamic> json) {
    return MarketCandle(
      time: DateTime.parse(json['openTime'].toString()),
      open: (json['open'] as num).toDouble(),
      high: (json['high'] as num).toDouble(),
      low: (json['low'] as num).toDouble(),
      close: (json['close'] as num).toDouble(),
      isOpen: json['isOpen'] == true,
    );
  }
}

class MarketData {
  static Future<List<MarketCandle>> fetchCandles({
    String symbol = 'XAUUSD',
    String interval = '1h',
    int limit = 100,
  }) async {
    if (symbol != 'XAUUSD') {
      throw ArgumentError('Faqat XAUUSD qo‘llab-quvvatlanadi.');
    }

    if (limit < 50 || limit > 500) {
      throw ArgumentError('Limit 50 dan 500 gacha bo‘lishi kerak.');
    }

    const allowedIntervals = [
      '1m', '5m', '15m', '30m', '1h', '4h', '1d'
    ];

    if (!allowedIntervals.contains(interval)) {
      throw ArgumentError('Noto‘g‘ri vaqt oralig‘i: $interval');
    }

    final uri = Uri.https(
      'biquote.io',
      '/api/$symbol/ohlc',
      {
        'interval': interval,
        'limit': '$limit',
      },
    );

    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Server xatosi: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);

    if (data is! Map || data['bars'] is! List) {
      throw Exception('Serverdan kelgan ma’lumot formati noto‘g‘ri.');
    }

    final bars = data['bars'] as List;

    if (bars.isEmpty) {
      throw Exception('XAUUSD uchun sham ma’lumotlari topilmadi.');
    }

    final candles = bars
        .map((item) => MarketCandle.fromJson(
              Map<String, dynamic>.from(item as Map),
            ))
        .toList()
      ..sort((a, b) => a.time.compareTo(b.time));

    return candles;
  }
}
