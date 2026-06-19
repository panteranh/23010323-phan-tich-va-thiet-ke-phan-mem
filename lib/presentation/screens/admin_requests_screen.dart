import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const _kPrimary   = Color(0xFF533AB7);
const _kPrimaryBg = Color(0xFFF4F2FD);
const _kSurface   = Color(0xFFFFFFFF);
const _kTextMain  = Color(0xFF1A1A2E);
const _kTextSub   = Color(0xFF8A8AA0);
const _kRadius    = 14.0;

class AdminRequestsScreen extends StatelessWidget {
  const AdminRequestsScreen({super.key});

  Future<void> _approveRequest(BuildContext context, String userId) async {
    final fs    = FirebaseFirestore.instance;
    final batch = fs.batch();
    batch.update(fs.collection('users').doc(userId), {'role': 'creator'});
    batch.update(fs.collection('creator_requests').doc(userId), {'status': 'approved'});
    await batch.commit();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Đã duyệt quyền Creator thành công!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Future<void> _rejectRequest(BuildContext context, String userId) async {
    await FirebaseFirestore.instance.collection('creator_requests').doc(userId).update({'status': 'rejected'});
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Đã từ chối yêu cầu.'),
        backgroundColor: Colors.orange,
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
        title: const Text('Duyệt quyền Creator', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _kTextMain)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('creator_requests').where('status', isEqualTo: 'pending').snapshots(),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.inbox_outlined, size: 52, color: _kTextSub.withValues(alpha: 0.4)),
                const SizedBox(height: 12),
                const Text('Hiện không có yêu cầu nào đang chờ duyệt.', style: TextStyle(color: _kTextSub)),
              ]),
            );
          }

          final requests = snap.data!.docs;
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: requests.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final req    = requests[i].data() as Map<String, dynamic>;
              final userId = req['userId'] ?? '';
              final reason = req['reason'] ?? 'Không có lý do';

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _kSurface,
                  borderRadius: BorderRadius.circular(_kRadius),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 2))],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(color: _kPrimaryBg, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.person_outline_rounded, size: 18, color: _kPrimary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(userId, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _kTextMain), overflow: TextOverflow.ellipsis)),
                  ]),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: _kPrimaryBg, borderRadius: BorderRadius.circular(8)),
                    child: Text(reason, style: const TextStyle(fontSize: 13, color: _kTextSub)),
                  ),
                  const SizedBox(height: 14),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    OutlinedButton(
                      onPressed: () => _rejectRequest(ctx, userId),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      child: const Text('Từ chối', style: TextStyle(fontSize: 13)),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () => _approveRequest(ctx, userId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      child: const Text('Phê duyệt', style: TextStyle(fontSize: 13)),
                    ),
                  ]),
                ]),
              );
            },
          );
        },
      ),
    );
  }
}