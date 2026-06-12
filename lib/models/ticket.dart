import 'package:event_space/models/event.dart';

class UserTicket {
  final String id;
  final Event event;
  final TicketType ticketType;
  final int quantity;
  final double totalPrice;
  final DateTime purchaseDate;
  final String qrCodeData;
  String status; // 'Aktif', 'Digunakan', 'Dibatalkan' — mutable untuk scan
  DateTime? usedAt; // waktu scan masuk

  UserTicket({
    required this.id,
    required this.event,
    required this.ticketType,
    required this.quantity,
    required this.totalPrice,
    required this.purchaseDate,
    required this.qrCodeData,
    this.status = 'Aktif',
    this.usedAt,
  });
}
