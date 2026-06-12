import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../models/project_model.dart';
import '../models/review_model.dart';
import 'mock_data_service.dart';

/// SupabaseService — fully online backend for auth, database, and storage.
/// Falls back to MockDataService when Supabase is not available.
class SupabaseService {
  SupabaseService._();

  static bool _isInitialized = false;

  /// Check if Supabase is properly initialized
  static bool get isOnline => _isInitialized;

  /// Initialize Supabase (call from main.dart)
  static Future<void> initialize({
    required String url,
    required String anonKey,
  }) async {
    try {
      await Supabase.initialize(url: url, anonKey: anonKey);
      _isInitialized = true;
    } catch (e) {
      _isInitialized = false;
    }
  }

  static SupabaseClient? get _client =>
      _isInitialized ? Supabase.instance.client : null;

  // ==================== AUTH ====================

  /// Login with email & password
  static Future<Map<String, dynamic>?> loginWithEmail(
      String email, String password) async {
    if (!_isInitialized) return null;
    final response = await _client!.auth.signInWithPassword(
      email: email,
      password: password,
    );
    if (response.user != null) {
      return {
        'uid': response.user!.id,
        'email': response.user!.email,
      };
    }
    return null;
  }

  /// Register with email & password
  static Future<Map<String, dynamic>?> registerWithEmail(
      String email, String password) async {
    if (!_isInitialized) return null;
    final response = await _client!.auth.signUp(
      email: email,
      password: password,
    );
    if (response.user != null) {
      return {
        'uid': response.user!.id,
        'email': response.user!.email,
      };
    }
    return null;
  }

  /// Reset password via email
  static Future<void> resetPassword(String email) async {
    if (!_isInitialized) {
      await Future.delayed(Duration(seconds: 1));
      return;
    }
    await _client!.auth.resetPasswordForEmail(email);
  }

  /// Update password
  static Future<void> updatePassword(String newPassword) async {
    if (!_isInitialized) return;
    await _client!.auth.updateUser(UserAttributes(password: newPassword));
  }

  /// Logout
  static Future<void> logout() async {
    if (!_isInitialized) return;
    await _client!.auth.signOut();
  }

  /// Get current user id
  static String? get currentUserId =>
      _isInitialized ? _client!.auth.currentUser?.id : null;

  // ==================== USER PROFILES ====================

  /// Save user profile (upsert)
  static Future<void> saveUserProfile({
    required String uid,
    required String role,
    required Map<String, dynamic> data,
  }) async {
    if (!_isInitialized) return;
    data['id'] = uid;
    data['role'] = role;
    data['created_at'] = DateTime.now().toIso8601String();
    data['updated_at'] = DateTime.now().toIso8601String();
    await _client!.from('users').upsert(data);
  }

  /// Get user profile by ID
  static Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    if (!_isInitialized) return null;
    return await _client!.from('users').select().eq('id', uid).maybeSingle();
  }

  /// Get all users by role
  static Future<List<Map<String, dynamic>>> getUsersByRole(String role) async {
    if (!_isInitialized) return [];
    final res = await _client!.from('users').select().eq('role', role).order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  /// Update user profile
  static Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    if (!_isInitialized) return;
    data['updated_at'] = DateTime.now().toIso8601String();
    await _client!.from('users').update(data).eq('id', uid);
  }

  /// Update profile photo URL
  static Future<void> updateProfilePhoto(String uid, String photoUrl) async {
    if (!_isInitialized) return;
    await _client!.from('users').update({
      'profile_image': photoUrl,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', uid);
  }

  // ==================== PROJECTS ====================

  /// Get all projects
  static Future<List<Map<String, dynamic>>> getProjects({String? status, String? umkmId, String? mahasiswaId}) async {
    if (!_isInitialized) return [];
    var query = _client!.from('projects').select();
    if (status != null) query = query.eq('status', status);
    if (umkmId != null) query = query.eq('umkm_id', umkmId);
    if (mahasiswaId != null) query = query.eq('mahasiswa_id', mahasiswaId);
    final res = await query.order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  /// Get single project by ID
  static Future<Map<String, dynamic>?> getProject(String projectId) async {
    if (!_isInitialized) return null;
    return await _client!.from('projects').select().eq('id', projectId).maybeSingle();
  }

  /// Create project
  static Future<String> createProject(Map<String, dynamic> data) async {
    if (!_isInitialized) return 'mock_${DateTime.now().millisecondsSinceEpoch}';
    data['created_at'] = DateTime.now().toIso8601String();
    final response = await _client!.from('projects').insert(data).select('id').single();
    return response['id'].toString();
  }

  /// Update project
  static Future<void> updateProject(String projectId, Map<String, dynamic> data) async {
    if (!_isInitialized) return;
    data['updated_at'] = DateTime.now().toIso8601String();
    await _client!.from('projects').update(data).eq('id', projectId);
  }

  /// Delete project
  static Future<void> deleteProject(String projectId) async {
    if (!_isInitialized) return;
    await _client!.from('projects').delete().eq('id', projectId);
  }

  // ==================== MILESTONES ====================

  /// Get milestones for a project
  static Future<List<Map<String, dynamic>>> getMilestones(String projectId) async {
    if (!_isInitialized) return [];
    final res = await _client!.from('milestones').select().eq('project_id', projectId).order('order');
    return List<Map<String, dynamic>>.from(res);
  }

  /// Toggle milestone completion
  static Future<void> updateMilestone(String milestoneId, bool isCompleted) async {
    if (!_isInitialized) return;
    await _client!.from('milestones').update({
      'is_completed': isCompleted,
      'completed_at': isCompleted ? DateTime.now().toIso8601String() : null,
    }).eq('id', milestoneId);
  }

  /// Create milestone
  static Future<void> createMilestone(Map<String, dynamic> data) async {
    if (!_isInitialized) return;
    data['created_at'] = DateTime.now().toIso8601String();
    await _client!.from('milestones').insert(data);
  }

  // ==================== PROJECT APPLICATIONS ====================

  /// Apply to project
  static Future<void> applyToProject({
    required String projectId,
    required String mahasiswaId,
    String proposal = '',
    double budgetOffer = 0,
  }) async {
    if (!_isInitialized) return;
    await _client!.from('project_applications').insert({
      'project_id': projectId,
      'mahasiswa_id': mahasiswaId,
      'proposal': proposal,
      'budget_offer': budgetOffer,
      'status': 'pending',
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  /// Get applications for project
  static Future<List<Map<String, dynamic>>> getApplications(String projectId) async {
    if (!_isInitialized) return [];
    final res = await _client!.from('project_applications').select().eq('project_id', projectId);
    return List<Map<String, dynamic>>.from(res);
  }

  // ==================== REVIEWS ====================

  /// Get reviews for a target user
  static Future<List<Map<String, dynamic>>> getReviews({String? targetId, String? reviewerId}) async {
    if (!_isInitialized) return [];
    var query = _client!.from('reviews').select();
    if (targetId != null) query = query.eq('target_id', targetId);
    if (reviewerId != null) query = query.eq('reviewer_id', reviewerId);
    final res = await query.order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  /// Add review
  static Future<void> addReview(Map<String, dynamic> data) async {
    if (!_isInitialized) return;
    data['created_at'] = DateTime.now().toIso8601String();
    await _client!.from('reviews').insert(data);
  }

  // ==================== CHAT ====================

  /// Get chats for user
  static Future<List<Map<String, dynamic>>> getChats(String userId) async {
    if (!_isInitialized) return [];
    final res = await _client!.from('chats').select()
        .or('participant_a.eq.$userId,participant_b.eq.$userId')
        .order('last_message_time', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  /// Get messages for chat
  static Future<List<Map<String, dynamic>>> getMessages(String chatId) async {
    if (!_isInitialized) return [];
    final res = await _client!.from('messages').select().eq('chat_id', chatId).order('sent_at');
    return List<Map<String, dynamic>>.from(res);
  }

  /// Send message
  static Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
    String type = 'text',
  }) async {
    if (!_isInitialized) return;
    await _client!.from('messages').insert({
      'chat_id': chatId,
      'sender_id': senderId,
      'content': content,
      'type': type,
      'sent_at': DateTime.now().toIso8601String(),
      'is_read': false,
    });
    await _client!.from('chats').update({
      'last_message': content,
      'last_message_time': DateTime.now().toIso8601String(),
    }).eq('id', chatId);
  }

  /// Mark messages as read
  static Future<void> markMessagesRead(String chatId, String userId) async {
    if (!_isInitialized) return;
    await _client!.from('messages')
        .update({'is_read': true})
        .eq('chat_id', chatId)
        .neq('sender_id', userId);
  }

  /// Create a new chat conversation
  static Future<String> createChat({
    required String participantA,
    required String participantB,
    String lastMessage = '',
  }) async {
    if (!_isInitialized) return 'local_${DateTime.now().millisecondsSinceEpoch}';
    // Check if conversation already exists
    final existing = await _client!.from('chats').select('id')
        .or('and(participant_a.eq.$participantA,participant_b.eq.$participantB),and(participant_a.eq.$participantB,participant_b.eq.$participantA)')
        .maybeSingle();
    if (existing != null) return existing['id'].toString();

    final res = await _client!.from('chats').insert({
      'participant_a': participantA,
      'participant_b': participantB,
      'last_message': lastMessage.isEmpty ? 'Percakapan baru dimulai' : lastMessage,
      'last_message_time': DateTime.now().toIso8601String(),
      'created_at': DateTime.now().toIso8601String(),
    }).select('id').single();
    return res['id'].toString();
  }

  /// Delete a chat conversation and its messages
  static Future<void> deleteChat(String chatId) async {
    if (!_isInitialized) return;
    await _client!.from('messages').delete().eq('chat_id', chatId);
    await _client!.from('chats').delete().eq('id', chatId);
  }

  // ==================== FRIENDSHIPS ====================

  /// Get all friend requests for a user (incoming + outgoing)
  static Future<List<Map<String, dynamic>>> getFriendRequests(String userId) async {
    if (!_isInitialized) return [];
    final res = await _client!.from('friend_requests').select()
        .or('sender_id.eq.$userId,receiver_id.eq.$userId')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  /// Send a friend request
  static Future<void> sendFriendRequest({
    required String senderId,
    required String senderName,
    required String senderRole,
    required String receiverId,
  }) async {
    if (!_isInitialized) return;
    await _client!.from('friend_requests').insert({
      'sender_id': senderId,
      'sender_name': senderName,
      'sender_role': senderRole,
      'receiver_id': receiverId,
      'status': 'pending',
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  /// Update friend request status (accept/reject)
  static Future<void> updateFriendRequestStatus(String requestId, String status) async {
    if (!_isInitialized) return;
    await _client!.from('friend_requests').update({
      'status': status,
    }).eq('id', requestId);
  }

  /// Get all friendships for a user
  static Future<List<Map<String, dynamic>>> getFriendships(String userId) async {
    if (!_isInitialized) return [];
    final res = await _client!.from('friendships').select()
        .or('user_a_id.eq.$userId,user_b_id.eq.$userId')
        .order('friend_since', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  /// Create a friendship
  static Future<void> createFriendship({
    required String userAId,
    required String userAName,
    required String userBId,
    required String userBName,
  }) async {
    if (!_isInitialized) return;
    await _client!.from('friendships').insert({
      'user_a_id': userAId,
      'user_a_name': userAName,
      'user_b_id': userBId,
      'user_b_name': userBName,
      'friend_since': DateTime.now().toIso8601String(),
    });
  }

  /// Remove a friendship
  static Future<void> removeFriendship(String friendshipId) async {
    if (!_isInitialized) return;
    await _client!.from('friendships').delete().eq('id', friendshipId);
  }

  // ==================== NOTIFICATIONS ====================

  /// Get notifications for user
  static Future<List<Map<String, dynamic>>> getNotifications(String userId) async {
    if (!_isInitialized) return [];
    final res = await _client!.from('notifications').select().eq('user_id', userId).order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  /// Mark notification as read
  static Future<void> markNotificationRead(String notifId) async {
    if (!_isInitialized) return;
    await _client!.from('notifications').update({'is_read': true}).eq('id', notifId);
  }

  /// Mark all notifications as read for user
  static Future<void> markAllNotificationsRead(String userId) async {
    if (!_isInitialized) return;
    await _client!.from('notifications').update({'is_read': true}).eq('user_id', userId);
  }

  /// Create a notification for a user
  static Future<void> createNotification({
    required String userId,
    required String title,
    required String body,
    String type = 'system',
    String? targetId,
  }) async {
    if (!_isInitialized) return;
    await _client!.from('notifications').insert({
      'user_id': userId,
      'title': title,
      'body': body,
      'type': type,
      'target_id': targetId,
      'is_read': false,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // ==================== PROJECT APPLICATIONS ====================

  /// Get applications for a project
  static Future<List<Map<String, dynamic>>> getApplicationsForProject(String projectId) async {
    if (!_isInitialized) return [];
    final res = await _client!.from('project_applications').select().eq('project_id', projectId).order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  /// Get all applications by a mahasiswa
  static Future<List<Map<String, dynamic>>> getApplicationsByMahasiswa(String mahasiswaId) async {
    if (!_isInitialized) return [];
    final res = await _client!.from('project_applications').select().eq('mahasiswa_id', mahasiswaId).order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  /// Update application status
  static Future<void> updateApplicationStatus(String applicationId, String status) async {
    if (!_isInitialized) return;
    await _client!.from('project_applications').update({
      'status': status,
    }).eq('id', applicationId);
  }

  // ==================== PORTFOLIOS ====================

  /// Get portfolios for mahasiswa
  static Future<List<Map<String, dynamic>>> getPortfolios(String mahasiswaId) async {
    if (!_isInitialized) return [];
    final res = await _client!.from('portfolios').select().eq('mahasiswa_id', mahasiswaId).order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  /// Add portfolio
  static Future<void> addPortfolio(Map<String, dynamic> data) async {
    if (!_isInitialized) return;
    data['created_at'] = DateTime.now().toIso8601String();
    await _client!.from('portfolios').insert(data);
  }

  // ==================== STORAGE ====================

  /// Upload file to Supabase Storage
  static Future<String?> uploadFile({
    required String bucket,
    required String path,
    required Uint8List fileBytes,
  }) async {
    if (!_isInitialized) return null;
    await _client!.storage.from(bucket).uploadBinary(path, fileBytes);
    return _client!.storage.from(bucket).getPublicUrl(path);
  }

  // ==================== SEED DATA ====================
  /// Seed database with initial mock data (run once to populate Supabase)
  static Future<void> seedDatabase() async {
    if (!_isInitialized) return;

    // Check if data already exists
    final existingUsers = await _client!.from('users').select('id').limit(1);
    if ((existingUsers as List).isNotEmpty) return; // Already seeded

    // 1. Seed UMKM users
    for (final umkm in MockDataService.umkmProfiles) {
      await _client!.from('users').insert({
        'id': umkm.id,
        'name': umkm.name,
        'email': umkm.email,
        'phone': umkm.phone,
        'profile_image': umkm.profileImage,
        'role': 'umkm',
        'rating': umkm.rating,
        'total_reviews': umkm.totalReviews,
        'business_name': umkm.businessName,
        'description': umkm.description,
        'category': umkm.category,
        'address': umkm.address,
        'operating_hours': umkm.operatingHours,
        'latitude': umkm.latitude,
        'longitude': umkm.longitude,
        'total_projects': umkm.totalProjects,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    }

    // 2. Seed Mahasiswa users
    for (final mhs in MockDataService.mahasiswaProfiles) {
      await _client!.from('users').insert({
        'id': mhs.id,
        'name': mhs.name,
        'email': mhs.email,
        'phone': mhs.phone,
        'profile_image': mhs.profileImage,
        'role': 'mahasiswa',
        'rating': mhs.rating,
        'total_reviews': mhs.totalReviews,
        'university': mhs.university,
        'major': mhs.major,
        'semester': mhs.semester,
        'bio': mhs.bio,
        'skills': mhs.skills,
        'completed_projects': mhs.completedProjects,
        'total_earnings': mhs.totalEarnings,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    }

    // 3. Seed Projects
    for (final prj in MockDataService.projects) {
      await _client!.from('projects').insert({
        'id': prj.id,
        'title': prj.title,
        'description': prj.description,
        'category': prj.category,
        'umkm_id': prj.umkmId,
        'umkm_name': prj.umkmName,
        'mahasiswa_id': prj.mahasiswaId,
        'mahasiswa_name': prj.mahasiswaName ?? '',
        'budget_min': prj.budgetMin,
        'budget_max': prj.budgetMax,
        'deadline': prj.deadline.toIso8601String(),
        'required_skills': prj.requiredSkills,
        'status': prj.status,
        'location': prj.location,
        'applicants': prj.applicants,
        'created_at': prj.createdAt.toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      // 3b. Seed milestones for this project
      for (final ms in prj.milestones) {
        await _client!.from('milestones').insert({
          'id': ms.id,
          'project_id': prj.id,
          'title': ms.title,
          'description': ms.description,
          'order': ms.order,
          'is_completed': ms.isCompleted,
          'completed_at': ms.completedAt?.toIso8601String(),
          'created_at': DateTime.now().toIso8601String(),
        });
      }
    }

    // 4. Seed Reviews
    for (final rev in MockDataService.reviews) {
      await _client!.from('reviews').insert({
        'id': rev.id,
        'reviewer_id': rev.reviewerId,
        'reviewer_name': rev.reviewerName,
        'target_id': rev.targetId,
        'project_title': rev.projectTitle,
        'rating': rev.rating,
        'comment': rev.comment,
        'created_at': rev.createdAt.toIso8601String(),
      });
    }
  }
}
