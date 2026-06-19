import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/manga.dart';
import '../providers/auth_provider.dart';
import '../providers/manga_provider.dart';

const _kPrimary = Color(0xFF533AB7);
const _kPrimaryLight = Color(0xFFEEEDFE);
const _kPrimaryDark = Color(0xFF3C3489);

class MangaDetailScreen extends ConsumerStatefulWidget {
  final String mangaId;
  const MangaDetailScreen({super.key, required this.mangaId});

  @override
  ConsumerState<MangaDetailScreen> createState() => _MangaDetailScreenState();
}

class _MangaDetailScreenState extends ConsumerState<MangaDetailScreen> {
  bool _isBookmarked = false;
  bool _isFollowed = false;
  bool _isDescriptionExpanded = false;
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userAsync = ref.watch(currentUserProvider);
    final mangaAsync = ref.watch(mangaDetailProvider(widget.mangaId));
    final isGuest = userAsync.value?.role == 'guest' || userAsync.value == null;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: mangaAsync.when(
        data: (manga) {
          if (manga == null) {
            return const Center(child: Text('Không tìm thấy thông tin bộ truyện này!'));
          }

          final chaptersList = manga.chapters ?? [];
          final totalChapters = chaptersList.length;

          return RefreshIndicator(
            onRefresh: () async => ref.refresh(mangaDetailProvider(widget.mangaId)),
            child: CustomScrollView(
              slivers: [
                _buildSliverAppBar(theme, manga),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTagRow(theme, manga),
                        const SizedBox(height: 16),
                        _buildStatCards(theme, manga, totalChapters),
                        const SizedBox(height: 16),
                        _buildActionRow(theme, isGuest),
                        if (isGuest) ...[
                          const SizedBox(height: 8),
                          Center(
                            child: Text(
                              'Đăng nhập để sử dụng Bookmark và Follow',
                              style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        _buildReadButton(manga),
                        const SizedBox(height: 20),
                        _buildDescription(theme, manga),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Danh sách chương',
                                style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700, letterSpacing: -0.2)),
                            Text('$totalChapters chương',
                                style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                totalChapters == 0
                    ? const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                        child: Text(
                            'Truyện chưa được thêm chương nào. Hãy nhấn nút Thêm chương!')),
                  ),
                )
                    : SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildChapterItem(
                        context, theme, manga, index, totalChapters),
                    childCount: totalChapters,
                  ),
                ),
                SliverToBoxAdapter(
                  child: _buildCommentSection(theme, isGuest),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: _kPrimary)),
        error: (err, __) => Center(
            child: Text('Đã xảy ra lỗi khi tải dữ liệu truyện: $err')),
      ),
    );
  }

  // ==================== Các phương thức build ====================

  Widget _buildSliverAppBar(ThemeData theme, Manga manga) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: _kPrimaryDark,
      surfaceTintColor: Colors.transparent,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: CircleAvatar(
          backgroundColor: Colors.black38,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          manga.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 15,
            letterSpacing: -0.2,
            shadows: [Shadow(blurRadius: 8, color: Colors.black54)],
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              manga.coverUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: _kPrimaryDark,
                  child: const Icon(Icons.broken_image, color: Colors.white24, size: 40),
                );
              },
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black38, Colors.black87],
                  stops: [0.3, 1.0],
                ),
              ),
            ),
            Positioned(
              left: 16,
              bottom: 56,
              child: Text(
                'Tác giả: ${manga.author}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagRow(ThemeData theme, Manga manga) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _Tag(label: manga.type, style: _TagStyle.purple),
        _Tag(label: manga.status, style: _TagStyle.teal),
        ...manga.categories.map((cat) => _Tag(label: cat, style: _TagStyle.coral)),
      ],
    );
  }

  Widget _buildStatCards(ThemeData theme, Manga manga, int totalChapters) {
    return Row(
      children: [
        _StatCard(
          value: manga.ratingAvg.toStringAsFixed(1),
          label: 'Đánh giá',
          icon: Icons.star_rounded,
          iconColor: const Color(0xFFEF9F27),
        ),
        const SizedBox(width: 10),
        _StatCard(
          value: _formatViews(manga.totalViews),
          label: 'Lượt xem',
          icon: Icons.remove_red_eye_outlined,
          iconColor: _kPrimary,
        ),
        const SizedBox(width: 10),
        _StatCard(
          value: '$totalChapters',
          label: 'Chương',
          icon: Icons.menu_book_rounded,
          iconColor: const Color(0xFF0F6E56),
        ),
      ],
    );
  }

  Widget _buildActionRow(ThemeData theme, bool isGuest) {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            icon: _isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            label: _isBookmarked ? 'Đã lưu' : 'Bookmark',
            isActive: _isBookmarked,
            isDisabled: isGuest,
            onTap: isGuest ? null : () => setState(() => _isBookmarked = !_isBookmarked),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionButton(
            icon: _isFollowed ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            label: _isFollowed ? 'Đang theo dõi' : 'Theo dõi',
            isActive: _isFollowed,
            isDisabled: isGuest,
            onTap: isGuest ? null : () => setState(() => _isFollowed = !_isFollowed),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionButton(
            icon: Icons.share_outlined,
            label: 'Chia sẻ',
            isActive: false,
            isDisabled: false,
            onTap: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildReadButton(Manga manga) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: () {
          // TODO: Điều hướng đến chương đầu tiên
        },
        icon: const Icon(Icons.play_arrow_rounded, size: 20, color: Colors.white),
        label: const Text('Đọc từ đầu', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        style: ElevatedButton.styleFrom(
          backgroundColor: _kPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildDescription(ThemeData theme, Manga manga) {
    final cleanDescription = manga.description.isNotEmpty
        ? manga.description
        : 'Chưa có giới thiệu nội dung truyện.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Giới thiệu',
            style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700, letterSpacing: -0.2)),
        const SizedBox(height: 8),
        AnimatedCrossFade(
          firstChild: Text(
            cleanDescription,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant, height: 1.6),
          ),
          secondChild: Text(
            cleanDescription,
            style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant, height: 1.6),
          ),
          crossFadeState: _isDescriptionExpanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
        ),
        GestureDetector(
          onTap: () => setState(() => _isDescriptionExpanded = !_isDescriptionExpanded),
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              _isDescriptionExpanded ? 'Thu gọn' : 'Xem thêm',
              style: const TextStyle(
                  color: _kPrimary, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChapterItem(
      BuildContext context, ThemeData theme, Manga manga, int index, int totalChapters) {
    final chaptersList = manga.chapters ?? [];
    final chapter = chaptersList[index];

    final chapterNum = chapter['chapterNumber'] ?? (index + 1);
    final chapterTitle = chapter['title'] ?? 'Chương $chapterNum';
    final isNew = index == 0;

    return InkWell(
      onTap: () {
        final List<dynamic> rawPages = chapter['pages'] ?? [];
        final List<String> pageUrls = rawPages.map((e) => e.toString()).toList();

        if (pageUrls.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chương này hiện tại chưa có nội dung!')),
          );
          return;
        }

        context.push(
          '/reader/${widget.mangaId}/$chapterNum',
          extra: {
            'mangaType': manga.type,
            'chapterTitle': chapterTitle,
            'pages': pageUrls,
          },
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isNew ? _kPrimaryLight.withValues(alpha: 0.5) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isNew ? _kPrimary : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    '$chapterNum',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isNew ? Colors.white : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            chapterTitle,
                            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isNew) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                                color: _kPrimary,
                                borderRadius: BorderRadius.circular(4)),
                            child: const Text('Mới',
                                style: TextStyle(
                                    color: _kPrimaryLight,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ],
                    ),
                    Text('Cập nhật gần đây',
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurfaceVariant, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommentSection(ThemeData theme, bool isGuest) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 32),
          Text('Bình luận',
              style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700, letterSpacing: -0.2)),
          const SizedBox(height: 12),

          // Input comment
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: _kPrimaryLight,
                child: const Icon(Icons.person_outline, size: 16, color: _kPrimary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _commentController,
                  enabled: !isGuest,
                  maxLines: null,
                  minLines: 1,
                  decoration: InputDecoration(
                    hintText: isGuest ? 'Đăng nhập để bình luận...' : 'Viết bình luận...',
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    suffixIcon: isGuest
                        ? null
                        : IconButton(
                      icon: const Icon(Icons.send_rounded,
                          color: _kPrimary, size: 18),
                      onPressed: () async {
                        final text = _commentController.text.trim();
                        if (text.isEmpty) return;

                        try {
                          final user = ref.read(currentUserProvider).value;
                          final username = user?.username ??
                              user?.email.split('@').first ??
                              'Ẩn danh';

                          await FirebaseFirestore.instance
                              .collection('manga')
                              .doc(widget.mangaId)
                              .collection('comments')
                              .add({
                            'username': username,
                            'content': text,
                            'createdAt': FieldValue.serverTimestamp(),
                          });

                          _commentController.clear();
                          if (context.mounted) {
                            FocusScope.of(context).unfocus();
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Không thể gửi bình luận: $e')),
                            );
                          }
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Danh sách bình luận
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('manga')
                .doc(widget.mangaId)
                .collection('comments')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(
                  child: Column(
                    children: [
                      Icon(Icons.chat_bubble_outline_rounded,
                          color: Colors.grey, size: 32),
                      SizedBox(height: 8),
                      Text(
                        'Chưa có bình luận nào. Hãy là người đầu tiên!',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                );
              }

              final commentDocs = snapshot.data!.docs;

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: commentDocs.length,
                itemBuilder: (context, index) {
                  final data = commentDocs[index].data() as Map<String, dynamic>;
                  final username = data['username'] ?? 'Người dùng';
                  final content = data['content'] ?? '';
                  String timeAgo = 'Vừa xong';

                  if (data['createdAt'] != null) {
                    final timestamp = data['createdAt'] as Timestamp;
                    final date = timestamp.toDate();
                    timeAgo =
                    '${date.hour}:${date.minute.toString().padLeft(2, '0')} - ${date.day}/${date.month}';
                  }

                  return _buildCommentItem(theme, username, content, timeAgo);
                },
              );
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildCommentItem(ThemeData theme, String username, String content, String time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: _kPrimaryLight,
            child: Text(
              username.isNotEmpty ? username[0].toUpperCase() : 'U',
              style: const TextStyle(
                  color: _kPrimaryDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 13),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(username,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(width: 6),
                    Text(time,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 10)),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                  ),
                  child: Text(content,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatViews(int views) {
    if (views >= 1000000) return '${(views / 1000000).toStringAsFixed(1)}M';
    if (views >= 1000) return '${(views / 1000).toStringAsFixed(0)}K';
    return views.toString();
  }
}

// ===================== Sub Widgets =====================

enum _TagStyle { purple, teal, coral }

class _Tag extends StatelessWidget {
  final String label;
  final _TagStyle style;
  const _Tag({required this.label, required this.style});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (style) {
      _TagStyle.purple => (const Color(0xFFEEEDFE), const Color(0xFF3C3489)),
      _TagStyle.teal => (const Color(0xFFE1F5EE), const Color(0xFF085041)),
      _TagStyle.coral => (const Color(0xFFFAECE7), const Color(0xFF712B13)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color iconColor;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
            Text(label,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final bool isDisabled;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.isDisabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? _kPrimaryLight
              : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? _kPrimary : theme.colorScheme.outlineVariant,
            width: 0.5,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 20,
              color: isActive
                  ? _kPrimary
                  : (isDisabled
                  ? theme.colorScheme.onSurface.withValues(alpha: 0.3)
                  : theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isActive
                    ? _kPrimary
                    : (isDisabled
                    ? theme.colorScheme.onSurface.withValues(alpha: 0.3)
                    : theme.colorScheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}