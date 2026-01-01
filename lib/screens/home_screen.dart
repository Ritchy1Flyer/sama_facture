import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/invoice_models.dart';
import '../utils/constants.dart';
import 'invoice_add_screen.dart';
import 'settings_screen.dart';
import 'pdf_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Invoice>> _invoicesFuture;

  @override
  void initState() {
    super.initState();
    // CORRECTION IMPORTANTE : Pas de setState ici
    _invoicesFuture = DatabaseHelper.instance.getAllInvoices();
  }

  void _refreshInvoices() {
    setState(() {
      _invoicesFuture = DatabaseHelper.instance.getAllInvoices();
    });
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'fr_SN', symbol: 'FCFA', decimalDigits: 0);

    return Scaffold(
      backgroundColor: Colors.grey[100], // Fond gris clair pour contraste
      appBar: AppBar(
        title: const Text("Mes Factures"),
        backgroundColor: kPrimaryColor, // Bleu Charte
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
              _refreshInvoices();
            },
          )
        ],
      ),
      body: FutureBuilder<List<Invoice>>(
        future: _invoicesFuture,
        builder: (context, snapshot) {
          // Chargement
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Vide
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text("Aucune facture pour le moment", style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            );
          }

          final invoices = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: invoices.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final inv = invoices[index];

              // SWIPE TO DELETE (Glisser pour supprimer)
              return Dismissible(
                key: Key(inv.id.toString()),
                direction: DismissDirection.endToStart,
                background: Container(
                  decoration: BoxDecoration(
                    color: Colors.red[400],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (direction) async {
                  return await showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text("Supprimer cette facture ?"),
                      content: const Text("Cette action est définitive."),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Annuler")),
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text("Supprimer", style: TextStyle(color: Colors.red))
                        ),
                      ],
                    ),
                  );
                },
                onDismissed: (direction) async {
                  await DatabaseHelper.instance.deleteInvoice(inv.id!);
                  _refreshInvoices();
                },

                // CARTE DESIGN
                child: InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PdfPreviewPage(invoice: inv))),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Partie Gauche : Nom et Date
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Client : ${inv.clientName}",
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color(0xFF333333) // Gris foncé
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              DateFormat('dd MMM yyyy', 'fr_FR').format(DateTime.parse(inv.date)),
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),

                        // Partie Droite : Montant en Orange
                        Text(
                          fmt.format(inv.total),
                          style: const TextStyle(
                            color: kAccentColor, // ORANGE
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),

      // BOUTON FLOTTANT ROND (ORANGE)
      floatingActionButton: FloatingActionButton(
        backgroundColor: kAccentColor, // ORANGE
        foregroundColor: Colors.white, // ICÔNE BLANCHE
        elevation: 4,
        shape: const CircleBorder(), // Bien rond comme sur la photo
        onPressed: () async {
          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const InvoiceFormScreen()));
          if (result == true) _refreshInvoices();
        },
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}