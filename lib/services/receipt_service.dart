import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../models/transaction_model.dart';
import '../models/business_model.dart';
import '../models/store_model.dart';

class ReceiptService {
  static final ReceiptService _instance = ReceiptService._internal();
  factory ReceiptService() => _instance;
  ReceiptService._internal();

  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  final _dateFormat = DateFormat('dd/MM/yyyy HH:mm');

  Future<Uint8List> generateReceiptPdf({
    required TransactionModel transaction,
    required BusinessModel business,
    required StoreModel store,
    Uint8List? logoBytes,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(8),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // Logo
              if (logoBytes != null)
                pw.Container(
                  height: 60,
                  child: pw.Image(pw.MemoryImage(logoBytes)),
                ),

              pw.SizedBox(height: 8),

              // Business Name
              pw.Text(
                business.name,
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),

              // Store Info
              if (store.address != null)
                pw.Text(
                  store.address!,
                  style: const pw.TextStyle(fontSize: 10),
                  textAlign: pw.TextAlign.center,
                ),

              if (store.phone != null)
                pw.Text(
                  'Telp: ${store.phone}',
                  style: const pw.TextStyle(fontSize: 10),
                  textAlign: pw.TextAlign.center,
                ),

              pw.SizedBox(height: 8),
              pw.Divider(thickness: 1),

              // Transaction Info
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'No: ${transaction.transactionNumber}',
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                  pw.Text(
                    _dateFormat.format(transaction.createdAt),
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ],
              ),

              if (transaction.employeeName != null)
                pw.Container(
                  alignment: pw.Alignment.centerLeft,
                  child: pw.Text(
                    'Kasir: ${transaction.employeeName}',
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ),

              if (transaction.customerName != null)
                pw.Container(
                  alignment: pw.Alignment.centerLeft,
                  child: pw.Text(
                    'Pelanggan: ${transaction.customerName}',
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ),

              pw.Divider(thickness: 1),
              pw.SizedBox(height: 4),

              // Items
              ...transaction.items!.map(
                (item) => pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 4),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        item.itemName,
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            '${item.quantity} x ${_currencyFormat.format(item.price)}',
                            style: const pw.TextStyle(fontSize: 9),
                          ),
                          pw.Text(
                            _currencyFormat.format(item.subtotal),
                            style: const pw.TextStyle(fontSize: 9),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              pw.Divider(thickness: 1),

              // Subtotal
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Subtotal', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text(
                    _currencyFormat.format(transaction.subtotal),
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),

              // Discount
              if (transaction.discountAmount > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Diskon ${transaction.discountPercent > 0 ? '(${transaction.discountPercent}%)' : ''}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.Text(
                      '-${_currencyFormat.format(transaction.discountAmount)}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),

              // Tax
              if (transaction.taxAmount > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Pajak ${transaction.taxPercent > 0 ? '(${transaction.taxPercent}%)' : ''}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.Text(
                      _currencyFormat.format(transaction.taxAmount),
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),

              pw.SizedBox(height: 4),
              pw.Divider(thickness: 2),

              // Total
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'TOTAL',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    _currencyFormat.format(transaction.total),
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 4),

              // Payment
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    _getPaymentMethodName(transaction.paymentMethod),
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                  pw.Text(
                    _currencyFormat.format(transaction.paymentAmount),
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),

              if (transaction.changeAmount > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Kembalian',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.Text(
                      _currencyFormat.format(transaction.changeAmount),
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),

              pw.Divider(thickness: 1),
              pw.SizedBox(height: 8),

              // Footer
              pw.Text(
                'Terima kasih telah berbelanja',
                style: const pw.TextStyle(fontSize: 10),
                textAlign: pw.TextAlign.center,
              ),
              pw.Text(
                'Barang yang sudah dibeli tidak dapat dikembalikan',
                style: const pw.TextStyle(fontSize: 8),
                textAlign: pw.TextAlign.center,
              ),

              pw.SizedBox(height: 16),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  String _getPaymentMethodName(String method) {
    switch (method) {
      case 'cash':
        return 'Tunai';
      case 'qr':
        return 'QRIS';
      case 'transfer':
        return 'Transfer';
      case 'debit':
        return 'Kartu Debit';
      default:
        return method;
    }
  }

  Future<File> saveReceiptPdf(
    Uint8List pdfBytes,
    String transactionNumber,
  ) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/receipt_$transactionNumber.pdf');
    await file.writeAsBytes(pdfBytes);
    return file;
  }

  Future<void> shareReceipt({
    required TransactionModel transaction,
    required BusinessModel business,
    required StoreModel store,
    Uint8List? logoBytes,
  }) async {
    final pdfBytes = await generateReceiptPdf(
      transaction: transaction,
      business: business,
      store: store,
      logoBytes: logoBytes,
    );

    final file = await saveReceiptPdf(pdfBytes, transaction.transactionNumber);

    await Share.shareXFiles([
      XFile(file.path),
    ], text: 'Struk ${business.name} - ${transaction.transactionNumber}');
  }

  Future<void> shareReceiptViaWhatsApp({
    required TransactionModel transaction,
    required BusinessModel business,
    required StoreModel store,
    required String phoneNumber,
    Uint8List? logoBytes,
  }) async {
    final pdfBytes = await generateReceiptPdf(
      transaction: transaction,
      business: business,
      store: store,
      logoBytes: logoBytes,
    );

    final file = await saveReceiptPdf(pdfBytes, transaction.transactionNumber);

    // Format phone number for WhatsApp
    String formattedPhone = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (formattedPhone.startsWith('0')) {
      formattedPhone = '62${formattedPhone.substring(1)}';
    }

    await Share.shareXFiles(
      [XFile(file.path)],
      text:
          'Struk ${business.name}\nNo: ${transaction.transactionNumber}\nTotal: ${_currencyFormat.format(transaction.total)}',
    );
  }

  String generateReceiptText({
    required TransactionModel transaction,
    required BusinessModel business,
    required StoreModel store,
  }) {
    final buffer = StringBuffer();

    buffer.writeln('================================');
    buffer.writeln(business.name.toUpperCase());
    if (store.address != null) buffer.writeln(store.address);
    if (store.phone != null) buffer.writeln('Telp: ${store.phone}');
    buffer.writeln('================================');
    buffer.writeln('No: ${transaction.transactionNumber}');
    buffer.writeln('Tgl: ${_dateFormat.format(transaction.createdAt)}');
    if (transaction.employeeName != null) {
      buffer.writeln('Kasir: ${transaction.employeeName}');
    }
    buffer.writeln('--------------------------------');

    for (final item in transaction.items!) {
      buffer.writeln(item.itemName);
      buffer.writeln(
        '  ${item.quantity} x ${_currencyFormat.format(item.price)} = ${_currencyFormat.format(item.subtotal)}',
      );
    }

    buffer.writeln('--------------------------------');
    buffer.writeln('Subtotal: ${_currencyFormat.format(transaction.subtotal)}');

    if (transaction.discountAmount > 0) {
      buffer.writeln(
        'Diskon: -${_currencyFormat.format(transaction.discountAmount)}',
      );
    }

    if (transaction.taxAmount > 0) {
      buffer.writeln('Pajak: ${_currencyFormat.format(transaction.taxAmount)}');
    }

    buffer.writeln('================================');
    buffer.writeln('TOTAL: ${_currencyFormat.format(transaction.total)}');
    buffer.writeln(
      '${_getPaymentMethodName(transaction.paymentMethod)}: ${_currencyFormat.format(transaction.paymentAmount)}',
    );

    if (transaction.changeAmount > 0) {
      buffer.writeln(
        'Kembalian: ${_currencyFormat.format(transaction.changeAmount)}',
      );
    }

    buffer.writeln('================================');
    buffer.writeln('Terima kasih telah berbelanja');
    buffer.writeln('');

    return buffer.toString();
  }
}
