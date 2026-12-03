import '../../domain/entities/species_template.dart';

/// Репозиторий шаблонов видов (VISION: SpeciesTemplate, T-19).
///
/// Шаблоны не хранятся отдельно — собираются из растений
/// коллекции. Один latinName = один шаблон; при расхождении
/// таксономических полей между экземплярами побеждает
/// запись с наиболее полной информацией.
abstract class SpeciesTemplateRepository {
  /// Все шаблоны видов, отсортированные по latinName.
  Future<List<SpeciesTemplate>> getAllTemplates();

  /// Шаблон по ключу (нормализованное latinName) или null.
  Future<SpeciesTemplate?> getTemplateByKey(String key);
}
