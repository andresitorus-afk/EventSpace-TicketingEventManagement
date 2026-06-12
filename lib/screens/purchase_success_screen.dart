import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import '../models/ticket.dart';

class PurchaseSuccessScreen extends StatelessWidget {
  final UserTicket ticket;

  const PurchaseSuccessScreen({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    final currency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('E-Ticket Berhasil'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Icon Berhasil
            const Icon(Icons.check_circle_rounded,
                color: Colors.green, size: 90),
            const SizedBox(height: 12),
            const Text(
              'Pembayaran Berhasil!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Terima kasih telah membeli tiket di EventSpace',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[400]),
            ),

            const SizedBox(height: 30),

            // ==================== DETAIL TIKET ====================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A24),
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: const Color(0xFFD4AF37).withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detail Tiket',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD4AF37)),
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow('Event', ticket.event.title),
                  _buildDetailRow('Tanggal',
                      DateFormat('dd MMMM yyyy').format(ticket.event.date)),
                  _buildDetailRow('Waktu', ticket.event.time),
                  _buildDetailRow('Lokasi', ticket.event.location),
                  const Divider(height: 30, color: Colors.grey),
                  _buildDetailRow('Jenis Tiket', ticket.ticketType.name),
                  _buildDetailRow('Jumlah', '${ticket.quantity} tiket'),
                  _buildDetailRow(
                      'Total Dibayar', currency.format(ticket.totalPrice)),
                  _buildDetailRow('Kode Tiket', ticket.qrCodeData),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // ==================== QR CODE ====================
            const Text(
              'QR Code Tiket Anda',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: QrImageView(
                data: ticket.qrCodeData,
                size: 220,
                backgroundColor: Colors.white,
              ),
            ),

            const SizedBox(height: 12),
            Text(
              'Tunjukkan QR Code ini saat masuk venue',
              style: TextStyle(color: Colors.grey[400], fontSize: 13),
            ),

            const SizedBox(height: 40),

            // Tombol Kembali
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: const Text('Kembali ke Beranda'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
