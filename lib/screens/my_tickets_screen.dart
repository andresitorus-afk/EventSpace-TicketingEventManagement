import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/event_space_provider.dart';
import '../utils/pdf_generator.dart';

class MyTicketsScreen extends StatelessWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EventSpaceProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Tiket Saya')),
      body: provider.myTickets.isEmpty
          ? const Center(child: Text('Belum ada tiket'))
          : ListView.builder(
              itemCount: provider.myTickets.length,
              itemBuilder: (context, index) {
                final ticket = provider.myTickets[index];
                return Card(
                  margin: const EdgeInsets.all(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ticket.event.title,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('${ticket.ticketType.name} × ${ticket.quantity}'),
                        const SizedBox(height: 8),
                        Text('Kode: ${ticket.qrCodeData}'),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () {
                            generateTicketPdf(ticket); // ← Panggil fungsi PDF
                          },
                          icon: const Icon(Icons.download),
                          label: const Text('Download PDF Tiket'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
