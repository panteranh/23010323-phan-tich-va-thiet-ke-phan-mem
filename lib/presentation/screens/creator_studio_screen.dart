import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../providers/manga_provider.dart';

const _kPrimary   = Color(0xFF533AB7);
const _kPrimaryBg = Color(0xFFF4F2FD);
const _kSurface   = Color(0xFFFFFFFF);
const _kTextMain  = Color(0xFF1A1A2E);
const _kTextSub   = Color(0xFF8A8AA0);
const _kDivider   = Color(0xFFE8E8F0);
const _kRadius    = 14.0;

class CreatorStudioScreen extends ConsumerWidget {
  const CreatorStudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync      = ref.watch(currentUserProvider);
    final mangaListAsync = ref.watch(mangaListProvider);
    final currentUserId  = userAsync.value?.uid ?? '';

    return Scaffold(
      backgroundColor: _kPrimaryBg,
      appBar: AppBar(
        backgroundColor: _kPrimaryBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _kTextMain),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Studio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _kTextMain)),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Add manga banner ──
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: GestureDetector(
              onTap: () => context.push('/creator/add-manga'),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF533AB7), Color(0xFF7B5FD3)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(_kRadius),
                  boxShadow: [
                    BoxShadow(color: _kPrimary.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 6)),
                  ],
                ),
                child: Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.add_box_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Đăng bộ truyện mới', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                      SizedBox(height: 2),
                      Text('Tạo hồ sơ truyện, đăng tải ảnh bìa và thông tin gốc', style: TextStyle(fontSize: 12, color: Colors.white70)),
                    ]),
                  ),
                  const Icon(Icons.arrow_forward_rounded, color: Colors.white70, size: 20),
                ]),
              ),
            ),
          ),

          // ── Section label ──
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 24, 20, 10),
            child: Text('Truyện của bạn', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _kTextMain)),
          ),

          // ── Manga list ──
          Expanded(
            child: mangaListAsync.when(
              data: (all) {
                final mine = all.where((m) => m.creatorId == currentUserId).toList();

                if (mine.isEmpty) {
                  return Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.collections_bookmark_outlined, size: 52, color: _kTextSub.withValues(alpha: 0.5)),
                      const SizedBox(height: 12),
                      const Text('Bạn chưa đăng bộ truyện nào.', style: TextStyle(color: _kTextSub)),
                    ]),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  itemCount: mine.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final manga = mine[i];
                    return Container(
                      decoration: BoxDecoration(
                        color: _kSurface,
                        borderRadius: BorderRadius.circular(_kRadius),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 2)),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(children: [
                          // Cover
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              manga.coverUrl,
                              width: 52,
                              height: 72,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 52, height: 72,
                                color: _kPrimaryBg,
                                child: const Icon(Icons.broken_image_outlined, size: 20, color: _kTextSub),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Info
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(manga.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _kTextMain), maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: _kPrimaryBg,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(manga.status, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: _kPrimary)),
                              ),
                            ]),
                          ),

                          // Actions
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            _ActionBtn(
                              icon: Icons.add_circle_outline_rounded,
                              color: const Color(0xFF16A34A),
                              tooltip: 'Thêm chương',
                              onTap: () => context.push('/add-chapter/${manga.id}'),
                            ),
                            _ActionBtn(
                              icon: Icons.edit_note_rounded,
                              color: Colors.blueAccent,
                              tooltip: 'Quản lý chương',
                              onTap: () => context.push('/creator/manage-chapters/${manga.id}'),
                            ),
                            _ActionBtn(
                              icon: Icons.edit_outlined,
                              color: Colors.orange,
                              tooltip: 'Sửa thông tin',
                              onTap: () => context.push('/creator/edit-manga/${manga.id}', extra: manga),
                            ),
                          ]),
                        ]),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, __) => Center(child: Text('Lỗi: $err')),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _ActionBtn({required this.icon, required this.color, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
        ),
      ),
    );
  }
}