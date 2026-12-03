/// Конкретный экземпляр растения (VISION: PlantInstance).
///
/// «Паспорт растения»: всё, что принадлежит конкретному экземпляру
/// коллекции — идентификаторы, статус, происхождение, связи
/// родитель↔потомки, фото, QR. Таксономия вынесена в [SpeciesTemplate],
/// события ухода — в [CareLog].
///
/// T-19: выделяется из PlantDto без изменения хранилища (D-28).
class PlantInstance {
  const PlantInstance({
    required this.permanentId,
    required this.latinName,
    required this.status,
    required this.year,
    required this.customNumber,
    required this.category,
    this.displayId = '',
    this.seedsCount = 0,
    this.germinatedCount = 0,
    this.aliveCount,
    this.isBatch = false,
    this.parentId,
    this.childrenIds = const [],
    this.fieldNumber,
    this.seller,
    this.harvestYear,
    this.userPhotos = const [],
    this.qrCodeJson,
    this.hasUnreadNotification = false,
    this.lastModified,
  });

  /// UUID, который никогда не меняется. Связан с QR, фото, логами.
  final String permanentId;

  /// Отображаемый ID (например "001", "A-123").
  final String displayId;

  /// Латинское название — ссылка на [SpeciesTemplate.key].
  final String latinName;

  /// Статус растения (alive, dead, unknown — через PlantStatusMapper).
  final String status;

  /// Год посева/покупки.
  final int year;

  /// Пользовательский номер.
  final int customNumber;

  /// Категория (кактус, суккулент и т.п.).
  final String category;

  /// Семян при посеве.
  final int seedsCount;

  /// Проросло/выжило.
  final int germinatedCount;

  /// Живых растений в партии (для isBatch).
  final int? aliveCount;

  /// Растение — партия (несколько растений под одной записью).
  final bool isBatch;

  /// permanentId родительского растения (сеянцы, прививки).
  final String? parentId;

  /// permanentId растений-детей.
  final List<String> childrenIds;

  /// Номер в полевом журнале.
  final String? fieldNumber;

  /// Продавец (для купленных).
  final String? seller;

  /// Год сбора семян/черенка.
  final int? harvestYear;

  /// Локальные фото растения.
  final List<String> userPhotos;

  /// JSON фото-паспорта (R-054).
  final String? qrCodeJson;

  /// Непрочитанное уведомление по растению.
  final bool hasUnreadNotification;

  /// Дата последнего изменения записи.
  final DateTime? lastModified;
}
