import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/models/user_model.dart';
import '../../../core/providers/data_provider.dart';
import '../../../shared/widgets/shared_widgets.dart';

class UmkmDetailScreen extends StatefulWidget {
  const UmkmDetailScreen({super.key});

  @override
  State<UmkmDetailScreen> createState() => _UmkmDetailScreenState();
}

class _UmkmDetailScreenState extends State<UmkmDetailScreen> {
  bool _isBookmarked = false;
  final MapController _mapController = MapController();

  /// Launch external Google Maps / Maps app with directions
  Future<void> _openExternalMaps(UmkmProfile umkm) async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${umkm.latitude},${umkm.longitude}',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tidak dapat membuka aplikasi Maps'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  /// Launch external dialer for phone number
  Future<void> _launchPhone(String phone) async {
    final url = Uri.parse('tel:$phone');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  /// Launch external email client
  Future<void> _launchEmail(String email) async {
    final url = Uri.parse('mailto:$email');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dp = Provider.of<DataProvider>(context);
    final umkm = ModalRoute.of(context)?.settings.arguments as UmkmProfile? ?? dp.umkmProfiles.first;
    final umkmLatLng = LatLng(umkm.latitude, umkm.longitude);

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: CustomScrollView(
        slivers: [
          // Hero Header
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.primaryDark,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.3), borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: () => setState(() => _isBookmarked = !_isBookmarked),
                child: Container(
                  margin: EdgeInsets.only(right: 16),
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.black.withOpacity(0.3), borderRadius: BorderRadius.circular(10)),
                  child: Icon(
                    _isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaryDarkest, AppColors.primaryAccent],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Icon(Icons.store_rounded, color: Colors.white.withOpacity(0.07), size: 180),
                    ),
                    Positioned(
                      bottom: 20,
                      left: 20,
                      right: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                            child: Text(umkm.category, style: TextStyle(fontSize: 12, color: Colors.white)),
                          ),
                          SizedBox(height: 8),
                          Text(umkm.businessName, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white)),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.star_rounded, color: AppColors.starFilled, size: 18),
                              SizedBox(width: 4),
                              Text('${umkm.rating} (${umkm.totalReviews} ulasan)', style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.9))),
                            ],
                          ),
                        ],
                      ),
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
                  // Quick Info Cards
                  Row(
                    children: [
                      Expanded(child: _buildInfoTile(Icons.access_time_rounded, 'Jam Buka', umkm.operatingHours)),
                      SizedBox(width: 12),
                      Expanded(child: _buildInfoTile(Icons.location_on_rounded, 'Lokasi', umkm.address.split(',').last.trim())),
                      SizedBox(width: 12),
                      Expanded(child: _buildInfoTile(Icons.work_rounded, 'Proyek', '${umkm.totalProjects}')),
                    ],
                  ),
                  SizedBox(height: 24),

                  // About
                  Text('Tentang', style: AppTextStyles.h4),
                  SizedBox(height: 8),
                  Text(umkm.description, style: AppTextStyles.bodyMedium.copyWith(height: 1.6)),
                  SizedBox(height: 24),

                  // Location — with real map
                  Text('Lokasi', style: AppTextStyles.h4),
                  SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => _openExternalMaps(umkm),
                    child: Container(
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.divider.withOpacity(0.5)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(10)),
                            child: Icon(Icons.map_rounded, color: AppColors.primaryDark, size: 22),
                          ),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(umkm.address, style: AppTextStyles.bodyMedium),
                                SizedBox(height: 2),
                                Text('Tap untuk buka di Google Maps', style: AppTextStyles.caption.copyWith(color: AppColors.primaryAccent)),
                              ],
                            ),
                          ),
                          Icon(Icons.open_in_new_rounded, color: AppColors.primaryAccent, size: 18),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 8),

                  // ===== EMBEDDED MAP (OpenStreetMap via flutter_map) =====
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      height: 200,
                      child: Stack(
                        children: [
                          FlutterMap(
                            mapController: _mapController,
                            options: MapOptions(
                              initialCenter: umkmLatLng,
                              initialZoom: 15.0,
                              interactionOptions: InteractionOptions(
                                flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
                              ),
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.mitrakarya.app',
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: umkmLatLng,
                                    width: 60,
                                    height: 60,
                                    child: GestureDetector(
                                      onTap: () => _openExternalMaps(umkm),
                                      child: Column(
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryAccent,
                                              borderRadius: BorderRadius.circular(10),
                                              boxShadow: [BoxShadow(color: AppColors.primaryAccent.withOpacity(0.3), blurRadius: 8, offset: Offset(0, 3))],
                                            ),
                                            child: Icon(Icons.store_rounded, color: Colors.white, size: 20),
                                          ),
                                          Container(
                                            width: 3, height: 8,
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryAccent,
                                              borderRadius: BorderRadius.only(
                                                bottomLeft: Radius.circular(2),
                                                bottomRight: Radius.circular(2),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          // Gradient overlay at bottom with address + navigate button
                          Positioned(
                            bottom: 0, left: 0, right: 0,
                            child: Container(
                              padding: EdgeInsets.fromLTRB(12, 20, 12, 8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.place_rounded, color: Colors.white, size: 16),
                                  SizedBox(width: 6),
                                  Expanded(child: Text(umkm.address, style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                  GestureDetector(
                                    onTap: () => _openExternalMaps(umkm),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(color: AppColors.primaryAccent, borderRadius: BorderRadius.circular(8)),
                                      child: Text('Navigasi', style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 24),

                  // Contact Info — tappable to launch phone/email
                  Text('Kontak', style: AppTextStyles.h4),
                  SizedBox(height: 8),
                  _buildContactTile(Icons.phone_outlined, umkm.phone, () => _launchPhone(umkm.phone)),
                  _buildContactTile(Icons.email_outlined, umkm.email, () => _launchEmail(umkm.email)),
                  SizedBox(height: 24),

                  // Reviews
                  Text('Ulasan', style: AppTextStyles.h4),
                  SizedBox(height: 12),
                  ...dp.reviews
                      .where((r) => r.targetId == umkm.id)
                      .map((review) => _buildReviewCard(review))
                      .toList(),
                  if (dp.reviews.where((r) => r.targetId == umkm.id).isEmpty)
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.divider.withOpacity(0.5)),
                      ),
                      child: Center(
                        child: Text('Belum ada ulasan', style: AppTextStyles.bodySmall),
                      ),
                    ),
                  SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      // Bottom Action Bar
      bottomSheet: Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 32),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: Offset(0, -5))],
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => _openExternalMaps(umkm),
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.divider),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.directions_rounded, color: AppColors.primaryAccent),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: GradientButton(
                text: 'Hubungi UMKM',
                icon: Icons.chat_rounded,
                onPressed: () {
                  Navigator.pushNamed(context, '/chat');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primaryAccent, size: 22),
          SizedBox(height: 6),
          Text(value, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary, fontSize: 11), textAlign: TextAlign.center),
          SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildContactTile(IconData icon, String value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, size: 18, color: AppColors.primaryDark),
            ),
            SizedBox(width: 12),
            Expanded(child: Text(value, style: AppTextStyles.bodyMedium)),
            Icon(Icons.open_in_new_rounded, size: 14, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCard(review) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primarySurface,
                child: Text(review.reviewerName[0], style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.primaryDark)),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.reviewerName, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary)),
                    RatingWidget(rating: review.rating, size: 12),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(review.comment, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
