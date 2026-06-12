import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/supabase_service.dart';
import '../services/mock_data_service.dart';

class AuthProvider extends ChangeNotifier {
  String? _userId;
  UserRole? _selectedRole;
  Map<String, dynamic>? _userProfile;
  bool _isLoading = false;
  String? _error;
  String? _profileImagePath;

  String? get userId => _userId;
  UserRole? get selectedRole => _selectedRole;
  Map<String, dynamic>? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _userId != null || _selectedRole != null;
  String? get error => _error;
  String? get profileImagePath => _profileImagePath;

  /// Login with email & password (online Supabase or offline mock)
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (SupabaseService.isOnline) {
        // === ONLINE MODE ===
        final result = await SupabaseService.loginWithEmail(email, password);
        if (result != null) {
          _userId = result['uid'];
          await _loadUserProfile();
          _isLoading = false;
          notifyListeners();
          return true;
        }
        _error = 'Login gagal. Email atau password salah.';
      } else {
        // === OFFLINE MOCK MODE ===
        await Future.delayed(Duration(milliseconds: 800));

        for (final umkm in MockDataService.umkmProfiles) {
          if (umkm.email == email) {
            _userId = umkm.id;
            _selectedRole = UserRole.umkm;
            _userProfile = {
              'name': umkm.name, 'email': umkm.email, 'phone': umkm.phone,
              'role': 'umkm', 'businessName': umkm.businessName,
              'description': umkm.description, 'category': umkm.category,
              'address': umkm.address,
            };
            _isLoading = false;
            notifyListeners();
            return true;
          }
        }

        for (final mhs in MockDataService.mahasiswaProfiles) {
          if (mhs.email == email) {
            _userId = mhs.id;
            _selectedRole = UserRole.mahasiswa;
            _userProfile = {
              'name': mhs.name, 'email': mhs.email, 'phone': mhs.phone,
              'role': 'mahasiswa', 'university': mhs.university,
              'major': mhs.major, 'semester': mhs.semester, 'skills': mhs.skills,
            };
            _isLoading = false;
            notifyListeners();
            return true;
          }
        }

        // Accept any email in offline mode as masyarakat
        _userId = 'offline_user';
        _selectedRole = UserRole.masyarakat;
        _userProfile = {
          'name': 'Pengguna MitraKarya', 'email': email, 'phone': '', 'role': 'masyarakat',
        };
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = _parseError(e.toString());
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Register new user
  Future<bool> register({
    required String email,
    required String password,
    required UserRole role,
    required Map<String, dynamic> profileData,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final roleStr = role == UserRole.umkm ? 'umkm' : role == UserRole.mahasiswa ? 'mahasiswa' : 'masyarakat';

      if (SupabaseService.isOnline) {
        // === ONLINE: Create auth user + profile in DB ===
        final result = await SupabaseService.registerWithEmail(email, password);
        if (result != null) {
          _userId = result['uid'];
          profileData['email'] = email;

          // Map form fields to DB column names
          final dbData = _mapProfileToDb(profileData, roleStr);
          await SupabaseService.saveUserProfile(
            uid: _userId!,
            role: roleStr,
            data: dbData,
          );
        } else {
          _error = 'Pendaftaran gagal';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } else {
        // === OFFLINE ===
        await Future.delayed(Duration(milliseconds: 800));
        _userId = 'offline_${DateTime.now().millisecondsSinceEpoch}';
        profileData['email'] = email;
      }

      _selectedRole = role;
      _userProfile = profileData;
      _userProfile!['role'] = roleStr;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _parseError(e.toString());
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Map camelCase form fields to snake_case DB columns
  Map<String, dynamic> _mapProfileToDb(Map<String, dynamic> data, String role) {
    final db = <String, dynamic>{
      'name': data['name'] ?? '',
      'email': data['email'] ?? '',
      'phone': data['phone'] ?? '',
    };
    if (role == 'umkm') {
      db['business_name'] = data['businessName'] ?? '';
      db['description'] = data['description'] ?? '';
      db['category'] = data['category'] ?? '';
      db['address'] = data['address'] ?? '';
    } else if (role == 'mahasiswa') {
      db['university'] = data['university'] ?? '';
      db['major'] = data['major'] ?? '';
      db['semester'] = data['semester'] ?? 1;
      db['skills'] = data['skills'] ?? [];
    } else {
      db['address'] = data['address'] ?? '';
    }
    return db;
  }

  /// Quick demo login (uses mock data, works online & offline)
  Future<void> loginAs(UserRole role) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(Duration(milliseconds: 500));
    _selectedRole = role;

    switch (role) {
      case UserRole.umkm:
        final mock = MockDataService.umkmProfiles[0];
        _userId = mock.id;
        _userProfile = {
          'name': mock.name, 'email': mock.email, 'phone': mock.phone,
          'role': 'umkm', 'businessName': mock.businessName,
          'description': mock.description, 'category': mock.category, 'address': mock.address,
        };
        break;
      case UserRole.mahasiswa:
        final mock = MockDataService.mahasiswaProfiles[0];
        _userId = mock.id;
        _userProfile = {
          'name': mock.name, 'email': mock.email, 'phone': mock.phone,
          'role': 'mahasiswa', 'university': mock.university,
          'major': mock.major, 'semester': mock.semester, 'skills': mock.skills,
        };
        break;
      case UserRole.masyarakat:
        _userId = 'masyarakat_user';
        _userProfile = {
          'name': 'Pengguna MitraKarya', 'email': 'user@mitrakarya.id',
          'phone': '081200000000', 'role': 'masyarakat', 'address': '',
        };
        break;
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Forgot password
  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await SupabaseService.resetPassword(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal mengirim email reset: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update profile data (in memory + sync to Supabase)
  void updateProfile(Map<String, dynamic> updates) {
    if (_userProfile != null) {
      _userProfile!.addAll(updates);
      notifyListeners();

      // Sync to Supabase if online
      if (SupabaseService.isOnline && _userId != null) {
        final roleStr = _userProfile!['role'] ?? '';
        final dbUpdates = _mapProfileToDb({..._userProfile!, ...updates}, roleStr);
        SupabaseService.updateUserProfile(_userId!, dbUpdates);
      }
    }
  }

  /// Set profile image path (local) + upload to Supabase
  void setProfileImagePath(String path) {
    _profileImagePath = path;
    notifyListeners();
  }

  /// Logout
  Future<void> logout() async {
    if (SupabaseService.isOnline) {
      await SupabaseService.logout();
    }
    _userId = null;
    _selectedRole = null;
    _userProfile = null;
    _profileImagePath = null;
    notifyListeners();
  }

  /// Load user profile from Supabase
  Future<void> _loadUserProfile() async {
    if (_userId == null) return;
    try {
      final profile = await SupabaseService.getUserProfile(_userId!);
      if (profile != null) {
        _userProfile = profile;
        final role = profile['role'] as String?;
        switch (role) {
          case 'umkm':
            _selectedRole = UserRole.umkm;
            break;
          case 'mahasiswa':
            _selectedRole = UserRole.mahasiswa;
            break;
          case 'masyarakat':
            _selectedRole = UserRole.masyarakat;
            break;
        }
      }
      notifyListeners();
    } catch (_) {}
  }

  void setSelectedRole(UserRole role) {
    _selectedRole = role;
    notifyListeners();
  }

  String _parseError(String message) {
    if (message.contains('invalid_credentials') || message.contains('Invalid login')) {
      return 'Email atau password salah';
    }
    if (message.contains('email_address_invalid')) {
      return 'Format email tidak valid';
    }
    if (message.contains('user_already_exists') || message.contains('already registered')) {
      return 'Email sudah digunakan';
    }
    if (message.contains('weak_password')) {
      return 'Password terlalu lemah (min 6 karakter)';
    }
    if (message.contains('too_many_requests')) {
      return 'Terlalu banyak percobaan, coba lagi nanti';
    }
    if (message.contains('email_not_confirmed')) {
      return 'Email belum dikonfirmasi. Cek inbox Anda.';
    }
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}
