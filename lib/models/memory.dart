class Memory {
  final int? id;
  final String imagePath;
  final String description;
  final String createdAt;

  Memory({
    this.id,
    required this.imagePath,
    required this.description,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'imagePath': imagePath,
        'description': description,
        'createdAt': createdAt,
      };

  factory Memory.fromMap(Map<String, dynamic> map) => Memory(
        id: map['id'] as int?,
        imagePath: map['imagePath'] as String,
        description: map['description'] as String,
        createdAt: map['createdAt'] as String,
      );
}
