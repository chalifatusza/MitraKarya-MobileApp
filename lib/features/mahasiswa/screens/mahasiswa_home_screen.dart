import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/user_model.dart';
import '../../../core/models/project_model.dart';
import '../../../core/models/review_model.dart';
import '../../../core/providers/data_provider.dart';
import '../../../core/routes/app_router.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../../shared/widgets/write_review_dialog.dart';

class MahasiswaHomeScreen extends StatefulWidget {
  const MahasiswaHomeScreen({super.key});

  @override
  State<MahasiswaHomeScreen> createState() => _MahasiswaHomeScreenState();
}

class _MahasiswaHomeScreenState extends State<MahasiswaHomeScreen> {
  int _currentIndex = 0;
  String _searchQuery = '';
  String _selectedCategory = 'Semua';

  String _getName(AuthProvider auth) {
    return auth.userProfile?['name'] ?? 'Mahasiswa';
  }

  String _getInitial(AuthProvider auth) {
    final name = _getName(auth);
    return name.isNotEmpty ? name[0].toUpperCase() : 'M';
  }

  String _getUniversity(AuthProvider auth) {
    return auth.userProfile?['university'] ?? '';
  }

  String _getMajor(AuthProvider auth) {
    return auth.userProfile?['major'] ?? '';
  }

  int _getSemester(AuthProvider auth) {
    return auth.userProfile?['semester'] ?? 1;
  }

  List<String> _getSkills(AuthProvider auth) {
    final skills = auth.userProfile?['skills'];
    if (skills is List) return skills.cast<String>();
    return [];
  }

  // Dynamic stats from DataProvider
  int _completedProjectCount(DataProvider dp) => dp.completedProjects.length;
  String _totalEarningsStr(DataProvider dp) {
    final total = dp.totalEarnings;
    if (total == 0) return 'Rp 0';
    if (total >= 1000000) return 'Rp ${(total / 1000000).toStringAsFixed(1)}jt';
    if (total >= 1000) return 'Rp ${(total / 1000).toStringAsFixed(0)}rb';
    return 'Rp $total';
  }
  String _averageRatingStr(DataProvider dp) {
    if (dp.reviews.isEmpty) return '-';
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
          _buildBrowseProjects(),
          _buildMyProjects(),
          _buildProfile(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.card(context),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: Offset(0, -5))],
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.dashboard_rounded, 'Dashboard'),
                _buildNavItem(1, Icons.search_rounded, 'Cari'),
                _buildNavItem(2, Icons.assignment_rounded, 'Proyek'),
                _buildNavItem(3, Icons.person_rounded, 'Profil'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryAccent.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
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
    final dp = Provider.of<DataProvider>(context);
    final name = _getName(auth);
    final university = _getUniversity(auth);
    final recommendedProjects = dp.openProjects;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            padding: EdgeInsets.fromLTRB(20, 60, 20, 28),
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.primaryDark, AppColors.primaryAccent]),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildProfileAvatar(auth, 24),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Halo, ${name.split(' ')[0]}! 🎓', style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.8))),
                          Text(university.isNotEmpty ? university : 'Mahasiswa', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white)),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, AppConstants.chatListRoute),
                      child: _buildHeaderIcon(Icons.chat_bubble_outline_rounded),
                    ),
                    SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, AppConstants.notificationsRoute),
                      child: _buildHeaderIcon(Icons.notifications_outlined, hasBadge: dp.unreadNotificationCount > 0),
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
                Expanded(child: StatCard(label: 'Proyek Selesai', value: '${_completedProjectCount(dp)}', icon: Icons.check_circle_outline_rounded, color: AppColors.success)),
                SizedBox(width: 12),
                Expanded(child: StatCard(label: 'Pendapatan', value: _totalEarningsStr(dp), icon: Icons.account_balance_wallet_outlined, color: AppColors.primaryAccent)),
                SizedBox(width: 12),
                Expanded(child: StatCard(label: 'Rating', value: _averageRatingStr(dp), icon: Icons.star_rounded, color: AppColors.warning)),
              ],
            ),
          ),
        ),
        // E-Statement Banner
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: GestureDetector(
              onTap: () => Navigator.pushNamed(context, AppConstants.mahasiswaEStatementRoute),
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [AppColors.primaryDarkest, Color(0xFF02457A)]),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: AppColors.primaryDarkest.withOpacity(0.3), blurRadius: 12, offset: Offset(0, 4))],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                      child: Icon(Icons.description_outlined, color: Colors.white, size: 24),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('E-Statement Portfolio', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                          Text('Lihat laporan aktivitas Anda', style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7))),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, color: Colors.white.withOpacity(0.5), size: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Recommended Projects
        SliverToBoxAdapter(
          child: SectionHeader(title: 'Proyek Rekomendasi', actionText: 'Lihat Semua', onAction: () => setState(() => _currentIndex = 1)),
        ),
        recommendedProjects.isEmpty
            ? SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(40), child: EmptyStateWidget(icon: Icons.search, title: 'Belum Ada Proyek', subtitle: 'Proyek dari UMKM akan muncul di sini')))
            : SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildProjectCard(recommendedProjects[index]),
                  childCount: recommendedProjects.length,
                ),
              ),
        SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildProfileAvatar(AuthProvider auth, double radius) {
    final path = auth.profileImagePath;
    if (path != null && path.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: FileImage(File(path)),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white.withOpacity(0.2),
      child: Text(_getInitial(auth), style: TextStyle(fontSize: radius * 0.8, fontWeight: FontWeight.w700, color: Colors.white)),
    );
  }

  Widget _buildHeaderIcon(IconData icon, {bool hasBadge = false}) {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
      child: Stack(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          if (hasBadge)
            Positioned(right: 0, top: 0, child: Container(width: 7, height: 7, decoration: BoxDecoration(color: AppColors.error, shape: BoxShape.circle))),
        ],
      ),
    );
  }

  Widget _buildProjectCard(ProjectModel project) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppConstants.mahasiswaProjectDetailRoute, arguments: project),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider.withOpacity(0.5)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primarySurface,
                  child: Text(project.umkmName[0], style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.primaryDark)),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(project.umkmName, style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
                      Text(project.title, style: AppTextStyles.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                StatusBadge(status: project.status),
              ],
            ),
            SizedBox(height: 10),
            Text(project.description, style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            SizedBox(height: 12),
            Wrap(
              spacing: 6, runSpacing: 6,
              children: project.requiredSkills.take(3).map((s) => Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(6)),
                child: Text(s, style: AppTextStyles.caption.copyWith(color: AppColors.primaryDark, fontSize: 10)),
              )).toList(),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.attach_money_rounded, size: 16, color: AppColors.success),
                SizedBox(width: 2),
                Text(project.budgetRange, style: AppTextStyles.labelMedium.copyWith(color: AppColors.success, fontSize: 12)),
                Spacer(),
                Icon(Icons.location_on_outlined, size: 14, color: AppColors.textTertiary),
                SizedBox(width: 2),
                Text(project.location, style: AppTextStyles.caption),
                SizedBox(width: 12),
                Icon(Icons.people_outline, size: 14, color: AppColors.textTertiary),
                SizedBox(width: 2),
                Text('${project.applicants}', style: AppTextStyles.caption),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrowseProjects() {
    final allProjects = Provider.of<DataProvider>(context).projects;
    // Filter by search & category
    final filtered = allProjects.where((p) {
      final matchesSearch = _searchQuery.isEmpty ||
          p.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.umkmName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.requiredSkills.any((s) => s.toLowerCase().contains(_searchQuery.toLowerCase()));
      final matchesCategory = _selectedCategory == 'Semua' || p.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 8), child: Text('Cari Proyek', style: AppTextStyles.h2)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: SearchBarWidget(
              hint: 'Cari proyek, skill, UMKM...',
              onChanged: (val) => setState(() => _searchQuery = val),
              onFilterTap: () {
                showModalBottomSheet(
                  context: context, backgroundColor: Colors.transparent,
                  builder: (ctx) => Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
                      SizedBox(height: 20),
                      Text('Filter & Urutkan', style: AppTextStyles.h3),
                      SizedBox(height: 16),
                      Text('Kategori', style: AppTextStyles.labelLarge),
                      SizedBox(height: 8),
                      Wrap(spacing: 8, runSpacing: 8, children: ['Semua', ...AppConstants.projectCategories].map((c) => GestureDetector(
                        onTap: () { setState(() => _selectedCategory = c); Navigator.pop(ctx); },
                        child: CategoryChip(label: c, isSelected: _selectedCategory == c),
                      )).toList()),
                      SizedBox(height: 16),
                      Text('Urutkan', style: AppTextStyles.labelLarge),
                      SizedBox(height: 8),
                      ...['Terbaru', 'Budget Tertinggi', 'Deadline Terdekat'].map((opt) => ListTile(
                        dense: true,
                        title: Text(opt, style: AppTextStyles.bodyMedium),
                        leading: Icon(Icons.sort_rounded, color: AppColors.primaryAccent, size: 20),
                        onTap: () { Navigator.pop(ctx); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Diurutkan: $opt'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))); },
                      )),
                      SizedBox(height: 16),
                    ]),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 20),
              children: [
                CategoryChip(label: 'Semua', isSelected: _selectedCategory == 'Semua', onTap: () => setState(() => _selectedCategory = 'Semua')),
                SizedBox(width: 8),
                ...AppConstants.projectCategories.take(5).map((c) => Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: CategoryChip(label: c, isSelected: _selectedCategory == c, onTap: () => setState(() => _selectedCategory = c)),
                )),
              ],
            ),
          ),
          SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateWidget(icon: Icons.search_off, title: 'Tidak Ditemukan', subtitle: 'Coba gunakan kata kunci atau kategori lain')
                : ListView.builder(itemCount: filtered.length, itemBuilder: (context, index) => _buildProjectCard(filtered[index])),
          ),
        ],
      ),
    );
  }

  Widget _buildMyProjects() {
    final myProjects = Provider.of<DataProvider>(context).inProgressProjects;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 16), child: Text('Proyek Saya', style: AppTextStyles.h2)),
          Expanded(
            child: myProjects.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.assignment_outlined,
                    title: 'Belum Ada Proyek',
                    subtitle: 'Mulai cari dan apply proyek yang sesuai dengan skill Anda',
                    actionText: 'Cari Proyek',
                    onAction: () => setState(() => _currentIndex = 1),
                  )
                : ListView.builder(
                    itemCount: myProjects.length,
                    itemBuilder: (context, index) {
                      final project = myProjects[index];
                      return _buildMyProjectCard(project);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyProjectCard(ProjectModel project) {
    final completedMilestones = project.milestones.where((m) => m.isCompleted).length;
    final totalMilestones = project.milestones.length;
    final progress = totalMilestones > 0 ? completedMilestones / totalMilestones : 0.0;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppConstants.mahasiswaProjectDetailRoute, arguments: project),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider.withOpacity(0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(project.title, style: AppTextStyles.labelLarge)),
                StatusBadge(status: project.status),
              ],
            ),
            SizedBox(height: 4),
            Text(project.umkmName, style: AppTextStyles.caption),
            if (totalMilestones > 0) ...[
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: AppColors.divider,
                        valueColor: AlwaysStoppedAnimation(progress == 1.0 ? AppColors.success : AppColors.primaryAccent),
                        minHeight: 6,
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Text('$completedMilestones/$totalMilestones', style: AppTextStyles.labelMedium),
                ],
              ),
            ],
            SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.attach_money, size: 14, color: AppColors.success),
                Text(project.budgetRange, style: AppTextStyles.caption.copyWith(color: AppColors.success)),
                Spacer(),
                Text('Deadline: ${project.deadline.day}/${project.deadline.month}', style: AppTextStyles.caption),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfile() {
    final auth = Provider.of<AuthProvider>(context);
    final name = _getName(auth);
    final university = _getUniversity(auth);
    final major = _getMajor(auth);
    final semester = _getSemester(auth);
    final skills = _getSkills(auth);
    final email = auth.userProfile?['email'] ?? '';

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            SizedBox(height: 10),
            _buildLargeProfileAvatar(auth),
            SizedBox(height: 14),
            Text(name, style: AppTextStyles.h3),
            SizedBox(height: 4),
            if (university.isNotEmpty || major.isNotEmpty)
              Text('${university}${major.isNotEmpty ? " • $major" : ""}', style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
            SizedBox(height: 6),
            if (semester > 0) Text('Semester $semester', style: AppTextStyles.caption),
            SizedBox(height: 4),
            Text(email, style: AppTextStyles.caption),
            SizedBox(height: 20),
            if (skills.isNotEmpty) ...[
              Align(alignment: Alignment.centerLeft, child: Text('Keahlian', style: AppTextStyles.labelLarge)),
              SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: skills.map((s) => CategoryChip(label: s, isSelected: true)).toList()),
              SizedBox(height: 20),
            ],
            _buildProfileOption(Icons.edit_outlined, 'Edit Profil', () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => _EditProfilePage()));
            }),
            _buildProfileOption(Icons.work_outline_rounded, 'Portfolio', () {
              Navigator.pushNamed(context, AppRouter.portfolioRoute);
            }),
            _buildProfileOption(Icons.description_outlined, 'E-Statement', () => Navigator.pushNamed(context, AppConstants.mahasiswaEStatementRoute)),
            _buildProfileOption(Icons.reviews_outlined, 'Ulasan', () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => _ReviewsPage()));
            }),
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
          ],
        ),
      ),
    );
  }

  Widget _buildLargeProfileAvatar(AuthProvider auth) {
    final path = auth.profileImagePath;
    return GestureDetector(
      onTap: () => _pickProfileImage(auth),
      child: Stack(
        children: [
          CircleAvatar(
            radius: 45,
            backgroundColor: AppColors.primarySurface,
            backgroundImage: path != null && path.isNotEmpty ? FileImage(File(path)) : null,
            child: path == null || path.isEmpty
                ? Text(_getInitial(auth), style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.primaryDark))
                : null,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primaryAccent,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(Icons.camera_alt_rounded, color: Colors.white, size: 14),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickProfileImage(AuthProvider auth) async {
    final picker = ImagePicker();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
            SizedBox(height: 20),
            Text('Ubah Foto Profil', style: AppTextStyles.h3),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      Navigator.pop(ctx);
                      final image = await picker.pickImage(source: ImageSource.camera, maxWidth: 512, maxHeight: 512, imageQuality: 80);
                      if (image != null) auth.setProfileImagePath(image.path);
                    },
                    child: Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(16)),
                      child: Column(children: [
                        Icon(Icons.camera_alt_rounded, color: AppColors.primaryDark, size: 32),
                        SizedBox(height: 8),
                        Text('Kamera', style: AppTextStyles.labelMedium),
                      ]),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      Navigator.pop(ctx);
                      final image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512, imageQuality: 80);
                      if (image != null) auth.setProfileImagePath(image.path);
                    },
                    child: Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(16)),
                      child: Column(children: [
                        Icon(Icons.photo_library_rounded, color: AppColors.primaryDark, size: 32),
                        SizedBox(height: 8),
                        Text('Galeri', style: AppTextStyles.labelMedium),
                      ]),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileOption(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppColors.primarySurface.withOpacity(0.5), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: AppColors.primaryDark, size: 20),
      ),
      title: Text(title, style: AppTextStyles.bodyMedium),
      trailing: Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    );
  }
}

/// Edit Profile page
class _EditProfilePage extends StatefulWidget {
  @override
  State<_EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<_EditProfilePage> {
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _uniCtrl;
  late TextEditingController _majorCtrl;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final p = auth.userProfile ?? {};
    _nameCtrl = TextEditingController(text: p['name'] ?? '');
    _phoneCtrl = TextEditingController(text: p['phone'] ?? '');
    _uniCtrl = TextEditingController(text: p['university'] ?? '');
    _majorCtrl = TextEditingController(text: p['major'] ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _uniCtrl.dispose();
    _majorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final path = auth.profileImagePath;
    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: AppBar(backgroundColor: AppColors.appBarBg(context), title: Text('Edit Profil', style: AppTextStyles.h3)),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: () async {
                final picker = ImagePicker();
                final image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512, imageQuality: 80);
                if (image != null) auth.setProfileImagePath(image.path);
              },
              child: CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.primarySurface,
                backgroundImage: path != null && path.isNotEmpty ? FileImage(File(path)) : null,
                child: path == null || path.isEmpty ? Icon(Icons.person, size: 40, color: AppColors.primaryDark) : null,
              ),
            ),
            TextButton(
              onPressed: () async {
                final picker = ImagePicker();
                final image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512, imageQuality: 80);
                if (image != null) auth.setProfileImagePath(image.path);
              },
              child: Text('Ubah Foto', style: TextStyle(color: AppColors.primaryAccent)),
            ),
            SizedBox(height: 16),
            TextFormField(controller: _nameCtrl, decoration: InputDecoration(labelText: 'Nama Lengkap', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            SizedBox(height: 12),
            TextFormField(controller: _phoneCtrl, decoration: InputDecoration(labelText: 'No. Telepon', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            SizedBox(height: 12),
            TextFormField(controller: _uniCtrl, decoration: InputDecoration(labelText: 'Universitas', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            SizedBox(height: 12),
            TextFormField(controller: _majorCtrl, decoration: InputDecoration(labelText: 'Program Studi', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  auth.updateProfile({
                    'name': _nameCtrl.text.trim(),
                    'phone': _phoneCtrl.text.trim(),
                    'university': _uniCtrl.text.trim(),
                    'major': _majorCtrl.text.trim(),
                  });
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Profil berhasil diperbarui ✓'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))));
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: Text('Simpan Perubahan', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reviews page with summary and write review capability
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

  double get _avgRating {
    if (_reviews.isEmpty) return 0;
    return _reviews.map((r) => r.rating).reduce((a, b) => a + b) / _reviews.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: AppBar(backgroundColor: AppColors.appBarBg(context), title: Text('Ulasan', style: AppTextStyles.h3)),
      body: Column(
        children: [
          // Rating Summary
          if (_reviews.isNotEmpty)
            Container(
              margin: EdgeInsets.all(16),
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.divider.withOpacity(0.5))),
              child: Row(
                children: [
                  Column(
                    children: [
                      Text(_avgRating.toStringAsFixed(1), style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: AppColors.primaryDark)),
                      RatingWidget(rating: _avgRating, size: 16, showValue: false),
                      SizedBox(height: 4),
                      Text('${_reviews.length} ulasan', style: AppTextStyles.caption),
                    ],
                  ),
                  SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      children: List.generate(5, (i) {
                        final star = 5 - i;
                        final count = _reviews.where((r) => r.rating.round() == star).length;
                        final pct = _reviews.isNotEmpty ? count / _reviews.length : 0.0;
                        return Padding(
                          padding: EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              Text('$star', style: AppTextStyles.caption),
                              Icon(Icons.star, size: 12, color: AppColors.starFilled),
                              SizedBox(width: 6),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: LinearProgressIndicator(value: pct, backgroundColor: AppColors.divider, valueColor: AlwaysStoppedAnimation(AppColors.starFilled), minHeight: 6),
                                ),
                              ),
                              SizedBox(width: 8),
                              Text('$count', style: AppTextStyles.caption),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _reviews.isEmpty
                ? EmptyStateWidget(icon: Icons.reviews_outlined, title: 'Belum Ada Ulasan', subtitle: 'Ulasan dari klien akan muncul di sini')
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 80),
                    itemCount: _reviews.length,
                    separatorBuilder: (_, __) => SizedBox(height: 12),
                    itemBuilder: (ctx, i) {
                      final r = _reviews[i];
                      return Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.divider.withOpacity(0.5))),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              CircleAvatar(radius: 18, backgroundColor: AppColors.primarySurface, child: Text(r.reviewerName[0], style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryDark))),
                              SizedBox(width: 10),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(r.reviewerName, style: AppTextStyles.labelMedium),
                                RatingWidget(rating: r.rating, size: 14, showValue: false),
                              ])),
                              Text(_formatTimeAgo(r.createdAt), style: AppTextStyles.caption),
                            ]),
                            SizedBox(height: 10),
                            Text(r.comment, style: AppTextStyles.bodySmall),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _formatTimeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m lalu';
    if (diff.inHours < 24) return '${diff.inHours}j lalu';
    if (diff.inDays < 30) return '${diff.inDays}h lalu';
    return '${time.day}/${time.month}/${time.year}';
  }
}
