// lib/note.dart
class Note {
  int? id;
  String title;
  String content;

  Note({this.id, required this.title, required this.content});

  // Not nesnesini bir Map'e dönüştürür (veritabanına kaydetmek için)
  Map<String, dynamic> toMap() {
    return {'id': id, 'title': title, 'content': content};
  }

  // Bir Map'ten Not nesnesi oluşturur (veritabanından okurken)
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as int?,
      title: map['title'] as String,
      content: map['content'] as String,
    );
  }
}
