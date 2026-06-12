import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/providers/data_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/review_model.dart';
import '../../chat/screens/chat_screens.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final dp = Provider.of<DataProvider>(context);
    final userId = auth.userId ?? '';
    final friends = dp.getFriends(userId);
    final incoming = dp.getIncomingRequests(userId);
    final outgoing = dp.getOutgoingRequests(userId);

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: AppBar(
        backgroundColor: AppColors.appBarBg(context),
        title: Text('Pertemanan', style: AppTextStyles.h3),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryAccent,
          unselectedLabelColor: AppColors.textTertiary,
          indicatorColor: AppColors.primaryAccent,
          indicatorWeight: 3,
          labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: [
            Tab(text: 'Teman (${friends.length})'),
            Tab(text: 'Masuk (${incoming.length})'),
            Tab(text: 'Terkirim (${outgoing.length})'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddFriendDialog(context, dp, auth),
        backgroundColor: AppColors.primaryAccent,
        icon: Icon(Icons.person_add_rounded, color: Colors.white),
        label: Text('Tambah Teman', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFriendsList(context, dp, auth, friends),
          _buildIncomingRequests(context, dp, incoming),
          _buildOutgoingRequests(context, outgoing),
        ],
      ),
    );
  }

  // ==================== TAB 1: Friends List ====================
  Widget _buildFriendsList(BuildContext context, DataProvider dp, AuthProvider auth, List<Friendship> friends) {
    final userId = auth.userId ?? '';
    final filtered = _searchQuery.isEmpty ? friends
        : friends.where((f) {
            final name = f.userAId == userId ? f.userBName : f.userAName;
            return name.toLowerCase().contains(_searchQuery.toLowerCase());
          }).toList();

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Container(
            height: 44,
            decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(12)),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              style: AppTextStyles.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Cari teman...',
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
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.people_outline_rounded, size: 64, color: AppColors.primaryLight),
                      SizedBox(height: 16),
                      Text(_searchQuery.isEmpty ? 'Belum ada teman' : 'Tidak ditemukan', style: AppTextStyles.h4),
                      SizedBox(height: 8),
                      Text('Tambah teman untuk mulai berinteraksi', style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => Divider(indent: 76, height: 1),
                  itemBuilder: (context, index) {
                    final f = filtered[index];
                    final friendName = f.userAId == userId ? f.userBName : f.userAName;
                    final friendId = f.userAId == userId ? f.userBId : f.userAId;
                    final since = f.friendSince;

                    return ListTile(
                      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.primarySurface,
                        child: Text(friendName.isNotEmpty ? friendName[0].toUpperCase() : '?',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.primaryDark)),
                      ),
                      title: Text(friendName, style: AppTextStyles.labelLarge),
                      subtitle: Text('Teman sejak ${since.day}/${since.month}/${since.year}', style: AppTextStyles.caption),
                      trailing: PopupMenuButton(
                        icon: Icon(Icons.more_vert, color: AppColors.textTertiary, size: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'chat',
                            child: Row(children: [Icon(Icons.chat_bubble_outline, size: 18, color: AppColors.primaryAccent), SizedBox(width: 10), Text('Kirim Pesan')]),
                          ),
                          PopupMenuItem(
                            value: 'remove',
                            child: Row(children: [Icon(Icons.person_remove_outlined, size: 18, color: AppColors.error), SizedBox(width: 10), Text('Hapus Teman', style: TextStyle(color: AppColors.error))]),
                          ),
                        ],
                        onSelected: (val) async {
                          if (val == 'chat') {
                            final chatId = await dp.startNewChat(participantId: friendId, participantName: friendName, currentUserId: auth.userId);
                            final conv = dp.chatConversations.firstWhere((c) => c.id == chatId);
                            if (!mounted) return;
                            Navigator.push(context, MaterialPageRoute(builder: (_) => ChatDetailScreen(conversation: conv)));
                          } else if (val == 'remove') {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                title: Text('Hapus Teman?'),
                                content: Text('Anda yakin ingin menghapus $friendName dari daftar teman?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Batal')),
                                  TextButton(
                                    onPressed: () {
                                      dp.removeFriend(f.id);
                                      Navigator.pop(ctx);
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                        content: Text('$friendName dihapus dari teman'),
                                        backgroundColor: AppColors.error,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ));
                                    },
                                    child: Text('Hapus', style: TextStyle(color: AppColors.error)),
                                  ),
                                ],
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ==================== TAB 2: Incoming Requests ====================
  Widget _buildIncomingRequests(BuildContext context, DataProvider dp, List<FriendRequest> incoming) {
    if (incoming.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.mail_outline_rounded, size: 64, color: AppColors.primaryLight),
            SizedBox(height: 16),
            Text('Tidak ada permintaan', style: AppTextStyles.h4),
            SizedBox(height: 8),
            Text('Permintaan pertemanan akan muncul di sini', style: AppTextStyles.bodySmall),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 8),
      itemCount: incoming.length,
      itemBuilder: (context, index) {
        final req = incoming[index];
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
                child: Text(req.senderName.isNotEmpty ? req.senderName[0].toUpperCase() : '?',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.primaryDark)),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(req.senderName, style: AppTextStyles.labelLarge),
                    SizedBox(height: 2),
                    Text(_roleLabel(req.senderRole), style: AppTextStyles.caption),
                  ],
                ),
              ),
              SizedBox(width: 8),
              SizedBox(
                height: 36,
                child: ElevatedButton(
                  onPressed: () {
                    dp.acceptFriendRequest(req.id);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('${req.senderName} ditambahkan sebagai teman! 🎉'),
                      backgroundColor: AppColors.success,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryAccent,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text('Terima', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ),
              SizedBox(width: 6),
              SizedBox(
                height: 36,
                child: OutlinedButton(
                  onPressed: () {
                    dp.rejectFriendRequest(req.id);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Permintaan dari ${req.senderName} ditolak'),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ));
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: BorderSide(color: AppColors.error.withOpacity(0.5)),
                    padding: EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text('Tolak', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==================== TAB 3: Outgoing Requests ====================
  Widget _buildOutgoingRequests(BuildContext context, List<FriendRequest> outgoing) {
    if (outgoing.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.send_rounded, size: 64, color: AppColors.primaryLight),
            SizedBox(height: 16),
            Text('Tidak ada permintaan terkirim', style: AppTextStyles.h4),
            SizedBox(height: 8),
            Text('Permintaan yang Anda kirim akan muncul di sini', style: AppTextStyles.bodySmall),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 8),
      itemCount: outgoing.length,
      itemBuilder: (context, index) {
        final req = outgoing[index];
        // Find receiver name
        final dp = Provider.of<DataProvider>(context, listen: false);
        String receiverName = 'User';
        for (final u in dp.umkmProfiles) {
          if (u.id == req.receiverId) { receiverName = u.name; break; }
        }
        for (final u in dp.mahasiswaProfiles) {
          if (u.id == req.receiverId) { receiverName = u.name; break; }
        }

        return Container(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
                child: Text(receiverName.isNotEmpty ? receiverName[0].toUpperCase() : '?',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.primaryDark)),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(receiverName, style: AppTextStyles.labelLarge),
                    SizedBox(height: 2),
                    Text('Menunggu konfirmasi...', style: AppTextStyles.caption.copyWith(color: AppColors.warning)),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('Pending', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.warning)),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==================== Add Friend Dialog ====================
  void _showAddFriendDialog(BuildContext context, DataProvider dp, AuthProvider auth) {
    final userId = auth.userId ?? '';
    final searchCtrl = TextEditingController();
    String query = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          // Combine all users
          final allUsers = <Map<String, String>>[];
          for (final u in dp.umkmProfiles) {
            if (u.id != userId) allUsers.add({'id': u.id, 'name': u.name, 'role': 'UMKM'});
          }
          for (final u in dp.mahasiswaProfiles) {
            if (u.id != userId) allUsers.add({'id': u.id, 'name': u.name, 'role': 'Mahasiswa'});
          }

          final filtered = query.isEmpty ? allUsers
              : allUsers.where((u) => u['name']!.toLowerCase().contains(query.toLowerCase())).toList();

          return Container(
            height: MediaQuery.of(ctx).size.height * 0.7,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              children: [
                SizedBox(height: 12),
                Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tambah Teman', style: AppTextStyles.h3),
                      SizedBox(height: 4),
                      Text('Cari dan kirim permintaan pertemanan', style: AppTextStyles.bodySmall),
                      SizedBox(height: 12),
                      Container(
                        height: 44,
                        decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(12)),
                        child: TextField(
                          controller: searchCtrl,
                          onChanged: (v) => setSheetState(() => query = v),
                          style: AppTextStyles.bodyMedium,
                          decoration: InputDecoration(
                            hintText: 'Cari nama pengguna...',
                            hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
                            prefixIcon: Icon(Icons.search, color: AppColors.textTertiary, size: 20),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final user = filtered[index];
                      final isFriendAlready = dp.isFriend(userId, user['id']!);
                      final hasPending = dp.hasPendingRequest(userId, user['id']!);

                      return ListTile(
                        contentPadding: EdgeInsets.symmetric(vertical: 4),
                        leading: CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.primarySurface,
                          child: Text(user['name']![0].toUpperCase(),
                              style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryDark)),
                        ),
                        title: Text(user['name']!, style: AppTextStyles.labelLarge),
                        subtitle: Text(user['role']!, style: AppTextStyles.caption),
                        trailing: isFriendAlready
                            ? Container(
                                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                child: Text('Teman ✓', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.success)),
                              )
                            : hasPending
                                ? Container(
                                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(color: AppColors.warning.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                    child: Text('Pending', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.warning)),
                                  )
                                : SizedBox(
                                    height: 34,
                                    child: ElevatedButton.icon(
                                      onPressed: () {
                                        dp.sendFriendRequest(
                                          senderId: userId,
                                          senderName: auth.userProfile?['name'] ?? 'User',
                                          senderRole: auth.userProfile?['role'] ?? '',
                                          receiverId: user['id']!,
                                        );
                                        setSheetState(() {});
                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                          content: Text('Permintaan terkirim ke ${user['name']}! 📩'),
                                          backgroundColor: AppColors.success,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ));
                                      },
                                      icon: Icon(Icons.person_add_alt_1_rounded, size: 16),
                                      label: Text('Tambah', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primaryAccent,
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(horizontal: 10),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                    ),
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

  String _roleLabel(String role) {
    switch (role) {
      case 'umkm': return 'UMKM';
      case 'mahasiswa': return 'Mahasiswa';
      case 'masyarakat': return 'Masyarakat';
      default: return role;
    }
  }
}
