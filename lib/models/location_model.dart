class Location {
  final String name;

  Location({required this.name});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(name: json['name']);
  }

  Map<String, dynamic> toJson() => {'name': name};
}
