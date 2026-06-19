import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/manga_provider.dart';
import '../../domain/entities/manga.dart';

const _kPrimary   = Color(0xFF533AB7);
const _kPrimaryBg = Color(0xFFF4F2FD);
const _kSurface   = Color(0xFFFFFFFF);
const _kTextMain  = Color(0xFF1A1A2E);
const _kTextSub   = Color(0xFF8A8AA0);
const _kDivider   = Color(0xFFE8E8F0);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _searchQuery  = '';
  String _selectedType = 'Tất cả';
  final PageController _bannerController = PageController();
  final List<String> _types = ['Tất cả', 'Manga', 'Manhwa', 'Comic'];

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mangaListAsync = ref.watch(mangaListProvider);

    return Scaffold(
      backgroundColor: _kPrimaryBg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── App bar ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    // Wordmark
                    RichText(
                      text: const TextSpan(
                        children: [
                          TextSpan(
                            text: 'Manga',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: _kTextMain,
                              letterSpacing: -0.5,
                            ),
                          ),
                          TextSpan(
                            text: 'K',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: _kPrimary,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    // Avatar button
                    GestureDetector(
                      onTap: () => context.push('/profile'),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _kSurface,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.person_outline_rounded, size: 20, color: _kPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Search bar ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Container(
                  decoration: BoxDecoration(
                    color: _kSurface,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                    style: const TextStyle(fontSize: 14, color: _kTextMain),
                    decoration: const InputDecoration(
                      hintText: 'Tìm truyện, tác giả...',
                      hintStyle: TextStyle(color: _kTextSub, fontSize: 14),
                      prefixIcon: Icon(Icons.search_rounded, size: 20, color: _kTextSub),
                      filled: false,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
            ),

            // ── Filter chips ──
            SliverToBoxAdapter(
              child: SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  itemCount: _types.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final selected = _selectedType == _types[i];
                    return GestureDetector(
                      onTap: () => setState(() => _selectedType = _types[i]),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: selected ? _kPrimary : _kSurface,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: selected
                              ? [BoxShadow(color: _kPrimary.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))]
                              : [],
                        ),
                        child: Text(
                          _types[i],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: selected ? Colors.white : _kTextSub,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // ── Section label ──
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Text(
                  'Tất cả truyện',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: _kTextMain),
                ),
              ),
            ),

            // ── Grid ──
            mangaListAsync.when(
              data: (mangas) {
                final filtered = mangas.where((m) {
                  final matchesSearch = m.title.toLowerCase().contains(_searchQuery);
                  final matchesType   = _selectedType == 'Tất cả' || m.type == _selectedType;
                  return matchesSearch && matchesType;
                }).toList();

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.58,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 12,
                    ),
                    delegate: SliverChildBuilderDelegate(
                          (ctx, i) => _MangaCard(manga: filtered[i]),
                      childCount: filtered.length,
                    ),
                  ),
                );
              },
              loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
              error: (err, _) => SliverFillRemaining(child: Center(child: Text('Lỗi: $err'))),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

class _MangaCard extends StatelessWidget {
  final Manga manga;
  const _MangaCard({required this.manga});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (manga.id.isNotEmpty) {
          context.push('/manga/${manga.id}');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lỗi: Không tìm thấy ID của bộ truyện này!')),
          );
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Cover ──
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    manga.coverUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: _kDivider,
                      child: const Icon(Icons.broken_image_outlined, color: _kTextSub),
                    ),
                    loadingBuilder: (_, child, progress) =>
                    progress == null ? child : Container(color: _kDivider),
                  ),
                  // Rating badge
                  Positioned(
                    bottom: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.star_rounded, size: 10, color: Colors.amber),
                        const SizedBox(width: 2),
                        Text(
                          manga.ratingAvg.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),

          // ── Title ──
          Text(
            manga.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _kTextMain,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}