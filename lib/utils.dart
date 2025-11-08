import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:quote_builder/form.dart';


Future<void> showQuotePreviewAndExport({
  required List<LineItem> lineItems,
  required TextEditingController clientNameController,
  required TextEditingController clientAddressController,
  required TextEditingController clientReferenceController,
  required double subtotal,
  required double totalTax,
  required double grandTotal,
}) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('QUOTATION',
                style:
                    pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 20),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('From:'),
                    pw.Text('Anmol'),
                    pw.Text('anmolgoyal.code@gmail.com'),
                    pw.Text('123 Business St, City'),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('To:'),
                    pw.Text(clientNameController.text.isEmpty
                        ? 'Client Name'
                        : clientNameController.text),
                    pw.Text(clientAddressController.text.isEmpty
                        ? 'Address'
                        : clientAddressController.text),
                    if (clientReferenceController.text.isNotEmpty)
                      pw.Text('Ref: ${clientReferenceController.text}'),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 30),

            // Table Header
            pw.Table(
              border: pw.TableBorder.all(),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        'Item',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        'Qty',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        'Rate',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        'Disc',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        'Tax %',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        'Total',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                ...lineItems.map((item) {
                  double qty = double.tryParse(item.qtyController.text) ?? 0;
                  double rate = double.tryParse(item.rateController.text) ?? 0;
                  double discount =
                      double.tryParse(item.discountController.text) ?? 0;
                  double taxPercent =
                      double.tryParse(item.taxController.text) ?? 0;
                  double itemTotal =
                      ((rate - discount) * qty) * (1 + taxPercent / 100);

                  return pw.TableRow(
                    children: [
                      pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(item.nameController.text.isEmpty
                              ? '—'
                              : item.nameController.text)),
                      pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(qty.toString())),
                      pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(rate.toStringAsFixed(2))),
                      pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(discount.toStringAsFixed(2))),
                      pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('$taxPercent%')),
                      pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(itemTotal.toStringAsFixed(2))),
                    ],
                  );
                }),
              ],
            ),

            pw.Spacer(),

            // Totals
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                children: [
                  pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Subtotal:'),
                        pw.Text('\$${subtotal.toStringAsFixed(2)}'),
                      ]),
                  pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Total Tax:'),
                        pw.Text('\$${totalTax.toStringAsFixed(2)}'),
                      ]),
                  pw.Divider(),
                  pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Grand Total:',
                            style:
                                pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text('\$${grandTotal.toStringAsFixed(2)}',
                            style:
                                pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ]),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Text('Thank you for your business!',
                style: const pw.TextStyle(fontSize: 12)),
          ],
        );
      },
    ),
  );

  // Show preview
  await Printing.layoutPdf(
    onLayout: (format) async => pdf.save(),
  );
}
