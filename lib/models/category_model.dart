import 'package:cloud_firestore/cloud_firestore.dart';

/// A food category: Firestore `categories/{id}`.
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    this.imageAsset,
    this.imageBase64,
    this.createdAt,
  });

  /// Document id.
  final String id;
  final String name;

  /// Bundled image (AppAssets path) for the seeded categories, else null.
  final String? imageAsset;

  /// Image uploaded by an admin (base64 JPEG), else null. Wins over
  /// [imageAsset] (see AppImage).
  final String? imageBase64;

  /// Server time of creation (list order). Null while pending.
  final DateTime? createdAt;

  /// Firestore fields (the id is the doc id, not a field).
  Map<String, dynamic> toMap() => {
    'name': name,
    'imageAsset': imageAsset,
    'imageBase64': imageBase64,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };

  factory CategoryModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final created = map['createdAt'];
    return CategoryModel(
      id: id ?? map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      imageAsset: _nonEmpty(map['imageAsset']),
      imageBase64: _nonEmpty(map['imageBase64']),
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }
}

/// '' and non-strings → null.
String? _nonEmpty(Object? value) =>
    value is String && value.isNotEmpty ? value : null;
