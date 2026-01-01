import 'dart:io'; // Nécessaire pour afficher l'image
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Pour choisir l'image
import '../database/db_helper.dart';
import '../models/invoice_models.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _profCtrl;
  late TextEditingController _addrCtrl;
  late TextEditingController _phoneCtrl;
  String? _logoPath; // Variable pour stocker le chemin temporaire
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() async {
    Profile p = await DatabaseHelper.instance.getProfile();
    _nameCtrl = TextEditingController(text: p.name);
    _profCtrl = TextEditingController(text: p.profession);
    _addrCtrl = TextEditingController(text: p.address);
    _phoneCtrl = TextEditingController(text: p.phone);
    setState(() {
      _logoPath = p.logoPath;
      _isLoading = false;
    });
  }

  // Fonction pour choisir une image
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _logoPath = image.path;
      });
    }
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      Profile p = Profile(
        name: _nameCtrl.text,
        profession: _profCtrl.text,
        address: _addrCtrl.text,
        phone: _phoneCtrl.text,
        logoPath: _logoPath, // On sauvegarde le chemin
      );
      await DatabaseHelper.instance.updateProfile(p);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profil mis à jour !")));
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: const Text("Paramètres Artisan")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // --- SÉLECTION DU LOGO ---
              GestureDetector(
                onTap: _pickImage,
                child: Column(
                  children: [
                    Container(
                      height: 100,
                      width: 100,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[400]!),
                        image: _logoPath != null
                            ? DecorationImage(image: FileImage(File(_logoPath!)), fit: BoxFit.cover)
                            : null,
                      ),
                      child: _logoPath == null
                          ? const Icon(Icons.add_a_photo, size: 40, color: Colors.grey)
                          : null,
                    ),
                    const SizedBox(height: 8),
                    Text(_logoPath == null ? "Ajouter un Logo (Optionnel)" : "Modifier le logo",
                        style: const TextStyle(color: kPrimaryColor, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              if (_logoPath != null)
                TextButton(
                  onPressed: () => setState(() => _logoPath = null),
                  child: const Text("Supprimer le logo", style: TextStyle(color: Colors.red)),
                ),

              const Divider(height: 40),

              // --- CHAMPS TEXTE ---
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: "Nom / Entreprise", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Requis" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _profCtrl,
                decoration: const InputDecoration(labelText: "Profession", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _addrCtrl,
                decoration: const InputDecoration(labelText: "Adresse", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: "Téléphone", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16)
                  ),
                  onPressed: _saveProfile,
                  child: const Text("ENREGISTRER"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}