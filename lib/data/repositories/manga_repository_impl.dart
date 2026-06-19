import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/manga.dart';
import '../../domain/repositories/manga_repository.dart';

class FirebaseMangaRepository implements MangaRepository {
  final FirebaseFirestore _firestore;

  FirebaseMangaRepository(this._firestore);

  CollectionReference get _mangaCollection => _firestore.collection('manga');

  @override
  Stream<List<Manga>> watchMangas() {
    return _mangaCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Manga.fromMap(data, id: doc.id);
      }).toList();
    });
  }

  @override
  Future<Manga?> getMangaById(String id) async {
    try {
      final doc = await _mangaCollection.doc(id).get();
      if (doc.exists && doc.data() != null) {
        return Manga.fromMap(doc.data() as Map<String, dynamic>, id: doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Lỗi khi lấy thông tin truyện: $e');
    }
  }

  @override
  Future<void> createManga(Manga manga) async {
    try {
      await _mangaCollection.add({
        'title': manga.title,
        'author': manga.author,
        'coverUrl': manga.coverUrl,
        'description': manga.description,
        'type': manga.type,
        'ratingAvg': manga.ratingAvg,
        'totalViews': manga.totalViews,
        'categories': manga.categories,
        'creatorId': manga.creatorId,
        'status': manga.status,
        'chapters': [],
        'createdAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Lỗi khi thêm truyện mới: $e');
    }
  }

  @override
  Future<void> updateManga(Manga manga) async {
    try {
      await _mangaCollection.doc(manga.id).update({
        'title': manga.title,
        'author': manga.author,
        'coverUrl': manga.coverUrl,
        'description': manga.description,
        'type': manga.type,
        'status': manga.status,
        'categories': manga.categories,
      });
    } catch (e) {
      throw Exception('Lỗi khi cập nhật thông tin truyện: $e');
    }
  }

  @override
  Future<void> deleteManga(String id) async {
    try {
      await _mangaCollection.doc(id).delete();
    } catch (e) {
      throw Exception('Lỗi khi xóa truyện: $e');
    }
  }
}