import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';

class PdfService {
  static Future<pw.Document?> generateEmployeePdf({
    required String name,
    required String email,
    required String phone,
    required String department,
    String? position,
    String? hireDate,
    String? employeeId,
  }) async {
    try {
      final pdf = pw.Document();
      final now = DateTime.now();
      final dateFormat = DateFormat('dd MMMM yyyy', 'fr_FR');

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return _buildPdfContent(
              name: name,
              email: email,
              phone: phone,
              department: department,
              position: position,
              hireDate: hireDate,
              employeeId: employeeId,
              now: now,
              dateFormat: dateFormat,
            );
          },
        ),
      );

      return pdf;
    } catch (e) {
      print('Error generating PDF: $e');
      return null;
    }
  }

  static pw.Widget _buildPdfContent({
    required String name,
    required String email,
    required String phone,
    required String department,
    String? position,
    String? hireDate,
    String? employeeId,
    required DateTime now,
    required DateFormat dateFormat,
  }) {
    return pw.Padding(
      padding: pw.EdgeInsets.all(50),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // En-tête avec logo ou ligne décorative
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    "ENTREPRISE",
                    style: pw.TextStyle(
                      fontSize: 12,
                      color: PdfColors.blue700,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    "Société SARL",
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
              pw.Container(
                width: 80,
                height: 80,
                decoration: pw.BoxDecoration(
                  color: PdfColors.blue50,
                  borderRadius: pw.BorderRadius.circular(40),
                  border: pw.Border.all(color: PdfColors.blue200, width: 2),
                ),
                child: pw.Center(
                  child: pw.Text(
                    "Logo",
                    style: pw.TextStyle(
                      color: PdfColors.blue700,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 20),
          pw.Container(height: 2, color: PdfColors.blue700),
          pw.SizedBox(height: 30),

          // Titre principal
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  "ATTESTATION DE TRAVAIL",
                  style: pw.TextStyle(
                    fontSize: 28,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue900,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Container(
                  width: 100,
                  height: 3,
                  color: PdfColors.blue700,
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 40),

          // Références
          pw.Container(
            padding: pw.EdgeInsets.symmetric(vertical: 10, horizontal: 5),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey50,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  "N° Réf: EMP-${employeeId ?? now.millisecondsSinceEpoch}",
                  style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                ),
                pw.Text(
                  "Date: ${dateFormat.format(now)}",
                  style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 40),

          // Introduction
          pw.Text(
            "OBJET : Attestation de travail",
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue700,
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            "Je soussigné, [Nom du représentant], agissant en qualité de [Fonction] "
                "de la société [Nom de l'entreprise], certifie que :",
            style: pw.TextStyle(
              fontSize: 12,
            ),
          ),

          pw.SizedBox(height: 30),

          // Carte d'informations employé
          pw.Container(
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.circular(12),
              border: pw.Border.all(color: PdfColors.grey300, width: 1),
            ),
            child: pw.Column(
              children: [
                // En-tête de la carte
                pw.Container(
                  padding: pw.EdgeInsets.all(15),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.blue50,
                    borderRadius: pw.BorderRadius.only(
                      topLeft: pw.Radius.circular(12),
                      topRight: pw.Radius.circular(12),
                    ),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Text(
                        "📋",
                        style: pw.TextStyle(fontSize: 20),
                      ),
                      pw.SizedBox(width: 10),
                      pw.Text(
                        "INFORMATIONS DE L'EMPLOYÉ",
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue700,
                        ),
                      ),
                    ],
                  ),
                ),

                // Contenu de la carte
                pw.Padding(
                  padding: pw.EdgeInsets.all(20),
                  child: pw.Column(
                    children: [
                      _buildInfoRow("Nom complet", name),
                      pw.SizedBox(height: 12),
                      if (position != null) _buildInfoRow("Poste occupé", position),
                      if (position != null) pw.SizedBox(height: 12),
                      _buildInfoRow("Département", department),
                      pw.SizedBox(height: 12),
                      if (hireDate != null) _buildInfoRow("Date d'embauche", hireDate),
                      if (hireDate != null) pw.SizedBox(height: 12),
                      _buildInfoRow("Email professionnel", email),
                      pw.SizedBox(height: 12),
                      _buildInfoRow("Téléphone", phone),
                    ],
                  ),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 30),

          // Attestation
          pw.Container(
            padding: pw.EdgeInsets.all(15),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey50,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              children: [
                pw.Text(
                  "ATTESTATION",
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue700,
                  ),
                ),
                pw.SizedBox(height: 15),
                pw.Text(
                  "M./Mme ${name.toUpperCase()} ${position != null ? 'occupe le poste de $position' : 'est employé(e)'} "
                      "au sein du département $department. "
                      "Cette attestation est délivrée pour servir et valoir ce que de droit.",
                  style: pw.TextStyle(
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 40),

          // Signature
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    "Fait à [Ville], le ${dateFormat.format(now)}",
                    style: pw.TextStyle(fontSize: 11),
                  ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    "Cachet et signature précédés de la mention",
                    style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
                  ),
                  pw.Text(
                    "« Lu et approuvé »",
                    style: pw.TextStyle(fontSize: 9),
                  ),
                ],
              ),
              pw.Column(
                children: [
                  pw.Text(
                    "Le représentant légal",
                    style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.SizedBox(height: 40),
                  pw.Container(
                    width: 150,
                    height: 1,
                    color: PdfColors.grey400,
                  ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    "(Signature et cachet)",
                    style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
                  ),
                ],
              ),
            ],
          ),

          pw.SizedBox(height: 30),

          // Pied de page
          pw.Container(height: 1, color: PdfColors.grey300),
          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                "[Nom de l'entreprise] - Adresse - Tél: 01 23 45 67 89",
                style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
              ),
              pw.Text(
                "www.entreprise.com",
                style: pw.TextStyle(fontSize: 8, color: PdfColors.blue600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: 120,
          child: pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey700,
            ),
          ),
        ),
        pw.Text(
          ":",
          style: pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
        ),
        pw.SizedBox(width: 10),
        pw.Expanded(
          child: pw.Text(
            value,
            style: pw.TextStyle(fontSize: 11),
          ),
        ),
      ],
    );
  }
}