import '../../domain/entities/entities.dart';
import '../models/plant.dart';

/// Мапперы Plant → сущности VISION 2.0 (T-19).
///
/// Чистые функции без побочных эффектов: один Plant разворачивается
/// в PlantInstance + SpeciesTemplate + CareLog. Обратное направление
/// (entity → Plant) не реализуется — запись по-прежнему идёт
/// через существующие DTO/провайдеры (D-28).
class EntityMapper {
  EntityMapper._();

  /// Plant → PlantInstance: «паспорт» конкретного растения.
  static PlantInstance toInstance(Plant p) => PlantInstance(
        permanentId: p.permanentId,
        displayId: p.displayId,
        latinName: p.latinName,
        status: p.status,
        year: p.year,
        customNumber: p.customNumber,
        category: p.category,
        seedsCount: p.seedsCount,
        germinatedCount: p.germinatedCount,
        aliveCount: p.aliveCount,
        isBatch: p.isBatch,
        parentId: p.parentId,
        childrenIds: p.childrenIds,
        fieldNumber: p.fieldNumber,
        seller: p.seller,
        harvestYear: p.harvestYear,
        userPhotos: p.userPhotos,
        hasUnreadNotification: p.hasUnreadNotification,
        lastModified: p.lastModified,
      );

  /// Plant → SpeciesTemplate: «паспорт вида».
  ///
  /// Таксономические поля у разных растений одного вида могут
  /// различаться (заполнялись в разное время) — при сборке
  /// коллекции шаблонов побеждает запись с наиболее полными
  /// данными (см. SpeciesTemplateRepository).
  static SpeciesTemplate toTemplate(Plant p) => SpeciesTemplate(
        latinName: p.latinName,
        synonyms: p.synonyms,
        description: p.description,
        habitat: p.habitat,
        country: p.country,
        countryFlag: p.countryFlag,
        floweringPeriod: p.floweringPeriod,
        careTips: p.careTips,
        lliflePhotoUrls: p.lliflePhotoUrls,
        gbifPhotoUrls: p.gbifPhotoUrls,
      );

  /// Plant → CareLog: типизированный журнал ухода.
  ///
  /// Восстанавливает события из плоских полей PlantDto:
  /// wateringDates/customWateringDates → watering,
  /// lastFertilization → fertilization, lastRepotting → repotting,
  /// plannedTransplantDate → plannedTransplant,
  /// germinationHistory → germination, floweringHistory → flowering,
  /// notes → note. Все записи помечаются source: legacy.
  static CareLog toCareLog(Plant p) {
    final entries = <CareLogEntry>[
      for (final d in p.wateringDates)
        CareLogEntry(
          plantId: p.permanentId,
          type: CareEventType.watering,
          date: d,
          source: CareLogSource.legacy,
        ),
      for (final d in p.customWateringDates)
        CareLogEntry(
          plantId: p.permanentId,
          type: CareEventType.watering,
          date: d,
          note: 'custom',
          source: CareLogSource.legacy,
        ),
      if (p.lastFertilization != null)
        CareLogEntry(
          plantId: p.permanentId,
          type: CareEventType.fertilization,
          date: p.lastFertilization!,
          source: CareLogSource.legacy,
        ),
      if (p.lastRepotting != null)
        CareLogEntry(
          plantId: p.permanentId,
          type: CareEventType.repotting,
          date: p.lastRepotting!,
          source: CareLogSource.legacy,
        ),
      if (p.plannedTransplantDate != null)
        CareLogEntry(
          plantId: p.permanentId,
          type: CareEventType.plannedTransplant,
          date: p.plannedTransplantDate!,
          source: CareLogSource.legacy,
        ),
      for (final r in p.germinationHistory)
        CareLogEntry(
          plantId: p.permanentId,
          type: CareEventType.germination,
          date: r.date,
          value: 'germinated:${r.germinatedCount},dead:${r.deadCount}',
          source: CareLogSource.legacy,
        ),
      for (final r in p.floweringHistory)
        CareLogEntry(
          plantId: p.permanentId,
          type: CareEventType.flowering,
          date: r.date,
          value: r.event,
          source: CareLogSource.legacy,
        ),
      for (final n in p.notes)
        CareLogEntry(
          plantId: p.permanentId,
          type: CareEventType.note,
          date: n.createdAt,
          value: n.title,
          note: n.text,
          source: CareLogSource.legacy,
        ),
    ];
    entries.sort((a, b) => a.date.compareTo(b.date));
    return CareLog(plantId: p.permanentId, entries: entries);
  }
}
