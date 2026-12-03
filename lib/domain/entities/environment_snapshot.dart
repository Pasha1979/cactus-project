/// Снимок условий среды (VISION: EnvironmentSnapshot).
///
/// Точка расширения под датчики (T-23): сейчас данных мало
/// (zimовка-логи, погода), структура закладывается под
/// автоматический сбор с BLE/Wi-Fi датчиков с fallback
/// на ручной ввод.
class EnvironmentSnapshot {
  const EnvironmentSnapshot({
    required this.id,
    required this.timestamp,
    this.plantId,
    this.temperatureC,
    this.humidityPercent,
    this.lightLux,
    this.substrateMoisturePercent,
    this.source = EnvironmentSource.manual,
    this.note,
  });

  /// Уникальный ID снимка.
  final String id;

  /// Когда измерено.
  final DateTime timestamp;

  /// permanentId растения, если снимок привязан к экземпляру.
  /// null — общий снимок помещения/теплицы.
  final String? plantId;

  /// Температура, °C.
  final double? temperatureC;

  /// Относительная влажность, %.
  final double? humidityPercent;

  /// Освещённость, люкс.
  final double? lightLux;

  /// Влажность субстрата, %.
  final double? substrateMoisturePercent;

  /// Источник данных.
  final EnvironmentSource source;

  /// Произвольный комментарий.
  final String? note;
}

/// Источник снимка среды.
enum EnvironmentSource {
  /// Введено пользователем вручную.
  manual,

  /// Автоматически с датчика (BLE/Wi-Fi) — T-23.
  sensor,

  /// Импортировано/восстановлено.
  imported,
}
