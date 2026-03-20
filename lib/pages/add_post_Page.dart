import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mechat/colors/colors.dart';
import 'package:mechat/pages/home_page.dart';
import 'package:mechat/pages/test_page.dart';

class AddPostPage extends StatefulWidget {
  const AddPostPage({super.key});

  @override
  State<AddPostPage> createState() => _AddPostPageState();
}

class _AddPostPageState extends State<AddPostPage> {
  final TextEditingController _postController = TextEditingController();
  bool _isLoading = false;
  bool _isAnonymous = false;
  String? _selectedCity;
  String? _selectedProvince;
  String? _selectedLangue;
  File? _selectedImage;

  final picker = ImagePicker();

  // ✅ Listes RDC
  final List<String> _rdcCities = [
    "Kinshasa", "Lubumbashi", "Likasi", "Kolwezi", "Mbuji-Mayi", "Kananga",
    "Goma", "Bukavu", "Kisangani", "Matadi", "Beni", "Butembo", "Kalemie",
  ];

  final List<String> _rdcProvinces = [
    "Kinshasa","Kongo-Central","Kwango","Kwilu","Mai-Ndombe","Kasaï",
    "Kasaï-Central","Kasaï-Oriental","Sankuru","Lomami","Maniema",
    "Sud-Kivu","Nord-Kivu","Ituri","Haut-Uele","Bas-Uele","Tshopo",
    "Mongala","Nord-Ubangi","Sud-Ubangi","Équateur","Tshuapa",
    "Haut-Lomami","Lualaba","Haut-Katanga","Tanganyika",
  ];

  final List<String> _rdcLangues = ["Lingala", "Swahili", "Kikongo", "Tshiluba", "Français"];

  // 📸 Choisir une image
  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
      print("📸 Image sélectionnée: ${pickedFile.path}");
    } else {
      print("❌ Aucune image choisie");
    }

  }

  // 🔥 Uploader l’image sur Firebase Storage
  Future<String?> _uploadImage(File imageFile) async {
    try {
      final fileName = "${DateTime.now().millisecondsSinceEpoch}.jpg";
      final ref = FirebaseStorage.instance.ref().child("posts/$fileName");

      print("📂 Uploading: ${imageFile.path}");

      final snapshot = await ref.putFile(imageFile);

      snapshot.ref.getMetadata().then((meta) {
        print("Metadata upload: ${meta.fullPath}");
      });

      if (snapshot.state == TaskState.success) {
        final url = await ref.getDownloadURL();
        print("✅ Upload réussi → $url");
        return url;
      } else {
        print("❌ Upload échoué → ${snapshot.state}");
        return null;
      }
    } catch (e) {
      print("⚠️ Erreur upload image: $e");
      return null;
    }
  }

// 🚀 Publier un post
  Future<void> _publishPost() async {
    final user = FirebaseAuth.instance.currentUser;
    final text = _postController.text.trim();

    if (user == null || text.isEmpty || _selectedCity == null || _selectedProvince == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs (texte, ville, province).")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String imageUrl = "";
      if (_selectedImage != null) {
        final uploadedUrl = await _uploadImage(_selectedImage!);
        if (uploadedUrl != null) {
          imageUrl = uploadedUrl;
        }
      }

      await FirebaseFirestore.instance.collection('posts').add({
        'userId': user.uid,
        'username': _isAnonymous ? "Anonyme" : (user.displayName ?? "Utilisateur"),
        'profilePic': _isAnonymous
            ? "https://cdn-icons-png.flaticon.com/512/149/149071.png"
            : (user.photoURL ?? "https://via.placeholder.com/150"),
        'content': text,
        'city': _selectedCity,
        'province': _selectedProvince,
        'langue': _selectedLangue,
        'imageUrl': imageUrl,   // ⚡ toujours une string (vide si pas d’image)
        'timestamp': FieldValue.serverTimestamp(),
      });

      _postController.clear();
      setState(() {
        _selectedCity = null;
        _selectedProvince = null;
        _selectedLangue = null;
        _selectedImage = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Post publié avec succès")),
      );

      Navigator.push(context, MaterialPageRoute(builder: (context) => const HomePage()));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: $e")),
      );
    }

    setState(() => _isLoading = false);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.PrimApp,
        title: const Text("Créer un post", style: TextStyle(color: AppColors.thirdApp)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Zone de texte
            TextField(
              controller: _postController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: "Exprimez-vous...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),

            // 📸 Aperçu image
            if (_selectedImage != null)
              Stack(
                children: [
                  Image.file(_selectedImage!, height: 180, width: double.infinity, fit: BoxFit.cover),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () => setState(() => _selectedImage = null),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 12),

            // Bouton ajouter une image
            OutlinedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.image, color: AppColors.PrimApp),
              label: const Text("Ajouter une photo", style: TextStyle(color: AppColors.PrimApp)),
            ),
            const SizedBox(height: 12),

            // Sélecteurs ville / province / langue
            DropdownButtonFormField<String>(
              value: _selectedCity,
              hint: const Text("Choisir une ville"),
              items: _rdcCities.map((city) => DropdownMenuItem(value: city, child: Text(city))).toList(),
              onChanged: (value) => setState(() => _selectedCity = value),
              decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: _selectedProvince,
              hint: const Text("Choisir une province"),
              items: _rdcProvinces.map((province) => DropdownMenuItem(value: province, child: Text(province))).toList(),
              onChanged: (value) => setState(() => _selectedProvince = value),
              decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: _selectedLangue,
              hint: const Text("Choisir une langue locale (optionnel)"),
              items: _rdcLangues.map((langue) => DropdownMenuItem(value: langue, child: Text("#$langue"))).toList(),
              onChanged: (value) => setState(() => _selectedLangue = value),
              decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            ),
            const SizedBox(height: 12),

            // Mode anonyme
            RadioListTile<bool>(
              value: true,
              groupValue: _isAnonymous,
              onChanged: (value) => setState(() => _isAnonymous = value ?? false),
              title: const Text("Publier en anonyme"),
              activeColor: AppColors.PrimApp,
            ),
            RadioListTile<bool>(
              value: false,
              groupValue: _isAnonymous,
              onChanged: (value) => setState(() => _isAnonymous = value ?? false),
              title: const Text("Publier avec mon profil"),
              activeColor: AppColors.PrimApp,
            ),
            const SizedBox(height: 16),

            // Bouton publier
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _publishPost,
              icon: _isLoading
                  ? const CircularProgressIndicator(color: AppColors.PrimApp)
                  : const Icon(Icons.send, color: AppColors.PrimApp),
              label: Text(_isLoading ? "Publication..." : "Publier",
                  style: const TextStyle(color: AppColors.thirdApp)),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: AppColors.SecApp,
              ),
            ),

            ElevatedButton(
            onPressed: (){
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return testPage();
                  },
                ),
              );
            }, child: Text("TestBtn"),
            ),
                

          ],
        ),
      ),
    );
  }
}
