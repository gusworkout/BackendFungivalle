import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../shared/models/user_profile.dart';

class EditProfileScreen extends StatefulWidget {
  final UserProfile user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController nameCtrl;
  late TextEditingController locationCtrl;
  File? imageFile;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.user.name);
    locationCtrl = TextEditingController(text: widget.user.location);
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        imageFile = File(picked.path);
      });
    }
  }

  void saveChanges() {
    final updatedUser = widget.user.copyWith(
      name: nameCtrl.text,
      location: locationCtrl.text,
      avatarPath: imageFile?.path ?? widget.user.avatarPath,
    );

    Navigator.pop(context, updatedUser);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Perfil',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),),
        actions: [
          TextButton(
            onPressed: saveChanges,
            child: const Text('Guardar'),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: pickImage,
              child: CircleAvatar(
                radius: 50,
                backgroundImage: imageFile != null
                    ? FileImage(imageFile!)
                    : AssetImage(widget.user.avatarPath) as ImageProvider,
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre completo',
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: locationCtrl,
              decoration: const InputDecoration(
                labelText: 'Ubicación',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

