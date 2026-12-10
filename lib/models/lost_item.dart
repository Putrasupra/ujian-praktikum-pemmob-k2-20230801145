class LostItem {
  final int id;
  final String itemName;
  final String description;
  final bool isFound;
  final double latitude;
  final double longitude;

  const LostItem({
    required this.id,
    required this.itemName,
    required this.description,
    required this.isFound,
    required this.latitude,
    required this.longitude,
  });

  factory LostItem.fromJson(Map<String, dynamic> json) {
    return LostItem(
      id: json['id'] as int? ?? 0,
      itemName: json['name'] as String? ?? json['itemName'] as String? ?? '',
      description: json['body'] as String? ?? json['description'] as String? ?? '',
      isFound: json['isFound'] as bool? ?? false,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'itemName': itemName,
        'description': description,
        'isFound': isFound,
        'latitude': latitude,
        'longitude': longitude,
      };

  LostItem copyWith({bool? isFound}) => LostItem(
        id: id,
        itemName: itemName,
        description: description,
        isFound: isFound ?? this.isFound,
        latitude: latitude,
        longitude: longitude,
      );
}
