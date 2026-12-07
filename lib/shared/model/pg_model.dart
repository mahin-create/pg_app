import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class PGModel {
  final String id;
  final String ownerId;
  final String name;
  final String contactPhone;
  final String ownerEmail;
  final String address;
  final String area;
  final double? latitude;
  final double? longitude;
  final String description;
  final double minRent;
  final double maxRent;
  final String gender; // Boys / Girls / Unisex
  final List<String> sharing; // 1 Sharing, 2 Sharing, ...
  final bool ac; // true = AC, false = Non-AC
  final bool food; // true = With food, false = Without food
  final List<String> features;
  final List<String> photos;
  final int favouriteCount;
  final DateTime createdAt;

  PGModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.contactPhone,
    required this.ownerEmail,
    required this.address,
    required this.area,
    this.latitude,
    this.longitude,
    required this.description,
    required this.minRent,
    required this.maxRent,
    required this.gender,
    required this.sharing,
    required this.ac,
    required this.food,
    required this.features,
    required this.photos,
    this.favouriteCount = 0,
    required this.createdAt,
  });

  double get rent => minRent;

  String get areaOrAddress => area.trim().isNotEmpty ? area.trim() : address;

  String get rentRangeLabel {
    final formatter = NumberFormat('#,##0', 'en_IN');
    final minStr = formatter.format(minRent.round());
    final maxStr = formatter.format(maxRent.round());
    if (minRent.round() == maxRent.round() || maxRent <= 0) {
      return 'Rs. $minStr';
    }
    return 'Rs. $minStr - Rs. $maxStr';
  }

  bool get hasCoordinates => latitude != null && longitude != null;

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'name': name,
      'contactPhone': contactPhone,
      'ownerEmail': ownerEmail,
      'address': address,
      'area': area,
      'latitude': latitude,
      'longitude': longitude,
      'description': description,
      'minRent': minRent,
      'maxRent': maxRent,
      'rent': minRent,
      'gender': gender,
      'sharing': sharing,
      'ac': ac,
      'food': food,
      'features': features,
      'photos': photos,
      'favouriteCount': favouriteCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory PGModel.fromMap(String id, Map<String, dynamic> map) {
    final legacyRent = (map['rent'] as num?)?.toDouble() ?? 0;
    final parsedMin = (map['minRent'] as num?)?.toDouble() ?? legacyRent;
    final parsedMax = (map['maxRent'] as num?)?.toDouble() ?? parsedMin;

    return PGModel(
      id: id,
      ownerId: (map['ownerId'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      contactPhone: (map['contactPhone'] ?? map['contact'] ?? '').toString(),
      ownerEmail: (map['ownerEmail'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
      area: (map['area'] ?? '').toString(),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      description: (map['description'] ?? '').toString(),
      minRent: parsedMin,
      maxRent: parsedMax >= parsedMin ? parsedMax : parsedMin,
      gender: (map['gender'] ?? 'Unisex').toString(),
      sharing: List<String>.from(map['sharing'] ?? const []),
      ac: map['ac'] == true,
      food: map['food'] == true,
      features: List<String>.from(map['features'] ?? const []),
      photos: List<String>.from(map['photos'] ?? const []),
      favouriteCount: ((map['favouriteCount'] as num?)?.toInt() ?? 0).clamp(
        0,
        999999,
      ),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  PGModel copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? contactPhone,
    String? ownerEmail,
    String? address,
    String? area,
    double? latitude,
    double? longitude,
    String? description,
    double? minRent,
    double? maxRent,
    String? gender,
    List<String>? sharing,
    bool? ac,
    bool? food,
    List<String>? features,
    List<String>? photos,
    int? favouriteCount,
    DateTime? createdAt,
  }) {
    return PGModel(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      contactPhone: contactPhone ?? this.contactPhone,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      address: address ?? this.address,
      area: area ?? this.area,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      description: description ?? this.description,
      minRent: minRent ?? this.minRent,
      maxRent: maxRent ?? this.maxRent,
      gender: gender ?? this.gender,
      sharing: sharing ?? this.sharing,
      ac: ac ?? this.ac,
      food: food ?? this.food,
      features: features ?? this.features,
      photos: photos ?? this.photos,
      favouriteCount: favouriteCount ?? this.favouriteCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
