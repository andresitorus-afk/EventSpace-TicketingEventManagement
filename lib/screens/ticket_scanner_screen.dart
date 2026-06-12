import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:intl/intl.dart';
import '../providers/event_space_provider.dart';
import '../models/ticket.dart';

class TicketScannerScreen extends StatefulWidget {
  const TicketScannerScreen({super.key});

  @override
  State<TicketScannerScreen> createState() => _TicketScannerScreenState();
}

class _TicketScannerScreenState extends State<TicketScannerScreen>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _scannerController = MobileScannerController();
  bool _isProcessing = false;
  bool _torchOn = false;
  _ScanResult? _lastResult;
  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scaleAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    setState(() => _isProcessing = true);
    final qrCode = barcode!.rawValue!;
    HapticFeedback.mediumImpact();

    final provider = context.read<EventSpaceProvider>();
    final result = provider.scanTicket(qrCode);
    final ticket = provider.getTicketByQr(qrCode);

    setState(() {
      _lastResult = _ScanResult(
        status: result,
        ticket: ticket,
        qrCode: qrCode,
        scannedAt: DateTime.now(),
      );
    });

    _animController.forward(from: 0);

    // Vibrate sesuai hasil
    if (result == 'valid') {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.vibrate();
    }

    // Auto reset setelah 4 detik
    await Future.delayed(const Duration(seconds: 4));
    if (mounted) setState(() => _isProcessing = false);
  }

  void _resetScan() {
    setState(() {
      _isProcessing = false;
      _lastResult = null;
    });
    _animController.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F17),
        title: const Text(
          'Scan Tiket',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _torchOn ? Icons.flashlight_on : Icons.flashlight_off,
              color: _torchOn ? const Color(0xFFD4AF37) : Colors.grey,
            ),
            onPressed: () {
              _scannerController.toggleTorch();
              setState(() => _torchOn = !_torchOn);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // ── Kamera ──
          Column(
            children: [
              // Scanner area
              Expanded(
                flex: 5,
                child: Stack(
                  children: [
                    MobileScanner(
                      controller: _scannerController,
                      onDetect: _onDetect,
                    ),
                    // Overlay gelap di luar scan area
                    _ScannerOverlay(isProcessing: _isProcessing),
                  ],
                ),
              ),

              // Panel bawah
              Expanded(
                flex: 4,
                child: _lastResult == null
                    ? _buildIdlePanel()
                    : _buildResultPanel(_lastResult!),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIdlePanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(0)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFD4AF37).withOpacity(0.1),
              border: Border.all(
                  color: const Color(0xFFD4AF37).withOpacity(0.3), width: 1.5),
            ),
            child: const Icon(Icons.qr_code_scanner_rounded,
                size: 48, color: Color(0xFFD4AF37)),
          ),
          const SizedBox(height: 16),
          const Text(
            'Arahkan kamera ke QR Code tiket',
            style: TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Posisikan QR Code di dalam area kotak di atas',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[500], fontSize: 13),
          ),
          const SizedBox(height: 24),
          _buildScanStats(),
        ],
      ),
    );
  }

  Widget _buildScanStats() {
    final provider = context.watch<EventSpaceProvider>();
    final total = provider.myTickets.length;
    final used =
        provider.myTickets.where((t) => t.status == 'Digunakan').length;
    final active = total - used;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _StatChip(label: 'Total Tiket', value: '$total', color: Colors.blue),
        _StatChip(
            label: 'Sudah Masuk',
            value: '$used',
            color: const Color(0xFF4CAF50)),
        _StatChip(label: 'Belum Masuk', value: '$active', color: Colors.orange),
      ],
    );
  }

  Widget _buildResultPanel(_ScanResult result) {
    final isValid = result.status == 'valid';
    final isUsed = result.status == 'already_used';
    final notFound = result.status == 'not_found';

    Color statusColor;
    IconData statusIcon;
    String statusTitle;
    String statusSubtitle;

    if (isValid) {
      statusColor = const Color(0xFF4CAF50);
      statusIcon = Icons.check_circle_rounded;
      statusTitle = 'TIKET VALID ✓';
      statusSubtitle = 'Pengunjung diizinkan masuk';
    } else if (isUsed) {
      statusColor = Colors.orange;
      statusIcon = Icons.warning_rounded;
      statusTitle = 'TIKET SUDAH DIGUNAKAN';
      statusSubtitle = 'Tiket ini telah di-scan sebelumnya';
    } else {
      statusColor = Colors.redAccent;
      statusIcon = Icons.cancel_rounded;
      statusTitle = 'TIKET TIDAK VALID';
      statusSubtitle = 'QR Code tidak ditemukan di sistem';
    }

    return ScaleTransition(
      scale: _scaleAnim,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(0),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A24),
          border: Border(
            top: BorderSide(color: statusColor, width: 3),
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            children: [
              // Status header
              Row(
                children: [
                  Icon(statusIcon, color: statusColor, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(statusTitle,
                            style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                        Text(statusSubtitle,
                            style: TextStyle(
                                color: Colors.grey[400], fontSize: 12)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: _resetScan,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close,
                          color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),

              if (result.ticket != null) ...[
                const SizedBox(height: 16),
                const Divider(color: Color(0xFF2A2A38)),
                const SizedBox(height: 12),
                _buildTicketInfo(result.ticket!),
              ] else if (notFound) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.qr_code, color: Colors.red, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'QR: ${result.qrCode}',
                          style: const TextStyle(
                              color: Colors.red,
                              fontSize: 11,
                              fontFamily: 'monospace'),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: statusColor.withOpacity(0.15),
                    foregroundColor: statusColor,
                    side: BorderSide(color: statusColor.withOpacity(0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: _resetScan,
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                  label: const Text('Scan Tiket Berikutnya'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTicketInfo(UserTicket ticket) {
    final currency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm');

    return Column(
      children: [
        // Event info
        _InfoRow(
          icon: Icons.event_rounded,
          label: 'Event',
          value: ticket.event.title,
          bold: true,
        ),
        _InfoRow(
          icon: Icons.location_on_outlined,
          label: 'Lokasi',
          value: ticket.event.location,
        ),
        _InfoRow(
          icon: Icons.calendar_today_outlined,
          label: 'Tanggal',
          value:
              '${DateFormat('dd MMM yyyy').format(ticket.event.date)} • ${ticket.event.time}',
        ),
        const SizedBox(height: 8),
        const Divider(color: Color(0xFF2A2A38)),
        const SizedBox(height: 8),
        _InfoRow(
          icon: Icons.confirmation_number_outlined,
          label: 'Jenis Tiket',
          value: ticket.ticketType.name,
          valueColor: const Color(0xFFD4AF37),
          bold: true,
        ),
        _InfoRow(
          icon: Icons.group_outlined,
          label: 'Jumlah',
          value: '${ticket.quantity} orang',
        ),
        _InfoRow(
          icon: Icons.payments_outlined,
          label: 'Total Bayar',
          value: currency.format(ticket.totalPrice),
        ),
        _InfoRow(
          icon: Icons.schedule_outlined,
          label: 'Tgl Beli',
          value: dateFormat.format(ticket.purchaseDate),
        ),
        if (ticket.usedAt != null)
          _InfoRow(
            icon: Icons.login_rounded,
            label: 'Scan Masuk',
            value: dateFormat.format(ticket.usedAt!),
            valueColor: Colors.orange,
          ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF0F0F17),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            ticket.qrCodeData,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: Color(0xFFD4AF37),
              letterSpacing: 1,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

// ─── Helper Widgets ──────────────────────────────────────────────────────────

class _ScannerOverlay extends StatelessWidget {
  final bool isProcessing;
  const _ScannerOverlay({required this.isProcessing});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _OverlayPainter(isProcessing: isProcessing),
      child: const SizedBox.expand(),
    );
  }
}

class _OverlayPainter extends CustomPainter {
  final bool isProcessing;
  _OverlayPainter({required this.isProcessing});

  @override
  void paint(Canvas canvas, Size size) {
    const double boxSize = 240;
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final rect = Rect.fromCenter(
      center: Offset(centerX, centerY),
      width: boxSize,
      height: boxSize,
    );

    // Gelap di luar kotak
    final darkPaint = Paint()..color = Colors.black.withOpacity(0.6);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, rect.top), darkPaint);
    canvas.drawRect(
        Rect.fromLTWH(0, rect.bottom, size.width, size.height - rect.bottom),
        darkPaint);
    canvas.drawRect(Rect.fromLTWH(0, rect.top, rect.left, boxSize), darkPaint);
    canvas.drawRect(
        Rect.fromLTWH(rect.right, rect.top, size.width - rect.right, boxSize),
        darkPaint);

    // Sudut kotak
    const cornerLen = 28.0;
    const cornerWidth = 3.5;
    final cornerColor = isProcessing ? Colors.green : const Color(0xFFD4AF37);
    final cornerPaint = Paint()
      ..color = cornerColor
      ..strokeWidth = cornerWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Top-left
    canvas.drawLine(
        rect.topLeft, rect.topLeft.translate(cornerLen, 0), cornerPaint);
    canvas.drawLine(
        rect.topLeft, rect.topLeft.translate(0, cornerLen), cornerPaint);
    // Top-right
    canvas.drawLine(
        rect.topRight, rect.topRight.translate(-cornerLen, 0), cornerPaint);
    canvas.drawLine(
        rect.topRight, rect.topRight.translate(0, cornerLen), cornerPaint);
    // Bottom-left
    canvas.drawLine(
        rect.bottomLeft, rect.bottomLeft.translate(cornerLen, 0), cornerPaint);
    canvas.drawLine(
        rect.bottomLeft, rect.bottomLeft.translate(0, -cornerLen), cornerPaint);
    // Bottom-right
    canvas.drawLine(rect.bottomRight, rect.bottomRight.translate(-cornerLen, 0),
        cornerPaint);
    canvas.drawLine(rect.bottomRight, rect.bottomRight.translate(0, -cornerLen),
        cornerPaint);
  }

  @override
  bool shouldRepaint(_OverlayPainter old) => old.isProcessing != isProcessing;
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatChip(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color: color, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: Colors.grey[500]),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(label,
                style: TextStyle(color: Colors.grey[500], fontSize: 12)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? Colors.white,
                fontSize: 13,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Data Class ──────────────────────────────────────────────────────────────

class _ScanResult {
  final String status; // 'valid' | 'already_used' | 'not_found'
  final UserTicket? ticket;
  final String qrCode;
  final DateTime scannedAt;

  _ScanResult({
    required this.status,
    required this.ticket,
    required this.qrCode,
    required this.scannedAt,
  });
}
