import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/settings_provider.dart'; // Đảm bảo đúng đường dẫn file settings_provider.dart của bạn

// Giả định cấu trúc Model dữ liệu Truyện của bạn
class MangaModel {
  final String id;
  final String title;
  final String coverUrl;
  final List<String> tags;

  const MangaModel({
    required this.id,
    required this.title,
    required this.coverUrl,
    required this.tags,
  });
}

class MangaCard extends ConsumerWidget {
  final MangaModel manga;

  const MangaCard({super.key, required this.manga});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Lắng nghe trạng thái cài đặt bộ lọc từ Riverpod
    final settings = ref.watch(settingsProvider);

    // Kiểm tra xem truyện này có chứa tag nhạy cảm hay không
    final isNsfwManga = manga.tags.contains('18+') || manga.tags.contains('NSFW');

    // Quyết định xem có kích hoạt hiệu ứng làm mờ hay không
    final shouldBlur = settings.nsfwFilter && isNsfwManga;

    return GestureDetector(
      onTap: () {
        // Nếu đang bật chế độ làm mờ bảo vệ, có thể chặn không cho bấm vào hoặc hiện cảnh báo trước
        if (shouldBlur) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Vui lòng tắt bộ lọc 18+ trong Cài đặt để xem truyện này.'),
              duration: Duration(seconds: 2),
            ),
          );
          return;
        }
        // Nếu an toàn -> Chuyển trang chi tiết truyện như bình thường
        context.push('/manga/${manga.id}');
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: Stack(
          children: [
            // Cấu trúc nội dung gốc của cái Card
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Image.network(
                    manga.coverUrl,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey,
                      child: Icon(Icons.broken_image, color: Colors.white),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    manga.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ],
            ),

            // 🟢 LOGIC SWITCH: LỌC NỘI DUNG NHẠY CẢM (18+)
            // Nếu thỏa mãn điều kiện, phủ một lớp Blur mờ mịt lên trên bề mặt Card
            if (shouldBlur)
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      color: Colors.black.withOpacity(0.4), // Phủ tối nhẹ để làm nổi bật icon cảnh báo
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.no_adult_content,
                            color: Colors.redAccent,
                            size: 36,
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Nội dung 18+',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}