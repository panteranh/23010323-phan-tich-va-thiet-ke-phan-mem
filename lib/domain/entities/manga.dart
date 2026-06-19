class Manga {
  final String id;
  final String title;
  final String author;
  final String description;
  final List<String> categories;
  final String type; // manga, manhwa, comic
  final String status;
  final String coverUrl;
  final double ratingAvg;
  final int totalViews;
  final String creatorId;
  final List<dynamic>? chapters;

  Manga({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.categories,
    required this.type,
    required this.status,
    required this.coverUrl,
    required this.ratingAvg,
    required this.totalViews,
    required this.creatorId,
    this.chapters,
  });

  factory Manga.fromMap(Map<String, dynamic> map, {required String id}) {
    return Manga(
      id: id,
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      coverUrl: map['coverUrl'] ?? '',
      description: map['description'] ?? '',
      type: map['type'] ?? 'Manga',
      ratingAvg: (map['ratingAvg'] ?? 0.0).toDouble(),
      totalViews: map['totalViews'] ?? 0,
      categories: List<String>.from(map['categories'] ?? []),
      creatorId: map['creatorId'] ?? '',
      chapters: map['chapters'],

      // BỔ SUNG DÒNG NÀY: Lấy trạng thái từ Firebase, mặc định là 'Đang tiến hành' nếu rỗng
      status: map['status'] ?? 'Đang tiến hành',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'description': description,
    'categories': categories,
    'type': type,
    'status': status,
    'coverUrl': coverUrl,
    'ratingAvg': ratingAvg,
    'totalViews': totalViews,
    'creatorId': creatorId,
    'chapters': chapters,
  };
}