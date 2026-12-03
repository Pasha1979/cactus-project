/// Тип события ухода (VISION: CareLog).
///
/// Типизированный журнал ухода: каждое событие имеет тип, дату
/// и опциональные детали. На первом этапе (T-19) события
/// восстанавливаются из плоских массивов дат PlantDto
/// (wateringDates, lastFertilization, lastRepotting, ...).
enum CareEventType {
  /// Полив.
  watering,

  /// Подкормка.
  fertilization,

  /// Пересадка.
  repotting,

  /// Плановая пересадка (запланированное событие, не факт).
  plannedTransplant,

  /// Всходы (germination).
  germination,

  /// Цветение.
  flowering,

  /// Произвольная заметка по уходу.
  note,
}

/// Одна запись журнала ухода.
///
/// Пока не персистится отдельно — является типизированным
/// представлением данных, которые сейчас лежат в PlantDto.
class CareLogEntry {
  const CareLogEntry({
    required this.plantId,
    required this.type,
    required this.date,
    this.value,
    this.note,
    this.source = CareLogSource.legacy,
  });

  /// permanentId растения, к которому относится событие.
  final String plantId;

  /// Тип события.
  final CareEventType type;

  /// Дата события.
  final DateTime date;

  /// Значение события (например количество всходов, текст заметки).
  final String? value;

  /// Произвольный комментарий.
  final String? note;

  /// Источник записи: восстановлено из legacy-полей или введено явно.
  final CareLogSource source;

  CareLogEntry copyWith({
    String? plantId,
    CareEventType? type,
    DateTime? date,
    String? value,
    String? note,
    CareLogSource? source,
  }) {
    return CareLogEntry(
      plantId: plantId ?? this.plantId,
      type: type ?? this.type,
      date: date ?? this.date,
      value: value ?? this.value,
      note: note ?? this.note,
      source: source ?? this.source,
    );
  }
}

/// Источник записи журнала ухода.
enum CareLogSource {
  /// Восстановлено из существующих полей PlantDto (wateringDates и т.п.).
  legacy,

  /// Явно создано пользователем/движком.
  explicit,
}

/// Журнал ухода растения (VISION: CareLog) — типизированная
/// коллекция событий [CareLogEntry] одного экземпляра.
///
/// На этапе T-19 строится поверх существующих полей PlantDto:
/// плоские массивы дат превращаются в записи с типом события.
class CareLog {
  const CareLog({required this.plantId, this.entries = const []});

  /// permanentId растения.
  final String plantId;

  /// Все записи журнала, отсортированные по дате (старые → новые).
  final List<CareLogEntry> entries;

  /// Записи одного типа.
  List<CareLogEntry> byType(CareEventType type) =>
      entries.where((e) => e.type == type).toList();

  /// Последняя запись журнала или null.
  CareLogEntry? get last =>
      entries.isEmpty ? null : entries.last;

  /// Последняя запись указанного типа или null.
  CareLogEntry? lastOfType(CareEventType type) {
    final filtered = byType(type);
    return filtered.isEmpty ? null : filtered.last;
  }
}
