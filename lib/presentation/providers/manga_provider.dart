import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/repositories/manga_repository_impl.dart';
import '../../domain/entities/manga.dart';
import '../../domain/repositories/manga_repository.dart';

// 1. Khởi tạo instance Firestore tập trung
final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

// 2. Khởi tạo Provider quản lý Repository
final mangaRepositoryProvider = Provider<MangaRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return FirebaseMangaRepository(firestore);
});

// 3. Lắng nghe danh sách truyện thời gian thực từ Firestore đổ về HomeScreen
final mangaListProvider = StreamProvider<List<Manga>>((ref) {
  final repository = ref.watch(mangaRepositoryProvider);
  return repository.watchMangas();
});

// 4. Lấy chi tiết một bộ truyện dựa trên ID (Dùng cho màn hình MangaDetailScreen)
final mangaDetailProvider = FutureProvider.family<Manga?, String>((ref, id) {
  final repository = ref.watch(mangaRepositoryProvider);
  return repository.getMangaById(id);
});