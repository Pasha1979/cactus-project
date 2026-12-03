import '../../domain/entities/species_template.dart';
import '../../domain/repositories/plant_repository.dart';
import '../../domain/repositories/species_template_repository.dart';
import '../mappers/entity_mapper.dart';

/// Реализация SpeciesTemplateRepository: дедупликация
/// таксономических полей по latinName.
class SpeciesTemplateRepositoryImpl implements SpeciesTemplateRepository {
  SpeciesTemplateRepositoryImpl(this._plantRepository);

  final PlantRepository _plantRepository;

  @override
  Future<List<SpeciesTemplate>> getAllTemplates() async {
    final plants = await _plantRepository.getAllPlants();
    return _mergeTemplates(plants.map(EntityMapper.toTemplate));
  }

  @override
  Future<SpeciesTemplate?> getTemplateByKey(String key) async {
    final templates = await getAllTemplates();
    for (final t in templates) {
      if (t.key == key.trim().toLowerCase()) return t;
    }
    return null;
  }

  /// Сливает шаблоны одного вида в один: непустые поля
  /// побеждают пустые, списки фото объединяются без дублей.
  static List<SpeciesTemplate> _mergeTemplates(
    Iterable<SpeciesTemplate> templates,
  ) {
    final byKey = <String, SpeciesTemplate>{};
    for (final t in templates) {
      final existing = byKey[t.key];
      byKey[t.key] = existing == null ? t : _merge(existing, t);
    }
    final result = byKey.values.toList()
      ..sort((a, b) => a.latinName.compareTo(b.latinName));
    return result;
  }

  static SpeciesTemplate _merge(SpeciesTemplate a, SpeciesTemplate b) {
    return SpeciesTemplate(
      latinName: a.latinName,
      synonyms: _prefer(a.synonyms, b.synonyms),
      description: _prefer(a.description, b.description),
      habitat: _prefer(a.habitat, b.habitat),
      country: _prefer(a.country, b.country),
      countryFlag: _prefer(a.countryFlag, b.countryFlag),
      floweringPeriod: _prefer(a.floweringPeriod, b.floweringPeriod),
      careTips: _prefer(a.careTips, b.careTips),
      lliflePhotoUrls: _mergeUrls(a.lliflePhotoUrls, b.lliflePhotoUrls),
      gbifPhotoUrls: _mergeUrls(a.gbifPhotoUrls, b.gbifPhotoUrls),
    );
  }

  static String? _prefer(String? a, String? b) {
    if (a == null || a.trim().isEmpty) return b;
    return a;
  }

  static List<String> _mergeUrls(List<String> a, List<String> b) {
    final seen = <String>{};
    return [...a, ...b].where(seen.add).toList();
  }
}
