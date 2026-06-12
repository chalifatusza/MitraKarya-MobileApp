class ReviewModel {
  final String id;
  final String reviewerId;
  final String reviewerName;
  final String reviewerImage;
  final String targetId;
  final String projectId;
  final String projectTitle;
  final double rating;
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.reviewerId,
    required this.reviewerName,
    this.reviewerImage = '',
    required this.targetId,
    this.projectId = '',
    this.projectTitle = '',
    required this.rating,
    required this.comment,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

class MessageModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final String type; // text, image, file
  final bool isRead;
  final DateTime sentAt;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    this.type = 'text',
    this.isRead = false,
    DateTime? sentAt,
  }) : sentAt = sentAt ?? DateTime.now();
}

class ChatConversation {
  final String id;
  final String participantId;
  final String participantName;
  final String participantImage;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final bool isOnline;

  ChatConversation({
    required this.id,
    required this.participantId,
    required this.participantName,
    this.participantImage = '',
    this.lastMessage = '',
    DateTime? lastMessageTime,
    this.unreadCount = 0,
    this.isOnline = false,
  }) : lastMessageTime = lastMessageTime ?? DateTime.now();
}

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String type; // project, chat, review, system
  final String? targetId;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.targetId,
    this.isRead = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

class EStatementModel {
  final String id;
  final String mahasiswaId;
  final String mahasiswaName;
  final String period; // "Maret 2026"
  final List<EStatementProject> projects;
  final List<String> skillsGained;
  final double totalEarnings;
  final double averageRating;
  final DateTime generatedAt;

  EStatementModel({
    required this.id,
    required this.mahasiswaId,
    required this.mahasiswaName,
    required this.period,
    this.projects = const [],
    this.skillsGained = const [],
    this.totalEarnings = 0,
    this.averageRating = 0,
    DateTime? generatedAt,
  }) : generatedAt = generatedAt ?? DateTime.now();
}

class EStatementProject {
  final String projectTitle;
  final String umkmName;
  final String category;
  final DateTime completedAt;
  final double rating;
  final List<String> skillsUsed;

  EStatementProject({
    required this.projectTitle,
    required this.umkmName,
    required this.category,
    required this.completedAt,
    this.rating = 0,
    this.skillsUsed = const [],
  });
}

class FriendRequest {
  final String id;
  final String senderId;
  final String senderName;
  final String senderImage;
  final String senderRole; // umkm, mahasiswa, masyarakat
  final String receiverId;
  final String status; // pending, accepted, rejected
  final DateTime createdAt;

  FriendRequest({
    required this.id,
    required this.senderId,
    required this.senderName,
    this.senderImage = '',
    this.senderRole = '',
    required this.receiverId,
    this.status = 'pending',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  FriendRequest copyWith({String? status}) => FriendRequest(
    id: id, senderId: senderId, senderName: senderName,
    senderImage: senderImage, senderRole: senderRole,
    receiverId: receiverId, status: status ?? this.status,
    createdAt: createdAt,
  );
}

class Friendship {
  final String id;
  final String userAId;
  final String userAName;
  final String userBId;
  final String userBName;
  final DateTime friendSince;

  Friendship({
    required this.id,
    required this.userAId,
    required this.userAName,
    required this.userBId,
    required this.userBName,
    DateTime? friendSince,
  }) : friendSince = friendSince ?? DateTime.now();
}

class ProjectApplication {
  final String id;
  final String projectId;
  final String mahasiswaId;
  final String mahasiswaName;
  final String proposal;
  final String status; // pending, accepted, rejected
  final DateTime createdAt;

  ProjectApplication({
    required this.id,
    required this.projectId,
    required this.mahasiswaId,
    required this.mahasiswaName,
    this.proposal = '',
    this.status = 'pending',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  ProjectApplication copyWith({String? status}) => ProjectApplication(
    id: id, projectId: projectId, mahasiswaId: mahasiswaId,
    mahasiswaName: mahasiswaName, proposal: proposal,
    status: status ?? this.status, createdAt: createdAt,
  );
}
