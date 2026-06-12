import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/user_model.dart';
import '../../../core/models/review_model.dart';
import '../../../core/providers/data_provider.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../../shared/widgets/write_review_dialog.dart';

class UmkmHomeScreen extends StatefulWidget {
  const UmkmHomeScreen({super.key});

  @override
  State<UmkmHomeScreen> createState() => _UmkmHomeScreenState();
}

class _UmkmHomeScreenState extends State<UmkmHomeScreen> {
  int _currentIndex = 0;
  String _projectSearchQuery = '';
  String _talentSearchQuery = '';
  String _selectedTalentCategory = 'Semua';

  String _getUserName(AuthProvider auth) {
    return auth.userProfile?['businessName'] ?? auth.userProfile?['name'] ?? 'UMKM';
  }

  String _getUserInitial(AuthProvider auth) {
    final name = _getUserName(auth);
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }

  String _getUserCategory(AuthProvider auth) {
    return auth.userProfile?['category'] ?? 'Belum diatur';
  }

  String _getUserEmail(AuthProvider auth) {
    return auth.userProfile?['email'] ?? '';
  }

  // Dynamic stats from DataProvider
  int _activeProjectCount(DataProvider dp) => dp.projects.where((p) => p.status != 'completed').length;
  String _averageRatingStr(DataProvider dp) {
    if (dp.reviews.isEmpty) return '4.8';
    return dp.averageRating.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildDashboard(),
          _buildMyProjectsTab(),
          _buildBrowseMahasiswaTab(),
          _buildProfileTab(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: AppColors.card(context), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: Offset(0, -5))]),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.dashboard_rounded, 'Dashboard'),
                _buildNavItem(1, Icons.work_rounded, 'Proyek'),
                _buildNavItem(2, Icons.people_rounded, 'Talenta'),
                _buildNavItem(3, Icons.person_rounded, 'Profil'),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.pushNamed(context, AppConstants.umkmPostProjectRoute),
              backgroundColor: AppColors.primaryAccent,
              icon: Icon(Icons.add_rounded, color: Colors.white),
              label: Text('Posting', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
              elevation: 4,
            )
          : null,
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(color: isActive ? AppColors.primaryAccent.withOpacity(0.1) : Colors.transparent, borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isActive ? AppColors.primaryAccent : AppColors.textTertiary, size: 24),
            SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: isActive ? FontWeight.w600 : FontWeight.w400, color: isActive ? AppColors.primaryAccent : AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboard() {
    final auth = Provider.of<AuthProvider>(context);
    final businessName = _getUserName(auth);
    final dp = Provider.of<DataProvider>(context);
    final activeProjects = dp.projects.where((p) => p.status != 'completed').toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            padding: EdgeInsets.fromLTRB(20, 60, 20, 28),
            decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.vertical(bottom: Radius.circular(28))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildProfileAvatar(auth, 24),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Selamat Datang! 👋', style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.7))),
                        Text(businessName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                      ]),
                    ),
                    GestureDetector(onTap: () => Navigator.pushNamed(context, AppConstants.chatListRoute), child: Container(padding: EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)), child: Icon(Icons.chat_bubble_outline_rounded, color: Colors.white, size: 20))),
                    SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, AppConstants.notificationsRoute),
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                        child: Stack(children: [Icon(Icons.notifications_outlined, color: Colors.white, size: 22), if (dp.unreadNotificationCount > 0) Positioned(right: 0, top: 0, child: Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.error, shape: BoxShape.circle)))]),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        // Dynamic Stats
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(
              children: [
                Expanded(child: StatCard(label: 'Proyek Aktif', value: '${_activeProjectCount(dp)}', icon: Icons.work_outline_rounded, color: AppColors.primaryAccent)),
                SizedBox(width: 12),
                Expanded(child: StatCard(label: 'Total Mahasiswa', value: '${dp.mahasiswaProfiles.length}', icon: Icons.people_outline_rounded, color: AppColors.success)),
                SizedBox(width: 12),
                Expanded(child: StatCard(label: 'Rating', value: _averageRatingStr(dp), icon: Icons.star_rounded, color: AppColors.warning)),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(child: SectionHeader(title: 'Proyek Aktif', actionText: 'Lihat Semua', onAction: () => setState(() => _currentIndex = 1))),
        activeProjects.isEmpty
            ? SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(40), child: EmptyStateWidget(icon: Icons.work_outline, title: 'Belum Ada Proyek', subtitle: 'Mulai posting proyek pertama Anda')))
            : SliverList(delegate: SliverChildBuilderDelegate((context, index) => _buildProjectCard(activeProjects[index]), childCount: activeProjects.length)),
        SliverToBoxAdapter(child: SectionHeader(title: 'Talenta Terbaru', actionText: 'Lihat Semua', onAction: () => setState(() => _currentIndex = 2))),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 140,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 20),
              itemCount: dp.mahasiswaProfiles.length,
              separatorBuilder: (_, __) => SizedBox(width: 12),
              itemBuilder: (context, index) => _buildTalentMiniCard(dp.mahasiswaProfiles[index]),
            ),
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildProfileAvatar(AuthProvider auth, double radius) {
    final path = auth.profileImagePath;
    if (path != null && path.isNotEmpty) return CircleAvatar(radius: radius, backgroundImage: FileImage(File(path)));
    return CircleAvatar(radius: radius, backgroundColor: Colors.white.withOpacity(0.2), child: Text(_getUserInitial(auth), style: TextStyle(fontSize: radius * 0.8, fontWeight: FontWeight.w700, color: Colors.white)));
  }

  Widget _buildProjectCard(project) {
    final dp = Provider.of<DataProvider>(context, listen: false);
    final pendingApps = dp.getApplicationsForProject(project.id).where((a) => a.status == 'pending').length;

    // Milestone progress
    final List milestones = project.milestones as List;
    final totalMs = milestones.length;
    final completedMs = milestones.where((m) => m.isCompleted == true).length;
    final progress = totalMs > 0 ? completedMs / totalMs : 0.0;

    return GestureDetector(
      onTap: () {
        if (project.status == 'open' && pendingApps > 0) {
          _showApplicantsSheet(project);
        } else {
          Navigator.pushNamed(context, AppConstants.mahasiswaProjectDetailRoute, arguments: project);
        }
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.divider.withOpacity(0.5)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: Offset(0, 2))]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(project.title, style: AppTextStyles.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis)),
              StatusBadge(status: project.status),
            ]),
            SizedBox(height: 8),
            Text(project.description, style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            // Milestone progress bar
            if (totalMs > 0 && project.status != 'open') ...[
              SizedBox(height: 12),
              Row(children: [
                Icon(Icons.flag_rounded, size: 14, color: progress == 1.0 ? AppColors.success : AppColors.primaryAccent),
                SizedBox(width: 6),
                Text('$completedMs/$totalMs milestone', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
                SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: AppColors.divider,
                      valueColor: AlwaysStoppedAnimation(progress == 1.0 ? AppColors.success : AppColors.primaryAccent),
                      minHeight: 5,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Text('${(progress * 100).toInt()}%', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700, color: progress == 1.0 ? AppColors.success : AppColors.primaryAccent)),
              ]),
            ],
            SizedBox(height: 12),
            Row(children: [
              Icon(Icons.attach_money_rounded, size: 16, color: AppColors.success), SizedBox(width: 4),
              Text(project.budgetRange, style: AppTextStyles.labelMedium.copyWith(color: AppColors.success)),
              Spacer(),
              if (pendingApps > 0) ...[
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(10)),
                  child: Text('$pendingApps baru', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
                SizedBox(width: 8),
              ],
              Icon(Icons.people_outline, size: 16, color: AppColors.textTertiary), SizedBox(width: 4),
              Text('${project.applicants} pelamar', style: AppTextStyles.caption),
            ]),
          ],
        ),
      ),
    );
  }

  void _showApplicantsSheet(dynamic project) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Consumer<DataProvider>(
        builder: (_, dp, __) {
          final apps = dp.getApplicationsForProject(project.id);
          return Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
                SizedBox(height: 20),
                Text('Pelamar — ${project.title}', style: AppTextStyles.h3, maxLines: 1, overflow: TextOverflow.ellipsis),
                SizedBox(height: 4),
                Text('${apps.length} lamaran', style: AppTextStyles.bodySmall),
                SizedBox(height: 16),
                Flexible(
                  child: apps.isEmpty
                      ? Center(child: Text('Belum ada pelamar', style: AppTextStyles.bodySmall))
                      : ListView.separated(
                          shrinkWrap: true,
                          itemCount: apps.length,
                          separatorBuilder: (_, __) => SizedBox(height: 10),
                          itemBuilder: (_, i) {
                            final app = apps[i];
                            return Container(
                              padding: EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    CircleAvatar(radius: 18, backgroundColor: AppColors.primarySurface, child: Text(app.mahasiswaName.isNotEmpty ? app.mahasiswaName[0] : '?', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryDark))),
                                    SizedBox(width: 10),
                                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text(app.mahasiswaName, style: AppTextStyles.labelMedium),
                                      Text('Status: ${app.status.toUpperCase()}', style: AppTextStyles.caption.copyWith(color: app.status == 'accepted' ? AppColors.success : app.status == 'rejected' ? AppColors.error : AppColors.warning)),
                                    ])),
                                  ]),
                                  if (app.proposal.isNotEmpty) ...[
                                    SizedBox(height: 8),
                                    Text(app.proposal, style: AppTextStyles.bodySmall, maxLines: 3, overflow: TextOverflow.ellipsis),
                                  ],
                                  if (app.status == 'pending') ...[
                                    SizedBox(height: 10),
                                    Row(children: [
                                      Expanded(child: OutlinedButton(
                                        onPressed: () { dp.rejectApplication(app.id); },
                                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.error, side: BorderSide(color: AppColors.error)),
                                        child: Text('Tolak'),
                                      )),
                                      SizedBox(width: 10),
                                      Expanded(child: ElevatedButton(
                                        onPressed: () {
                                          dp.acceptApplication(app.id);
                                          Navigator.pop(ctx);
                                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${app.mahasiswaName} diterima! 🎉'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating));
                                        },
                                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.success, foregroundColor: Colors.white),
                                        child: Text('Terima'),
                                      )),
                                    ]),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTalentMiniCard(MahasiswaProfile mhs) {
    return GestureDetector(
      onTap: () => _showMahasiswaDetail(mhs),
      child: Container(
        width: 130,
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.divider.withOpacity(0.5))),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(radius: 22, backgroundColor: AppColors.primarySurface, child: Text(mhs.name[0], style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryDark))),
            SizedBox(height: 8),
            Text(mhs.name.split(' ')[0], style: AppTextStyles.labelMedium, textAlign: TextAlign.center, maxLines: 1),
            SizedBox(height: 2),
            Text(mhs.skills.isNotEmpty ? mhs.skills[0] : '', style: AppTextStyles.caption, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
            SizedBox(height: 4),
            RatingWidget(rating: mhs.rating, size: 12, showValue: false),
          ],
        ),
      ),
    );
  }

  void _showMahasiswaDetail(MahasiswaProfile mhs) {
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
          SizedBox(height: 20),
          CircleAvatar(radius: 36, backgroundColor: AppColors.primarySurface, child: Text(mhs.name[0], style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.primaryDark))),
          SizedBox(height: 14),
          Text(mhs.name, style: AppTextStyles.h3),
          SizedBox(height: 4),
          Text('${mhs.university} • ${mhs.major}', style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
          SizedBox(height: 6),
          Text('Semester ${mhs.semester}', style: AppTextStyles.caption),
          SizedBox(height: 8),
          RatingWidget(rating: mhs.rating, reviewCount: mhs.totalReviews),
          SizedBox(height: 16),
          if (mhs.skills.isNotEmpty) Wrap(spacing: 6, runSpacing: 6, children: mhs.skills.map((s) => CategoryChip(label: s, isSelected: true)).toList()),
          SizedBox(height: 20),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () { Navigator.pop(ctx); Navigator.pushNamed(context, AppConstants.chatListRoute); }, icon: Icon(Icons.chat_outlined), label: Text('Hubungi'))),
            SizedBox(width: 12),
            Expanded(child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Undangan terkirim ke ${mhs.name}'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))));
              },
              icon: Icon(Icons.person_add_outlined), label: Text('Undang'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryAccent, foregroundColor: Colors.white),
            )),
          ]),
          SizedBox(height: 16),
        ]),
      ),
    );
  }

  String _projectStatusFilter = 'Semua';

  Widget _buildMyProjectsTab() {
    final allProjects = Provider.of<DataProvider>(context).projects;
    final filtered = allProjects.where((p) {
      final matchesSearch = _projectSearchQuery.isEmpty ||
          p.title.toLowerCase().contains(_projectSearchQuery.toLowerCase()) ||
          p.description.toLowerCase().contains(_projectSearchQuery.toLowerCase());
      final matchesStatus = _projectStatusFilter == 'Semua' ||
          (_projectStatusFilter == 'Terbuka' && p.status == 'open') ||
          (_projectStatusFilter == 'Berjalan' && p.status == 'in_progress') ||
          (_projectStatusFilter == 'Selesai' && p.status == 'completed');
      return matchesSearch && matchesStatus;
    }).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 8), child: Text('Proyek Saya', style: AppTextStyles.h2)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: SearchBarWidget(hint: 'Cari proyek...', onChanged: (v) => setState(() => _projectSearchQuery = v), onFilterTap: () {
              showModalBottomSheet(
                context: context, backgroundColor: Colors.transparent,
                builder: (ctx) => Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
                    SizedBox(height: 20),
                    Text('Filter Proyek', style: AppTextStyles.h3),
                    SizedBox(height: 16),
                    ...['Semua', 'Terbuka', 'Berjalan', 'Selesai'].map((opt) => ListTile(
                      dense: true,
                      title: Text(opt, style: AppTextStyles.bodyMedium.copyWith(fontWeight: _projectStatusFilter == opt ? FontWeight.w700 : FontWeight.w400)),
                      leading: Icon(_projectStatusFilter == opt ? Icons.radio_button_checked : Icons.radio_button_off, color: _projectStatusFilter == opt ? AppColors.primaryAccent : AppColors.textTertiary, size: 20),
                      onTap: () { setState(() => _projectStatusFilter = opt); Navigator.pop(ctx); },
                    )),
                    SizedBox(height: 16),
                  ]),
                ),
              );
            }),
          ),
          SizedBox(height: 8),
          if (_projectStatusFilter != 'Semua')
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: GestureDetector(
                onTap: () => setState(() => _projectStatusFilter = 'Semua'),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.primaryAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('Filter: $_projectStatusFilter', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primaryAccent)),
                    SizedBox(width: 6),
                    Icon(Icons.close, size: 16, color: AppColors.primaryAccent),
                  ]),
                ),
              ),
            ),
          SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateWidget(icon: Icons.work_outline, title: _projectSearchQuery.isEmpty && _projectStatusFilter == 'Semua' ? 'Belum Ada Proyek' : 'Tidak Ditemukan', subtitle: _projectSearchQuery.isEmpty && _projectStatusFilter == 'Semua' ? 'Posting proyek pertama Anda' : 'Coba kata kunci atau filter lain', actionText: _projectSearchQuery.isEmpty && _projectStatusFilter == 'Semua' ? 'Posting Proyek' : null, onAction: _projectSearchQuery.isEmpty && _projectStatusFilter == 'Semua' ? () => Navigator.pushNamed(context, AppConstants.umkmPostProjectRoute) : null)
                : ListView.builder(padding: EdgeInsets.symmetric(horizontal: 0), itemCount: filtered.length, itemBuilder: (context, index) => _buildProjectCard(filtered[index])),
          ),
        ],
      ),
    );
  }

  Widget _buildBrowseMahasiswaTab() {
    final allMhs = Provider.of<DataProvider>(context).mahasiswaProfiles;
    final filtered = allMhs.where((mhs) {
      final matchesSearch = _talentSearchQuery.isEmpty ||
          mhs.name.toLowerCase().contains(_talentSearchQuery.toLowerCase()) ||
          mhs.skills.any((s) => s.toLowerCase().contains(_talentSearchQuery.toLowerCase())) ||
          mhs.university.toLowerCase().contains(_talentSearchQuery.toLowerCase());
      final matchesCategory = _selectedTalentCategory == 'Semua' ||
          mhs.skills.any((s) => s.toLowerCase().contains(_selectedTalentCategory.toLowerCase()));
      return matchesSearch && matchesCategory;
    }).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 8), child: Text('Cari Talenta', style: AppTextStyles.h2)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: SearchBarWidget(hint: 'Cari mahasiswa, skill...', onChanged: (v) => setState(() => _talentSearchQuery = v), onFilterTap: () {
              showModalBottomSheet(
                context: context, backgroundColor: Colors.transparent,
                builder: (ctx) => Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
                    SizedBox(height: 20),
                    Text('Filter Talenta', style: AppTextStyles.h3),
                    SizedBox(height: 16),
                    Text('Skill', style: AppTextStyles.labelLarge),
                    SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8, children: ['Semua', 'Design', 'Development', 'Marketing', 'Content'].map((c) => GestureDetector(
                      onTap: () { setState(() => _selectedTalentCategory = c); Navigator.pop(ctx); },
                      child: CategoryChip(label: c, isSelected: _selectedTalentCategory == c),
                    )).toList()),
                    SizedBox(height: 16),
                    Text('Urutkan', style: AppTextStyles.labelLarge),
                    SizedBox(height: 8),
                    ...['Rating Tertinggi', 'Proyek Terbanyak', 'Terbaru'].map((opt) => ListTile(
                      dense: true, title: Text(opt, style: AppTextStyles.bodyMedium),
                      leading: Icon(Icons.sort_rounded, color: AppColors.primaryAccent, size: 20),
                      onTap: () { Navigator.pop(ctx); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Diurutkan: $opt'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))); },
                    )),
                    SizedBox(height: 16),
                  ]),
                ),
              );
            }),
          ),
          SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 20),
              children: [
                CategoryChip(label: 'Semua', isSelected: _selectedTalentCategory == 'Semua', onTap: () => setState(() => _selectedTalentCategory = 'Semua')),
                SizedBox(width: 8),
                ...['Design', 'Development', 'Marketing', 'Content'].map((c) => Padding(padding: EdgeInsets.only(right: 8), child: CategoryChip(label: c, isSelected: _selectedTalentCategory == c, onTap: () => setState(() => _selectedTalentCategory = c)))),
              ],
            ),
          ),
          SizedBox(height: 12),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateWidget(icon: Icons.people_outline, title: 'Tidak Ditemukan', subtitle: 'Coba kata kunci atau kategori lain')
                : ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => SizedBox(height: 12),
                    itemBuilder: (context, index) => _buildMahasiswaCard(filtered[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMahasiswaCard(MahasiswaProfile mhs) {
    return GestureDetector(
      onTap: () => _showMahasiswaDetail(mhs),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.divider.withOpacity(0.5))),
        child: Row(children: [
          CircleAvatar(radius: 28, backgroundColor: AppColors.primarySurface, child: Text(mhs.name[0], style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.primaryDark))),
          SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(mhs.name, style: AppTextStyles.labelLarge),
            SizedBox(height: 2),
            Text(mhs.university, style: AppTextStyles.caption),
            SizedBox(height: 6),
            Wrap(spacing: 4, runSpacing: 4, children: mhs.skills.take(2).map((s) => Container(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(6)), child: Text(s, style: AppTextStyles.caption.copyWith(color: AppColors.primaryDark, fontSize: 10)))).toList()),
          ])),
          Column(children: [
            RatingWidget(rating: mhs.rating, size: 14),
            SizedBox(height: 4),
            Text('${mhs.completedProjects} proyek', style: AppTextStyles.caption),
          ]),
        ]),
      ),
    );
  }

  Widget _buildProfileTab() {
    final auth = Provider.of<AuthProvider>(context);
    final name = _getUserName(auth);
    final category = _getUserCategory(auth);
    final email = _getUserEmail(auth);
    final description = auth.userProfile?['description'] ?? '';
    final address = auth.userProfile?['address'] ?? '';
    final phone = auth.userProfile?['phone'] ?? '';

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(children: [
          SizedBox(height: 10),
          _buildLargeProfileAvatar(auth),
          SizedBox(height: 14),
          Text(name, style: AppTextStyles.h3),
          SizedBox(height: 4),
          Container(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(8)), child: Text(category, style: AppTextStyles.labelSmall.copyWith(color: AppColors.primaryDark))),
          SizedBox(height: 6),
          Text(email, style: AppTextStyles.bodySmall),
          SizedBox(height: 24),
          _buildProfileOption(Icons.edit_outlined, 'Edit Profil', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => _UmkmEditProfilePage()));
          }),
          _buildProfileOption(Icons.business_outlined, 'Info Bisnis', () { _showInfoDialog('Info Bisnis', ['Nama Usaha: $name', 'Kategori: $category', 'Deskripsi: ${description.isNotEmpty ? description : "Belum diisi"}']); }),
          _buildProfileOption(Icons.location_on_outlined, 'Alamat & Lokasi', () {
            _showLocationMapDialog(address, phone);
          }),
          _buildProfileOption(Icons.access_time_outlined, 'Jam Operasional', () { _showInfoDialog('Jam Operasional', ['Senin - Jumat: 08:00 - 17:00', 'Sabtu: 08:00 - 12:00', 'Minggu: Tutup']); }),
          _buildProfileOption(Icons.photo_library_outlined, 'Galeri Foto', () {
            showModalBottomSheet(
              context: context, backgroundColor: Colors.transparent,
              builder: (ctx) => Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
                  SizedBox(height: 20),
                  Text('Galeri Foto', style: AppTextStyles.h3),
                  SizedBox(height: 16),
                  SizedBox(
                    height: 100,
                    child: ListView(scrollDirection: Axis.horizontal, children: [
                      GestureDetector(
                        onTap: () async {
                          Navigator.pop(ctx);
                          final picker = ImagePicker();
                          final image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1024, imageQuality: 85);
                          if (image != null) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Foto berhasil ditambahkan! 📸'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))));
                          }
                        },
                        child: Container(width: 100, height: 100, decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.primaryAccent.withOpacity(0.3), style: BorderStyle.solid, width: 2)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_photo_alternate_outlined, color: AppColors.primaryAccent, size: 32), SizedBox(height: 4), Text('Tambah', style: AppTextStyles.caption.copyWith(color: AppColors.primaryAccent))])),
                      ),
                      SizedBox(width: 12),
                      ...List.generate(3, (i) => Container(width: 100, height: 100, margin: EdgeInsets.only(right: 12), decoration: BoxDecoration(color: [AppColors.primarySurface, AppColors.successLight, AppColors.warningLight][i], borderRadius: BorderRadius.circular(14)), child: Center(child: Icon([Icons.store_rounded, Icons.food_bank_rounded, Icons.handshake_rounded][i], size: 36, color: AppColors.primaryDark.withOpacity(0.4))))),
                    ]),
                  ),
                  SizedBox(height: 16),
                ]),
              ),
            );
          }),
          _buildProfileOption(Icons.reviews_outlined, 'Ulasan', () { Navigator.push(context, MaterialPageRoute(builder: (_) => _ReviewsPage())); }),
          Divider(height: 32),
          _buildProfileOption(Icons.people_outlined, 'Teman', () => Navigator.pushNamed(context, AppConstants.friendsRoute)),
          _buildProfileOption(Icons.chat_outlined, 'Pesan', () => Navigator.pushNamed(context, AppConstants.chatListRoute)),
          _buildProfileOption(Icons.notifications_outlined, 'Notifikasi', () => Navigator.pushNamed(context, AppConstants.notificationsRoute)),
          _buildProfileOption(Icons.settings_outlined, 'Pengaturan', () => Navigator.pushNamed(context, AppConstants.settingsRoute)),
          SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    title: Text('Keluar?', style: AppTextStyles.h4),
                    content: Text('Apakah Anda yakin ingin keluar dari akun?', style: AppTextStyles.bodyMedium),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Batal')),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          Provider.of<AuthProvider>(context, listen: false).logout();
                          Navigator.pushNamedAndRemoveUntil(context, AppConstants.loginRoute, (r) => false);
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
                        child: Text('Keluar'),
                      ),
                    ],
                  ),
                );
              },
              icon: Icon(Icons.logout_rounded, color: AppColors.error),
              label: Text('Keluar', style: TextStyle(color: AppColors.error)),
              style: OutlinedButton.styleFrom(side: BorderSide(color: AppColors.error.withOpacity(0.3)), padding: EdgeInsets.symmetric(vertical: 14)),
            ),
          ),
          SizedBox(height: 40),
        ]),
      ),
    );
  }

  Widget _buildLargeProfileAvatar(AuthProvider auth) {
    final path = auth.profileImagePath;
    return GestureDetector(
      onTap: () => _pickProfileImage(auth),
      child: Stack(
        children: [
          CircleAvatar(radius: 45, backgroundColor: AppColors.primarySurface, backgroundImage: path != null && path.isNotEmpty ? FileImage(File(path)) : null, child: path == null || path.isEmpty ? Text(_getUserInitial(auth), style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.primaryDark)) : null),
          Positioned(bottom: 0, right: 0, child: Container(padding: EdgeInsets.all(6), decoration: BoxDecoration(color: AppColors.primaryAccent, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)), child: Icon(Icons.camera_alt_rounded, color: Colors.white, size: 14))),
        ],
      ),
    );
  }

  Future<void> _pickProfileImage(AuthProvider auth) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512, imageQuality: 80);
    if (image != null) auth.setProfileImagePath(image.path);
  }

  void _showInfoDialog(String title, List<String> items) {
    showModalBottomSheet(
      context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
          SizedBox(height: 20),
          Text(title, style: AppTextStyles.h3),
          SizedBox(height: 16),
          ...items.map((item) => Padding(padding: EdgeInsets.only(bottom: 10), child: Text(item, style: AppTextStyles.bodyMedium))),
          SizedBox(height: 16),
        ]),
      ),
    );
  }

  /// Show a bottom sheet with an embedded map for the UMKM location
  void _showLocationMapDialog(String address, String phone) {
    final lat = -6.2088;
    final lng = 106.8456;
    final point = LatLng(lat, lng);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.55,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Padding(padding: EdgeInsets.only(top: 12), child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))))),
            Padding(
              padding: EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Text('Alamat & Lokasi', style: AppTextStyles.h3),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Alamat: ${address.isNotEmpty ? address : "Belum diisi"}', style: AppTextStyles.bodyMedium),
                SizedBox(height: 4),
                Text('Telepon: ${phone.isNotEmpty ? phone : "Belum diisi"}', style: AppTextStyles.bodyMedium),
              ]),
            ),
            SizedBox(height: 12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    children: [
                      FlutterMap(
                        options: MapOptions(
                          initialCenter: point,
                          initialZoom: 15.0,
                          interactionOptions: InteractionOptions(flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag),
                        ),
                        children: [
                          TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.mitrakarya.app'),
                          MarkerLayer(markers: [
                            Marker(point: point, width: 50, height: 50, child: Container(
                              padding: EdgeInsets.all(6),
                              decoration: BoxDecoration(color: AppColors.primaryAccent, borderRadius: BorderRadius.circular(10), boxShadow: [BoxShadow(color: AppColors.primaryAccent.withOpacity(0.3), blurRadius: 8)]),
                              child: Icon(Icons.store_rounded, color: Colors.white, size: 20),
                            )),
                          ]),
                        ],
                      ),
                      Positioned(
                        bottom: 8, right: 8,
                        child: GestureDetector(
                          onTap: () async {
                            final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
                            if (await canLaunchUrl(url)) await launchUrl(url, mode: LaunchMode.externalApplication);
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(color: AppColors.primaryAccent, borderRadius: BorderRadius.circular(10), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8)]),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.directions_rounded, color: Colors.white, size: 16),
                              SizedBox(width: 6),
                              Text('Google Maps', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                            ]),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileOption(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Container(padding: EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.primarySurface.withOpacity(0.5), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: AppColors.primaryDark, size: 20)),
      title: Text(title, style: AppTextStyles.bodyMedium),
      trailing: Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    );
  }
}

/// Reviews Page for UMKM
class _ReviewsPage extends StatefulWidget {
  @override
  State<_ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<_ReviewsPage> {
  List<ReviewModel> _reviews = [];
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _reviews = List.from(Provider.of<DataProvider>(context, listen: false).reviews);
      _loaded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: AppBar(backgroundColor: AppColors.appBarBg(context), title: Text('Ulasan', style: AppTextStyles.h3)),
      body: _reviews.isEmpty
          ? EmptyStateWidget(icon: Icons.reviews_outlined, title: 'Belum Ada Ulasan', subtitle: 'Ulasan dari mahasiswa akan muncul di sini')
          : ListView.separated(
              padding: EdgeInsets.all(16),
              itemCount: _reviews.length,
              separatorBuilder: (_, __) => SizedBox(height: 12),
              itemBuilder: (ctx, i) {
                final r = _reviews[i];
                return Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.divider.withOpacity(0.5))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      CircleAvatar(radius: 18, backgroundColor: AppColors.primarySurface, child: Text(r.reviewerName[0], style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryDark))),
                      SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(r.reviewerName, style: AppTextStyles.labelMedium), RatingWidget(rating: r.rating, size: 14, showValue: false)])),
                    ]),
                    SizedBox(height: 10),
                    Text(r.comment, style: AppTextStyles.bodySmall),
                  ]),
                );
              },
            ),
    );
  }
}

/// UMKM Edit Profile Page
class _UmkmEditProfilePage extends StatefulWidget {
  @override
  State<_UmkmEditProfilePage> createState() => _UmkmEditProfilePageState();
}

class _UmkmEditProfilePageState extends State<_UmkmEditProfilePage> {
  late TextEditingController _nameCtrl;
  late TextEditingController _categoryCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final p = auth.userProfile ?? {};
    _nameCtrl = TextEditingController(text: p['businessName'] ?? p['name'] ?? '');
    _categoryCtrl = TextEditingController(text: p['category'] ?? '');
    _descCtrl = TextEditingController(text: p['description'] ?? '');
    _addressCtrl = TextEditingController(text: p['address'] ?? '');
    _phoneCtrl = TextEditingController(text: p['phone'] ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _categoryCtrl.dispose();
    _descCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: AppBar(backgroundColor: AppColors.appBarBg(context), title: Text('Edit Profil UMKM', style: AppTextStyles.h3)),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(children: [
          TextFormField(controller: _nameCtrl, decoration: InputDecoration(labelText: 'Nama Usaha', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          SizedBox(height: 12),
          TextFormField(controller: _categoryCtrl, decoration: InputDecoration(labelText: 'Kategori Bisnis', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          SizedBox(height: 12),
          TextFormField(controller: _descCtrl, maxLines: 3, decoration: InputDecoration(labelText: 'Deskripsi Bisnis', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          SizedBox(height: 12),
          TextFormField(controller: _addressCtrl, decoration: InputDecoration(labelText: 'Alamat', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          SizedBox(height: 12),
          TextFormField(controller: _phoneCtrl, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: 'No. Telepon', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          SizedBox(height: 24),
          SizedBox(
            width: double.infinity, height: 50,
            child: ElevatedButton(
              onPressed: () {
                final auth = Provider.of<AuthProvider>(context, listen: false);
                auth.updateProfile({
                  'businessName': _nameCtrl.text.trim(),
                  'name': _nameCtrl.text.trim(),
                  'category': _categoryCtrl.text.trim(),
                  'description': _descCtrl.text.trim(),
                  'address': _addressCtrl.text.trim(),
                  'phone': _phoneCtrl.text.trim(),
                });
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Profil berhasil diperbarui ✓'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))));
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: Text('Simpan Perubahan', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ]),
      ),
    );
  }
}
