import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/db_helper.dart';
import '../models/invoice_models.dart';
import '../utils/constants.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _profCtrl = TextEditingController();
  final _addrCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  Future<void> _finishOnboarding() async {
    if (_formKey.currentState!.validate()) {
      // 1. Sauvegarder les infos dans SQLite
      Profile p = Profile(
        name: _nameCtrl.text,
        profession: _profCtrl.text,
        address: _addrCtrl.text,
        phone: _phoneCtrl.text,
      );
      await DatabaseHelper.instance.updateProfile(p);

      // 2. Marquer que l'intro est terminée dans les préférences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isFirstRun', false);

      // 3. Aller à l'écran d'accueil
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Style des champs de texte pour être cohérent (Bordure bleue quand sélectionné)
    final inputDecoration = InputDecoration(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: kPrimaryColor, width: 2), // Bleu au focus
      ),
      labelStyle: const TextStyle(color: Colors.grey),
      prefixIconColor: kPrimaryColor, // Icônes en bleu
    );

    return Scaffold(
      backgroundColor: kPrimaryColor, // FOND BLEU (Respect de la charte)
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              color: Colors.white, // CARTE BLANCHE
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Icône et Titre en Bleu
                      const Icon(Icons.handyman, size: 60, color: kPrimaryColor),
                      const SizedBox(height: 16),
                      const Text(
                        "Bienvenue Artisan !",
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: kPrimaryColor
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "Avant de commencer, configurez vos informations qui apparaîtront sur vos factures.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 30),

                      // Champs de saisie (4 champs conservés)
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: inputDecoration.copyWith(
                            labelText: "Nom complet / Entreprise",
                            prefixIcon: const Icon(Icons.person)
                        ),
                        validator: (v) => v!.isEmpty ? "Requis" : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _profCtrl,
                        decoration: inputDecoration.copyWith(
                            labelText: "Profession (ex: Soudeur)",
                            prefixIcon: const Icon(Icons.work)
                        ),
                        validator: (v) => v!.isEmpty ? "Requis" : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _addrCtrl,
                        decoration: inputDecoration.copyWith(
                            labelText: "Adresse",
                            prefixIcon: const Icon(Icons.location_on)
                        ),
                        validator: (v) => v!.isEmpty ? "Requis" : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: inputDecoration.copyWith(
                            labelText: "Téléphone",
                            prefixIcon: const Icon(Icons.phone)
                        ),
                        validator: (v) => v!.isEmpty ? "Requis" : null,
                      ),

                      const SizedBox(height: 30),

                      // BOUTON ORANGE (Respect de la charte)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kAccentColor, // ORANGE
                            foregroundColor: Colors.white, // Texte BLANC
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            elevation: 2,
                          ),
                          onPressed: _finishOnboarding,
                          child: const Text(
                              "COMMENCER",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}