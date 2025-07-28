class Skills {
  String id;
  String name;
  String description;
  String iconUrl;
  String createdDateTime;
  String modifiedDateTime;
  bool isSelected;

  Skills({
    required this.id,
    required this.name,
    required this.description,
    required this.iconUrl,
    required this.createdDateTime,
    required this.modifiedDateTime,
    this.isSelected = false,
  });

  factory Skills.fromJson(Map<String, dynamic> json) {
    return Skills(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      iconUrl: json['iconUrl'] ?? '',
      createdDateTime: json['createdDateTime'] ?? '',
      modifiedDateTime: json['modifiedDateTime'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'iconUrl': iconUrl,
      'createdDateTime': createdDateTime,
      'modifiedDateTime': modifiedDateTime,
    };
  }
}
