import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/user_model.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with back button
            Padding(
              padding: EdgeInsets.all(20),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 24),
                  ),
                  SizedBox(width: 16),
                  Text(
                    'Daftar Akun',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            // Divider line
            Container(
              width: double.infinity,
              height: 1,
              color: AppColors.divider.withOpacity(0.5),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 8),
                    Text(
                      'Pilih Jenis Akun Anda',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 28),
                    // UMKM Card
                    _buildRoleCard(
                      index: 0,
                      icon: Icons.store_rounded,
                      title: 'UMKM',
                      subtitle: 'Posting kebutuhan jasa dan\ntemukan talenta mahasiswa',
                      borderColor: AppColors.primaryDarkest,
                      onTap: () => _navigateToForm(UserRole.umkm),
                    ),
                    SizedBox(height: 16),
                    // Mahasiswa Card
                    _buildRoleCard(
                      index: 1,
                      icon: Icons.school_rounded,
                      title: 'Mahasiswa',
                      subtitle: 'Ambil proyek nyata dan bangun\nportfolio profesional',
                      borderColor: AppColors.primaryDark,
                      onTap: () => _navigateToForm(UserRole.mahasiswa),
                    ),
                    SizedBox(height: 16),
                    // Masyarakat Umum Card
                    _buildRoleCard(
                      index: 2,
                      icon: Icons.people_rounded,
                      title: 'Masyarakat Umum',
                      subtitle: 'Temukan UMKM lokal terdekat\ndan dukung ekonomi lokal',
                      borderColor: AppColors.primaryAccent,
                      onTap: () => _navigateToForm(UserRole.masyarakat),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleCard({
    required int index,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 150)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Left blue accent border
              Container(
                width: 5,
                height: 100,
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
              ),
              // Card content
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(icon, color: borderColor, size: 26),
                          SizedBox(width: 10),
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDarkest,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.4,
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
    );
  }

  void _navigateToForm(UserRole role) {
    Provider.of<AuthProvider>(context, listen: false).setSelectedRole(role);
    Navigator.of(context).pushNamed(AppConstants.registerFormRoute, arguments: role);
  }
}
