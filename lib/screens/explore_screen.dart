import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/event_space_provider.dart';
import '../widgets/event_card.dart';
import 'event_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String searchQuery = '';
  String selectedFilter = 'Terbaru';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EventSpaceProvider>(context);

    // Filter berdasarkan pencarian
    List filteredEvents = provider.events.where((event) {
      final query = searchQuery.toLowerCase();
      return event.title.toLowerCase().contains(query) ||
          event.location.toLowerCase().contains(query) ||
          event.category.toLowerCase().contains(query);
    }).toList();

    // Sorting
    if (selectedFilter == 'Termurah') {
      filteredEvents.sort((a, b) => a.priceFrom.compareTo(b.priceFrom));
    } else if (selectedFilter == 'Populer') {
      filteredEvents.sort((a, b) => b.soldTickets.compareTo(a.soldTickets));
    } else {
      // Terbaru
      filteredEvents.sort((a, b) => a.date.compareTo(b.date));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jelajahi Event'),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari event, lokasi, atau kategori...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFF1A1A24),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() => searchQuery = value);
              },
            ),
          ),

          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: ['Terbaru', 'Termurah', 'Populer'].map((filter) {
                final isSelected = selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() => selectedFilter = filter);
                    },
                    selectedColor: const Color(0xFFD4AF37),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.black : Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 8),

          // List Event
          Expanded(
            child: filteredEvents.isEmpty
                ? const Center(
                    child: Text(
                      'Tidak ada event ditemukan',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredEvents.length,
                    itemBuilder: (context, index) {
                      final event = filteredEvents[index];
                      return EventCard(
                        event: event,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EventDetailScreen(event: event),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
