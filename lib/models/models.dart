// lib/models/models.dart

class Profile {
  final String id;
  final String fullName;
  final String email;
  final String role;

  Profile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        id: json['id'] ?? '',
        fullName: json['full_name'] ?? '',
        email: json['email'] ?? '',
        role: json['role'] ?? 'mahasiswa',
      );

  // Cek apakah user ini admin
  bool get isAdmin => role == 'admin';
}

class Category {
  final String id;
  final String name;
  final String icon;

  Category({required this.id, required this.name, required this.icon});

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        icon: json['icon'] ?? '🔧',
      );
}

class ReportPhoto {
  final String id;
  final String reportId;
  final String photoUrl;

  ReportPhoto({required this.id, required this.reportId, required this.photoUrl});

  factory ReportPhoto.fromJson(Map<String, dynamic> json) => ReportPhoto(
        id: json['id'] ?? '',
        reportId: json['report_id'] ?? '',
        photoUrl: json['photo_url'] ?? '',
      );
}

class Report {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String locationName;
  final double? latitude;
  final double? longitude;
  final String status;
  final String? adminNote;
  final DateTime createdAt;
  final Category? category;
  final List<ReportPhoto> photos;
  final String? reporterName; // Nama pelapor (khusus tampilan admin)

  Report({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.locationName,
    this.latitude,
    this.longitude,
    required this.status,
    this.adminNote,
    required this.createdAt,
    this.category,
    this.photos = const [],
    this.reporterName,
  });

  factory Report.fromJson(Map<String, dynamic> json) => Report(
        id: json['id'] ?? '',
        userId: json['user_id'] ?? '',
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        locationName: json['location_name'] ?? '',
        latitude: json['latitude']?.toDouble(),
        longitude: json['longitude']?.toDouble(),
        status: json['status'] ?? 'pending',
        adminNote: json['admin_note'],
        createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
        category: json['categories'] != null
            ? Category.fromJson(json['categories'])
            : null,
        photos: json['report_photos'] != null
            ? (json['report_photos'] as List)
                .map((p) => ReportPhoto.fromJson(p))
                .toList()
            : [],
        // Nama pelapor dari join tabel profiles
        reporterName: json['profiles'] != null
            ? json['profiles']['full_name']
            : null,
      );
}