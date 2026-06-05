class Symptom {
  final String id;
  final String name;
  final String description;
  final String icon;

  Symptom({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'icon': icon,
    };
  }

  factory Symptom.fromMap(String id, Map<String, dynamic> map) {
    return Symptom(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      icon: map['icon'] ?? '',
    );
  }
}
