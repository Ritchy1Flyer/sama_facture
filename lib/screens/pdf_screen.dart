import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/invoice_models.dart';
import '../database/db_helper.dart';

class PdfPreviewPage extends StatelessWidget {
  final Invoice invoice;
  const PdfPreviewPage({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Aperçu du Document")),
      body: PdfPreview(
        build: (format) => _generatePdf(format),
        pageFormats: const {'A4': PdfPageFormat.a4},
      ),
    );
  }

  Future<Uint8List> _generatePdf(PdfPageFormat format) async {
    final pdf = pw.Document();
    final fmt = NumberFormat("#,##0", "fr_SN");
    final profile = await DatabaseHelper.instance.getProfile();

    // Définition des couleurs
    const PdfColor baseColor = PdfColor.fromInt(0xFF1565C0);
    const PdfColor accentColor = PdfColor.fromInt(0xFFE65100);
    const PdfColor lightGrey = PdfColor.fromInt(0xFFEEEEEE);

    // Préparation du logo (Image ou rien)
    pw.Widget? logoWidget;
    if (profile.logoPath != null && File(profile.logoPath!).existsSync()) {
      // Si une image existe sur le téléphone
      final imageBytes = File(profile.logoPath!).readAsBytesSync();
      logoWidget = pw.Container(
        height: 60,
        width: 60,
        child: pw.Image(pw.MemoryImage(imageBytes), fit: pw.BoxFit.contain),
      );
    } else {
      // SINON : On génère le carré avec les initiales (Design "Sans logo mais joli")
      logoWidget = pw.Container(
        height: 50,
        width: 50,
        alignment: pw.Alignment.center,
        decoration: const pw.BoxDecoration(
          color: baseColor,
          borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
        ),
        child: pw.Text(
          profile.name.isNotEmpty ? profile.name.substring(0, 1).toUpperCase() : "A",
          style: pw.TextStyle(color: PdfColors.white, fontSize: 30, fontWeight: pw.FontWeight.bold),
        ),
      );
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: format.copyWith(marginBottom: 1.5 * PdfPageFormat.cm),

        // --- EN-TÊTE ---
        header: (context) {
          return pw.Column(
            children: [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  // Partie Gauche : Logo + Infos
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.center, // Aligné verticalement
                    children: [
                      logoWidget!, // Affiche soit l'image, soit les initiales
                      pw.SizedBox(width: 15),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(profile.name, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: baseColor)),
                          pw.Text(profile.profession.toUpperCase(), style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                          pw.SizedBox(height: 5),
                          pw.Text(profile.address, style: const pw.TextStyle(fontSize: 10)),
                          pw.Text(profile.phone, style: const pw.TextStyle(fontSize: 10)),
                        ],
                      ),
                    ],
                  ),

                  // Partie Droite : N° Facture
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text("FACTURE", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: baseColor)),
                      pw.Text("Date : ${DateFormat('dd/MM/yyyy').format(DateTime.parse(invoice.date))}"),
                      pw.Text("N° : ${invoice.id.toString().padLeft(4, '0')}"),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Divider(color: baseColor, thickness: 2),
              pw.SizedBox(height: 20),
            ],
          );
        },

        // --- PIED DE PAGE ---
        footer: (context) {
          return pw.Column(
            children: [
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Généré par Facture Pro", style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500)),
                  pw.Text("Page ${context.pageNumber}/${context.pagesCount}", style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500)),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Container(height: 10, color: baseColor),
            ],
          );
        },

        // --- CORPS ---
        build: (context) => [
          // Client Box
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(15),
            decoration: pw.BoxDecoration(
              color: lightGrey,
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
              border: pw.Border.all(color: PdfColors.grey300),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("CLIENT :", style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
                pw.SizedBox(height: 5),
                pw.Text(invoice.clientName, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: baseColor)),
                if (invoice.clientPhone.isNotEmpty)
                  pw.Text(invoice.clientPhone, style: const pw.TextStyle(fontSize: 12)),
              ],
            ),
          ),

          pw.SizedBox(height: 30),

          // Tableau
          pw.TableHelper.fromTextArray(
            context: context,
            border: null,
            headerDecoration: const pw.BoxDecoration(color: baseColor),
            headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold),
            rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey200, width: 0.5))),
            cellAlignments: {0: pw.Alignment.centerLeft, 1: pw.Alignment.centerRight, 2: pw.Alignment.centerRight, 3: pw.Alignment.centerRight},
            cellPadding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            headers: ['Désignation', 'Qté', 'Prix U.', 'Total'],
            data: [
              ...invoice.items.map((item) => [
                item.designation,
                item.quantity.toString(),
                "${fmt.format(item.unitPrice)} F",
                "${fmt.format(item.total)} F",
              ]),
            ],
          ),

          pw.SizedBox(height: 20),

          // Totaux
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Container(
                width: 220,
                child: pw.Column(
                  children: [
                    pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text("Sous-total"), pw.Text("${fmt.format(invoice.subTotal)} F")]),
                    pw.SizedBox(height: 5),
                    pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text("Main d'Œuvre"), pw.Text("${fmt.format(invoice.laborCost)} F")]),
                    pw.Divider(),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text("NET À PAYER", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text("${fmt.format(invoice.total)} F", style: pw.TextStyle(color: accentColor, fontWeight: pw.FontWeight.bold, fontSize: 18)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return pdf.save();
  }
}