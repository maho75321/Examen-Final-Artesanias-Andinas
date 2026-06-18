import '../../domain/entities/artisan_entity.dart';

class ArtisanModel {
  final int id;
  final String name;

  ArtisanModel({
    required this.id,
    required this.name,
  });

  factory ArtisanModel.fromJson(Map<String, dynamic> json) {
    final nameData = json['name'];

    return ArtisanModel(
      id: json['id'],
      name: "${nameData['firstname']} ${nameData['lastname']}",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }

  ArtisanEntity toEntity() {
    return ArtisanEntity(
      id: id,
      name: name,
      community: "Cusco",
      specialty: Specialty.textiles,
      yearsOfExperience: 5,
      photoUrl: "",
      biography: "",
    );
  }
}