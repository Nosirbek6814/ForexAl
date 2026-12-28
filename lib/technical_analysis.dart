import 'dart:math';
import 'market_data.dart';

class TechnicalAnalysis {
  static double ema(List<double> values, int period) {
    if (period <= 0 || values.length < period) return 0;

    final k = 2.0 / (period + 1);
    double result =
        values.take(period).reduce((a, b) => a + b) / period;

    for (final value in values.skip(period)) {
      result = value * k + result * (1 - k);
    }

    return result;
  }

  // RSI: Wilder smoothing
  static double rsi(List<double> values, int period) {
    if (period <= 0 || values.length <= period) return 50;

    double gains = 0;
    double losses = 0;

    for (int i = 1; i <= period; i++) {
      final change = values[i] - values[i - 1];
      if (change > 0) {
        gains += change;
      } else {
        losses -= change;
      }
    }

    double averageGain = gains / period;
    double averageLoss = losses / period;

    for (int i = period + 1; i < values.length; i++) {
      final change = values[i] - values[i - 1];
      final gain = change > 0 ? change : 0.0;
      final loss = change < 0 ? -change : 0.0;

      averageGain =
          (averageGain * (period - 1) + gain) / period;
      averageLoss =
          (averageLoss * (period - 1) + loss) / period;
    }

    if (averageGain == 0 && averageLoss == 0) return 50;
    if (averageLoss == 0) return 100;
    if (averageGain == 0) return 0;

    final rs = averageGain / averageLoss;
    return 100 - (100 / (1 + rs));
  }

  // ATR: Wilder smoothing
  static double atr(List<MarketCandle> candles, int period) {
    if (period <= 0 || candles.length <= period) return 0;

    final ranges = <double>[];

    for (int i = 1; i < candles.length; i++) {
      final candle = candles[i];
      final previousClose = candles[i - 1].close;

      final trueRange = [
        candle.high - candle.low,
        (candle.high - previousClose).abs(),
        (candle.low - previousClose).abs(),
      ].reduce(max);

      ranges.add(trueRange);
    }

    if (ranges.length < period) return 0;

    double result =
        ranges.take(period).reduce((a, b) => a + b) / period;

    for (final range in ranges.skip(period)) {
      result = (result * (period - 1) + range) / period;
    }

    return result;
  }

  static Map<String, double> calculate(
    List<MarketCandle> candles,
  ) {
    final closes = candles.map((c) => c.close).toList();

    return {
      'ema20': ema(closes, 20),
      'ema50': ema(closes, 50),
      'rsi14': rsi(closes, 14),
      'atr14': atr(candles, 14),
    };
  }
}
