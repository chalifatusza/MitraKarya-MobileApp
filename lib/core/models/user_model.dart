enum UserRole { umkm, mahasiswa, masyarakat }

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String profileImage;
  final UserRole role;
  final double rating;
  final int totalReviews;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.profileImage = '',
    required this.role,
    this.rating = 0.0,
    this.totalReviews = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

class UmkmProfile extends UserModel {
  final String businessName;
  final String description;
  final String category;
  final String address;
  final String operatingHours;
  final List<String> gallery;
  final double latitude;
  final double longitude;
  final int totalProjects;

  UmkmProfile({
    required super.id,
    required super.name,
    required super.email,
    required super.phone,
    super.profileImage,
    super.rating,
    super.totalReviews,
    super.createdAt,
    required this.businessName,
    required this.description,
    required this.category,
    required this.address,
    this.operatingHours = '08:00 - 17:00',
    this.gallery = const [],
    this.latitude = -6.2088,
    this.longitude = 106.8456,
    this.totalProjects = 0,
  }) : super(role: UserRole.umkm);
}

class MahasiswaProfile extends UserModel {
  final String university;
  final String major;
  final int semester;
  final String bio;
  final List<String> skills;
  final List<String> portfolio;
  final int completedProjects;
  final double totalEarnings;

  MahasiswaProfile({
    required super.id,
    required super.name,
    required super.email,
    required super.phone,
    super.profileImage,
    super.rating,
    super.totalReviews,
    super.createdAt,
    required this.university,
    required this.major,
    this.semester = 1,
    this.bio = '',
    this.skills = const [],
    this.portfolio = const [],
    this.completedProjects = 0,
    this.totalEarnings = 0,
  }) : super(role: UserRole.mahasiswa);
}

class MasyarakatProfile extends UserModel {
  final String address;
  final List<String> bookmarkedUmkm;

  MasyarakatProfile({
    required super.id,
    required super.name,
    required super.email,
    required super.phone,
    super.profileImage,
    super.rating,
    super.totalReviews,
    super.createdAt,
    this.address = '',
    this.bookmarkedUmkm = const [],
  }) : super(role: UserRole.masyarakat);
}
