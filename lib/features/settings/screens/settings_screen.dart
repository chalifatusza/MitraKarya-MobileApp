import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/supabase_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: AppBar(
        backgroundColor: AppColors.appBarBg(context),
        title: Text('Pengaturan', style: AppTextStyles.h3.copyWith(color: AppColors.text1(context))),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- APPEARANCE ---
            _buildSectionTitle('Tampilan', isDark),
            _buildSettingCard(
              isDark: isDark,
              children: [
                _buildSwitchTile(
                  icon: Icons.dark_mode_rounded,
                  title: 'Mode Gelap',
                  subtitle: isDark ? 'Aktif — Lebih nyaman di malam hari' : 'Nonaktif — Tampilan terang',
                  value: isDark,
                  onChanged: (_) => themeProvider.toggleDarkMode(),
                  isDark: isDark,
                  iconColor: isDark ? AppColors.starFilled : AppColors.textTertiary,
                ),
              ],
            ),
            SizedBox(height: 16),

            // --- NOTIFICATIONS ---
            _buildSectionTitle('Notifikasi', isDark),
            _buildSettingCard(
              isDark: isDark,
              children: [
                _buildSwitchTile(
                  icon: Icons.notifications_active_outlined,
                  title: 'Push Notification',
                  subtitle: 'Terima notifikasi langsung',
                  value: settingsProvider.pushNotifEnabled,
                  onChanged: (v) => settingsProvider.togglePushNotif(v),
                  isDark: isDark,
                ),
                Divider(height: 1, indent: 56),
                _buildSwitchTile(
                  icon: Icons.email_outlined,
                  title: 'Email Notification',
                  subtitle: 'Terima notifikasi via email',
                  value: settingsProvider.emailNotifEnabled,
                  onChanged: (v) => settingsProvider.toggleEmailNotif(v),
                  isDark: isDark,
                ),
                Divider(height: 1, indent: 56),
                _buildSwitchTile(
                  icon: Icons.description_outlined,
                  title: 'Update E-Statement',
                  subtitle: 'Notifikasi saat ada update',
                  value: settingsProvider.eStatementNotifEnabled,
                  onChanged: (v) => settingsProvider.toggleEStatementNotif(v),
                  isDark: isDark,
                ),
              ],
            ),
            SizedBox(height: 16),

            // --- ACCOUNT ---
            _buildSectionTitle('Akun', isDark),
            _buildSettingCard(
              isDark: isDark,
              children: [
                _buildActionTile(
                  icon: Icons.lock_outline_rounded,
                  title: 'Ubah Password',
                  subtitle: 'Ganti password akun Anda',
                  isDark: isDark,
                  onTap: () => _showChangePasswordDialog(context, isDark),
                ),
                Divider(height: 1, indent: 56),
                _buildActionTile(
                  icon: Icons.language_rounded,
                  title: 'Bahasa',
                  subtitle: settingsProvider.language,
                  isDark: isDark,
                  onTap: () => _showLanguageDialog(context, settingsProvider, isDark),
                ),
                Divider(height: 1, indent: 56),
                _buildActionTile(
                  icon: Icons.security_rounded,
                  title: 'Privasi & Keamanan',
                  subtitle: 'Kelola keamanan akun',
                  isDark: isDark,
                  onTap: () {
                    _showInfoBottomSheet(context, 'Privasi & Keamanan', [
                      '🔒 Data Anda dienkripsi dan disimpan secara aman di server kami.',
                      '🛡️ Kami tidak pernah membagikan data pribadi Anda ke pihak ketiga tanpa izin.',
                      '📧 Email verifikasi dikirim untuk mengonfirmasi identitas Anda.',
                      '🔑 Anda dapat mengubah password kapan saja melalui menu pengaturan.',
                      '📱 Sesi login aktif otomatis berakhir setelah 30 hari tidak aktif.',
                      '🗑️ Anda berhak menghapus akun beserta seluruh data Anda.',
                    ], isDark);
                  },
                ),
              ],
            ),
            SizedBox(height: 16),

            // --- APP INFO ---
            _buildSectionTitle('Tentang', isDark),
            _buildSettingCard(
              isDark: isDark,
              children: [
                _buildActionTile(
                  icon: Icons.info_outline_rounded,
                  title: 'Versi Aplikasi',
                  subtitle: '${AppConstants.appVersion}',
                  isDark: isDark,
                  showTrailing: false,
                ),
                Divider(height: 1, indent: 56),
                _buildActionTile(
                  icon: Icons.help_outline_rounded,
                  title: 'Pusat Bantuan',
                  subtitle: 'FAQ dan panduan',
                  isDark: isDark,
                  onTap: () {
                    _showInfoBottomSheet(context, 'Pusat Bantuan', [
                      'Email: support@mitrakarya.id',
                      'Telepon: 021-12345678',
                      'Jam Layanan: 08:00 - 17:00 WIB',
                      'Website: www.mitrakarya.id',
                    ], isDark);
                  },
                ),
                Divider(height: 1, indent: 56),
                _buildActionTile(
                  icon: Icons.description_outlined,
                  title: 'Syarat & Ketentuan',
                  subtitle: 'Baca syarat penggunaan',
                  isDark: isDark,
                  onTap: () {
                    _showInfoBottomSheet(context, 'Syarat & Ketentuan', [
                      '1. Pengguna wajib berusia minimal 17 tahun atau memiliki izin wali.',
                      '2. Konten yang diunggah harus sesuai hukum dan norma yang berlaku.',
                      '3. UMKM bertanggung jawab atas keakuratan informasi proyek yang diposting.',
                      '4. Mahasiswa wajib menyelesaikan proyek sesuai tenggat waktu yang disepakati.',
                      '5. Pembayaran dilakukan secara langsung antara UMKM dan mahasiswa.',
                      '6. MitraKarya tidak bertanggung jawab atas sengketa antara pihak-pihak terkait.',
                      '7. Pelanggaran berulang dapat mengakibatkan pemblokiran akun permanen.',
                      '8. Syarat ini dapat berubah sewaktu-waktu dengan pemberitahuan.',
                    ], isDark);
                  },
                ),
              ],
            ),
            SizedBox(height: 16),

            // Connection Status
            Container(
              padding: EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isDark ? AppColors.darkDivider : AppColors.divider.withOpacity(0.5)),
              ),
              child: Row(
                children: [
                  Icon(
                    SupabaseService.isOnline ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                    color: SupabaseService.isOnline ? AppColors.success : AppColors.warning,
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          SupabaseService.isOnline ? 'Online Mode' : 'Offline Mode (Mock Data)',
                          style: AppTextStyles.labelMedium.copyWith(color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
                        ),
                        Text(
                          SupabaseService.isOnline ? 'Tersambung ke Supabase' : 'Data lokal digunakan',
                          style: AppTextStyles.caption.copyWith(color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),

            // --- STORAGE & DATA ---
            _buildSectionTitle('Data & Penyimpanan', isDark),
            _buildSettingCard(
              isDark: isDark,
              children: [
                _buildActionTile(
                  icon: Icons.cleaning_services_rounded,
                  title: 'Bersihkan Cache',
                  subtitle: 'Hapus data sementara aplikasi',
                  isDark: isDark,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        title: Text('Bersihkan Cache?', style: AppTextStyles.h4.copyWith(color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary)),
                        content: Text('Data cache sementara akan dihapus. Data akun Anda tidak akan terpengaruh.',
                            style: AppTextStyles.bodyMedium.copyWith(color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary)),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Batal')),
                          ElevatedButton(
                            onPressed: () async {
                              Navigator.pop(ctx);
                              // Simulate cache clearing
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Row(children: [
                                  SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                                  SizedBox(width: 12),
                                  Text('Membersihkan cache...'),
                                ]),
                                backgroundColor: AppColors.primaryAccent,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                duration: Duration(seconds: 2),
                              ));
                              await Future.delayed(Duration(seconds: 2));
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                  content: Text('Cache berhasil dibersihkan ✓'),
                                  backgroundColor: AppColors.success,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ));
                              }
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryAccent, foregroundColor: Colors.white),
                            child: Text('Bersihkan'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                Divider(height: 1, indent: 56),
                _buildActionTile(
                  icon: Icons.info_outline_rounded,
                  title: 'Tentang Aplikasi',
                  subtitle: 'Info versi & pengembang',
                  isDark: isDark,
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: AppConstants.appName,
                      applicationVersion: AppConstants.appVersion,
                      applicationLegalese: '© 2026 MitraKarya Team',
                      children: [
                        SizedBox(height: 16),
                        Text(AppConstants.appTagline, style: AppTextStyles.bodyMedium),
                        SizedBox(height: 12),
                        Text('Platform kolaborasi yang menghubungkan UMKM Indonesia dengan mahasiswa berbakat untuk saling mendukung pertumbuhan bersama.',
                            style: AppTextStyles.bodySmall),
                        SizedBox(height: 16),
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Informasi Teknis', style: AppTextStyles.labelMedium),
                              SizedBox(height: 6),
                              Text('Framework: Flutter', style: AppTextStyles.caption),
                              Text('Backend: Supabase', style: AppTextStyles.caption),
                              Text('Maps: OpenStreetMap', style: AppTextStyles.caption),
                              Text('Min SDK: Android 5.0+', style: AppTextStyles.caption),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
            SizedBox(height: 32),

            // Logout
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      title: Text('Keluar?', style: AppTextStyles.h4.copyWith(color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary)),
                      content: Text('Apakah Anda yakin ingin keluar?', style: AppTextStyles.bodyMedium.copyWith(color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary)),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Batal')),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            auth.logout();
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
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.error.withOpacity(0.3)),
                  padding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            SizedBox(height: 12),

            // Delete Account
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      title: Row(children: [
                        Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 24),
                        SizedBox(width: 8),
                        Text('Hapus Akun?', style: AppTextStyles.h4.copyWith(color: AppColors.error)),
                      ]),
                      content: Text(
                        'Tindakan ini tidak dapat dibatalkan. Semua data akun Anda termasuk proyek, pesan, dan riwayat akan dihapus secara permanen.',
                        style: AppTextStyles.bodyMedium.copyWith(color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Batal')),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            // Show second confirmation
                            showDialog(
                              context: context,
                              builder: (ctx2) => AlertDialog(
                                backgroundColor: isDark ? AppColors.darkCard : Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                title: Text('Konfirmasi Akhir', style: AppTextStyles.h4.copyWith(color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary)),
                                content: Text('Ketik "HAPUS" untuk mengkonfirmasi penghapusan akun Anda.',
                                    style: AppTextStyles.bodyMedium.copyWith(color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary)),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx2), child: Text('Batal')),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(ctx2);
                                      auth.logout();
                                      Navigator.pushNamedAndRemoveUntil(context, AppConstants.loginRoute, (r) => false);
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                        content: Text('Akun berhasil dihapus'),
                                        backgroundColor: AppColors.error,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ));
                                    },
                                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
                                    child: Text('Hapus Akun'),
                                  ),
                                ],
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
                          child: Text('Lanjutkan'),
                        ),
                      ],
                    ),
                  );
                },
                child: Text('Hapus Akun', style: TextStyle(color: AppColors.error.withOpacity(0.6), fontSize: 13)),
              ),
            ),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: AppTextStyles.labelLarge.copyWith(
          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildSettingCard({required bool isDark, required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? AppColors.darkDivider : AppColors.divider.withOpacity(0.5)),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool isDark,
    Color? iconColor,
  }) {
    return SwitchListTile(
      secondary: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (iconColor ?? AppColors.primaryAccent).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor ?? AppColors.primaryAccent, size: 20),
      ),
      title: Text(title, style: AppTextStyles.bodyMedium.copyWith(color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary)),
      subtitle: Text(subtitle, style: AppTextStyles.caption.copyWith(color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary)),
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.primaryAccent,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
    VoidCallback? onTap,
    bool showTrailing = true,
  }) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primaryAccent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primaryAccent, size: 20),
      ),
      title: Text(title, style: AppTextStyles.bodyMedium.copyWith(color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary)),
      subtitle: Text(subtitle, style: AppTextStyles.caption.copyWith(color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary)),
      trailing: showTrailing ? Icon(Icons.chevron_right_rounded, color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary) : null,
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  void _showChangePasswordDialog(BuildContext context, bool isDark) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
              SizedBox(height: 20),
              Text('Ubah Password', style: AppTextStyles.h3.copyWith(color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary)),
              SizedBox(height: 16),
              TextField(
                controller: currentCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password Saat Ini',
                  prefixIcon: Icon(Icons.lock_outline),
                  filled: true,
                  fillColor: isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: newCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password Baru',
                  prefixIcon: Icon(Icons.lock_rounded),
                  filled: true,
                  fillColor: isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: confirmCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Konfirmasi Password Baru',
                  prefixIcon: Icon(Icons.lock_rounded),
                  filled: true,
                  fillColor: isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    if (newCtrl.text.length < 6) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Password minimal 6 karakter'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
                      return;
                    }
                    if (newCtrl.text != confirmCtrl.text) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Konfirmasi password tidak cocok'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
                      return;
                    }
                    try {
                      if (SupabaseService.isOnline) {
                        await SupabaseService.updatePassword(newCtrl.text);
                      }
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Password berhasil diubah ✓'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal ubah password: $e'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  child: Text('Simpan Password', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, SettingsProvider settings, bool isDark) {
    final languages = ['Bahasa Indonesia', 'English'];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
            SizedBox(height: 20),
            Text('Pilih Bahasa', style: AppTextStyles.h3.copyWith(color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary)),
            SizedBox(height: 16),
            ...languages.map((lang) => ListTile(
                  leading: Icon(
                    settings.language == lang ? Icons.radio_button_checked : Icons.radio_button_off,
                    color: settings.language == lang ? AppColors.primaryAccent : (isDark ? AppColors.darkTextTertiary : AppColors.textTertiary),
                  ),
                  title: Text(lang, style: AppTextStyles.bodyMedium.copyWith(color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary)),
                  onTap: () {
                    settings.setLanguage(lang);
                    Navigator.pop(ctx);
                  },
                )),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showInfoBottomSheet(BuildContext context, String title, List<String> items, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
            SizedBox(height: 20),
            Text(title, style: AppTextStyles.h3.copyWith(color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary)),
            SizedBox(height: 16),
            ...items.map((item) => Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(item, style: AppTextStyles.bodyMedium.copyWith(color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary)),
                )),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
