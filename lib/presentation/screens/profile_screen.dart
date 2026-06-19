import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../widgets/creator_request_dialog.dart';

const _kPrimary   = Color(0xFF533AB7);
const _kPrimaryBg = Color(0xFFF4F2FD);
const _kSurface   = Color(0xFFFFFFFF);
const _kTextMain  = Color(0xFF1A1A2E);
const _kTextSub   = Color(0xFF8A8AA0);
const _kDivider   = Color(0xFFE8E8F0);
const _kRadius    = 14.0;

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final isAnonymous = currentUser?.isAnonymous ?? true;
    final userEmail   = isAnonymous ? 'Khách' : (currentUser?.email ?? 'Không có email');

    final userAsync = ref.watch(currentUserProvider);
    final userRole  = userAsync.value?.role ?? (isAnonymous ? 'guest' : 'user');

    return Scaffold(
      backgroundColor: _kPrimaryBg,
      body: CustomScrollView(
        slivers: [
          // ── Header area ──
          SliverToBoxAdapter(
            child: Container(
              color: _kSurface,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  child: Column(
                    children: [
                      // App bar row
                      Row(children: [
                        const Text(
                          'Trang cá nhân',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _kTextMain),
                        ),
                      ]),
                      const SizedBox(height: 28),

                      // ── Avatar ──
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _kPrimaryBg,
                          border: Border.all(color: _kDivider, width: 2),
                        ),
                        child: Icon(
                          isAnonymous ? Icons.account_circle_outlined : Icons.person_rounded,
                          size: 44,
                          color: _kPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ── Email ──
                      Text(
                        userEmail,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _kTextMain),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),

                      // ── Role badge ──
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getRoleColor(userRole).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _roleLabel(userRole),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _getRoleColor(userRole),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Body ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Role-based actions ──
                  if (userRole == 'admin' ||
                      userRole == 'creator' ||
                      (!isAnonymous && userRole == 'user') ||
                      isAnonymous) ...[
                    _SectionLabel(label: 'Hoạt động'),
                    _MenuCard(items: [
                      if (userRole == 'admin')
                        _MenuItem(
                          icon: Icons.admin_panel_settings_rounded,
                          iconColor: Colors.redAccent,
                          title: 'Bảng điều khiển Admin',
                          subtitle: 'Duyệt quyền dịch giả, quản lý ứng dụng',
                          onTap: () => context.push('/admin/requests'),
                        ),
                      if (userRole == 'creator' || userRole == 'admin')
                        _MenuItem(
                          icon: Icons.post_add_rounded,
                          iconColor: Colors.blueAccent,
                          title: 'Studio của dịch giả',
                          subtitle: 'Đăng truyện mới, quản lý chương',
                          onTap: () => context.push('/creator/studio'),
                        ),
                      if (!isAnonymous && userRole == 'user')
                        _MenuItem(
                          icon: Icons.cloud_upload_outlined,
                          iconColor: _kPrimary,
                          title: 'Đăng ký làm Creator',
                          subtitle: 'Gửi yêu cầu đăng tải nội dung truyện',
                          onTap: () {
                            if (currentUser != null) {
                              showCreatorRequestDialog(context, ref, currentUser.uid);
                            }
                          },
                        ),
                      if (isAnonymous)
                        _MenuItem(
                          icon: Icons.person_add_alt_1_rounded,
                          iconColor: _kPrimary,
                          title: 'Đăng ký tài khoản',
                          subtitle: 'Lưu trữ lịch sử đọc của bạn',
                          onTap: () => context.go('/register'),
                        ),
                    ]),
                    const SizedBox(height: 20),
                  ],

                  // ── System ──
                  const _SectionLabel(label: 'Hệ thống'),
                  _MenuCard(items: [
                    _MenuItem(
                      icon: Icons.settings_rounded,
                      title: 'Cài đặt ứng dụng',
                      subtitle: 'Giao diện, thông báo, lưu trữ...',
                      onTap: () => context.push('/settings'),
                    ),
                    _MenuItem(
                      icon: Icons.help_outline_rounded,
                      title: 'Trợ giúp & Hỗ trợ',
                      subtitle: 'FAQ, Báo cáo lỗi',
                      onTap: () {},
                    ),
                  ]),
                  const SizedBox(height: 28),

                  // ── Sign out ──
                  SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        if (context.mounted) context.go('/login');
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_kRadius)),
                      ),
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: Text(
                        isAnonymous ? 'Thoát chế độ Guest' : 'Đăng xuất',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':   return Colors.redAccent;
      case 'creator':
      case 'translator': return Colors.blueAccent;
      default:        return _kPrimary;
    }
  }

  String _roleLabel(String role) {
    switch (role.toLowerCase()) {
      case 'admin':   return 'ADMIN';
      case 'creator': return 'CREATOR';
      case 'translator': return 'TRANSLATOR';
      case 'guest':   return 'KHÁCH';
      default:        return 'THÀNH VIÊN';
    }
  }
}

// ── Shared section widgets ──────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 10),
    child: Text(
      label,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _kTextSub, letterSpacing: 0.5),
    ),
  );
}

class _MenuCard extends StatelessWidget {
  final List<_MenuItem> items;
  const _MenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(_kRadius),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: List.generate(items.length, (i) {
          final isLast = i == items.length - 1;
          return Column(
            children: [
              items[i],
              if (!isLast)
                const Divider(height: 1, thickness: 1, color: _kDivider, indent: 54, endIndent: 0),
            ],
          );
        }),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    this.iconColor = _kTextSub,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _kTextMain)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: _kTextSub)),
      trailing: const Icon(Icons.chevron_right_rounded, size: 18, color: _kTextSub),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}