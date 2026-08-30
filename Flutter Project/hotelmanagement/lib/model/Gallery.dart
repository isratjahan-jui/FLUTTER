class Gallery {
  final int id;
  final String imageUrl;
  final String? category;

  Gallery({required this.id, required this.imageUrl, this.category});

  factory Gallery.fromJson(Map<String, dynamic> json) {
    return Gallery(
      id: json['id'],
      imageUrl: json['imageUrl'],
      category: json['category'],
    );
  }
}
