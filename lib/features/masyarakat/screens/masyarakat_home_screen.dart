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

class MasyarakatHomeScreen extends StatefulWidget {
  const MasyarakatHomeScreen({super.key});

  @override
  State<MasyarakatHomeScreen> createState() => _MasyarakatHomeScreenState();
}

class _MasyarakatHomeScreenState extends State<MasyarakatHomeScreen> {
  int _currentIndex = 0;
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  List<String> _bookmarkedIds = [];
  bool _showMapView = false;

  String _getName(AuthProvider auth) {
    return auth.userProfile?['name'] ?? 'Pengguna';
  }

  String _getInitial(AuthProvider auth) {
    final name = _getName(auth);
    return name.isNotEmpty ? name[0].toUpperCase() : 'P';
  }

  String _getEmail(AuthProvider auth) {
    return auth.userProfile?['email'] ?? '';
  }

  List<UmkmProfile> get _filteredUmkm {
    final all = Provider.of<DataProvider>(context, listen: false).umkmProfiles;
    return all.where((u) {
      final matchesSearch = _searchQuery.isEmpty ||
          u.businessName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          u.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          u.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == 'Semua' ||
          u.category.toLowerCase().contains(_selectedCategory.toLowerCase());
      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHome(),
          _buildDirectory(),
          _buildBookmarks(),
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
                _buildNavItem(0, Icons.home_rounded, 'Beranda'),
                _buildNavItem(1, Icons.store_rounded, 'UMKM'),
                _buildNavItem(2, Icons.bookmark_rounded, 'Tersimpan'),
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

  Widget _buildHome() {
    final auth = Provider.of<AuthProvider>(context);
    final umkmList = Provider.of<DataProvider>(context).umkmProfiles;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            padding: EdgeInsets.fromLTRB(20, 60, 20, 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.primaryAccent, AppColors.primaryDark]),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Halo, ${_getName(auth).split(' ')[0]}! 👋', style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.8))),
                          Text('Temukan UMKM 🏪', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                          Text('Dukung ekonomi lokal di sekitarmu', style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.7))),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, AppConstants.chatListRoute),
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                        child: Icon(Icons.chat_bubble_outline_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                    SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, AppConstants.notificationsRoute),
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                        child: Icon(Icons.notifications_outlined, color: Colors.white, size: 22),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                // Search bar in header
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 12, offset: Offset(0, 4))],
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 14),
                      Icon(Icons.search_rounded, color: AppColors.textTertiary, size: 22),
                      SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          onChanged: (v) => setState(() => _searchQuery = v),
                          style: AppTextStyles.bodyMedium,
                          decoration: InputDecoration(
                            hintText: 'Cari UMKM, produk, jasa...',
                            hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _currentIndex = 1;
                            _showMapView = true;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Menampilkan UMKM di peta 📍'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                          );
                        },
                        child: Container(
                          margin: EdgeInsets.only(right: 6),
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppColors.primaryAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                          child: Icon(Icons.my_location_rounded, color: AppColors.primaryAccent, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Categories
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(0, 20, 0, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text('Kategori', style: AppTextStyles.h4)),
                SizedBox(height: 12),
                SizedBox(
                  height: 90,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      _buildCategoryIcon(Icons.restaurant_rounded, 'Makanan', Colors.orange),
                      _buildCategoryIcon(Icons.checkroom_rounded, 'Fashion', Colors.pink),
                      _buildCategoryIcon(Icons.handyman_rounded, 'Kerajinan', Colors.brown),
                      _buildCategoryIcon(Icons.build_circle_outlined, 'Jasa', Colors.blue),
                      _buildCategoryIcon(Icons.computer_rounded, 'Teknologi', Colors.purple),
                      _buildCategoryIcon(Icons.spa_rounded, 'Kecantikan', Colors.teal),
                      _buildCategoryIcon(Icons.more_horiz_rounded, 'Lainnya', Colors.grey),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // UMKM Terdekat (filtered by search)
        SliverToBoxAdapter(child: SectionHeader(title: 'UMKM Terdekat 📍', actionText: 'Lihat Semua', onAction: () => setState(() => _currentIndex = 1))),
        SliverToBoxAdapter(
          child: _filteredUmkm.isEmpty && _searchQuery.isNotEmpty
              ? Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: Text('Tidak ditemukan untuk "$_searchQuery"', style: AppTextStyles.bodySmall)),
                )
              : SizedBox(
                  height: 210,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _filteredUmkm.isEmpty ? umkmList.length : _filteredUmkm.length,
                    separatorBuilder: (_, __) => SizedBox(width: 14),
                    itemBuilder: (context, index) => _buildUmkmHorizontalCard(
                        _filteredUmkm.isEmpty ? umkmList[index] : _filteredUmkm[index]),
                  ),
                ),
        ),
        // UMKM Populer
        SliverToBoxAdapter(child: SectionHeader(title: 'UMKM Populer ⭐', actionText: 'Lihat Semua', onAction: () => setState(() => _currentIndex = 1))),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _buildUmkmListCard(umkmList[index]),
            childCount: umkmList.length,
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildCategoryIcon(IconData icon, String label, Color color) {
    return GestureDetector(
      onTap: () => setState(() {
        _selectedCategory = label;
        _currentIndex = 1;
      }),
      child: Container(
        width: 72,
        margin: EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: color, size: 26),
            ),
            SizedBox(height: 6),
            Text(label, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w500), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildUmkmHorizontalCard(UmkmProfile umkm) {
    final isBookmarked = _bookmarkedIds.contains(umkm.id);
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppConstants.masyarakatUmkmDetailRoute, arguments: umkm),
      child: Container(
        width: 180,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.divider.withOpacity(0.5)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: Offset(0, 3))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [AppColors.primaryDark.withOpacity(0.8), AppColors.primaryAccent.withOpacity(0.6)]),
                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              ),
              child: Stack(
                children: [
                  Center(child: Icon(Icons.store_rounded, color: Colors.white.withOpacity(0.5), size: 40)),
                  Positioned(
                    top: 8, right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() {
                        if (isBookmarked) _bookmarkedIds.remove(umkm.id); else _bookmarkedIds.add(umkm.id);
                      }),
                      child: Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: Icon(isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded, color: isBookmarked ? AppColors.primaryAccent : AppColors.textTertiary, size: 18),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8, left: 8,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(6)),
                      child: Text(umkm.category, style: AppTextStyles.caption.copyWith(fontSize: 9, color: AppColors.primaryDark)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(umkm.businessName, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  SizedBox(height: 4),
                  Row(children: [
                    Icon(Icons.star_rounded, color: AppColors.starFilled, size: 14),
                    SizedBox(width: 2),
                    Text('${umkm.rating}', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
                    Text(' (${umkm.totalReviews})', style: AppTextStyles.caption),
                  ]),
                  SizedBox(height: 4),
                  Row(children: [
                    Icon(Icons.location_on_outlined, size: 12, color: AppColors.textTertiary),
                    SizedBox(width: 2),
                    Expanded(child: Text('2.3 km', style: AppTextStyles.caption, maxLines: 1)),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUmkmListCard(UmkmProfile umkm) {
    final isBookmarked = _bookmarkedIds.contains(umkm.id);
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppConstants.masyarakatUmkmDetailRoute, arguments: umkm),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(14)),
              child: Center(child: Text(umkm.businessName[0], style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white))),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(umkm.businessName, style: AppTextStyles.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                  SizedBox(height: 2),
                  Text(umkm.category, style: AppTextStyles.caption),
                  SizedBox(height: 4),
                  Row(children: [
                    Icon(Icons.star_rounded, color: AppColors.starFilled, size: 14),
                    SizedBox(width: 2),
                    Text('${umkm.rating} (${umkm.totalReviews})', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w500)),
                    SizedBox(width: 10),
                    Icon(Icons.location_on_outlined, size: 13, color: AppColors.textTertiary),
                    SizedBox(width: 2),
                    Text('2.3 km', style: AppTextStyles.caption),
                  ]),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => setState(() {
                if (isBookmarked) _bookmarkedIds.remove(umkm.id); else _bookmarkedIds.add(umkm.id);
              }),
              child: Icon(isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded, color: isBookmarked ? AppColors.primaryAccent : AppColors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }

  /// Open external Google Maps for a UMKM
  Future<void> _openExternalMaps(UmkmProfile umkm) async {
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=${umkm.latitude},${umkm.longitude}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildDirectory() {
    final filtered = _filteredUmkm;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(
              children: [
                Text('Direktori UMKM', style: AppTextStyles.h2),
                Spacer(),
                // Map / List toggle button
                GestureDetector(
                  onTap: () => setState(() => _showMapView = !_showMapView),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _showMapView ? AppColors.primaryAccent : AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_showMapView ? Icons.list_rounded : Icons.map_rounded, size: 18, color: _showMapView ? Colors.white : AppColors.primaryDark),
                        SizedBox(width: 4),
                        Text(_showMapView ? 'List' : 'Peta', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _showMapView ? Colors.white : AppColors.primaryDark)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: SearchBarWidget(
              hint: 'Cari UMKM, produk, jasa...',
              onChanged: (v) => setState(() => _searchQuery = v),
              onFilterTap: () {
                showModalBottomSheet(
                  context: context, backgroundColor: Colors.transparent,
                  builder: (ctx) => Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
                      SizedBox(height: 20),
                      Text('Filter UMKM', style: AppTextStyles.h3),
                      SizedBox(height: 16),
                      Text('Kategori', style: AppTextStyles.labelLarge),
                      SizedBox(height: 8),
                      Wrap(spacing: 8, runSpacing: 8, children: ['Semua', ...AppConstants.umkmCategories].map((c) => GestureDetector(
                        onTap: () { setState(() => _selectedCategory = c); Navigator.pop(ctx); },
                        child: CategoryChip(label: c, isSelected: _selectedCategory == c),
                      )).toList()),
                      SizedBox(height: 16),
                      Text('Urutkan', style: AppTextStyles.labelLarge),
                      SizedBox(height: 8),
                      ...['Rating Tertinggi', 'Terdekat', 'Terbanyak Ulasan'].map((opt) => ListTile(
                        dense: true, title: Text(opt, style: AppTextStyles.bodyMedium),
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
                ...AppConstants.umkmCategories.map((c) => Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: CategoryChip(label: c, isSelected: _selectedCategory == c, onTap: () => setState(() => _selectedCategory = c)),
                )),
              ],
            ),
          ),
          SizedBox(height: 8),
          Expanded(
            child: _showMapView
                ? _buildUmkmMapView(filtered)
                : filtered.isEmpty
                    ? EmptyStateWidget(icon: Icons.store_outlined, title: 'Tidak Ditemukan', subtitle: 'Coba kata kunci atau kategori lain')
                    : ListView.builder(itemCount: filtered.length, itemBuilder: (context, index) => _buildUmkmListCard(filtered[index])),
          ),
        ],
      ),
    );
  }

  /// Full interactive map showing all UMKM locations
  Widget _buildUmkmMapView(List<UmkmProfile> umkmList) {
    // Center on Indonesia (roughly Java) if no UMKM
    final center = umkmList.isNotEmpty
        ? LatLng(umkmList.first.latitude, umkmList.first.longitude)
        : LatLng(-6.5, 107.5);

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: center,
            initialZoom: umkmList.length > 1 ? 7.0 : 14.0,
            interactionOptions: InteractionOptions(
              flags: InteractiveFlag.all,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.mitrakarya.app',
            ),
            MarkerLayer(
              markers: umkmList.map((umkm) => Marker(
                point: LatLng(umkm.latitude, umkm.longitude),
                width: 140,
                height: 70,
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, AppConstants.masyarakatUmkmDetailRoute, arguments: umkm),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 6, offset: Offset(0, 2))],
                        ),
                        child: Text(umkm.businessName, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.primaryDark), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      SizedBox(height: 2),
                      Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryAccent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [BoxShadow(color: AppColors.primaryAccent.withOpacity(0.3), blurRadius: 8, offset: Offset(0, 3))],
                        ),
                        child: Icon(Icons.store_rounded, color: Colors.white, size: 18),
                      ),
                    ],
                  ),
                ),
              )).toList(),
            ),
          ],
        ),
        // UMKM count badge
        Positioned(
          bottom: 16, left: 20, right: 20,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 12, offset: Offset(0, 4))],
            ),
            child: Row(
              children: [
                Icon(Icons.store_rounded, color: AppColors.primaryAccent, size: 20),
                SizedBox(width: 8),
                Text('${umkmList.length} UMKM ditemukan', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primaryDark)),
                Spacer(),
                Text('Tap marker untuk detail', style: AppTextStyles.caption),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBookmarks() {
    final bookmarked = Provider.of<DataProvider>(context).umkmProfiles.where((u) => _bookmarkedIds.contains(u.id)).toList();
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 16), child: Text('UMKM Tersimpan', style: AppTextStyles.h2)),
          Expanded(
            child: bookmarked.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.bookmark_outline_rounded,
                    title: 'Belum Ada Bookmark',
                    subtitle: 'Simpan UMKM favorit Anda untuk akses cepat',
                    actionText: 'Jelajahi UMKM',
                    onAction: () => setState(() => _currentIndex = 1),
                  )
                : ListView.builder(itemCount: bookmarked.length, itemBuilder: (context, index) => _buildUmkmListCard(bookmarked[index])),
          ),
        ],
      ),
    );
  }

  Widget _buildProfile() {
    final auth = Provider.of<AuthProvider>(context);
    final name = _getName(auth);
    final email = _getEmail(auth);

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
            Text(email, style: AppTextStyles.bodySmall),
            SizedBox(height: 24),
            _buildProfileOption(Icons.person_outlined, 'Edit Profil', () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => _EditProfilePage()));
            }),
            _buildProfileOption(Icons.location_on_outlined, 'Alamat Saya', () {
              final address = auth.userProfile?['address'] ?? '';
              final phone = auth.userProfile?['phone'] ?? '';
              _showInfoDialog('Alamat Saya', [
                'Alamat: ${address.isNotEmpty ? address : "Belum diisi"}',
                'Telepon: ${phone.isNotEmpty ? phone : "Belum diisi"}',
              ]);
            }),
            _buildProfileOption(Icons.bookmark_outlined, 'UMKM Tersimpan', () => setState(() => _currentIndex = 2)),
            _buildProfileOption(Icons.rate_review_outlined, 'Ulasan Saya', () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => _ReviewsPage()));
            }),
            Divider(height: 32),
            _buildProfileOption(Icons.people_outlined, 'Teman', () => Navigator.pushNamed(context, AppConstants.friendsRoute)),
            _buildProfileOption(Icons.chat_outlined, 'Pesan', () => Navigator.pushNamed(context, AppConstants.chatListRoute)),
            _buildProfileOption(Icons.notifications_outlined, 'Notifikasi', () => Navigator.pushNamed(context, AppConstants.notificationsRoute)),
            _buildProfileOption(Icons.settings_outlined, 'Pengaturan', () => Navigator.pushNamed(context, AppConstants.settingsRoute)),
            _buildProfileOption(Icons.help_outline_rounded, 'Bantuan', () {
              _showInfoDialog('Bantuan', ['Email: support@mitrakarya.id', 'Telepon: 021-12345678', 'Jam layanan: 08:00 - 17:00 WIB']);
            }),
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
            bottom: 0, right: 0,
            child: Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(color: AppColors.primaryAccent, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
              child: Icon(Icons.camera_alt_rounded, color: Colors.white, size: 14),
            ),
          ),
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
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
            SizedBox(height: 20),
            Text(title, style: AppTextStyles.h3),
            SizedBox(height: 16),
            ...items.map((item) => Padding(padding: EdgeInsets.only(bottom: 10), child: Text(item, style: AppTextStyles.bodyMedium))),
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

/// Edit Profile page for masyarakat
class _EditProfilePage extends StatefulWidget {
  @override
  State<_EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<_EditProfilePage> {
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addressCtrl;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final p = auth.userProfile ?? {};
    _nameCtrl = TextEditingController(text: p['name'] ?? '');
    _phoneCtrl = TextEditingController(text: p['phone'] ?? '');
    _addressCtrl = TextEditingController(text: p['address'] ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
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
            TextFormField(controller: _addressCtrl, maxLines: 2, decoration: InputDecoration(labelText: 'Alamat', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  auth.updateProfile({
                    'name': _nameCtrl.text.trim(),
                    'phone': _phoneCtrl.text.trim(),
                    'address': _addressCtrl.text.trim(),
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

/// Reviews page for masyarakat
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
      appBar: AppBar(backgroundColor: AppColors.appBarBg(context), title: Text('Ulasan Saya', style: AppTextStyles.h3)),
      body: _reviews.isEmpty
          ? EmptyStateWidget(icon: Icons.rate_review_outlined, title: 'Belum Ada Ulasan', subtitle: 'Ulasan Anda untuk UMKM akan muncul di sini')
          : ListView.separated(
              padding: EdgeInsets.all(16),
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
                      ]),
                      SizedBox(height: 10),
                      Text(r.comment, style: AppTextStyles.bodySmall),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
