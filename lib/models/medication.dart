class Medication {
  final int? id;
  final String name;
  final String time;
  final String? imagePath;
  final String createdAt;

  Medication({
    this.id,
    required this.name,
    required this.time,
    this.imagePath,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'time': time,
        'imagePath': imagePath,
        'createdAt': createdAt,
      };

  factory Medication.fromMap(Map<String, dynamic> map) => Medication(
        id: map['id'] as int?,
        name: map['name'] as String,
        time: map['time'] as String,
        imagePath: map['imagePath'] as String?,
        createdAt: map['createdAt'] as String,
      );
}
