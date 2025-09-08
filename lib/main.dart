// lib/main.dart
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:io' show Platform;

import 'package:readmore/readmore.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;
// Aşağıdaki satırı bırakın, diğerini silin:
import 'package:AcilNotAl/screens/note_detail_screen.dart'; // Bu tek import yeterli

import 'database_helper.dart';
import 'note.dart';

// ... (geri kalan kodunuz aynı kalacak)

void main() async {
  // Flutter motorunun widget'ları başlatmasını bekle
  WidgetsFlutterBinding.ensureInitialized();

  // Platforma özgü sqflite veritabanı fabrikası başlatması
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    // Masaüstü platformları için (Windows, Linux, macOS)
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    debugPrint("DEBUG: Sqflite FFI initialized for desktop.");
  } else {
    // Mobil platformlar (Android, iOS) için standart sqflite paketi yeterlidir
    debugPrint("DEBUG: Sqflite initialized for mobile (default).");
  }

  // Uygulamayı başlat
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quick Note Apk',
      debugShowCheckedModeBanner:
          false, // Sağ üst köşedeki DEBUG şeridini kaldırır
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true, // Opsiyonel: Material 3 tasarımını etkinleştirir
      ),
      home: const NoteListScreen(),
    );
  }
}

class NoteListScreen extends StatefulWidget {
  const NoteListScreen({super.key});

  @override
  State<NoteListScreen> createState() => _NoteListScreenState();
}

class _NoteListScreenState extends State<NoteListScreen> {
  late Future<List<Note>> _notes; // Asenkron olarak alınacak not listesi

  @override
  void initState() {
    super.initState();
    _refreshNotes(); // Widget ilk oluşturulduğunda notları yenile
  }

  // Not listesini veritabanından yeniden yüklemek için
  void _refreshNotes() {
    setState(() {
      _notes = DatabaseHelper.instance.getNotes();
    });
  }

  // Yeni not eklemek için diyalog kutusu gösterir
  Future<void> _addNoteDialog() async {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController contentController = TextEditingController();

    return showDialog<void>(
      context: context,
      barrierDismissible:
          false, // Kullanıcının diyalog dışına tıklayarak kapatmasını engeller
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Add a new Note'),
          content: SizedBox(
            width: 400, // 👈 Genişlik ayarı
            height: 250, // 👈 Yükseklik ayarı
            child: SingleChildScrollView(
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
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text('Add'),
              onPressed: () async {
                final String title = titleController.text.trim();
                final String content = contentController.text.trim();

                if (title.isNotEmpty && content.isNotEmpty) {
                  await DatabaseHelper.instance.insertNote(
                    Note(title: title, content: content),
                  );
                  _refreshNotes();
                  if (!mounted) return;
                  Navigator.of(dialogContext).pop();
                } else {
                  if (!mounted) return;
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Header and Content cannot be empty!'),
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

  // Not silme fonksiyonu (Şu an kullanılmıyor ama ileride belki geri getirilebilir)
  // Future<void> _deleteNote(int id) async {
  //   await DatabaseHelper.instance.deleteNote(id);
  //   _refreshNotes();
  //   if (!mounted) return;
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     const SnackBar(
  //       content: Text('Not silindi!'),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 68, 68, 68),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 25, 56, 143),
        title: const Text(
          'Can Hasan\'s Notes',
          style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 28,
              color: Color.fromARGB(255, 255, 253, 252)),
        ),
        centerTitle: true,
        elevation: 4,
      ),
      body: FutureBuilder<List<Note>>(
        future: _notes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Hata: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'You don\'t have any Notes,\n press (+) to add a new Note.',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 25,
                  color: Color.fromARGB(126, 255, 255, 255),
                ),
                textAlign: TextAlign.center,
              ),
            );
          } else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final note = snapshot.data![index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 6.0,
                  ),
                  elevation: 2,
                  child: ListTile(
                    title: Text(
                      note.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Color.fromARGB(255, 250, 115, 5),
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: ReadMoreText(
                        note.content, // 👈 tarih burada
                        trimLines: 3,
                        colorClickableText:
                            const Color.fromARGB(255, 59, 255, 59),
                        trimMode: TrimMode.Line,
                        trimCollapsedText: ' show more',
                        trimExpandedText: ' show less ',
                        moreStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 32, 155, 1),
                        ),
                        lessStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 30, 150, 0),
                        ),
                        style: const TextStyle(
                          fontSize: 15,
                          color: Color.fromARGB(221, 129, 95, 0),
                          height: 1.5,
                        ),
                      ),
                    ),
                    onTap: () {
                      // Not detay sayfasına git ve callback'leri gönder
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => NoteDetailScreen(
                            note: note,
                            onNoteUpdated:
                                _refreshNotes, // Not güncellendiğinde listeyi yenile
                            onNoteDeleted:
                                _refreshNotes, // Not silindiğinde listeyi yenile
                          ),
                        ),
                      );
                    },
                    // Silme ikonu artık Detay Sayfasında yer alıyor.
                    // İsterseniz buraya tekrar ekleyebilirsiniz:
                    // trailing: IconButton(
                    //   icon: const Icon(Icons.delete, color: Colors.red),
                    //   onPressed: () => _deleteNote(note.id!),
                    // ),
                  ),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNoteDialog,
        tooltip: 'Add a new Note',
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
