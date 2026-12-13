class CourtModel {
  final int? id;
  final String name;
  final String description;
  final int price; // harga per jam dalam Rupiah
  final String facilities;
  final String image;
  final String status; // 'Tersedia' atau 'Perawatan'

  CourtModel({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.facilities,
    this.image = '',
    this.status = 'Tersedia',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'facilities': facilities,
      'image': image,
      'status': status,
    };
  }

  factory CourtModel.fromMap(Map<String, dynamic> map) {
    return CourtModel(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      price: map['price'],
      facilities: map['facilities'],
      image: map['image'] ?? '',
      status: map['status'] ?? 'Tersedia',
    );
  }
}