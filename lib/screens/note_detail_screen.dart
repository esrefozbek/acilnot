// lib/screens/note_detail_screen.dart
import 'package:flutter/material.dart';
import '../../note.dart'; // Note modelimizi import ediyoruz
import '../../database_helper.dart'; // DatabaseHelper'ı import ediyoruz

class NoteDetailScreen extends StatefulWidget {
  final Note note; // Görüntülenecek not nesnesi
  final VoidCallback
      onNoteUpdated; // Not güncellendiğinde listeyi yenilemek için callback
  final VoidCallback
      onNoteDeleted; // Not silindiğinde listeyi yenilemek için callback

  const NoteDetailScreen({
    super.key,
    required this.note,
    required this.onNoteUpdated,
    required this.onNoteDeleted,
  });

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  // Notun güncel hali (düzenleme sonrası güncellenecek)
  late Note _currentNote;

  @override
  void initState() {
    super.initState();
    _currentNote = widget.note; // İlk başta gelen notu ata
  }

  // Notu düzenlemek için diyalog kutusu
  Future<void> _editNoteDialog(BuildContext context) async {
    final TextEditingController titleController =
        TextEditingController(text: _currentNote.title);
    final TextEditingController contentController =
        TextEditingController(text: _currentNote.content);

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        // Dialog için ayrı bir context kullanıldı
        return AlertDialog(
          title: const Text(
            'Edit this Note',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22,
                color: Color.fromARGB(255, 255, 59, 59)),
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(hintText: 'Header'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: contentController,
                  decoration: const InputDecoration(hintText: 'Content'),
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text(
                'Cancel',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color.fromARGB(255, 255, 121, 121)),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Diyalogu kapat
              },
            ),
            TextButton(
              child: const Text(
                'save',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color.fromARGB(255, 255, 5, 5)),
              ),
              onPressed: () async {
                final String newTitle = titleController.text.trim();
                final String newContent = contentController.text.trim();

                if (newTitle.isNotEmpty && newContent.isNotEmpty) {
                  // Notu güncelle
                  final updatedNote = Note(
                    id: _currentNote.id,
                    title: newTitle,
                    content: newContent,
                  );
                  await DatabaseHelper.instance.updateNote(updatedNote);

                  setState(() {
                    _currentNote =
                        updatedNote; // Detay sayfasını güncel not ile yenile
                  });

                  widget
                      .onNoteUpdated(); // Liste ekranını güncellemek için callback çağır
                  if (!mounted) return;
                  Navigator.of(dialogContext).pop(); // Diyalogu kapat
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('the note updated!')),
                  );
                } else {
                  if (!mounted) return;
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    // Diyalog context'i kullanıldı
                    const SnackBar(
                      content: Text('header and content cannot be empty!'),
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  // Notu silmek için onay diyalog kutusu
  Future<void> _confirmDeleteDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(
            'delete this Note',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22,
                color: Color.fromARGB(255, 255, 62, 62)),
          ),
          content: const Text('Are you sure you want to delete this note?'),
          actions: <Widget>[
            TextButton(
              child: const Text(
                'CANCEL',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    color: Color.fromARGB(255, 131, 131, 131)),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text(
                'DELETE',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    color: Color.fromARGB(255, 255, 0, 0)),
              ),
              onPressed: () async {
                if (_currentNote.id != null) {
                  await DatabaseHelper.instance.deleteNote(_currentNote.id!);
                  widget
                      .onNoteDeleted(); // Liste ekranını güncellemek için callback çağır
                  if (!mounted) return;
                  Navigator.of(dialogContext).pop(); // Onay diyaloğunu kapat
                  Navigator.of(context)
                      .pop(); // Detay sayfasını kapat ve liste ekranına dön
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('The note deleted!')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 34, 34, 34),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(108, 99, 211, 255),
        iconTheme: const IconThemeData(
          color: Color.fromARGB(255, 150, 248, 255), // 👈 Geri ok simgesi rengi
        ),
        title: const Text(
          'Details',
          style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 32,
              color: Color.fromARGB(255, 170, 170, 170)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () => _editNoteDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete,
                color: Color.fromARGB(255, 106, 233, 255)),
            onPressed: () => _confirmDeleteDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                _currentNote.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color.fromARGB(255, 255, 161, 39),
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                _currentNote.content,
                textAlign: TextAlign.center, // 👈 ORTALAMA BURADA
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.5, // Satır yüksekliği
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(211, 209, 208, 208),
                ),
              ),
            ),
            // Diğer not detayları (örneğin oluşturulma tarihi) buraya eklenebilir
          ],
        ),
      ),
    );
  }
}
