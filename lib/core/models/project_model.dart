class ProjectModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String umkmId;
  final String umkmName;
  final String umkmImage;
  final String? mahasiswaId;
  final String? mahasiswaName;
  final double budgetMin;
  final double budgetMax;
  final DateTime deadline;
  final List<String> requiredSkills;
  final String status; // draft, open, in_progress, completed, cancelled
  final String location;
  final int applicants;
  final List<MilestoneModel> milestones;
  final DateTime createdAt;

  ProjectModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.umkmId,
    required this.umkmName,
    this.umkmImage = '',
    this.mahasiswaId,
    this.mahasiswaName,
    required this.budgetMin,
    required this.budgetMax,
    required this.deadline,
    this.requiredSkills = const [],
    this.status = 'open',
    this.location = '',
    this.applicants = 0,
    this.milestones = const [],
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String get budgetRange {
    final minStr = _formatCurrency(budgetMin);
    final maxStr = _formatCurrency(budgetMax);
    return 'Rp $minStr - Rp $maxStr';
  }

  String get statusLabel {
    switch (status) {
      case 'draft':
        return 'Draft';
      case 'open':
        return 'Terbuka';
      case 'in_progress':
        return 'Berjalan';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  static String _formatCurrency(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}jt';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}rb';
    }
    return amount.toStringAsFixed(0);
  }
}

class MilestoneModel {
  final String id;
  final String title;
  final String description;
  final int order;
  final bool isCompleted;
  final DateTime? completedAt;
  final String? deliverableUrl;

  MilestoneModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.order,
    this.isCompleted = false,
    this.completedAt,
    this.deliverableUrl,
  });
}
