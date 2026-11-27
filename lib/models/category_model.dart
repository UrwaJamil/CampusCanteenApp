/// A food category (Pizza, Burger, ...).
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.image,
  });

  final String id;
  final String name;

  /// Asset path (AppAssets) for now; a URL once categories come from Firestore.
  final String image;

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'image': image};

  factory CategoryModel.fromMap(Map<String, dynamic> map, {String? id}) =>
      CategoryModel(
        id: id ?? map['id'] as String? ?? '',
        name: map['name'] as String? ?? '',
        image: map['image'] as String? ?? '',
      );
}
