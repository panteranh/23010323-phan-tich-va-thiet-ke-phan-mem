import 'package:flutter/material.dart';

const _kPrimary   = Color(0xFF533AB7);
const _kPrimaryBg = Color(0xFFF4F2FD);
const _kSurface   = Color(0xFFFFFFFF);
const _kTextMain  = Color(0xFF1A1A2E);
const _kTextSub   = Color(0xFF8A8AA0);
const _kRadius    = 14.0;

class BlockedUsersScreen extends StatelessWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const blockedUsers = <String>[];

    return Scaffold(
      backgroundColor: _kPrimaryBg,
      appBar: AppBar(
        backgroundColor: _kPrimaryBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded, color: _kTextMain), onPressed: () => Navigator.pop(context)),
        title: const Text('Danh sách đã chặn', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _kTextMain)),
      ),
      body: blockedUsers.isEmpty
          ? Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.block_outlined, size: 52, color: _kTextSub.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          const Text('Bạn chưa chặn người dùng nào.', style: TextStyle(color: _kTextSub)),
        ]),
      )
          : ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: blockedUsers.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => Container(
          decoration: BoxDecoration(
            color: _kSurface,
            borderRadius: BorderRadius.circular(_kRadius),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Container(
              width: 40, height: 40,
              decoration: const BoxDecoration(color: _kPrimaryBg, shape: BoxShape.circle),
              child: const Icon(Icons.person_outline_rounded, size: 18, color: _kPrimary),
            ),
            title: Text(blockedUsers[i], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _kTextMain)),
            trailing: TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(foregroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(horizontal: 12)),
              child: const Text('Bỏ chặn', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ),
    );
  }
}