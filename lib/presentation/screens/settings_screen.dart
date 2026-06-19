import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/settings_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

const _kPrimary = Color(0xFF533AB7);
const _kPrimaryBg = Color(0xFFF4F2FD);
const _kSurface = Color(0xFFFFFFFF);
const _kTextMain = Color(0xFF1A1A2E);
const _kTextSub = Color(0xFF8A8AA0);
const _kDivider = Color(0xFFE8E8F0);
const _kRadius = 14.0;

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _cacheSizeStr = 'Đang tính toán...';
  String _appVersionStr = 'v1.0.0 (Build 1)';

  @override
  void initState() {
    super.initState();
    _initializeGoogleSignIn();
    _calculateCacheSize();
    _loadAppVersion();
  }

  Future<void> _initializeGoogleSignIn() async {
    try {
      await GoogleSignIn.instance.initialize();
    } catch (e) {
      debugPrint('Google Sign-In init error: $e');
    }
  }

  Future<void> _calculateCacheSize() async {
    try {
      final cacheDir = await getTemporaryDirectory();
      int total = 0;
      if (await cacheDir.exists()) {
        cacheDir.listSync(recursive: true).forEach((f) {
          if (f is File) total += f.lengthSync();
        });
      }
      setState(() => _cacheSizeStr = '${(total / (1024 * 1024)).toStringAsFixed(2)} MB');
    } catch (_) {
      setState(() => _cacheSizeStr = 'Không thể tính dung lượng');
    }
  }

  Future<void> _loadAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() => _appVersionStr = 'v${info.version} (Build ${info.buildNumber})');
  }

  Future<void> _clearAppCache() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đang xóa bộ nhớ đệm...'), duration: Duration(milliseconds: 800)),
    );
    await DefaultCacheManager().emptyCache();
    await _calculateCacheSize();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã dọn dẹp bộ nhớ đệm thành công!')),
      );
    }
  }

  void _showThemeBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _kSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Chọn giao diện',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _kTextMain)),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.brightness_auto, color: _kPrimary),
              title: const Text('Tự động theo hệ thống', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement theme mode = system
              },
            ),
            ListTile(
              leading: const Icon(Icons.light_mode, color: Colors.orange),
              title: const Text('Giao diện Sáng', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement theme mode = light
              },
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode, color: Colors.indigo),
              title: const Text('Giao diện Tối', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement theme mode = dark
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openWebUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể mở: $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: _kPrimaryBg,
      appBar: AppBar(
        backgroundColor: _kPrimaryBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _kTextMain),
          onPressed: () => context.pop(),
        ),
        title: const Text('Cài đặt', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _kTextMain)),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        children: [
          // 1. TÀI KHOẢN & BẢO MẬT
          _SectionLabel(label: 'Tài khoản & Bảo mật'),
          _SettingsCard(children: [
            _TapTile(
              icon: Icons.manage_accounts_outlined,
              title: 'Chỉnh sửa hồ sơ',
              subtitle: 'Thay đổi avatar, tên hiển thị',
              onTap: () => context.push('/profile/edit'),
            ),
            _TapTile(
              icon: Icons.lock_outline_rounded,
              title: 'Đổi mật khẩu',
              subtitle: 'Cập nhật mật khẩu bảo mật',
              onTap: () => context.push('/profile/change-password'),
            ),
            _TapTile(
              icon: Icons.link_rounded,
              title: 'Liên kết tài khoản',
              subtitle: 'Quản lý Google',
              onTap: () async {
                try {
                  final googleUser = await GoogleSignIn.instance.authenticate();
                  if (googleUser == null) return;

                  final googleAuth = await googleUser.authentication;

                  final credential = GoogleAuthProvider.credential(
                    idToken: googleAuth.idToken,
                  );

                  await FirebaseAuth.instance.currentUser?.linkWithCredential(credential);

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Liên kết tài khoản Google thành công!')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Liên kết thất bại: $e')),
                    );
                  }
                }
              },
            ),
            _SwitchTile(
              icon: Icons.cloud_sync_outlined,
              title: 'Đồng bộ đám mây',
              subtitle: 'Lưu lịch sử đọc xuyên thiết bị',
              value: settings.cloudSync,
              onChanged: (v) => notifier.toggleCloudSync(v),
            ),
            _TapTile(
              icon: Icons.person_remove_outlined,
              title: 'Xóa tài khoản',
              subtitle: 'Xóa vĩnh viễn dữ liệu của bạn',
              isDestructive: true,
              onTap: () => showDialog(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  title: const Text('Xóa tài khoản?'),
                  content: const Text('Hành động này không thể hoàn tác. Toàn bộ lịch sử đọc và tài khoản sẽ bị xóa vĩnh viễn.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Hủy')),
                    TextButton(
                      onPressed: () async {
                        try {
                          final user = FirebaseAuth.instance.currentUser;
                          if (user != null) {
                            await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
                            await user.delete();
                          }
                          if (context.mounted) {
                            Navigator.pop(dialogContext);
                            context.go('/login');
                          }
                        } catch (_) {
                          if (context.mounted) {
                            Navigator.pop(dialogContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Vui lòng đăng nhập lại trước khi thực hiện hành động này.')),
                            );
                          }
                        }
                      },
                      child: const Text('Xóa vĩnh viễn', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              ),
            ),
          ]),

          // 2. GIAO DIỆN & ĐỌC TRUYỆN
          _SectionLabel(label: 'Trải nghiệm đọc & Giao diện'),
          _SettingsCard(children: [
            _TapTile(
              icon: Icons.palette_outlined,
              title: 'Giao diện (Theme)',
              subtitle: 'Đổi chế độ Sáng / Tối',
              onTap: _showThemeBottomSheet,
            ),
            _SwitchTile(
              icon: Icons.volume_up_outlined,
              title: 'Lật trang bằng phím âm lượng',
              subtitle: 'Sử dụng phím cứng để lật',
              value: settings.volumeKeyNav,
              onChanged: (v) => notifier.toggleVolumeKeyNav(v),
            ),
            _SwitchTile(
              icon: Icons.lightbulb_outline,
              title: 'Chống ngủ màn hình',
              subtitle: 'Sáng màn hình khi đang đọc',
              value: settings.keepScreenAwake,
              onChanged: (v) => notifier.toggleKeepScreenAwake(v),
            ),
          ]),

          // 3. LƯU TRỮ & TẢI XUỐNG
          _SectionLabel(label: 'Lưu trữ & Tải xuống'),
          _SettingsCard(children: [
            _TapTile(
              icon: Icons.pie_chart_outline_rounded,
              title: 'Thống kê dung lượng',
              subtitle: _cacheSizeStr,
              onTap: () {},
            ),
            _TapTile(
              icon: Icons.cleaning_services_outlined,
              title: 'Xóa bộ nhớ đệm',
              subtitle: 'Giải phóng ảnh lưu tạm',
              onTap: _clearAppCache,
            ),
            _SwitchTile(
              icon: Icons.wifi_rounded,
              title: 'Chỉ tải qua Wi-Fi',
              subtitle: 'Tiết kiệm dữ liệu di động',
              value: settings.wifiOnlyDownload,
              onChanged: (v) => notifier.toggleWifiOnlyDownload(v),
            ),
            _SwitchTile(
              icon: Icons.delete_sweep_outlined,
              title: 'Dọn dẹp thông minh',
              subtitle: 'Tự xóa truyện tải về sau khi đọc',
              value: settings.autoDeleteRead,
              onChanged: (v) => notifier.toggleAutoDeleteRead(v),
            ),
          ]),

          // 4. THÔNG BÁO
          _SectionLabel(label: 'Thông báo'),
          _SettingsCard(children: [
            _SwitchTile(
              icon: Icons.library_books_outlined,
              title: 'Chương mới của truyện theo dõi',
              subtitle: 'Nhận thông báo ngay lập tức',
              value: settings.notifyNewChapter,
              onChanged: (v) => notifier.toggleNotifyNewChapter(v),
            ),
            _SwitchTile(
              icon: Icons.forum_outlined,
              title: 'Tương tác bình luận',
              subtitle: 'Khi có người trả lời bạn',
              value: settings.notifyComments,
              onChanged: (v) => notifier.toggleNotifyComments(v),
            ),
            _SwitchTile(
              icon: Icons.do_not_disturb_alt_rounded,
              title: 'Chế độ Không làm phiền',
              subtitle: 'Tắt thông báo từ 23:00 – 06:00',
              value: settings.doNotDisturb,
              onChanged: (v) => notifier.toggleDoNotDisturb(v),
            ),
          ]),

          // 5. QUYỀN RIÊNG TƯ & AN TOÀN
          _SectionLabel(label: 'Quyền riêng tư & An toàn'),
          _SettingsCard(children: [
            _SwitchTile(
              icon: Icons.visibility_off_outlined,
              title: 'Chế độ ẩn danh',
              subtitle: 'Không lưu lịch sử đọc',
              value: settings.incognitoMode,
              onChanged: (v) => notifier.toggleIncognitoMode(v),
            ),
            _SwitchTile(
              icon: Icons.no_adult_content,
              title: 'Lọc nội dung nhạy cảm (18+)',
              subtitle: 'Làm mờ truyện có yếu tố nhạy cảm',
              value: settings.nsfwFilter,
              onChanged: (v) => notifier.toggleNsfwFilter(v),
            ),
            _TapTile(
              icon: Icons.block_flipped,
              title: 'Danh sách đã chặn',
              subtitle: 'Quản lý người dùng bị chặn',
              onTap: () => context.push('/blocked-users'),
            ),
          ]),

          // 6. THÔNG TIN & HỖ TRỢ
          _SectionLabel(label: 'Thông tin & Hỗ trợ'),
          _SettingsCard(children: [
            _TapTile(
              icon: Icons.help_outline_rounded,
              title: 'Trung tâm trợ giúp',
              subtitle: 'Câu hỏi thường gặp (FAQ)',
              onTap: () => _openWebUrl('https://yourdomain.com/faq'),
            ),
            _TapTile(
              icon: Icons.bug_report_outlined,
              title: 'Báo cáo lỗi & Góp ý',
              subtitle: 'Gửi phản hồi cho lập trình viên',
              onTap: () => _openWebUrl('https://yourdomain.com/report'),
            ),
            _TapTile(
              icon: Icons.star_rate_rounded,
              title: 'Đánh giá ứng dụng',
              subtitle: 'Cho chúng mình 5 sao nhé ⭐',
              onTap: () {},
            ),
            _TapTile(
              icon: Icons.description_outlined,
              title: 'Điều khoản & Chính sách',
              subtitle: 'Quy định sử dụng nền tảng',
              onTap: () => _openWebUrl('https://yourdomain.com/privacy'),
            ),
            ListTile(
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _kPrimaryBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.info_outline_rounded, size: 18, color: _kTextSub),
              ),
              title: const Text('Phiên bản ứng dụng',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _kTextMain)),
              trailing: Text(_appVersionStr, style: const TextStyle(fontSize: 12, color: _kTextSub)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            ),
          ]),

          const SizedBox(height: 36),
        ],
      ),
    );
  }
}

// ==================== HELPER WIDGETS ====================

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, top: 24, bottom: 10),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: _kTextSub,
        letterSpacing: 0.4,
      ),
    ),
  );
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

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
        children: List.generate(children.length, (i) {
          final isLast = i == children.length - 1;
          return Column(
            children: [
              children[i],
              if (!isLast)
                const Divider(height: 1, thickness: 1, color: _kDivider, indent: 54),
            ],
          );
        }),
      ),
    );
  }
}

class _TapTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDestructive;
  final VoidCallback onTap;

  const _TapTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isDestructive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? Colors.redAccent : _kPrimary;
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDestructive ? Colors.redAccent : _kTextMain,
        ),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: _kTextSub)),
      trailing: const Icon(Icons.chevron_right_rounded, size: 18, color: _kTextSub),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: _kPrimaryBg, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 18, color: _kPrimary),
      ),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _kTextMain)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: _kTextSub)),
      trailing: Switch(value: value, onChanged: onChanged, activeColor: _kPrimary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}