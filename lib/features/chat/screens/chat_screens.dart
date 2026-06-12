import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/providers/data_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/review_model.dart';
import 'new_chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Consumer<DataProvider>(
      builder: (context, dp, _) {
        final conversations = dp.chatConversations;
        final filtered = _searchQuery.isEmpty
            ? conversations
            : conversations.where((c) =>
                c.participantName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                c.lastMessage.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
        final totalUnread = conversations.fold<int>(0, (sum, c) => sum + c.unreadCount);

        return Scaffold(
          backgroundColor: AppColors.bg(context),
          appBar: AppBar(
            backgroundColor: AppColors.appBarBg(context),
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Pesan', style: AppTextStyles.h3),
                if (totalUnread > 0) ...[
                  SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.primaryAccent, borderRadius: BorderRadius.circular(10)),
                    child: Text('$totalUnread', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ],
              ],
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.edit_note_rounded, color: AppColors.primaryAccent),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NewChatScreen())),
                tooltip: 'Pesan Baru',
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NewChatScreen())),
            backgroundColor: AppColors.primaryAccent,
            child: Icon(Icons.add_comment_rounded, color: Colors.white),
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
                      hintText: 'Cari percakapan...',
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
                            Icon(Icons.chat_bubble_outline, size: 64, color: AppColors.primaryLight),
                            SizedBox(height: 16),
                            Text(_searchQuery.isEmpty ? 'Belum ada pesan' : 'Tidak ditemukan', style: AppTextStyles.h4),
                            SizedBox(height: 8),
                            Text(_searchQuery.isEmpty ? 'Mulai percakapan dengan UMKM atau Mahasiswa' : 'Coba kata kunci lain',
                                style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
                            if (_searchQuery.isEmpty) ...[
                              SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NewChatScreen())),
                                icon: Icon(Icons.add_comment_rounded, size: 18),
                                label: Text('Mulai Chat'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryAccent,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ],
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => Divider(indent: 76, height: 1),
                        itemBuilder: (context, index) {
                          // Find the actual index in the original list for deletion
                          final actualIndex = conversations.indexOf(filtered[index]);
                          return _buildChatTile(context, dp, filtered[index], actualIndex);
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChatTile(BuildContext context, DataProvider dp, ChatConversation conv, int index) {
    return Dismissible(
      key: Key(conv.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 24),
        color: AppColors.error,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline_rounded, color: Colors.white, size: 22),
            SizedBox(height: 2),
            Text('Hapus', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Hapus Percakapan?'),
            content: Text('Percakapan dengan ${conv.participantName} akan dihapus.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Batal')),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text('Hapus', style: TextStyle(color: AppColors.error)),
              ),
            ],
          ),
        ) ?? false;
      },
      onDismissed: (_) {
        dp.deleteChat(index);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Percakapan dihapus'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
      },
      child: ListTile(
        onTap: () async {
          dp.markChatRead(index);
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ChatDetailScreen(conversation: conv)),
          );
        },
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        leading: Stack(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.primarySurface,
              child: Text(
                conv.participantName.isNotEmpty ? conv.participantName[0] : '?',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: AppColors.primaryDark),
              ),
            ),
            if (conv.isOnline)
              Positioned(
                bottom: 0, right: 0,
                child: Container(
                  width: 14, height: 14,
                  decoration: BoxDecoration(color: AppColors.success, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                ),
              ),
          ],
        ),
        title: Text(conv.participantName.isNotEmpty ? conv.participantName : 'User ${conv.participantId}', style: AppTextStyles.labelLarge),
        subtitle: Padding(
          padding: EdgeInsets.only(top: 4),
          child: Text(conv.lastMessage, style: AppTextStyles.bodySmall.copyWith(
            fontWeight: conv.unreadCount > 0 ? FontWeight.w600 : FontWeight.w400,
            color: conv.unreadCount > 0 ? AppColors.textPrimary : AppColors.textTertiary,
          ), maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(_formatTime(conv.lastMessageTime), style: AppTextStyles.caption),
            if (conv.unreadCount > 0) ...[
              SizedBox(height: 6),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: AppColors.primaryAccent, borderRadius: BorderRadius.circular(10)),
                child: Text('${conv.unreadCount}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }
}

class ChatDetailScreen extends StatefulWidget {
  final ChatConversation conversation;
  const ChatDetailScreen({super.key, required this.conversation});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    // Poll for new messages every 3 seconds
    _startMessagePolling();
  }

  void _startMessagePolling() {
    Future.doWhile(() async {
      await Future.delayed(Duration(seconds: 3));
      if (!mounted) return false;
      await _refreshMessages();
      return mounted;
    });
  }

  Future<void> _refreshMessages() async {
    final dp = Provider.of<DataProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final dbMessages = await dp.loadMessages(widget.conversation.id);
    if (dbMessages.isNotEmpty && mounted) {
      final newMessages = dbMessages.map((m) => _ChatMessage(m.content, m.senderId == auth.userId, m.sentAt)).toList();
      if (newMessages.length != _messages.length) {
        setState(() {
          _messages.clear();
          _messages.addAll(newMessages);
        });
        _scrollToBottom();
      }
    }
  }

  Future<void> _loadMessages() async {
    final dp = Provider.of<DataProvider>(context, listen: false);
    final dbMessages = await dp.loadMessages(widget.conversation.id);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    if (mounted) {
      setState(() {
        _isLoading = false;
        _messages.clear();
        for (final m in dbMessages) {
          _messages.add(_ChatMessage(m.content, m.senderId == auth.userId, m.sentAt));
        }
      });
    }
    _scrollToBottom();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent,
            duration: Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  void _showProfileInfo() {
    final dp = Provider.of<DataProvider>(context, listen: false);
    String role = '';
    String detail = '';
    String bio = '';

    for (final u in dp.umkmProfiles) {
      if (u.id == widget.conversation.participantId) {
        role = 'UMKM';
        detail = u.businessName;
        bio = u.description;
        break;
      }
    }
    for (final u in dp.mahasiswaProfiles) {
      if (u.id == widget.conversation.participantId) {
        role = 'Mahasiswa';
        detail = '${u.university} - ${u.major}';
        bio = u.bio;
        break;
      }
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
            SizedBox(height: 20),
            CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.primarySurface,
              child: Text(widget.conversation.participantName.isNotEmpty
                  ? widget.conversation.participantName[0].toUpperCase() : '?',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.primaryDark)),
            ),
            SizedBox(height: 12),
            Text(widget.conversation.participantName, style: AppTextStyles.h3),
            if (role.isNotEmpty) ...[
              SizedBox(height: 4),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: role == 'UMKM' ? AppColors.warning.withOpacity(0.1) : AppColors.primaryAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(role, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                    color: role == 'UMKM' ? AppColors.warning : AppColors.primaryAccent)),
              ),
            ],
            if (detail.isNotEmpty) ...[
              SizedBox(height: 8),
              Text(detail, style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
            ],
            if (bio.isNotEmpty) ...[
              SizedBox(height: 8),
              Text(bio, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textTertiary), textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis),
            ],
            SizedBox(height: 16),
            if (widget.conversation.isOnline)
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.success, shape: BoxShape.circle)),
                SizedBox(width: 6),
                Text('Online sekarang', style: AppTextStyles.caption.copyWith(color: AppColors.success)),
              ]),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfVar(context),
      appBar: AppBar(
        backgroundColor: AppColors.appBarBg(context),
        leadingWidth: 30,
        title: GestureDetector(
          onTap: _showProfileInfo,
          child: Row(
            children: [
              CircleAvatar(
                radius: 18, backgroundColor: AppColors.primarySurface,
                child: Text(widget.conversation.participantName.isNotEmpty ? widget.conversation.participantName[0] : '?',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.primaryDark)),
              ),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.conversation.participantName.isNotEmpty ? widget.conversation.participantName : 'User',
                      style: AppTextStyles.labelLarge.copyWith(fontSize: 15)),
                  if (widget.conversation.isOnline)
                    Text('Online', style: AppTextStyles.caption.copyWith(color: AppColors.success)),
                ],
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline_rounded, color: AppColors.textSecondary),
            onPressed: _showProfileInfo,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) => _buildMessageBubble(_messages[index]),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(12, 8, 12, 32),
            decoration: BoxDecoration(
              color: AppColors.card(context),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: Offset(0, -3))],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(color: AppColors.surfVar(context), borderRadius: BorderRadius.circular(20)),
                    child: TextField(
                      controller: _messageController,
                      style: AppTextStyles.bodyMedium,
                      decoration: InputDecoration(
                        hintText: 'Ketik pesan...',
                        hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
                        border: InputBorder.none, isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(12)),
                    child: Icon(Icons.send_rounded, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(_ChatMessage message) {
    return Align(
      alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: 8, left: message.isMe ? 60 : 0, right: message.isMe ? 0 : 60),
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: message.isMe ? AppColors.primaryAccent : AppColors.card(context),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16), topRight: Radius.circular(16),
            bottomLeft: Radius.circular(message.isMe ? 16 : 4),
            bottomRight: Radius.circular(message.isMe ? 4 : 16),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(message.text, style: AppTextStyles.bodyMedium.copyWith(color: message.isMe ? Colors.white : AppColors.textPrimary)),
            SizedBox(height: 4),
            Text(
              '${message.time.hour.toString().padLeft(2, '0')}:${message.time.minute.toString().padLeft(2, '0')}',
              style: AppTextStyles.caption.copyWith(color: message.isMe ? Colors.white.withOpacity(0.6) : AppColors.textTertiary, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;
    final text = _messageController.text.trim();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final dp = Provider.of<DataProvider>(context, listen: false);

    setState(() {
      _messages.add(_ChatMessage(text, true, DateTime.now()));
      _messageController.clear();
    });
    _scrollToBottom();

    // Persist to Supabase
    dp.sendMessage(widget.conversation.id, auth.userId ?? '', text);
  }
}

class _ChatMessage {
  final String text;
  final bool isMe;
  final DateTime time;
  _ChatMessage(this.text, this.isMe, this.time);
}
