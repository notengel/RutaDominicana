/// Categoría turística usada en los filtros y en la navegación.
class Category {
  final String id;
  final String name;
  /// Nombre simbólico del icono (por ejemplo: 'waterfall', 'beach', 'forest').
  final String iconName;

  const Category({
    required this.id,
    required this.name,
    required this.iconName,
  });

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      iconName: (map['icon_name'] ?? map['iconName'] ?? '').toString(),
    );
  }

  factory Category.fromJson(Map<String, dynamic> json) => Category.fromMap(json);

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'name': name,
        'icon_name': iconName,
      };

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'iconName': iconName,
      };

  Category copyWith({
    String? id,
    String? name,
    String? iconName,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
    );
  }

  @override
  String toString() => 'Category(id: $id, name: $name, iconName: $iconName)';
}
