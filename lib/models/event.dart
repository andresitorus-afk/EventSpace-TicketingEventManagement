
class Event {
  final String id;
  final String title;
  final String description;
  final String category; // 'Konser' or 'Pameran'
  final String location;
  final DateTime date;
  final String time;
  final double priceFrom; // Harga mulai
  final String imageUrl; // Nanti dari Cloudinary
  final String organizer;
  final int totalTickets;
  int soldTickets;
  final List<TicketType> ticketTypes;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.date,
    required this.time,
    required this.priceFrom,
    required this.imageUrl,
    required this.organizer,
    required this.totalTickets,
    this.soldTickets = 0,
    required this.ticketTypes,
  });

  double get availableTickets => (totalTickets - soldTickets).toDouble();
  double get soldPercentage => totalTickets > 0 ? (soldTickets / totalTickets) * 100 : 0;
}

class TicketType {
  final String name; // Regular, VIP, VVIP
  final double price;
  final int available;
  final String benefits;

  TicketType({
    required this.name,
    required this.price,
    required this.available,
    required this.benefits,
  });
}