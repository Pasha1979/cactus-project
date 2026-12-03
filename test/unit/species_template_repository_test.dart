import 'package:flutter_test/flutter_test.dart';
import 'package:my_cactus/data/models/plant.dart';
import 'package:my_cactus/data/repositories/species_template_repository_impl.dart';
import 'package:my_cactus/domain/repositories/plant_repository.dart';

class _FakePlantRepository implements PlantRepository {
  _FakePlantRepository(this._plants);
  final List<Plant> _plants;

  @override
  Future<List<Plant>> getAllPlants() async => _plants;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Plant _plant({
  required String latinName,
  String? synonyms,
  String? habitat,
  String? careTips,
  List<String>? lliflePhotoUrls,
  List<String>? gbifPhotoUrls,
}) =>
    Plant(
      latinName: latinName,
      status: 'alive',
      year: 2024,
      customNumber: 1,
      category: 'cactus',
      synonyms: synonyms,
      habitat: habitat,
      careTips: careTips,
      lliflePhotoUrls: lliflePhotoUrls ?? const [],
      gbifPhotoUrls: gbifPhotoUrls ?? const [],
    );

void main() {
  group('SpeciesTemplateRepositoryImpl', () {
    test('дедупликация: 2 растения одного вида → 1 шаблон', () async {
      final repo = SpeciesTemplateRepositoryImpl(
        _FakePlantRepository([
          _plant(latinName: 'Echinocactus grusonii', habitat: 'Mexico'),
          _plant(latinName: 'echinocactus GRUSONII', synonyms: 'E. grusonii'),
          _plant(latinName: 'Astrophytum myriostigma'),
        ]),
      );
      final templates = await repo.getAllTemplates();
      expect(templates, hasLength(2));
      final grusonii =
          templates.firstWhere((t) => t.latinName == 'Echinocactus grusonii');
      expect(grusonii.habitat, 'Mexico'); // непустое поле сохранилось
      expect(grusonii.synonyms, 'E. grusonii'); // из второй записи
    });

    test('фото-списки объединяются без дублей', () async {
      final repo = SpeciesTemplateRepositoryImpl(
        _FakePlantRepository([
          _plant(
            latinName: 'A',
            lliflePhotoUrls: ['u1', 'u2'],
            gbifPhotoUrls: ['g1'],
          ),
          _plant(
            latinName: 'a',
            lliflePhotoUrls: ['u2', 'u3'],
            gbifPhotoUrls: ['g1', 'g2'],
          ),
        ]),
      );
      final t = (await repo.getAllTemplates()).single;
      expect(t.lliflePhotoUrls, ['u1', 'u2', 'u3']);
      expect(t.gbifPhotoUrls, ['g1', 'g2']);
    });

    test('getTemplateByKey регистронезависим', () async {
      final repo = SpeciesTemplateRepositoryImpl(
        _FakePlantRepository([_plant(latinName: 'Mammillaria elongata')]),
      );
      final t = await repo.getTemplateByKey('  MAMMILLARIA ELONGATA  ');
      expect(t?.key, 'mammillaria elongata');
      expect(await repo.getTemplateByKey('nonexistent'), isNull);
    });
  });
}
