import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/providers/data_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/review_model.dart';
import '../../chat/screens/chat_screens.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DataProvider>(
      builder: (context, dp, _) {
        final notifications = dp.notifications;
        final unreadCount = dp.unreadNotificationCount;

        return Scaffold(
          backgroundColor: AppColors.bg(context),
          appBar: AppBar(
            backgroundColor: AppColors.appBarBg(context),
            title: Text('Notifikasi', style: AppTextStyles.h3),
            actions: [
              if (unreadCount > 0)
                TextButton(
                  onPressed: () {
                    final auth = Provider.of<AuthProvider>(context, listen: false);
                    dp.markAllNotificationsRead(auth.userId);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Semua notifikasi ditandai telah dibaca ✓'),
                        backgroundColor: AppColors.success,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    );
                  },
                  child: Text('Baca Semua', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.w600)),
                ),
            ],
          ),
          body: notifications.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_off_outlined, size: 64, color: AppColors.textTertiary),
                      SizedBox(height: 16),
                      Text('Belum ada notifikasi', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    final auth = Provider.of<AuthProvider>(context, listen: false);
                    await dp.refresh(userId: auth.userId);
                  },
                  child: ListView.separated(
                    padding: EdgeInsets.all(16),
                    itemCount: notifications.length,
                    separatorBuilder: (_, __) => SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final notif = notifications[index];
                      return _buildNotificationTile(context, dp, notif, index);
                    },
                  ),
                ),
        );
      },
    );
  }

  Widget _buildNotificationTile(BuildContext context, DataProvider dp, NotificationModel notif, int index) {
    IconData icon;
    Color color;
    switch (notif.type) {
      case 'project':
        icon = Icons.work_rounded;
        color = AppColors.primaryAccent;
        break;
      case 'chat':
        icon = Icons.chat_bubble_rounded;
        color = AppColors.info;
        break;
      case 'review':
        icon = Icons.star_rounded;
        color = AppColors.warning;
        break;
      default:
        icon = Icons.info_rounded;
        color = AppColors.textTertiary;
    }

    return GestureDetector(
      onTap: () {
        dp.markNotificationRead(index);
        _showNotificationDetail(context, notif, icon, color);
      },
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notif.isRead ? AppColors.card(context) : AppColors.primaryAccent.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: notif.isRead ? AppColors.cardBorder(context) : AppColors.primaryAccent.withOpacity(0.2),
          ),
          boxShadow: notif.isRead
              ? []
              : [BoxShadow(color: AppColors.primaryAccent.withOpacity(0.08), blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notif.title,
                          style: AppTextStyles.labelMedium.copyWith(
                            fontWeight: notif.isRead ? FontWeight.w500 : FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!notif.isRead)
                        Container(
                          width: 8, height: 8,
                          decoration: BoxDecoration(color: AppColors.primaryAccent, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Text(notif.body, style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                  SizedBox(height: 6),
                  Text(_formatTimeAgo(notif.createdAt), style: TextStyle(fontSize: 11, color: AppColors.textTertiary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  void _showNotificationDetail(BuildContext context, NotificationModel notif, IconData icon, Color color) {
    // Label for notification type
    String typeLabel;
    switch (notif.type) {
      case 'project': typeLabel = 'Proyek'; break;
      case 'chat': typeLabel = 'Pesan'; break;
      case 'review': typeLabel = 'Ulasan'; break;
      default: typeLabel = 'Informasi';
    }

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      backgroundColor: AppColors.card(context),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.dividerC(context), borderRadius: BorderRadius.circular(2))),
            SizedBox(height: 20),
            // Icon
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            SizedBox(height: 16),
            // Type badge
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Text(typeLabel, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
            ),
            SizedBox(height: 12),
            // Title
            Text(notif.title, style: AppTextStyles.h4, textAlign: TextAlign.center),
            SizedBox(height: 8),
            // Body
            Text(notif.body, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.text2(context)), textAlign: TextAlign.center),
            SizedBox(height: 12),
            // Timestamp
            Text(
              '${notif.createdAt.day}/${notif.createdAt.month}/${notif.createdAt.year} • ${notif.createdAt.hour.toString().padLeft(2, '0')}:${notif.createdAt.minute.toString().padLeft(2, '0')}',
              style: TextStyle(fontSize: 12, color: AppColors.text3(context)),
            ),
            SizedBox(height: 20),
            // Action button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  // Navigate based on type
                  if (notif.type == 'project') {
                    Navigator.pop(context); // Back to home to see project
                  } else if (notif.type == 'chat') {
                    // Find matching chat by targetId and navigate
                    final dp = Provider.of<DataProvider>(context, listen: false);
                    final chats = dp.chatConversations.where((c) => c.id == notif.targetId).toList();
                    if (chats.isNotEmpty) {
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => ChatDetailScreen(conversation: chats.first),
                      ));
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: color, foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  notif.type == 'project' ? 'Lihat Proyek' : notif.type == 'chat' ? 'Buka Chat' : 'Tutup',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
