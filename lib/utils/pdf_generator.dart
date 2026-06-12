import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/ticket.dart';

Future<void> generateTicketPdf(UserTicket ticket) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (pw.Context context) {
        return pw.Padding(
          padding: const pw.EdgeInsets.all(24),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // Header
              pw.Text(
                'E-TICKET EVENTSPACE',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.amber,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                'Tiket Digital Resmi',
                style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey),
              ),
              pw.SizedBox(height: 30),

              // Event Info
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.amber, width: 2),
                  borderRadius: pw.BorderRadius.circular(12),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      ticket.event.title,
                      style: pw.TextStyle(
                          fontSize: 20, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.SizedBox(height: 12),
                    pw.Text('Lokasi: ${ticket.event.location}'),
                    pw.Text(
                        'Tanggal: ${ticket.event.date.day}/${ticket.event.date.month}/${ticket.event.date.year}'),
                    pw.Text('Waktu: ${ticket.event.time}'),
                    pw.SizedBox(height: 12),
                    pw.Text('Jenis Tiket: ${ticket.ticketType.name}'),
                    pw.Text('Jumlah: ${ticket.quantity} tiket'),
                    pw.Text('Total Dibayar: Rp ${ticket.totalPrice}'),
                    pw.SizedBox(height: 12),
                    pw.Text('Kode Tiket: ${ticket.qrCodeData}',
                        style: const pw.TextStyle(fontSize: 12)),
                  ],
                ),
              ),

              pw.SizedBox(height: 30),

              // QR Code
              pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(),
                data: ticket.qrCodeData,
                width: 180,
                height: 180,
              ),

              pw.SizedBox(height: 20),
              pw.Text(
                'Tunjukkan QR Code ini saat masuk venue',
                style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey),
              ),
              pw.SizedBox(height: 30),

              // Footer
              pw.Text(
                'EventSpace - Premium Event Platform',
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
              ),
            ],
          ),
        );
      },
    ),
  );

  // Download / Share PDF
  await Printing.sharePdf(
    bytes: await pdf.save(),
    filename: 'Tiket_${ticket.event.title.replaceAll(' ', '_')}.pdf',
  );
}
