class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'MitraKarya';
  static const String appTagline = 'Kolaborasi UMKM & Mahasiswa';
  static const String appVersion = '1.0.0';

  // Route Names
  static const String splashRoute = '/';
  static const String loginRoute = '/login';
  static const String registerRoute = '/register';
  static const String registerFormRoute = '/register-form';
  static const String otpRoute = '/otp';
  static const String forgotPasswordRoute = '/forgot-password';

  static const String umkmHomeRoute = '/umkm/home';
  static const String umkmProfileRoute = '/umkm/profile';
  static const String umkmPostProjectRoute = '/umkm/post-project';
  static const String umkmBrowseMahasiswaRoute = '/umkm/browse-mahasiswa';
  static const String umkmProjectManagementRoute = '/umkm/project-management';
  static const String umkmMyProjectsRoute = '/umkm/my-projects';

  static const String mahasiswaHomeRoute = '/mahasiswa/home';
  static const String mahasiswaProfileRoute = '/mahasiswa/profile';
  static const String mahasiswaBrowseProjectsRoute = '/mahasiswa/browse-projects';
  static const String mahasiswaProjectDetailRoute = '/mahasiswa/project-detail';
  static const String mahasiswaMyProjectsRoute = '/mahasiswa/my-projects';
  static const String mahasiswaEStatementRoute = '/mahasiswa/e-statement';

  static const String masyarakatHomeRoute = '/masyarakat/home';
  static const String masyarakatUmkmDirectoryRoute = '/masyarakat/umkm-directory';
  static const String masyarakatUmkmDetailRoute = '/masyarakat/umkm-detail';
  static const String masyarakatBookmarksRoute = '/masyarakat/bookmarks';

  static const String chatListRoute = '/chat';
  static const String chatDetailRoute = '/chat/detail';
  static const String newChatRoute = '/chat/new';
  static const String friendsRoute = '/friends';
  static const String notificationsRoute = '/notifications';
  static const String settingsRoute = '/settings';

  // User Roles
  static const String roleUmkm = 'umkm';
  static const String roleMahasiswa = 'mahasiswa';
  static const String roleMasyarakat = 'masyarakat';

  // Project Status
  static const String statusDraft = 'draft';
  static const String statusOpen = 'open';
  static const String statusInProgress = 'in_progress';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';

  // Categories
  static const List<String> umkmCategories = [
    'Makanan & Minuman',
    'Fashion & Pakaian',
    'Kerajinan Tangan',
    'Jasa & Layanan',
    'Teknologi',
    'Kesehatan & Kecantikan',
    'Pendidikan',
    'Pertanian',
    'Lainnya',
  ];

  static const List<String> projectCategories = [
    'Desain Grafis',
    'Pembuatan Website',
    'Digital Marketing',
    'Pengelolaan Media Sosial',
    'Fotografi & Videografi',
    'Copywriting & Content',
    'Konsultasi Bisnis',
    'Pengembangan Aplikasi',
    'Lainnya',
  ];

  static const List<String> skills = [
    'UI/UX Design',
    'Graphic Design',
    'Web Development',
    'Mobile Development',
    'Digital Marketing',
    'Social Media Management',
    'Copywriting',
    'Photography',
    'Videography',
    'Data Analysis',
    'Content Creation',
    'SEO Optimization',
    'Branding',
    'Illustration',
    'Video Editing',
  ];

  // Animations
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationMedium = Duration(milliseconds: 350);
  static const Duration animationSlow = Duration(milliseconds: 500);
  static const Duration splashDuration = Duration(seconds: 3);
}
