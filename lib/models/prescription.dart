class Prescription {
  final String id;
  final String name;
  final String description;
  final List<String> symptoms;
  final List<String> medicineIds;

  Prescription({
    required this.id,
    required this.name,
    required this.description,
    required this.symptoms,
    required this.medicineIds,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'symptoms': symptoms,
      'medicineIds': medicineIds,
    };
  }

  factory Prescription.fromMap(String id, Map<String, dynamic> map) {
    return Prescription(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      symptoms: List<String>.from(map['symptoms'] ?? []),
      medicineIds: List<String>.from(map['medicineIds'] ?? []),
    );
  }
}
