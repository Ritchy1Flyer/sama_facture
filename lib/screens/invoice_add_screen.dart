import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/invoice_models.dart';
import '../database/db_helper.dart';
import '../utils/constants.dart';

class InvoiceFormScreen extends StatefulWidget {
  const InvoiceFormScreen({super.key});
  @override
  State<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends State<InvoiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clientNameCtrl = TextEditingController();
  final _clientPhoneCtrl = TextEditingController();
  final _laborCtrl = TextEditingController(); // Nouveau contrôleur pour la main d'oeuvre

  List<InvoiceItem> items = [InvoiceItem(designation: '', quantity: 1, unitPrice: 0)];

  // Calcul du total : Articles + Main d'oeuvre
  double _getTotal() {
    double itemsTotal = items.fold(0, (sum, item) => sum + item.total);
    double laborTotal = double.tryParse(_laborCtrl.text) ?? 0;
    return itemsTotal + laborTotal;
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      await DatabaseHelper.instance.createInvoice(Invoice(
        clientName: _clientNameCtrl.text,
        clientPhone: _clientPhoneCtrl.text,
        laborCost: double.tryParse(_laborCtrl.text) ?? 0, // Enregistrement de la main d'oeuvre
        date: DateTime.now().toIso8601String(),
        items: items,
      ));
      if(mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'fr_SN', symbol: 'FCFA', decimalDigits: 0);

    final inputDecoration = InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: kPrimaryColor),
      ),
      filled: true,
      fillColor: Colors.grey.shade50,
      labelStyle: TextStyle(color: Colors.grey.shade600),
    );

    return Scaffold(
      backgroundColor: kPrimaryColor,
      appBar: AppBar(
        title: const Text("Nouvelle Facture"),
        elevation: 0,
        backgroundColor: kPrimaryColor,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // --- CARTE 1 : INFO CLIENT ---
                    Card(
                      color: Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _header("Info Client"),
                            const SizedBox(height: 16),
                            TextFormField(
                                controller: _clientNameCtrl,
                                decoration: inputDecoration.copyWith(labelText: "Nom du Client", prefixIcon: const Icon(Icons.person, color: kPrimaryColor)),
                                validator: (v) => v!.isEmpty ? "Requis" : null
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                                controller: _clientPhoneCtrl,
                                keyboardType: TextInputType.phone,
                                decoration: inputDecoration.copyWith(labelText: "Téléphone", prefixIcon: const Icon(Icons.phone, color: kPrimaryColor))
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // --- CARTE 2 : MATÉRIAUX ---
                    Card(
                      color: Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _header("Matériaux"),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: kAccentColor,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)
                                  ),
                                  onPressed: () => setState(() => items.add(InvoiceItem(designation: '', quantity: 1, unitPrice: 0))),
                                  icon: const Icon(Icons.add, size: 16),
                                  label: const Text("Ajouter"),
                                )
                              ],
                            ),
                            const SizedBox(height: 10),
                            ...items.asMap().entries.map((e) => _buildItemRow(e.key, e.value, inputDecoration)),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // --- CARTE 3 : MAIN D'ŒUVRE (NOUVEAU) ---
                    Card(
                      color: Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _header("Main d'Œuvre (Optionnel)"),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _laborCtrl,
                              keyboardType: TextInputType.number,
                              // On met à jour le total global à chaque frappe
                              onChanged: (v) => setState((){}),
                              decoration: inputDecoration.copyWith(
                                  labelText: "Coût Main d'Œuvre",
                                  prefixIcon: const Icon(Icons.handyman, color: kPrimaryColor),
                                  suffixText: "FCFA"
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // --- FOOTER : TOTAL & VALIDATION ---
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
                color: Color(0xFF1565C0),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -5))]
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("TOTAL GLOBAL:", style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(fmt.format(_getTotal()), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kAccentColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                    ),
                    onPressed: _save,
                    child: const Text("VALIDER LA FACTURE", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _header(String text) => Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kTextColorDark));

  Widget _buildItemRow(int index, InvoiceItem item, InputDecoration decor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12, right: 8),
            child: InkWell(
              onTap: items.length > 1 ? () => setState(() => items.removeAt(index)) : null,
              child: Icon(Icons.remove_circle, color: items.length > 1 ? Colors.red[300] : Colors.grey[300], size: 24),
            ),
          ),

          Expanded(
            child: Column(
              children: [
                TextFormField(
                  initialValue: item.designation,
                  decoration: decor.copyWith(hintText: "Désignation (ex: Fer plat)"),
                  onChanged: (v) => item.designation = v,
                  validator: (v) => v!.isEmpty ? "Requis" : null,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: TextFormField(
                        initialValue: item.quantity.toString(),
                        keyboardType: TextInputType.number,
                        decoration: decor.copyWith(labelText: "Qté", contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                        onChanged: (v) => setState(() => item.quantity = int.tryParse(v) ?? 1),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: item.unitPrice == 0 ? '' : item.unitPrice.toStringAsFixed(0),
                        keyboardType: TextInputType.number,
                        decoration: decor.copyWith(labelText: "Prix Unitaire", suffixText: "F", contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                        onChanged: (v) => setState(() => item.unitPrice = double.tryParse(v) ?? 0),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}