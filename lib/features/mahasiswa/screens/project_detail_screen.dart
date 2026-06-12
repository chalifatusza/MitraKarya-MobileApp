import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/models/project_model.dart';
import '../../../core/models/review_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/data_provider.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../chat/screens/chat_screens.dart';

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  late ProjectModel _project;
  late List<bool> _milestoneCompleted;
  bool _isBookmarked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _project = ModalRoute.of(context)?.settings.arguments as ProjectModel? ??
        ProjectModel(
          id: 'prj_1',
          title: 'Desain Logo',
          description: 'Deskripsi proyek',
          category: 'Desain Grafis',
          umkmId: 'umkm_1',
          umkmName: 'UMKM',
          budgetMin: 500000,
          budgetMax: 1500000,
          deadline: DateTime.now().add(Duration(days: 14)),
        );
    _milestoneCompleted = _project.milestones.map((m) => m.isCompleted).toList();
  }

  double get _progress {
    if (_milestoneCompleted.isEmpty) return 0.0;
    final completed = _milestoneCompleted.where((c) => c).length;
    return completed / _milestoneCompleted.length;
  }

  void _toggleMilestone(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          _milestoneCompleted[index] ? 'Batalkan Milestone?' : 'Selesaikan Milestone?',
          style: AppTextStyles.h4,
        ),
        content: Text(
          _milestoneCompleted[index]
              ? 'Tandai "${_project.milestones[index].title}" sebagai belum selesai?'
              : 'Tandai "${_project.milestones[index].title}" sebagai selesai?',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _milestoneCompleted[index] = !_milestoneCompleted[index];
              });
              // Persist to Supabase
              final dp = Provider.of<DataProvider>(context, listen: false);
              dp.toggleMilestone(_project.id, index);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _milestoneCompleted[index]
                        ? 'Milestone selesai! ✓'
                        : 'Milestone dibatalkan',
                  ),
                  backgroundColor: _milestoneCompleted[index] ? AppColors.success : AppColors.warning,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _milestoneCompleted[index] ? AppColors.warning : AppColors.success,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(_milestoneCompleted[index] ? 'Batalkan' : 'Selesai'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.primaryDark,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(gradient: AppColors.accentGradient),
                padding: EdgeInsets.fromLTRB(20, 100, 20, 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(_project.category, style: TextStyle(fontSize: 12, color: Colors.white)),
                    ),
                    SizedBox(height: 8),
                    Text(_project.title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Text(_project.umkmName, style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.8))),
                        SizedBox(width: 12),
                        StatusBadge(status: _project.status),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info Cards
                  Row(
                    children: [
                      Expanded(child: _buildInfoCard(Icons.attach_money_rounded, 'Budget', _project.budgetRange, AppColors.success)),
                      SizedBox(width: 12),
                      Expanded(child: _buildInfoCard(Icons.calendar_today_outlined, 'Deadline', '${_project.deadline.day}/${_project.deadline.month}/${_project.deadline.year}', AppColors.warning)),
                      SizedBox(width: 12),
                      Expanded(child: _buildInfoCard(Icons.people_outline, 'Pelamar', '${_project.applicants}', AppColors.primaryAccent)),
                    ],
                  ),
                  SizedBox(height: 24),

                  // Description
                  Text('Deskripsi Proyek', style: AppTextStyles.h4),
                  SizedBox(height: 8),
                  Text(_project.description, style: AppTextStyles.bodyMedium.copyWith(height: 1.6)),
                  SizedBox(height: 24),

                  // Required Skills
                  Text('Skill yang Dibutuhkan', style: AppTextStyles.h4),
                  SizedBox(height: 12),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: _project.requiredSkills.map((s) => Container(
                      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(10)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.code_rounded, size: 16, color: AppColors.primaryDark),
                          SizedBox(width: 6),
                          Text(s, style: AppTextStyles.labelMedium.copyWith(color: AppColors.primaryDark)),
                        ],
                      ),
                    )).toList(),
                  ),
                  SizedBox(height: 24),

                  // Milestones — now interactive!
                  if (_project.milestones.isNotEmpty) ...[
                    Row(
                      children: [
                        Text('Milestone Proyek', style: AppTextStyles.h4),
                        Spacer(),
                        Text(
                          '${_milestoneCompleted.where((c) => c).length}/${_milestoneCompleted.length}',
                          style: AppTextStyles.labelMedium.copyWith(color: AppColors.primaryAccent),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _progress,
                        backgroundColor: AppColors.divider,
                        valueColor: AlwaysStoppedAnimation(_progress == 1.0 ? AppColors.success : AppColors.primaryAccent),
                        minHeight: 6,
                      ),
                    ),
                    SizedBox(height: 12),
                    ...List.generate(_project.milestones.length, (i) => _buildMilestoneItem(i)),
                    SizedBox(height: 16),
                  ],

                  // UMKM Info
                  Text('Tentang UMKM', style: AppTextStyles.h4),
                  SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.divider.withOpacity(0.5)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.primarySurface,
                          child: Text(_project.umkmName[0], style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryDark, fontSize: 18)),
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_project.umkmName, style: AppTextStyles.labelLarge),
                              SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(Icons.location_on_outlined, size: 14, color: AppColors.textTertiary),
                                  SizedBox(width: 4),
                                  Text(_project.location, style: AppTextStyles.caption),
                                ],
                              ),
                            ],
                          ),
                        ),
                        RatingWidget(rating: 4.8, size: 14),
                      ],
                    ),
                  ),
                  SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Builder(
        builder: (context) {
          final auth = Provider.of<AuthProvider>(context, listen: false);
          final isOwner = auth.userId == _project.umkmId;
          final isUmkm = auth.selectedRole == UserRole.umkm;

          // Determine chat target: UMKM chats with mahasiswa, mahasiswa chats with UMKM
          final chatTargetId = isOwner ? (_project.mahasiswaId ?? '') : _project.umkmId;
          final chatTargetName = isOwner ? (_project.mahasiswaName ?? 'Mahasiswa') : _project.umkmName;
          final canChat = chatTargetId.isNotEmpty;

          return Container(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 32),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: Offset(0, -5))],
            ),
            child: Row(
              children: [
                // Bookmark (only for mahasiswa)
                if (!isOwner) ...[
                  GestureDetector(
                    onTap: () {
                      setState(() => _isBookmarked = !_isBookmarked);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(_isBookmarked ? 'Proyek disimpan ✓' : 'Proyek dihapus dari simpan'),
                          behavior: SnackBarBehavior.floating,
                          duration: Duration(seconds: 1),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      );
                    },
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: _isBookmarked ? AppColors.primaryAccent : AppColors.divider),
                        borderRadius: BorderRadius.circular(12),
                        color: _isBookmarked ? AppColors.primarySurface : Colors.transparent,
                      ),
                      child: Icon(
                        _isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                        color: AppColors.primaryAccent,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                ],
                // Chat button (adapts to role)
                if (canChat)
                  GestureDetector(
                    onTap: () async {
                      final dp = Provider.of<DataProvider>(context, listen: false);
                      final chatId = await dp.startNewChat(
                        participantId: chatTargetId,
                        participantName: chatTargetName,
                        currentUserId: auth.userId,
                      );
                      if (!mounted) return;
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => ChatDetailScreen(conversation: ChatConversation(
                          id: chatId,
                          participantId: chatTargetId,
                          participantName: chatTargetName,
                        )),
                      ));
                    },
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.divider),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.chat_bubble_outline_rounded, color: AppColors.primaryAccent),
                    ),
                  ),
                if (canChat) SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(isOwner, isUmkm),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Role-based action button
  Widget _buildActionButton(bool isOwner, bool isUmkm) {
    // UMKM owner always sees "Cek Progress"
    if (isOwner || isUmkm) {
      return GradientButton(
        text: 'Cek Progress',
        icon: Icons.analytics_rounded,
        onPressed: () => _showProgressSheet(),
      );
    }
    // Mahasiswa: Apply (open) or Lihat Progress (in_progress/completed)
    if (_project.status == 'open') {
      return GradientButton(
        text: 'Apply Proyek',
        icon: Icons.send_rounded,
        onPressed: () => _showApplyDialog(context, _project),
      );
    }
    return GradientButton(
      text: 'Lihat Progress',
      icon: Icons.visibility_rounded,
      onPressed: () => _showProgressSheet(),
    );
  }

  void _showProgressSheet() {
    final completed = _milestoneCompleted.where((c) => c).length;
    final total = _milestoneCompleted.length;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
          SizedBox(height: 20),
          Text('Progress Proyek', style: AppTextStyles.h3),
          SizedBox(height: 16),
          if (total > 0) ...[
            Row(children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: AppColors.divider,
                    valueColor: AlwaysStoppedAnimation(_progress == 1.0 ? AppColors.success : AppColors.primaryAccent),
                    minHeight: 10,
                  ),
                ),
              ),
              SizedBox(width: 12),
              Text('${(100 * _progress).toInt()}%', style: AppTextStyles.h4.copyWith(color: AppColors.primaryAccent)),
            ]),
            SizedBox(height: 12),
            Text('$completed dari $total milestone selesai', style: AppTextStyles.bodyMedium),
            SizedBox(height: 16),
            ...List.generate(total, (i) => Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Icon(_milestoneCompleted[i] ? Icons.check_circle : Icons.radio_button_unchecked, color: _milestoneCompleted[i] ? AppColors.success : AppColors.textTertiary, size: 20),
                SizedBox(width: 10),
                Expanded(child: Text(_project.milestones[i].title, style: AppTextStyles.bodyMedium.copyWith(decoration: _milestoneCompleted[i] ? TextDecoration.lineThrough : null, color: _milestoneCompleted[i] ? AppColors.textTertiary : AppColors.textPrimary))),
              ]),
            )),
          ] else
            Text('Belum ada milestone yang ditetapkan untuk proyek ini.', style: AppTextStyles.bodySmall),
          SizedBox(height: 16),
        ]),
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          SizedBox(height: 6),
          Text(value, style: AppTextStyles.labelMedium.copyWith(color: color, fontSize: 11), textAlign: TextAlign.center),
          SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }

  Widget _buildMilestoneItem(int index) {
    final milestone = _project.milestones[index];
    final isCompleted = _milestoneCompleted[index];

    return GestureDetector(
      onTap: () => _toggleMilestone(index),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        margin: EdgeInsets.only(bottom: 8),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isCompleted ? AppColors.successLight.withOpacity(0.3) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isCompleted ? AppColors.success.withOpacity(0.3) : AppColors.divider.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: Duration(milliseconds: 300),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isCompleted ? AppColors.success : AppColors.divider,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: isCompleted
                    ? Icon(Icons.check, color: Colors.white, size: 16)
                    : Text('${milestone.order}', style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary)),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                milestone.title,
                style: AppTextStyles.bodyMedium.copyWith(
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                  color: isCompleted ? AppColors.textTertiary : AppColors.textPrimary,
                ),
              ),
            ),
            Icon(
              isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isCompleted ? AppColors.success : AppColors.textTertiary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _showApplyDialog(BuildContext context, ProjectModel project) {
    final proposalCtrl = TextEditingController();
    final budgetCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
                SizedBox(height: 20),
                Text('Apply Proyek', style: AppTextStyles.h3),
                SizedBox(height: 4),
                Text(project.title, style: AppTextStyles.bodySmall),
                SizedBox(height: 20),
                TextFormField(
                  controller: proposalCtrl,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Proposal / Cover Letter',
                    hintText: 'Jelaskan mengapa Anda cocok untuk proyek ini...',
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: AppColors.surfaceVariant,
                  ),
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: budgetCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Penawaran Budget (Rp)',
                    hintText: 'Masukkan penawaran Anda',
                    filled: true,
                    fillColor: AppColors.surfaceVariant,
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                ),
                SizedBox(height: 24),
                GradientButton(
                  text: 'Kirim Lamaran',
                  icon: Icons.send_rounded,
                  onPressed: () async {
                    if (proposalCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Tulis proposal terlebih dahulu'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating),
                      );
                      return;
                    }

                    final auth = Provider.of<AuthProvider>(context, listen: false);
                    final dp = Provider.of<DataProvider>(context, listen: false);

                    Navigator.pop(ctx);

                    await dp.applyToProject(
                      project.id,
                      auth.userId ?? '',
                      proposal: proposalCtrl.text.trim(),
                      mahasiswaName: auth.userProfile?['name'] ?? 'Mahasiswa',
                    );

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Lamaran berhasil dikirim! 🎉'),
                          backgroundColor: AppColors.success,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      );
                    }
                  },
                ),
                SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }
}
