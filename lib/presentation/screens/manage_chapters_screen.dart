import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const _kPrimary   = Color(0xFF533AB7);
const _kPrimaryBg = Color(0xFFF4F2FD);
const _kSurface   = Color(0xFFFFFFFF);
const _kTextMain  = Color(0xFF1A1A2E);
const _kTextSub   = Color(0xFF8A8AA0);
const _kRadius    = 14.0;

class ManageChaptersScreen extends StatelessWidget {
  final String mangaId;
  const ManageChaptersScreen({super.key, required this.mangaId});

  Future<void> _deleteChapter(BuildContext context, List<dynamic> all, int idx) async {
    all.removeAt(idx);
    await FirebaseFirestore.instance.collection('manga').doc(mangaId).update({'chapters': all});

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Đã xóa chương thành công!'),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kPrimaryBg,
      appBar: AppBar(
        backgroundColor: _kPrimaryBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded, color: _kTextMain), onPressed: () => Navigator.pop(context)),
        title: const Text('Quản lý chương', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _kTextMain)),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('manga').doc(mangaId).snapshots(),
        builder: (ctx, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final data     = snap.data!.data() as Map<String, dynamic>?;
          final chapters = List<dynamic>.from(data?['chapters'] ?? []);

          if (chapters.isEmpty) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.layers_clear_outlined, size: 52, color: _kTextSub.withValues(alpha: 0.4)),
                const SizedBox(height: 12),
                const Text('Bộ truyện này chưa có chương nào.', style: TextStyle(color: _kTextSub)),
              ]),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: chapters.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final ch    = chapters[i] as Map<String, dynamic>;
              final title = ch['title'] ?? 'Không rõ tên';
              final num   = ch['chapterNumber'] ?? '?';
              final pages = (ch['pages'] as List).length;

              return Container(
                decoration: BoxDecoration(
                  color: _kSurface,
                  borderRadius: BorderRadius.circular(_kRadius),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 2))],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: _kPrimaryBg, borderRadius: BorderRadius.circular(10)),
                    child: Center(child: Text('$num', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: _kPrimary))),
                  ),
                  title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _kTextMain)),
                  subtitle: Text('$pages trang ảnh', style: const TextStyle(fontSize: 12, color: _kTextSub)),
                  trailing: IconButton(
                    icon: Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.delete_outline_rounded, size: 16, color: Colors.redAccent),
                    ),
                    onPressed: () => _deleteChapter(ctx, chapters, i),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}