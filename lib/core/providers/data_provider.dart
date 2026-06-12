import 'package:flutter/material.dart';
import '../models/project_model.dart';
import '../models/user_model.dart';
import '../models/review_model.dart';
import '../services/supabase_service.dart';
import '../services/mock_data_service.dart';

/// DataProvider — centralized data layer.
/// All screens read from here. All mutations go through here → Supabase + local state.
class DataProvider extends ChangeNotifier {
  // === DATA STORES ===
  List<ProjectModel> _projects = [];
  List<UmkmProfile> _umkmProfiles = [];
  List<MahasiswaProfile> _mahasiswaProfiles = [];
  List<ReviewModel> _reviews = [];
  List<NotificationModel> _notifications = [];
  List<ChatConversation> _chatConversations = [];
  List<MessageModel> _messages = [];
  /// Stores per-chat local messages for offline mode
  final Map<String, List<MessageModel>> _localChatMessages = {};
  bool _isLoading = false;
  bool _isLoaded = false;
  /// The currently logged-in user's ID (for RBAC filtering)
  String? _currentUserId;
  String? get currentUserId => _currentUserId;

  // === GETTERS ===
  List<ProjectModel> get projects => _projects;
  List<UmkmProfile> get umkmProfiles => _umkmProfiles;
  List<MahasiswaProfile> get mahasiswaProfiles => _mahasiswaProfiles;
  List<ReviewModel> get reviews => _reviews;
  List<NotificationModel> get notifications => _notifications;
  List<ChatConversation> get chatConversations => _chatConversations;
  List<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isLoaded => _isLoaded;

  // Filtered getters
  List<ProjectModel> get openProjects => _projects.where((p) => p.status == 'open').toList();
  List<ProjectModel> get inProgressProjects => _projects.where((p) => p.status == 'in_progress').toList();
  List<ProjectModel> get completedProjects => _projects.where((p) => p.status == 'completed').toList();
  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;

  double get averageRating {
    if (_reviews.isEmpty) return 0.0;
    return _reviews.map((r) => r.rating).reduce((a, b) => a + b) / _reviews.length;
  }

  double get totalEarnings {
    return completedProjects.fold<double>(0, (sum, p) => sum + p.budgetMin);
  }

  // ==================== LOAD ALL DATA ====================

  Future<void> loadAll({String? userId}) async {
    if (_isLoading) return;
    _currentUserId = userId;
    _isLoading = true;
    notifyListeners();

    try {
      if (SupabaseService.isOnline) {
        // Each load is individually error-safe so one missing table
        // doesn't block the rest of the data from loading
        await Future.wait([
          _safeLoad(() => _loadProjectsFromDb()),
          _safeLoad(() => _loadUsersFromDb()),
          _safeLoad(() => _loadReviewsFromDb()),
          _safeLoad(() => _loadNotificationsFromDb(userId)),
          _safeLoad(() => _loadChatsFromDb(userId)),
          _safeLoad(() => _loadFriendRequestsFromDb(userId)),
          _safeLoad(() => _loadFriendshipsFromDb(userId)),
        ]);
        // Applications depend on projects being loaded first
        await _loadApplicationsFromDb();
      } else {
        _loadFromMock();
      }
      _isLoaded = true;
    } catch (e) {
      _loadFromMock();
      _isLoaded = true;
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Wraps a DB loader in try-catch so it never throws
  Future<void> _safeLoad(Future<void> Function() loader) async {
    try { await loader(); } catch (_) {}
  }

  void _loadFromMock() {
    _projects = List.from(MockDataService.projects);
    _umkmProfiles = List.from(MockDataService.umkmProfiles);
    _mahasiswaProfiles = List.from(MockDataService.mahasiswaProfiles);
    _reviews = List.from(MockDataService.reviews);
    _notifications = MockDataService.notifications.map((n) => NotificationModel(
      id: n.id, title: n.title, body: n.body, type: n.type,
      targetId: n.targetId, isRead: n.isRead, createdAt: n.createdAt,
    )).toList();
    _chatConversations = MockDataService.chatConversations.map((c) => ChatConversation(
      id: c.id, participantId: c.participantId, participantName: c.participantName,
      lastMessage: c.lastMessage, lastMessageTime: c.lastMessageTime,
      unreadCount: c.unreadCount, isOnline: c.isOnline,
    )).toList();
    _friendRequests = List.from(MockDataService.friendRequests);
    _friendships = List.from(MockDataService.friendships);
  }

  // ==================== DB LOADERS ====================

  Future<void> _loadProjectsFromDb() async {
    final rows = await SupabaseService.getProjects();
    _projects = rows.map((r) => ProjectModel(
      id: r['id'] ?? '',
      title: r['title'] ?? '',
      description: r['description'] ?? '',
      category: r['category'] ?? '',
      umkmId: r['umkm_id'] ?? '',
      umkmName: r['umkm_name'] ?? '',
      umkmImage: r['umkm_image'] ?? '',
      mahasiswaId: r['mahasiswa_id'],
      mahasiswaName: r['mahasiswa_name'],
      budgetMin: (r['budget_min'] ?? 0).toDouble(),
      budgetMax: (r['budget_max'] ?? 0).toDouble(),
      deadline: DateTime.tryParse(r['deadline'] ?? '') ?? DateTime.now().add(Duration(days: 14)),
      requiredSkills: (r['required_skills'] as List?)?.cast<String>() ?? [],
      status: r['status'] ?? 'open',
      location: r['location'] ?? '',
      applicants: r['applicants'] ?? 0,
      createdAt: DateTime.tryParse(r['created_at'] ?? '') ?? DateTime.now(),
    )).toList();

    // Load milestones for each project
    for (int i = 0; i < _projects.length; i++) {
      final ms = await SupabaseService.getMilestones(_projects[i].id);
      if (ms.isNotEmpty) {
        final milestones = ms.map((m) => MilestoneModel(
          id: m['id'] ?? '',
          title: m['title'] ?? '',
          description: m['description'] ?? '',
          order: m['order'] ?? 1,
          isCompleted: m['is_completed'] ?? false,
          completedAt: m['completed_at'] != null ? DateTime.tryParse(m['completed_at']) : null,
        )).toList();
        // Reconstruct project with milestones
        final p = _projects[i];
        _projects[i] = ProjectModel(
          id: p.id, title: p.title, description: p.description, category: p.category,
          umkmId: p.umkmId, umkmName: p.umkmName, umkmImage: p.umkmImage,
          mahasiswaId: p.mahasiswaId, mahasiswaName: p.mahasiswaName,
          budgetMin: p.budgetMin, budgetMax: p.budgetMax, deadline: p.deadline,
          requiredSkills: p.requiredSkills, status: p.status, location: p.location,
          applicants: p.applicants, milestones: milestones, createdAt: p.createdAt,
        );
      }
    }
  }

  Future<void> _loadUsersFromDb() async {
    final umkmRows = await SupabaseService.getUsersByRole('umkm');
    _umkmProfiles = umkmRows.map((r) => UmkmProfile(
      id: r['id'] ?? '', name: r['name'] ?? '', email: r['email'] ?? '',
      phone: r['phone'] ?? '', profileImage: r['profile_image'] ?? '',
      rating: (r['rating'] ?? 0).toDouble(), totalReviews: r['total_reviews'] ?? 0,
      businessName: r['business_name'] ?? '', description: r['description'] ?? '',
      category: r['category'] ?? '', address: r['address'] ?? '',
      operatingHours: r['operating_hours'] ?? '08:00 - 17:00',
      totalProjects: r['total_projects'] ?? 0,
      latitude: (r['latitude'] ?? -6.2088).toDouble(),
      longitude: (r['longitude'] ?? 106.8456).toDouble(),
    )).toList();

    final mhsRows = await SupabaseService.getUsersByRole('mahasiswa');
    _mahasiswaProfiles = mhsRows.map((r) => MahasiswaProfile(
      id: r['id'] ?? '', name: r['name'] ?? '', email: r['email'] ?? '',
      phone: r['phone'] ?? '', profileImage: r['profile_image'] ?? '',
      rating: (r['rating'] ?? 0).toDouble(), totalReviews: r['total_reviews'] ?? 0,
      university: r['university'] ?? '', major: r['major'] ?? '',
      semester: r['semester'] ?? 1, bio: r['bio'] ?? '',
      skills: (r['skills'] as List?)?.cast<String>() ?? [],
      completedProjects: r['completed_projects'] ?? 0,
      totalEarnings: (r['total_earnings'] ?? 0).toDouble(),
    )).toList();
  }

  Future<void> _loadReviewsFromDb() async {
    final rows = await SupabaseService.getReviews();
    _reviews = rows.map((r) => ReviewModel(
      id: r['id'] ?? '', reviewerId: r['reviewer_id'] ?? '',
      reviewerName: r['reviewer_name'] ?? '', reviewerImage: r['reviewer_image'] ?? '',
      targetId: r['target_id'] ?? '', projectId: r['project_id'] ?? '',
      projectTitle: r['project_title'] ?? '',
      rating: (r['rating'] ?? 0).toDouble(), comment: r['comment'] ?? '',
      createdAt: DateTime.tryParse(r['created_at'] ?? '') ?? DateTime.now(),
    )).toList();
  }

  Future<void> _loadNotificationsFromDb(String? userId) async {
    if (userId == null) return;
    final rows = await SupabaseService.getNotifications(userId);
    _notifications = rows.map((r) => NotificationModel(
      id: r['id'] ?? '', title: r['title'] ?? '', body: r['body'] ?? '',
      type: r['type'] ?? 'system', targetId: r['target_id'],
      isRead: r['is_read'] ?? false,
      createdAt: DateTime.tryParse(r['created_at'] ?? '') ?? DateTime.now(),
    )).toList();
  }

  Future<void> _loadChatsFromDb(String? userId) async {
    if (userId == null) return;
    final rows = await SupabaseService.getChats(userId);
    _chatConversations = rows.map((r) {
      final isA = r['participant_a'] == userId;
      final participantId = isA ? r['participant_b'] ?? '' : r['participant_a'] ?? '';
      // Resolve participant name from loaded profiles
      String participantName = '';
      for (final u in _umkmProfiles) {
        if (u.id == participantId) { participantName = u.name; break; }
      }
      if (participantName.isEmpty) {
        for (final u in _mahasiswaProfiles) {
          if (u.id == participantId) { participantName = u.name; break; }
        }
      }
      return ChatConversation(
        id: (r['id'] ?? '').toString(),
        participantId: participantId,
        participantName: participantName.isNotEmpty ? participantName : 'User',
        lastMessage: r['last_message'] ?? '',
        lastMessageTime: DateTime.tryParse(r['last_message_time'] ?? '') ?? DateTime.now(),
      );
    }).toList();
  }

  // ==================== MUTATIONS ====================

  /// Add a review (persists to Supabase + updates local state)
  Future<void> addReview({
    required String reviewerId,
    required String reviewerName,
    required String targetId,
    required double rating,
    required String comment,
    String projectId = '',
    String projectTitle = '',
  }) async {
    final newReview = ReviewModel(
      id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
      reviewerId: reviewerId, reviewerName: reviewerName,
      targetId: targetId, projectId: projectId, projectTitle: projectTitle,
      rating: rating, comment: comment, createdAt: DateTime.now(),
    );
    _reviews.insert(0, newReview);
    notifyListeners();

    if (SupabaseService.isOnline) {
      await SupabaseService.addReview({
        'reviewer_id': reviewerId, 'reviewer_name': reviewerName,
        'target_id': targetId, 'project_id': projectId.isNotEmpty ? projectId : null,
        'project_title': projectTitle, 'rating': rating, 'comment': comment,
      });
    }
  }

  /// Create a project (with milestones)
  Future<void> createProject(Map<String, dynamic> data) async {
    // Extract milestones before sending to Supabase (separate table)
    final rawMilestones = data.remove('milestones') as List? ?? [];
    final id = await SupabaseService.createProject(data);

    // Build milestone models from form data
    final milestones = <MilestoneModel>[];
    for (int i = 0; i < rawMilestones.length; i++) {
      final m = rawMilestones[i];
      final msId = 'ms_${DateTime.now().millisecondsSinceEpoch}_$i';
      milestones.add(MilestoneModel(
        id: msId,
        title: m['title'] ?? '',
        description: m['description'] ?? '',
        order: i + 1,
      ));
      // Persist milestone to Supabase
      if (SupabaseService.isOnline) {
        await SupabaseService.createMilestone({
          'project_id': id,
          'title': m['title'] ?? '',
          'description': m['description'] ?? '',
          'order': i + 1,
          'is_completed': false,
        });
      }
    }

    final newProject = ProjectModel(
      id: id, title: data['title'] ?? '', description: data['description'] ?? '',
      category: data['category'] ?? '', umkmId: data['umkm_id'] ?? '',
      umkmName: data['umkm_name'] ?? '',
      budgetMin: (data['budget_min'] ?? 0).toDouble(),
      budgetMax: (data['budget_max'] ?? 0).toDouble(),
      deadline: DateTime.tryParse(data['deadline'] ?? '') ?? DateTime.now().add(Duration(days: 14)),
      requiredSkills: (data['required_skills'] as List?)?.cast<String>() ?? [],
      status: 'open', location: data['location'] ?? '',
      milestones: milestones,
    );
    _projects.insert(0, newProject);
    notifyListeners();
  }

  // ==================== APPLICATIONS ====================

  List<ProjectApplication> _applications = [];
  List<ProjectApplication> get applications => _applications;

  List<ProjectApplication> getApplicationsForProject(String projectId) =>
      _applications.where((a) => a.projectId == projectId).toList();

  List<ProjectApplication> getApplicationsByMahasiswa(String mahasiswaId) =>
      _applications.where((a) => a.mahasiswaId == mahasiswaId).toList();

  bool hasApplied(String projectId, String mahasiswaId) =>
      _applications.any((a) => a.projectId == projectId && a.mahasiswaId == mahasiswaId);

  /// Apply to a project (with notification to UMKM)
  Future<void> applyToProject(String projectId, String mahasiswaId, {String proposal = '', String mahasiswaName = ''}) async {
    if (hasApplied(projectId, mahasiswaId)) return;

    final appId = 'app_${DateTime.now().millisecondsSinceEpoch}';
    _applications.add(ProjectApplication(
      id: appId, projectId: projectId,
      mahasiswaId: mahasiswaId, mahasiswaName: mahasiswaName,
      proposal: proposal,
    ));

    // Update local applicant count
    final idx = _projects.indexWhere((p) => p.id == projectId);
    if (idx >= 0) {
      final p = _projects[idx];
      _projects[idx] = ProjectModel(
        id: p.id, title: p.title, description: p.description, category: p.category,
        umkmId: p.umkmId, umkmName: p.umkmName, mahasiswaId: p.mahasiswaId,
        mahasiswaName: p.mahasiswaName, budgetMin: p.budgetMin, budgetMax: p.budgetMax,
        deadline: p.deadline, requiredSkills: p.requiredSkills, status: p.status,
        location: p.location, applicants: p.applicants + 1,
        milestones: p.milestones, createdAt: p.createdAt,
      );
      // Send notification to UMKM
      _pushNotification(
        userId: p.umkmId,
        title: 'Lamaran Baru 📋',
        body: '$mahasiswaName melamar proyek "${p.title}"',
        type: 'project',
        targetId: projectId,
      );
    }
    notifyListeners();

    if (SupabaseService.isOnline) {
      await SupabaseService.applyToProject(
        projectId: projectId, mahasiswaId: mahasiswaId, proposal: proposal,
      );
    }
  }

  /// Accept an application (assign mahasiswa to project)
  void acceptApplication(String applicationId) {
    final aIdx = _applications.indexWhere((a) => a.id == applicationId);
    if (aIdx < 0) return;
    final app = _applications[aIdx];
    _applications[aIdx] = app.copyWith(status: 'accepted');

    // Update project: assign mahasiswa + change status to in_progress
    final pIdx = _projects.indexWhere((p) => p.id == app.projectId);
    if (pIdx >= 0) {
      final p = _projects[pIdx];
      _projects[pIdx] = ProjectModel(
        id: p.id, title: p.title, description: p.description, category: p.category,
        umkmId: p.umkmId, umkmName: p.umkmName, mahasiswaId: app.mahasiswaId,
        mahasiswaName: app.mahasiswaName, budgetMin: p.budgetMin, budgetMax: p.budgetMax,
        deadline: p.deadline, requiredSkills: p.requiredSkills, status: 'in_progress',
        location: p.location, applicants: p.applicants,
        milestones: p.milestones, createdAt: p.createdAt,
      );
      // Reject other pending applications
      for (int i = 0; i < _applications.length; i++) {
        if (_applications[i].projectId == app.projectId && _applications[i].id != applicationId && _applications[i].status == 'pending') {
          _applications[i] = _applications[i].copyWith(status: 'rejected');
        }
      }
      // Notify mahasiswa
      _pushNotification(
        userId: app.mahasiswaId,
        title: 'Lamaran Diterima! 🎉',
        body: 'Anda diterima di proyek "${p.title}"',
        type: 'project',
        targetId: app.projectId,
      );
      // Persist
      if (SupabaseService.isOnline) {
        SupabaseService.updateApplicationStatus(applicationId, 'accepted');
        SupabaseService.updateProject(p.id, {
          'mahasiswa_id': app.mahasiswaId,
          'mahasiswa_name': app.mahasiswaName,
          'status': 'in_progress',
        });
      }
    }
    notifyListeners();
  }

  /// Reject an application
  void rejectApplication(String applicationId) {
    final aIdx = _applications.indexWhere((a) => a.id == applicationId);
    if (aIdx < 0) return;
    final app = _applications[aIdx];
    _applications[aIdx] = app.copyWith(status: 'rejected');
    notifyListeners();

    final pIdx = _projects.indexWhere((p) => p.id == app.projectId);
    if (pIdx >= 0) {
      _pushNotification(
        userId: app.mahasiswaId,
        title: 'Lamaran Ditolak',
        body: 'Lamaran Anda di proyek "${_projects[pIdx].title}" ditolak',
        type: 'project',
        targetId: app.projectId,
      );
    }
    if (SupabaseService.isOnline) {
      SupabaseService.updateApplicationStatus(applicationId, 'rejected');
    }
  }

  /// Load applications from Supabase
  Future<void> _loadApplicationsFromDb() async {
    try {
      // Load all applications for all projects the user owns
      final allApps = <ProjectApplication>[];
      for (final p in _projects) {
        final rows = await SupabaseService.getApplicationsForProject(p.id);
        allApps.addAll(rows.map((r) => ProjectApplication(
          id: (r['id'] ?? '').toString(),
          projectId: r['project_id'] ?? '',
          mahasiswaId: r['mahasiswa_id'] ?? '',
          mahasiswaName: r['mahasiswa_name'] ?? '',
          proposal: r['proposal'] ?? '',
          status: r['status'] ?? 'pending',
          createdAt: DateTime.tryParse(r['created_at'] ?? '') ?? DateTime.now(),
        )));
      }
      _applications = allApps;
    } catch (_) {
      // Table may not exist yet — silently ignore
      _applications = [];
    }
  }

  // ==================== MILESTONE & PROJECT STATUS ====================

  /// Toggle milestone completion — auto-updates project status
  Future<void> toggleMilestone(String projectId, int milestoneIndex) async {
    final pIdx = _projects.indexWhere((p) => p.id == projectId);
    if (pIdx < 0) return;
    final p = _projects[pIdx];
    if (milestoneIndex >= p.milestones.length) return;

    final ms = p.milestones[milestoneIndex];
    final newCompleted = !ms.isCompleted;

    // Update locally
    final newMilestones = List<MilestoneModel>.from(p.milestones);
    newMilestones[milestoneIndex] = MilestoneModel(
      id: ms.id, title: ms.title, description: ms.description,
      order: ms.order, isCompleted: newCompleted,
      completedAt: newCompleted ? DateTime.now() : null,
    );

    // Check if ALL milestones are completed → auto-update status
    final allCompleted = newMilestones.isNotEmpty && newMilestones.every((m) => m.isCompleted);
    final newStatus = allCompleted ? 'completed' : (p.status == 'completed' ? 'in_progress' : p.status);

    _projects[pIdx] = ProjectModel(
      id: p.id, title: p.title, description: p.description, category: p.category,
      umkmId: p.umkmId, umkmName: p.umkmName, mahasiswaId: p.mahasiswaId,
      mahasiswaName: p.mahasiswaName, budgetMin: p.budgetMin, budgetMax: p.budgetMax,
      deadline: p.deadline, requiredSkills: p.requiredSkills, status: newStatus,
      location: p.location, applicants: p.applicants,
      milestones: newMilestones, createdAt: p.createdAt,
    );
    notifyListeners();

    if (SupabaseService.isOnline) {
      await SupabaseService.updateMilestone(ms.id, newCompleted);
      if (newStatus != p.status) {
        await SupabaseService.updateProject(p.id, {'status': newStatus});
      }
    }

    // If project just completed, notify both parties
    if (allCompleted && p.status != 'completed') {
      _pushNotification(
        userId: p.umkmId,
        title: 'Proyek Selesai! 🎉',
        body: 'Semua milestone proyek "${p.title}" telah diselesaikan',
        type: 'project', targetId: p.id,
      );
      if (p.mahasiswaId != null && p.mahasiswaId!.isNotEmpty) {
        _pushNotification(
          userId: p.mahasiswaId!,
          title: 'Proyek Selesai! 🎉',
          body: 'Semua milestone proyek "${p.title}" telah diselesaikan',
          type: 'project', targetId: p.id,
        );
      }
    }
  }

  // ==================== NOTIFICATION HELPER ====================

  /// Push a notification to a user (local + Supabase)
  /// RBAC: Only adds to local list if notification is for the current user.
  /// Always persists to Supabase so the target user sees it when they load.
  void _pushNotification({
    required String userId,
    required String title,
    required String body,
    String type = 'system',
    String? targetId,
  }) {
    final notif = NotificationModel(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}_${userId.hashCode}',
      title: title, body: body, type: type, targetId: targetId,
    );
    // RBAC: Only show in local UI if this notification is for the logged-in user
    if (userId == _currentUserId) {
      _notifications.insert(0, notif);
      notifyListeners();
    }
    // Always persist to Supabase so the target user gets it
    SupabaseService.createNotification(
      userId: userId, title: title, body: body, type: type, targetId: targetId,
    );
  }

  /// Mark notification as read
  void markNotificationRead(int index) {
    if (index < 0 || index >= _notifications.length) return;
    if (_notifications[index].isRead) return;
    final n = _notifications[index];
    _notifications[index] = NotificationModel(
      id: n.id, title: n.title, body: n.body, type: n.type,
      targetId: n.targetId, isRead: true, createdAt: n.createdAt,
    );
    notifyListeners();
    if (SupabaseService.isOnline) {
      SupabaseService.markNotificationRead(n.id);
    }
  }

  /// Mark all notifications as read
  void markAllNotificationsRead(String? userId) {
    for (int i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        final n = _notifications[i];
        _notifications[i] = NotificationModel(
          id: n.id, title: n.title, body: n.body, type: n.type,
          targetId: n.targetId, isRead: true, createdAt: n.createdAt,
        );
      }
    }
    notifyListeners();
    if (SupabaseService.isOnline && userId != null) {
      SupabaseService.markAllNotificationsRead(userId);
    }
  }

  /// Send chat message
  Future<void> sendMessage(String chatId, String senderId, String content) async {
    // Update local chat conversation
    final cIdx = _chatConversations.indexWhere((c) => c.id == chatId);
    if (cIdx >= 0) {
      final c = _chatConversations[cIdx];
      _chatConversations[cIdx] = ChatConversation(
        id: c.id, participantId: c.participantId, participantName: c.participantName,
        lastMessage: content, lastMessageTime: DateTime.now(),
        unreadCount: c.unreadCount, isOnline: c.isOnline,
      );
    }

    // Add to local messages (both global and per-chat for offline sync)
    final msg = MessageModel(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderId: senderId,
      receiverId: cIdx >= 0 ? _chatConversations[cIdx].participantId : '',
      content: content,
      sentAt: DateTime.now(),
    );
    _messages.add(msg);
    _localChatMessages.putIfAbsent(chatId, () => []).add(msg);
    notifyListeners();

    if (SupabaseService.isOnline) {
      await SupabaseService.sendMessage(chatId: chatId, senderId: senderId, content: content);
    }

    // Resolve sender name for the notification
    String senderName = 'Pengguna';
    for (final u in _umkmProfiles) {
      if (u.id == senderId) { senderName = u.name; break; }
    }
    if (senderName == 'Pengguna') {
      for (final u in _mahasiswaProfiles) {
        if (u.id == senderId) { senderName = u.name; break; }
      }
    }

    // Notify the chat participant (RBAC: only target user sees it locally)
    if (cIdx >= 0) {
      final participantId = _chatConversations[cIdx].participantId;
      _pushNotification(
        userId: participantId,
        title: 'Pesan dari $senderName 💬',
        body: content.length > 50 ? '${content.substring(0, 50)}...' : content,
        type: 'chat',
        targetId: chatId,
      );
    }
  }

  /// Load messages for a specific chat
  Future<List<MessageModel>> loadMessages(String chatId) async {
    if (SupabaseService.isOnline) {
      try {
        final rows = await SupabaseService.getMessages(chatId);
        if (rows.isNotEmpty) {
          return rows.map((r) => MessageModel(
            id: r['id'] ?? '', senderId: r['sender_id'] ?? '',
            receiverId: '', content: r['content'] ?? '',
            type: r['type'] ?? 'text', isRead: r['is_read'] ?? false,
            sentAt: DateTime.tryParse(r['sent_at'] ?? '') ?? DateTime.now(),
          )).toList();
        }
      } catch (_) {}
    }
    // Offline fallback: return locally stored messages for this chat
    return _localChatMessages[chatId] ?? [];
  }

  /// Mark chat as read
  void markChatRead(int index) {
    if (index < 0 || index >= _chatConversations.length) return;
    final c = _chatConversations[index];
    if (c.unreadCount == 0) return;
    _chatConversations[index] = ChatConversation(
      id: c.id, participantId: c.participantId, participantName: c.participantName,
      lastMessage: c.lastMessage, lastMessageTime: c.lastMessageTime,
      unreadCount: 0, isOnline: c.isOnline,
    );
    notifyListeners();
  }

  // ==================== FRIENDSHIP SYSTEM ====================

  List<FriendRequest> _friendRequests = [];
  List<Friendship> _friendships = [];

  List<FriendRequest> get friendRequests => _friendRequests;
  List<Friendship> get friendships => _friendships;

  /// Get incoming pending friend requests for a user
  List<FriendRequest> getIncomingRequests(String userId) =>
      _friendRequests.where((r) => r.receiverId == userId && r.status == 'pending').toList();

  /// Get outgoing pending friend requests from a user
  List<FriendRequest> getOutgoingRequests(String userId) =>
      _friendRequests.where((r) => r.senderId == userId && r.status == 'pending').toList();

  /// Get all friends for a user
  List<Friendship> getFriends(String userId) =>
      _friendships.where((f) => f.userAId == userId || f.userBId == userId).toList();

  /// Check if two users are friends
  bool isFriend(String userId, String otherId) =>
      _friendships.any((f) =>
        (f.userAId == userId && f.userBId == otherId) ||
        (f.userAId == otherId && f.userBId == userId));

  /// Check if a request is already pending
  bool hasPendingRequest(String fromId, String toId) =>
      _friendRequests.any((r) =>
        r.status == 'pending' &&
        ((r.senderId == fromId && r.receiverId == toId) ||
         (r.senderId == toId && r.receiverId == fromId)));

  /// Send a friend request (persists to Supabase)
  void sendFriendRequest({
    required String senderId,
    required String senderName,
    required String senderRole,
    required String receiverId,
  }) {
    if (isFriend(senderId, receiverId) || hasPendingRequest(senderId, receiverId)) return;
    final id = 'fr_${DateTime.now().millisecondsSinceEpoch}';
    _friendRequests.add(FriendRequest(
      id: id, senderId: senderId, senderName: senderName,
      senderRole: senderRole, receiverId: receiverId,
    ));
    notifyListeners();
    // Persist to Supabase
    SupabaseService.sendFriendRequest(
      senderId: senderId, senderName: senderName,
      senderRole: senderRole, receiverId: receiverId,
    );
    // Notify receiver
    _pushNotification(
      userId: receiverId,
      title: 'Permintaan Pertemanan 👋',
      body: '$senderName ingin berteman dengan Anda',
      type: 'friend',
    );
  }

  /// Accept a friend request (persists to Supabase)
  void acceptFriendRequest(String requestId) {
    final idx = _friendRequests.indexWhere((r) => r.id == requestId);
    if (idx < 0) return;
    final req = _friendRequests[idx];
    _friendRequests[idx] = req.copyWith(status: 'accepted');

    // Create friendship
    String receiverName = '';
    for (final u in _umkmProfiles) {
      if (u.id == req.receiverId) { receiverName = u.name; break; }
    }
    for (final u in _mahasiswaProfiles) {
      if (u.id == req.receiverId) { receiverName = u.name; break; }
    }
    if (receiverName.isEmpty) receiverName = 'User';

    _friendships.add(Friendship(
      id: 'fs_${DateTime.now().millisecondsSinceEpoch}',
      userAId: req.senderId, userAName: req.senderName,
      userBId: req.receiverId, userBName: receiverName,
    ));
    notifyListeners();
    // Persist to Supabase
    SupabaseService.updateFriendRequestStatus(requestId, 'accepted');
    SupabaseService.createFriendship(
      userAId: req.senderId, userAName: req.senderName,
      userBId: req.receiverId, userBName: receiverName,
    );
  }

  /// Reject a friend request (persists to Supabase)
  void rejectFriendRequest(String requestId) {
    final idx = _friendRequests.indexWhere((r) => r.id == requestId);
    if (idx < 0) return;
    _friendRequests[idx] = _friendRequests[idx].copyWith(status: 'rejected');
    notifyListeners();
    SupabaseService.updateFriendRequestStatus(requestId, 'rejected');
  }

  /// Remove a friend (persists to Supabase)
  void removeFriend(String friendshipId) {
    _friendships.removeWhere((f) => f.id == friendshipId);
    notifyListeners();
    SupabaseService.removeFriendship(friendshipId);
  }

  /// Load friend requests from Supabase
  Future<void> _loadFriendRequestsFromDb(String? userId) async {
    if (userId == null) return;
    final rows = await SupabaseService.getFriendRequests(userId);
    _friendRequests = rows.map((r) => FriendRequest(
      id: (r['id'] ?? '').toString(),
      senderId: r['sender_id'] ?? '',
      senderName: r['sender_name'] ?? '',
      senderRole: r['sender_role'] ?? '',
      receiverId: r['receiver_id'] ?? '',
      status: r['status'] ?? 'pending',
      createdAt: DateTime.tryParse(r['created_at'] ?? '') ?? DateTime.now(),
    )).toList();
  }

  /// Load friendships from Supabase
  Future<void> _loadFriendshipsFromDb(String? userId) async {
    if (userId == null) return;
    final rows = await SupabaseService.getFriendships(userId);
    _friendships = rows.map((r) => Friendship(
      id: (r['id'] ?? '').toString(),
      userAId: r['user_a_id'] ?? '',
      userAName: r['user_a_name'] ?? '',
      userBId: r['user_b_id'] ?? '',
      userBName: r['user_b_name'] ?? '',
      friendSince: DateTime.tryParse(r['friend_since'] ?? '') ?? DateTime.now(),
    )).toList();
  }

  // ==================== NEW CHAT / DELETE ====================

  /// Start a new chat conversation with a user (persists to Supabase)
  Future<String> startNewChat({
    required String participantId,
    required String participantName,
    String? currentUserId,
  }) async {
    // Check if conversation already exists locally
    final existing = _chatConversations.where(
      (c) => c.participantId == participantId,
    ).toList();
    if (existing.isNotEmpty) return existing.first.id;

    // Get real ID from Supabase (or generate local fallback)
    String id;
    if (SupabaseService.isOnline && currentUserId != null) {
      id = await SupabaseService.createChat(
        participantA: currentUserId,
        participantB: participantId,
      );
    } else {
      id = 'chat_${DateTime.now().millisecondsSinceEpoch}';
    }

    _chatConversations.insert(0, ChatConversation(
      id: id,
      participantId: participantId,
      participantName: participantName,
      lastMessage: 'Percakapan baru dimulai',
      lastMessageTime: DateTime.now(),
    ));
    notifyListeners();
    return id;
  }

  /// Delete a chat conversation (persists to Supabase)
  void deleteChat(int index) {
    if (index < 0 || index >= _chatConversations.length) return;
    final chatId = _chatConversations[index].id;
    _chatConversations.removeAt(index);
    notifyListeners();
    SupabaseService.deleteChat(chatId);
  }

  // ==================== PROFILE UPDATE ====================

  /// Update UMKM profile fields
  void updateUmkmProfile(String userId, Map<String, dynamic> data) {
    final idx = _umkmProfiles.indexWhere((u) => u.id == userId);
    if (idx < 0) return;
    final old = _umkmProfiles[idx];
    _umkmProfiles[idx] = UmkmProfile(
      id: old.id,
      name: data['name'] ?? old.name,
      email: data['email'] ?? old.email,
      phone: data['phone'] ?? old.phone,
      profileImage: data['profileImage'] ?? old.profileImage,
      rating: old.rating,
      totalReviews: old.totalReviews,
      businessName: data['businessName'] ?? old.businessName,
      description: data['description'] ?? old.description,
      category: data['category'] ?? old.category,
      address: data['address'] ?? old.address,
      operatingHours: data['operatingHours'] ?? old.operatingHours,
      totalProjects: old.totalProjects,
      latitude: old.latitude,
      longitude: old.longitude,
    );
    notifyListeners();
  }

  /// Update Mahasiswa profile fields
  void updateMahasiswaProfile(String userId, Map<String, dynamic> data) {
    final idx = _mahasiswaProfiles.indexWhere((u) => u.id == userId);
    if (idx < 0) return;
    final old = _mahasiswaProfiles[idx];
    _mahasiswaProfiles[idx] = MahasiswaProfile(
      id: old.id,
      name: data['name'] ?? old.name,
      email: data['email'] ?? old.email,
      phone: data['phone'] ?? old.phone,
      profileImage: data['profileImage'] ?? old.profileImage,
      rating: old.rating,
      totalReviews: old.totalReviews,
      university: data['university'] ?? old.university,
      major: data['major'] ?? old.major,
      semester: data['semester'] ?? old.semester,
      bio: data['bio'] ?? old.bio,
      skills: data['skills'] != null ? List<String>.from(data['skills']) : old.skills,
      completedProjects: old.completedProjects,
      totalEarnings: old.totalEarnings,
    );
    notifyListeners();
  }

  /// Refresh all data
  Future<void> refresh({String? userId}) async {
    _isLoaded = false;
    await loadAll(userId: userId);
  }
}
