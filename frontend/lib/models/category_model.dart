class CategoryModel {
  final int id;
  final String name;
  final String? description;
  final int tracksCount;

  CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.tracksCount = 0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      description: json['description'],
      tracksCount: json['tracks_count'] ?? 0,
    );
  }
}
