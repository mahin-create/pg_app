import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role; // 'user' or 'owner'
  final String phone;
  final String address;
  final DateTime? dob;
  final String gender; // Male / Female / Other
  final String occupation; // Studying / Employee
  // Conditional: Studying
  final String collegeName;
  final String course;
  final String yearOfStudy;
  // Conditional: Employee
  final String yearsOfExperience;
  final String companyName;
  // User favourites (stored only on user doc; never exposed to PG owners)
  final List<String> favouritePgIds;
  // Owner-specific primary PG name
  final String pgName;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.phone = '',
    this.address = '',
    this.dob,
    this.gender = 'Male',
    this.occupation = 'Studying',
    this.collegeName = '',
    this.course = '',
    this.yearOfStudy = '',
    this.yearsOfExperience = '',
    this.companyName = '',
    this.favouritePgIds = const [],
    this.pgName = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'address': address,
      'dob': dob != null ? Timestamp.fromDate(dob!) : null,
      'gender': gender,
      'occupation': occupation,
      'collegeName': collegeName,
      'course': course,
      'yearOfStudy': yearOfStudy,
      'yearsOfExperience': yearsOfExperience,
      'companyName': companyName,
      'favouritePgIds': favouritePgIds,
      'pgName': pgName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    DateTime? parsedDob;
    final rawDob = map['dob'];
    if (rawDob is Timestamp) {
      parsedDob = rawDob.toDate();
    } else if (rawDob is String && rawDob.isNotEmpty) {
      parsedDob = DateTime.tryParse(rawDob);
    }

    return UserModel(
      uid: uid,
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      role: (map['role'] ?? 'user').toString(),
      phone: (map['phone'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
      dob: parsedDob,
      gender: (map['gender'] ?? 'Male').toString(),
      occupation: (map['occupation'] ?? 'Studying').toString(),
      collegeName: (map['collegeName'] ?? '').toString(),
      course: (map['course'] ?? '').toString(),
      yearOfStudy: (map['yearOfStudy'] ?? '').toString(),
      yearsOfExperience: (map['yearsOfExperience'] ?? '').toString(),
      companyName: (map['companyName'] ?? '').toString(),
      favouritePgIds: List<String>.from(map['favouritePgIds'] ?? const []),
      pgName: (map['pgName'] ?? '').toString(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? role,
    String? phone,
    String? address,
    DateTime? dob,
    String? gender,
    String? occupation,
    String? collegeName,
    String? course,
    String? yearOfStudy,
    String? yearsOfExperience,
    String? companyName,
    List<String>? favouritePgIds,
    String? pgName,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      occupation: occupation ?? this.occupation,
      collegeName: collegeName ?? this.collegeName,
      course: course ?? this.course,
      yearOfStudy: yearOfStudy ?? this.yearOfStudy,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      companyName: companyName ?? this.companyName,
      favouritePgIds: favouritePgIds ?? this.favouritePgIds,
      pgName: pgName ?? this.pgName,
      createdAt: createdAt,
    );
  }
}
