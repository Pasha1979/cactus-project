/// Шаблон вида растения (VISION: SpeciesTemplate).
///
/// «Паспорт вида»: всё, что описывает latinName и не зависит от
/// конкретного экземпляра — синонимы, ареал, сроки цветения, советы
/// по уходу, фото из внешних баз (LLIFLE, GBIF).
///
/// T-19: собирается из существующих PlantDto — таксономические поля
/// сейчас дублируются в каждой записи растения, шаблон дедуплицирует их.
class SpeciesTemplate {
  const SpeciesTemplate({
    required this.latinName,
    this.synonyms,
    this.description,
    this.habitat,
    this.country,
    this.countryFlag,
    this.floweringPeriod,
    this.careTips,
    this.lliflePhotoUrls = const [],
    this.gbifPhotoUrls = const [],
  });

  /// Ключ шаблона — нормализованное латинское название (lowercase, trim).
  String get key => latinName.trim().toLowerCase();

  /// Латинское название вида.
  final String latinName;

  /// Синонимы (строка, как хранится в PlantDto).
  final String? synonyms;

  /// Описание вида.
  final String? description;

  /// Естественный ареал.
  final String? habitat;

  /// Страна происхождения.
  final String? country;

  /// Эмодзи-флаг страны.
  final String? countryFlag;

  /// Период цветения.
  final String? floweringPeriod;

  /// Советы по уходу.
  final String? careTips;

  /// Фото вида с LLIFLE.
  final List<String> lliflePhotoUrls;

  /// Фото вида с GBIF.
  final List<String> gbifPhotoUrls;

  SpeciesTemplate copyWith({
    String? latinName,
    String? synonyms,
    String? description,
    String? habitat,
    String? country,
    String? countryFlag,
    String? floweringPeriod,
    String? careTips,
    List<String>? lliflePhotoUrls,
    List<String>? gbifPhotoUrls,
  }) {
    return SpeciesTemplate(
      latinName: latinName ?? this.latinName,
      synonyms: synonyms ?? this.synonyms,
      description: description ?? this.description,
      habitat: habitat ?? this.habitat,
      country: country ?? this.country,
      countryFlag: countryFlag ?? this.countryFlag,
      floweringPeriod: floweringPeriod ?? this.floweringPeriod,
      careTips: careTips ?? this.careTips,
      lliflePhotoUrls: lliflePhotoUrls ?? this.lliflePhotoUrls,
      gbifPhotoUrls: gbifPhotoUrls ?? this.gbifPhotoUrls,
    );
  }
}
