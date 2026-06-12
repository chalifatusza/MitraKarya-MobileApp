import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/providers/data_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../chat/screens/chat_screens.dart';

class NewChatScreen extends StatefulWidget {
  const NewChatScreen({super.key});

  @override
  State<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends State<NewChatScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final dp = Provider.of<DataProvider>(context);
    final userId = auth.userId ?? '';

    // Combine all users (UMKM + Mahasiswa)
    final allUsers = <Map<String, String>>[];
    for (final u in dp.umkmProfiles) {
      if (u.id != userId) allUsers.add({'id': u.id, 'name': u.name, 'role': 'UMKM', 'sub': u.businessName});
    }
    for (final u in dp.mahasiswaProfiles) {
      if (u.id != userId) allUsers.add({'id': u.id, 'name': u.name, 'role': 'Mahasiswa', 'sub': u.university});
    }

    final filtered = _searchQuery.isEmpty
        ? allUsers
        : allUsers.where((u) => u['name']!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            u['sub']!.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    // Separate friends from non-friends
    final friends = filtered.where((u) => dp.isFriend(userId, u['id']!)).toList();
    final others = filtered.where((u) => !dp.isFriend(userId, u['id']!)).toList();

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('Pesan Baru', style: AppTextStyles.h3),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Container(
              height: 44,
              decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(12)),
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Cari nama pengguna...',
                  hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
                  prefixIcon: Icon(Icons.search_rounded, color: AppColors.textTertiary, size: 20),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                  isDense: true,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                if (friends.isNotEmpty) ...[
                  Padding(
                    padding: EdgeInsets.fromLTRB(20, 12, 20, 6),
                    child: Text('TEMAN', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1, color: AppColors.primaryAccent)),
                  ),
                  ...friends.map((user) => _buildUserTile(context, dp, user)),
                ],
                if (others.isNotEmpty) ...[
                  Padding(
                    padding: EdgeInsets.fromLTRB(20, 16, 20, 6),
                    child: Text('PENGGUNA LAIN', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1, color: AppColors.textTertiary)),
                  ),
                  ...others.map((user) => _buildUserTile(context, dp, user)),
                ],
                if (friends.isEmpty && others.isEmpty)
                  Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.search_off_rounded, size: 48, color: AppColors.primaryLight),
                          SizedBox(height: 12),
                          Text('Tidak ditemukan', style: AppTextStyles.h4),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserTile(BuildContext context, DataProvider dp, Map<String, String> user) {
    // Check if already has a conversation
    final existingChat = dp.chatConversations.where((c) => c.participantId == user['id']).toList();

    return ListTile(
      onTap: () async {
        final auth = Provider.of<AuthProvider>(context, listen: false);
        final chatId = await dp.startNewChat(participantId: user['id']!, participantName: user['name']!, currentUserId: auth.userId);
        final conv = dp.chatConversations.firstWhere((c) => c.id == chatId);
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => ChatDetailScreen(conversation: conv)),
        );
      },
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: AppColors.primarySurface,
        child: Text(user['name']![0].toUpperCase(),
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.primaryDark)),
      ),
      title: Text(user['name']!, style: AppTextStyles.labelLarge),
      subtitle: Row(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: user['role'] == 'UMKM' ? AppColors.warning.withOpacity(0.1) : AppColors.primaryAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(user['role']!, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                color: user['role'] == 'UMKM' ? AppColors.warning : AppColors.primaryAccent)),
          ),
          SizedBox(width: 6),
          Expanded(child: Text(user['sub'] ?? '', style: AppTextStyles.caption, overflow: TextOverflow.ellipsis)),
        ],
      ),
      trailing: existingChat.isNotEmpty && existingChat.first.unreadCount > 0
          ? Container(
              padding: EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(color: AppColors.primaryAccent, borderRadius: BorderRadius.circular(10)),
              child: Text('${existingChat.first.unreadCount}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
            )
          : Icon(Icons.chat_bubble_outline_rounded, size: 20, color: AppColors.textTertiary),
    );
  }
}
