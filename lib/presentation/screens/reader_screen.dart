import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:volume_controller/volume_controller.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';
import 'package:comic_manga_reader/presentation/providers/settings_provider.dart';
import 'package:comic_manga_reader/presentation/providers/connectivity_provider.dart';
import 'package:comic_manga_reader/domain/repositories/history_repository.dart';

const _kPrimary = Color(0xFF533AB7);

class ReaderScreen extends ConsumerStatefulWidget {
  final String mangaId;
  final String chapterId;
  final String mangaType;    // 'manga', 'manhwa', 'comic'
  final String chapterTitle;
  final List<String> pages;

  const ReaderScreen({
    super.key,
    required this.mangaId,
    required this.chapterId,
    required this.mangaType,
    required this.chapterTitle,
    required this.pages,
  });

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen>
    with SingleTickerProviderStateMixin {

  bool _showControls = true;
  int _currentPage = 0;
  final PageController _pageController = PageController();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Quản lý âm lượng
  double _currentVolume = 0.5;
  bool _isVolumeListenerActive = false;
  StreamSubscription<double>? _volumeSubscription;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: 1.0,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    if (widget.mangaType.toLowerCase() == 'manhwa') {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // Lấy giá trị âm lượng khởi tạo trên máy
    _initCurrentVolume();
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateReadingHistory());
  }

  Future<void> _initCurrentVolume() async {
    try {
      final volume = await VolumeController.instance.getVolume();
      if (volume != null) {
        _currentVolume = volume;
      }
    } catch (e) {
      print('Lỗi lấy âm lượng: $e');
    }
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _pageController.dispose();
    _fadeController.dispose();
    _deactivateVolumeListener();
    WakelockPlus.disable();
    super.dispose();
  }

  // --- LOGIC 1: Cập nhật lịch sử đọc truyện tuân thủ bộ lọc Ẩn danh/Đám mây ---
  void _updateReadingHistory() {
    ref.read(historyRepositoryProvider).saveReadingHistory(
      mangaId: widget.mangaId,
      chapterId: widget.chapterId,
      chapterTitle: widget.chapterTitle,
    );
  }

  /// --- LOGIC 2: Khởi tạo/Hủy lắng nghe Phím Âm LƯỢNG bằng volume_controller ---
  void _initVolumeListener(bool isManga) {
    if (_isVolumeListenerActive) return;
    _isVolumeListenerActive = true;

    // Sử dụng .instance.addListener thay vì gọi hàm khởi tạo rỗng
    VolumeController.instance.addListener((volume) {
      if (!mounted) return;

      // So sánh giá trị âm lượng mới nhận được với giá trị cũ để xác định hướng bấm
      if (volume > _currentVolume) {
        _nextPage(isManga);
      } else if (volume < _currentVolume) {
        _prevPage(isManga);
      }

      // Cập nhật lại mốc âm lượng hiện tại
      _currentVolume = volume;
    });
  }

  void _deactivateVolumeListener() {
    if (!_isVolumeListenerActive) return;
    // Sử dụng .instance.removeListener() để hủy đăng ký một cách sạch sẽ
    VolumeController.instance.removeListener();
    _isVolumeListenerActive = false;
  }

  String _getSafeImageUrl(String url) {
    final cleanUrl = url.trim();
    if (cleanUrl.contains('picsum.photos') || cleanUrl.contains('firestore.googleapis')) {
      return cleanUrl;
    }
    return 'https://wsrv.nl/?url=${Uri.encodeComponent(cleanUrl)}';
  }

  void _toggleControls() {
    if (_showControls) {
      _fadeController.reverse().then((_) {
        if (mounted) setState(() => _showControls = false);
      });
    } else {
      setState(() => _showControls = true);
      _fadeController.forward();
    }
  }

  void _onPageChanged(int page) {
    setState(() => _currentPage = page);
  }

  void _nextPage(bool isManga) {
    if (isManga) {
      if (_currentPage > 0) {
        _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      }
    } else {
      if (_currentPage < widget.pages.length - 1) {
        _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      }
    }
  }

  void _prevPage(bool isManga) {
    if (isManga) {
      if (_currentPage < widget.pages.length - 1) {
        _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      }
    } else {
      if (_currentPage > 0) {
        _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final connectivity = ref.watch(connectivityStreamProvider).value ?? [];

    final isManga = widget.mangaType.toLowerCase() == 'manga';
    final isManhwa = widget.mangaType.toLowerCase() == 'manhwa';

    // KÍCH HOẠT CHỐNG NGỦ MÀN HÌNH
    if (settings.keepScreenAwake) {
      WakelockPlus.enable();
    } else {
      WakelockPlus.disable();
    }

    // KÍCH HOẠT LẬT TRANG BẰNG PHÍM ÂM LƯỢNG
    if (settings.volumeKeyNav) {
      _initVolumeListener(isManga);
    } else {
      _deactivateVolumeListener();
    }

    // CHÈN CHỐT CHẶN: Kiểm tra nếu đang bật "Chỉ tải qua Wi-Fi" nhưng máy lại bật 4G/5G
    final bool blockNetwork = settings.wifiOnlyDownload && !connectivity.contains(ConnectivityResult.wifi);

    if (widget.pages.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.transparent, foregroundColor: Colors.white),
        body: const Center(
          child: Text('Chương này hiện chưa có nội dung ảnh.', style: TextStyle(color: Colors.white)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Nếu bị chặn mạng -> Hiển thị cảnh báo, ngược lại hiển thị Content truyện bình thường
          blockNetwork
              ? _buildWifiBlockWarning()
              : _buildReaderContent(),

          Positioned.fill(
            left: 70, right: 70, top: 80, bottom: 80,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _toggleControls,
            ),
          ),

          if (!isManhwa && !blockNetwork) ...[
            Positioned(
              left: 0, top: 0, bottom: 0, width: 70,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => _prevPage(isManga),
                child: Container(
                  color: Colors.transparent,
                  child: _showControls
                      ? const Center(child: Icon(Icons.arrow_back_ios_rounded, color: Colors.white54, size: 28))
                      : null,
                ),
              ),
            ),
            Positioned(
              right: 0, top: 0, bottom: 0, width: 70,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => _nextPage(isManga),
                child: Container(
                  color: Colors.transparent,
                  child: _showControls
                      ? const Center(child: Icon(Icons.arrow_forward_ios_rounded, color: Colors.white54, size: 28))
                      : null,
                ),
              ),
            ),
          ],

          if (_showControls)
            FadeTransition(
              opacity: _fadeAnimation,
              child: Positioned(top: 0, left: 0, right: 0, child: _buildTopBar()),
            ),

          if (_showControls)
            FadeTransition(
              opacity: _fadeAnimation,
              child: Positioned(bottom: 0, left: 0, right: 0, child: _buildBottomBar()),
            ),
        ],
      ),
    );
  }

  // Giao diện chặn khi sử dụng mạng di động lúc bật tính năng "Chỉ tải qua Wi-Fi"
  Widget _buildWifiBlockWarning() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded, color: Colors.white54, size: 64),
            SizedBox(height: 16),
            Text(
              "Đã chặn tải dữ liệu ảnh",
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              "Ứng dụng đang bật chế độ 'Chỉ tải qua Wi-Fi' để tiết kiệm dung lượng mạng di động của bạn.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReaderContent() {
    final orientation = MediaQuery.of(context).orientation;
    final type = widget.mangaType.toLowerCase();

    if (type == 'manhwa') {
      return ListView.builder(
        itemCount: widget.pages.length,
        itemBuilder: (context, index) => Image.network(
          _getSafeImageUrl(widget.pages[index]),
          fit: BoxFit.fitWidth,
          width: double.infinity,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const SizedBox(height: 400, child: Center(child: CircularProgressIndicator(color: _kPrimary)));
          },
          errorBuilder: (_, __, ___) => const SizedBox(
            height: 400,
            child: Center(child: Icon(Icons.broken_image_outlined, color: Colors.white38, size: 48)),
          ),
        ),
      );
    }

    final isManga = type == 'manga';

    if (orientation == Orientation.landscape) {
      List<List<String>> doublePages = [];
      doublePages.add([widget.pages[0]]);
      for (int i = 1; i < widget.pages.length; i += 2) {
        if (i + 1 < widget.pages.length) {
          doublePages.add([widget.pages[i], widget.pages[i + 1]]);
        } else {
          doublePages.add([widget.pages[i]]);
        }
      }

      return PageView.builder(
        controller: _pageController,
        reverse: isManga,
        onPageChanged: _onPageChanged,
        itemCount: doublePages.length,
        itemBuilder: (context, index) {
          final pair = doublePages[index];
          final orderedPair = isManga ? pair.reversed.toList() : pair;

          return Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: orderedPair.map((url) {
                  return Expanded(
                    child: Image.network(
                      _getSafeImageUrl(url),
                      fit: BoxFit.contain,
                      alignment: orderedPair.indexOf(url) == 0 ? Alignment.centerRight : Alignment.centerLeft,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(child: CircularProgressIndicator(color: _kPrimary));
                      },
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.broken_image_outlined, color: Colors.white38, size: 48),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          );
        },
      );
    }

    return PageView.builder(
      controller: _pageController,
      reverse: isManga,
      onPageChanged: _onPageChanged,
      itemCount: widget.pages.length,
      itemBuilder: (context, index) => InteractiveViewer(
        minScale: 1.0,
        maxScale: 4.0,
        child: Image.network(
          _getSafeImageUrl(widget.pages[index]),
          fit: BoxFit.contain,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const Center(child: CircularProgressIndicator(color: _kPrimary));
          },
          errorBuilder: (_, __, ___) => const Center(
            child: Icon(Icons.broken_image_outlined, color: Colors.white38, size: 48),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Colors.black.withAlpha((0.9 * 255).round()), Colors.transparent],
        ),
      ),
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 4, bottom: 20, left: 8, right: 16),
      child: Row(
        children: [
          IconButton(
            icon: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: Colors.white.withAlpha((0.1 * 255).round()), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 18),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Đang đọc truyện', style: TextStyle(color: Colors.white70, fontSize: 11)),
                Text(
                  widget.chapterTitle,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: Colors.white.withAlpha((0.1 * 255).round()), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.tune_rounded, color: Colors.white, size: 18),
            ),
            onPressed: () => _showSettingsSheet(context),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    final progress = widget.pages.isEmpty ? 0.0 : (_currentPage + 1) / widget.pages.length;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter, end: Alignment.topCenter,
          colors: [Colors.black.withAlpha((0.95 * 255).round()), Colors.transparent],
        ),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 12, top: 20, left: 16, right: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ChapterNavButton(icon: Icons.skip_previous_rounded, label: 'Chương trước', onTap: () {}),
              Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(color: Colors.white.withAlpha((0.1 * 255).round()), borderRadius: BorderRadius.circular(10)),
                child: Center(
                  child: Text(
                    widget.chapterTitle.split(':').first,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              _ChapterNavButton(icon: Icons.skip_next_rounded, label: 'Chương sau', isTrailing: true, onTap: () {}),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('Trang ${_currentPage + 1}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
              const SizedBox(width: 10),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white.withAlpha((0.15 * 255).round()),
                    valueColor: const AlwaysStoppedAnimation<Color>(_kPrimary),
                    minHeight: 4,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text('${widget.pages.length}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 36, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 20),
            const Text('Cài đặt đọc truyện', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _SettingsRow(label: 'Chế độ đọc', value: widget.mangaType == 'manhwa' ? 'Cuộn dọc' : 'Lật trang'),
            const _SettingsRow(label: 'Độ sáng', value: 'Mặc định hệ thống'),
            _SettingsRow(label: 'Hướng đọc', value: widget.mangaType == 'manga' ? 'Phải → Trái' : 'Trái → Phải'),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _ChapterNavButton extends StatelessWidget {
  final IconData icon; final String label; final bool isTrailing; final VoidCallback onTap;
  const _ChapterNavButton({required this.icon, required this.label, required this.onTap, this.isTrailing = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: isTrailing
            ? [Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)), const SizedBox(width: 4), Icon(icon, color: Colors.white70, size: 20)]
            : [Icon(icon, color: Colors.white70, size: 20), const SizedBox(width: 4), Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12))],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final String label; final String value;
  const _SettingsRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}