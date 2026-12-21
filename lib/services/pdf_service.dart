import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/khata_models.dart';
import 'khata_store.dart';

class PdfService {
  static String _fmt(double v) =>
      'BDT ${v.toStringAsFixed(v == v.roundToDouble() ? 0 : 2)}';

  static Future<void> exportMonthlyStatement(KhataStore store) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'Khata Pro — Financial Statement',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Net Balance: ${_fmt(store.netBalance)}'),
              pw.Text('Cash In: ${_fmt(store.totalCashIn)}'),
              pw.Text('Cash Out: ${_fmt(store.totalCashOut)}'),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Text('Direct People Payouts (Not Baki): ${_fmt(store.totalPayouts)}'),
          pw.Text('Baki Receivable: ${_fmt(store.totalPabo)} | Payable: ${_fmt(store.totalDebo)}'),
          pw.SizedBox(height: 16),
          pw.Text(
            'Transactions (${store.transactions.length})',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (store.transactions.isEmpty)
            pw.Text('No transactions recorded yet (Clean ৳0 state).')
          else
            pw.TableHelper.fromTextArray(
              headers: ['Date', 'Title', 'Khata', 'Method', 'Type', 'Amount'],
              data: store.transactions
                  .map(
                    (tx) => [
                      tx.date,
                      tx.title,
                      tx.khata,
                      tx.method,
                      tx.type == 'in' ? 'IN' : 'OUT',
                      _fmt(tx.amount),
                    ],
                  )
                  .toList(),
            ),
        ],
      ),
    );
    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: 'khata_pro_statement.pdf',
    );
  }

  static Future<void> exportPayoutSlip(
    KhataStore store,
    PayoutRecipient recipient,
  ) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'Khata Pro — Payout Slip (Not Baki)',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Text('Recipient: ${recipient.name}'),
          pw.Text('Category: ${recipient.category}'),
          pw.Text('Total Given: ${_fmt(recipient.total)}'),
          pw.SizedBox(height: 12),
          if (recipient.entries.isEmpty)
            pw.Text('No payout entries recorded.')
          else
            pw.TableHelper.fromTextArray(
              headers: ['Date', 'Purpose', 'Method', 'Khata', 'Amount'],
              data: recipient.entries
                  .map(
                    (e) => [
                      e.date,
                      e.purpose,
                      e.method,
                      e.khata,
                      _fmt(e.amount),
                    ],
                  )
                  .toList(),
            ),
        ],
      ),
    );
    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: 'khata_pro_payout_slip.pdf',
    );
  }
}
