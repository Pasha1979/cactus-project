/// Запись калибровки (VISION: CalibrationHistory).
///
/// Основа для EMA-автокалибровки (T-21): фиксирует расхождение
/// между предсказанным интервалом полива (Readiness Engine, T-20)
/// и фактическим количеством «сухих» дней. По накопленным записям
/// движок корректирует базовый интервал вида (±20%, confidence ≥0.3).
class CalibrationHistoryEntry {
  const CalibrationHistoryEntry({
    required this.id,
    required this.plantId,
    required this.predictedIntervalDays,
    required this.actualDryDays,
    required this.createdAt,
    this.errorDelta,
    this.confidence,
    this.note,
  });

  /// Уникальный ID записи.
  final String id;

  /// permanentId растения.
  final String plantId;

  /// Предсказанный интервал полива в днях (от Readiness Engine).
  final int predictedIntervalDays;

  /// Фактическое число дней до полива (actual dry_days).
  final int actualDryDays;

  /// Расхождение: actual - predicted (положительное = пересушили,
  /// отрицательное = полили раньше прогноза). null — не вычислено.
  final int? errorDelta;

  /// Уверенность прогноза 0.0–1.0.
  final double? confidence;

  /// Когда зафиксирована калибровка.
  final DateTime createdAt;

  /// Комментарий.
  final String? note;

  /// errorDelta по умолчанию = actual - predicted.
  static int computeErrorDelta({
    required int predictedIntervalDays,
    required int actualDryDays,
  }) =>
      actualDryDays - predictedIntervalDays;
}
