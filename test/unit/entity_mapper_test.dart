import 'package:flutter_test/flutter_test.dart';
import 'package:my_cactus/data/mappers/entity_mapper.dart';
import 'package:my_cactus/data/models/plant.dart';
import 'package:my_cactus/domain/entities/entities.dart';

Plant _plant({
  String latinName = 'Echinocactus grusonii',
  String permanentId = 'pid-1',
  List<DateTime>? wateringDates,
  DateTime? lastFertilization,
  DateTime? lastRepotting,
  List<GerminationRecord>? germinationHistory,
  List<FloweringRecord>? floweringHistory,
  List<Note>? notes,
}) =>
    Plant(
      permanentId: permanentId,
      latinName: latinName,
      status: 'alive',
      year: 2024,
      customNumber: 1,
      category: 'cactus',
      wateringDates: wateringDates,
      lastFertilization: lastFertilization,
      lastRepotting: lastRepotting,
      germinationHistory: germinationHistory,
      floweringHistory: floweringHistory,
      notes: notes ?? const [],
    );

void main() {
  group('EntityMapper.toInstance', () {
    test('переносит идентификаторы и связи', () {
      final p = _plant(permanentId: 'abc');
      p.childrenIds.addAll(['c1', 'c2']);
      final i = EntityMapper.toInstance(p);
      expect(i.permanentId, 'abc');
      expect(i.latinName, 'Echinocactus grusonii');
      expect(i.childrenIds, ['c1', 'c2']);
      expect(i.status, 'alive');
    });
  });

  group('EntityMapper.toTemplate', () {
    test('переносит таксономические поля', () {
      final p = Plant(
        latinName: 'Astrophytum myriostigma',
        status: 'alive',
        year: 2024,
        customNumber: 2,
        category: 'cactus',
        synonyms: 'Echinocactus myriostigma',
        habitat: 'Mexico',
        floweringPeriod: 'June-July',
      );
      final t = EntityMapper.toTemplate(p);
      expect(t.key, 'astrophytum myriostigma');
      expect(t.synonyms, 'Echinocactus myriostigma');
      expect(t.habitat, 'Mexico');
      expect(t.floweringPeriod, 'June-July');
    });
  });

  group('EntityMapper.toCareLog', () {
    test('пустой Plant → пустой журнал', () {
      final log = EntityMapper.toCareLog(_plant());
      expect(log.entries, isEmpty);
      expect(log.last, isNull);
    });

    test('wateringDates → записи watering, отсортированы по дате', () {
      final d1 = DateTime(2024, 3, 1);
      final d2 = DateTime(2024, 1, 15);
      final log = EntityMapper.toCareLog(
        _plant(wateringDates: [d1, d2]),
      );
      expect(log.entries, hasLength(2));
      expect(log.entries.every((e) => e.type == CareEventType.watering), isTrue);
      expect(log.entries.first.date, d2); // старые → новые
      expect(log.entries.last.date, d1);
      expect(log.entries.first.source, CareLogSource.legacy);
      expect(log.plantId, 'pid-1');
    });

    test('все типы событий маппятся корректно', () {
      final fert = DateTime(2024, 5, 1);
      final repot = DateTime(2024, 6, 1);
      final germ = GerminationRecord(
        date: DateTime(2024, 2, 1),
        germinatedCount: 5,
        deadCount: 2,
      );
      final bloom = FloweringRecord(
        date: DateTime(2024, 7, 1),
        event: 'bloomed',
      );
      final note = Note(
        id: 'n1',
        title: 'Пересох',
        text: 'Сухой субстрат',
        createdAt: DateTime(2024, 8, 1),
      );
      final log = EntityMapper.toCareLog(
        _plant(
          wateringDates: [DateTime(2024, 4, 1)],
          lastFertilization: fert,
          lastRepotting: repot,
          germinationHistory: [germ],
          floweringHistory: [bloom],
          notes: [note],
        ),
      );
      final types = log.entries.map((e) => e.type).toSet();
      expect(types, containsAll([
        CareEventType.watering,
        CareEventType.fertilization,
        CareEventType.repotting,
        CareEventType.germination,
        CareEventType.flowering,
        CareEventType.note,
      ]));
      expect(log.lastOfType(CareEventType.fertilization)?.date, fert);
      expect(log.byType(CareEventType.germination).single.value,
          contains('germinated:5'));
    });
  });
}
