import '../entities/manga.dart';

abstract class MangaRepository {
  Stream<List<Manga>> watchMangas();
  Future<Manga?> getMangaById(String id);
  Future<void> createManga(Manga manga);
  Future<void> updateManga(Manga manga);
  Future<void> deleteManga(String id);
}