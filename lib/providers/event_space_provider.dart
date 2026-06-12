import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';

import '../models/event.dart';
import '../models/ticket.dart';

class EventSpaceProvider extends ChangeNotifier {
  List<Event> events = [];
  List<UserTicket> myTickets = [];
  List<Event> myCreatedEvents = [];

  String userRole = 'User';

  bool get isAdmin => userRole == 'Admin';

  EventSpaceProvider() {
    _loadSampleData();
  }

  void setUserRole(String role) {
    userRole = role;
    notifyListeners();
  }

  void toggleOrganizerMode() {
    userRole = (userRole == 'Admin') ? 'User' : 'Admin';
    notifyListeners();
  }

  void _loadSampleData() {
    final now = DateTime.now();

    events = [
      Event(
        id: 'evt_001',
        title: 'Eclipse Live in Medan',
        description:
            'Konser spektakuler dengan penampilan spesial dari artis internasional.',
        category: 'Konser',
        location: 'Medan Convention Center, Medan',
        date: now.add(const Duration(days: 12)),
        time: '19:30 WIB',
        priceFrom: 450000,
        imageUrl: 'https://picsum.photos/id/1015/800/600',
        organizer: 'Stellar Productions',
        totalTickets: 2500,
        soldTickets: 1870,
        ticketTypes: [
          TicketType(
              name: 'Regular',
              price: 450000,
              available: 800,
              benefits: 'Akses standar + merchandise'),
          TicketType(
              name: 'VIP',
              price: 850000,
              available: 420,
              benefits: 'VIP + meet & greet'),
          TicketType(
              name: 'VVIP',
              price: 1500000,
              available: 80,
              benefits: 'VVIP + soundcheck + dinner'),
        ],
      ),
    ];
    myTickets = [];
    myCreatedEvents = [];
  }

  Future<void> addEvent(Event newEvent) async {
    events.insert(0, newEvent);
    myCreatedEvents.add(newEvent);
    notifyListeners();
  }

  void updateEvent(Event updatedEvent) {
    final index = events.indexWhere((e) => e.id == updatedEvent.id);
    if (index != -1) events[index] = updatedEvent;

    final createdIndex =
        myCreatedEvents.indexWhere((e) => e.id == updatedEvent.id);
    if (createdIndex != -1) myCreatedEvents[createdIndex] = updatedEvent;
    notifyListeners();
  }

  void deleteEvent(String eventId) {
    events.removeWhere((e) => e.id == eventId);
    myCreatedEvents.removeWhere((e) => e.id == eventId);
    notifyListeners();
  }

  void purchaseTicket(Event event, TicketType type, int qty) {
    final total = type.price * qty;

    final newTicket = UserTicket(
      id: 'tkt_${DateTime.now().millisecondsSinceEpoch}',
      event: event,
      ticketType: type,
      quantity: qty,
      totalPrice: total,
      purchaseDate: DateTime.now(),
      qrCodeData:
          'ES-${event.id.substring(4)}-${type.name.toUpperCase()}-${DateTime.now().millisecond}',
      status: 'Aktif',
    );

    myTickets.add(newTicket);

    final idx = events.indexWhere((e) => e.id == event.id);
    if (idx != -1) events[idx].soldTickets += qty;

    notifyListeners();
    sendTicketEmailDirect(newTicket, 'andresiitorus@gmail.com');
  }

  // Scan tiket masuk — returns 'valid', 'already_used', 'not_found'
  String scanTicket(String qrCode) {
    final idx = myTickets.indexWhere((t) => t.qrCodeData == qrCode);
    if (idx == -1) return 'not_found';

    final ticket = myTickets[idx];
    if (ticket.status == 'Digunakan') return 'already_used';

    myTickets[idx].status = 'Digunakan';
    myTickets[idx].usedAt = DateTime.now();
    notifyListeners();
    return 'valid';
  }

  UserTicket? getTicketByQr(String qrCode) {
    try {
      return myTickets.firstWhere((t) => t.qrCodeData == qrCode);
    } catch (_) {
      return null;
    }
  }

  Future<String?> uploadImageToCloudinary(File imageFile) async {
    const String cloudName = 'djw9rfajo';
    const String uploadPreset = 'eventspace_unsigned';
    final url =
        Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

    try {
      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

      final response = await request.send();
      final resBody = await http.Response.fromStream(response);

      if (response.statusCode == 200) {
        final data = jsonDecode(resBody.body);
        return data['secure_url'] as String?;
      }
      return null;
    } catch (e) {
      debugPrint('Cloudinary Error: $e');
      return null;
    }
  }

  Future<void> sendTicketEmailDirect(
      UserTicket ticket, String userEmail) async {
    const String resendApiKey = 're_XKC9d61U_KRpsdPFiqbrjh7g8jcDJTGsz';
    final url = Uri.parse('https://api.resend.com/emails');

    final emailHtml = '''
      <div style="font-family: Arial, sans-serif; max-width: 600px; margin: auto;">
        <h1 style="color: #D4AF37;">E-Ticket EventSpace</h1>
        <p><strong>Event:</strong> ${ticket.event.title}</p>
        <p><strong>Jenis Tiket:</strong> ${ticket.ticketType.name} × ${ticket.quantity}</p>
        <p><strong>Total Dibayar:</strong> Rp ${ticket.totalPrice}</p>
        <p><strong>Kode Tiket:</strong> ${ticket.qrCodeData}</p>
        <img src="https://api.qrserver.com/v1/create-qr-code/?size=280x280&data=${ticket.qrCodeData}" />
      </div>
    ''';

    try {
      await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $resendApiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'from': 'EventSpace <onboarding@resend.dev>',
          'to': [userEmail],
          'subject': 'E-Ticket Anda untuk ${ticket.event.title}',
          'html': emailHtml,
        }),
      );
    } catch (e) {
      debugPrint('Resend Error: $e');
    }
  }
}
