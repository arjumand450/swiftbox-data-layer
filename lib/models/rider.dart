class Rider {
  final String id;
  final String name; 
  final String phone; 
  final bool isGenerated;

  Rider({
    required this.id,
    required this.name,
    required this.phone,
    this.isGenerated = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'isGenerated': isGenerated,
      };

  factory Rider.fromJson(Map<String, dynamic> j) => Rider(
        id: j['id'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String,
        isGenerated: j['isGenerated'] as bool? ?? true,
      );
}