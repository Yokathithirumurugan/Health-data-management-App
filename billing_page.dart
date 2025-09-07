import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:printing/printing.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class BillingPage extends StatefulWidget {
  @override
  _BillingPageState createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  List<Map<String, dynamic>> transactions = [
    {
      'name': 'Paracetamol',
      'dosage': '500mg',
      'frequency': 'Twice a day',
      'amount': 50.0,
      'payment_method': 'Credit Card',
      'status': 'Paid',
      'date_purchased': '2025-02-20',
    },
    {
      'name': 'Amoxicillin',
      'dosage': '250mg',
      'frequency': 'Three times a day',
      'amount': 120.0,
      'payment_method': 'Cash',
      'status': 'Pending',
      'date_purchased': '2025-02-20',
    },
    {
      'name': 'Ibuprofen',
      'dosage': '200mg',
      'frequency': 'Once a day',
      'amount': 80.0,
      'payment_method': 'UPI',
      'status': 'Paid',
      'date_purchased': '2025-02-20',
    }
  ];

  double totalAmount = 0.0;

  @override
  void initState() {
    super.initState();
    _calculateTotalAmount();
    _requestPermissions();
  }

  void _calculateTotalAmount() {
    totalAmount = transactions.fold(0, (sum, item) => sum + item['amount']);
  }

  Future<void> _requestPermissions() async {
    await Permission.storage.request();
  }

  /// ✅ Generate and Download Bill PDF
  Future<void> _downloadBill() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text("Medical Bill", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Table.fromTextArray(
              headers: ['Medicine', 'Dosage', 'Frequency', 'Amount', 'Payment', 'Status', 'Date'],
              data: transactions.map((trans) => [
                trans['name'], trans['dosage'], trans['frequency'],
                '₹${trans['amount'].toStringAsFixed(2)}',
                trans['payment_method'], trans['status'], trans['date_purchased']
              ]).toList(),
            ),
            pw.SizedBox(height: 10),
            pw.Text("Total Amount: ₹${totalAmount.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          ],
        ),
      ),
    );

    try {
      final directory = await getExternalStorageDirectory();
      final filePath = "${directory!.path}/medical_bill.pdf";
      final file = File(filePath);
      await file.writeAsBytes(await pdf.save());

      // ✅ Share the generated bill
      await Share.shareXFiles([XFile(filePath)], text: "Here is your medical bill.");
    } catch (e) {
      print("Error generating or sharing PDF: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Billing Details"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  var trans = transactions[index];
                  return Card(
                    child: ListTile(
                      title: Text(trans['name'], style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        "Dosage: ${trans['dosage']} | Frequency: ${trans['frequency']}\n"
                            "Payment: ${trans['payment_method']} | Status: ${trans['status']}\n"
                            "Date Purchased: ${trans['date_purchased']}",
                      ),
                      trailing: Text("₹${trans['amount'].toStringAsFixed(2)}",
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            Text("Total: ₹${totalAmount.toStringAsFixed(2)}",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _downloadBill,
              icon: const Icon(Icons.download, color: Colors.white), // Set the color of the icon to white
              label: const Text(
                "Download Bill",
                style: TextStyle(color: Colors.white), // Set the color of the text to white
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple, // Keep the background color as deep purple
                foregroundColor: Colors.white, // Set the foreground color for the text (and icon)
              ),
            ),
          ],
        ),
      ),
    );
  }
}
