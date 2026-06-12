import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/event.dart';
import '../providers/event_space_provider.dart';
import 'purchase_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final Event event;
  final TicketType ticketType;
  final int quantity;

  const CheckoutScreen({
    super.key,
    required this.event,
    required this.ticketType,
    required this.quantity,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String _selectedPayment = 'E-Wallet';

  final List<String> _paymentMethods = ['E-Wallet', 'QRIS', 'Transfer Bank'];

  Future<void> _processPayment() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<EventSpaceProvider>(context, listen: false);

    // Simulasi proses pembayaran
    await Future.delayed(const Duration(seconds: 1));

    // Buat tiket
    provider.purchaseTicket(widget.event, widget.ticketType, widget.quantity);

    final newTicket = provider.myTickets.last;

    // Kirim email via Resend
    await provider.sendTicketEmailDirect(newTicket, 'andresiitorus@gmail.com');

    if (!mounted) return;

    // Pindah ke halaman sukses
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PurchaseSuccessScreen(ticket: newTicket),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPrice = widget.ticketType.price * widget.quantity;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout & Pembayaran')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Ringkasan Tiket
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.event.title,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('${widget.ticketType.name} × ${widget.quantity}'),
                    const SizedBox(height: 8),
                    Text('Total: Rp $totalPrice',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD4AF37))),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Biodata
            const Text('Data Pembeli',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nama Lengkap'),
              validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(labelText: 'Nomor HP'),
              keyboardType: TextInputType.phone,
              validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
            ),

            const SizedBox(height: 24),

            // Metode Pembayaran
            const Text('Metode Pembayaran',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            ..._paymentMethods.map((method) => RadioListTile<String>(
                  title: Text(method),
                  value: method,
                  groupValue: _selectedPayment,
                  onChanged: (value) =>
                      setState(() => _selectedPayment = value!),
                )),

            const SizedBox(height: 40),

            ElevatedButton(
              onPressed: _processPayment,
              child: const Text('Bayar Sekarang'),
            ),
          ],
        ),
      ),
    );
  }
}
