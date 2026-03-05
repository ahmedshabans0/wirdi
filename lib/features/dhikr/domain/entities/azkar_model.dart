/// A single Dhikr (zikr) item.
class AzkarModel {
  final int id;
  final String text;
  final String source;
  final int targetRepeat;
  int currentRepeat;

  AzkarModel({
    required this.id,
    required this.text,
    required this.source,
    required this.targetRepeat,
    this.currentRepeat = 0,
  });

  bool get isCompleted => currentRepeat >= targetRepeat;

  factory AzkarModel.fromJson(Map<String, dynamic> json) {
    return AzkarModel(
      id: json['id'] as int,
      text: json['text'] as String,
      source: json['source'] as String,
      targetRepeat: json['repeat'] as int,
    );
  }
}

/// A category grouping multiple azkar items.
class AzkarCategory {
  final int id;
  final String name;
  final List<AzkarModel> azkar;

  AzkarCategory({
    required this.id,
    required this.name,
    required this.azkar,
  });

  factory AzkarCategory.fromJson(Map<String, dynamic> json) {
    final azkarList = (json['azkar'] as List<dynamic>)
        .map((item) => AzkarModel.fromJson(item as Map<String, dynamic>))
        .toList();
    return AzkarCategory(
      id: json['id'] as int,
      name: json['name'] as String,
      azkar: azkarList,
    );
  }
}
