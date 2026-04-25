import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});


@override
Widget build(BuildContext context){
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: GalleryPage(),
  );
 }
}
class GalleryPage extends StatefulWidget {

  @override
  _GalleryPageState createState() => _GalleryPageState();

}
class _GalleryPageState extends State<GalleryPage> {
  List<File> images = [];
  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadImages(); 
  }

  // NUEVO: Función para cargar las imágenes guardada
  Future<void> _loadImages() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? imagePaths = prefs.getStringList('image_paths');
    if (imagePaths != null) {
      setState(() {
        images = imagePaths.map((path) => File(path)).toList();
      });
    }
  }


  Future<void> _saveImages() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> imagePaths = images.map((image) => image.path).toList();
    await prefs.setStringList('image_paths', imagePaths);
  }


  Future<void> pickerImage() async {
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        images.add(File(pickedFile.path));
      });
      _saveImages();
    }
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gallery"),
        backgroundColor: Colors.blueAccent,
      ),
      body: GridView.builder(
        itemCount: images.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 5,
            mainAxisSpacing: 5
        ),
        itemBuilder: (context, index){
          return GestureDetector(
            onTap: (){
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => DetailPage(image: images[index])
                  )
              );
            },
            child: Image.file(
              images[index],
              fit: BoxFit.cover,
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
          onPressed: pickerImage,
          child: const Icon(Icons.add)
      ),


    );

  }
}
class DetailPage extends StatelessWidget {
  final File image;
  const DetailPage({super.key, required this.image});

  Future <void> shareImage() async {
    await Share.shareXFiles([XFile(image.path)]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: shareImage,
            tooltip: "Compartir Imagen",
          ),
        ],
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        title: const Text("Vista Previa"),

      ),
      body: Center(


        child: Image.file(image),
      ),
    );
  }
}
