import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/event.dart';
import '../providers/event_space_provider.dart';

class EditEventScreen extends StatefulWidget {
  final Event event;

  const EditEventScreen({super.key, required this.event});

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _locationController;

  late String _category;
  DateTime? _eventDate;
  TimeOfDay? _eventTime;
  File? _posterImage;
  late List<TicketType> _ticketTypes;
  bool _isLoading = false;

  final List<String> _categories = ['Konser', 'Pameran', 'Festival', 'Seminar'];

  @override
  void initState() {
    super.initState();
    final event = widget.event;

    _titleController = TextEditingController(text: event.title);
    _descriptionController = TextEditingController(text: event.description);
    _locationController = TextEditingController(text: event.location);

    _category = event.category;
    _eventDate = event.date;
    _ticketTypes = List.from(event.ticketTypes);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _posterImage = File(pickedFile.path));
    }
  }

  void _addTicketType() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final availableCtrl = TextEditingController();
    final benefitCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Jenis Tiket'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Tiket')),
            TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: 'Harga'),
                keyboardType: TextInputType.number),
            TextField(
                controller: availableCtrl,
                decoration: const InputDecoration(labelText: 'Jumlah Tersedia'),
                keyboardType: TextInputType.number),
            TextField(
                controller: benefitCtrl,
                decoration: const InputDecoration(labelText: 'Benefit')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty && priceCtrl.text.isNotEmpty) {
                setState(() {
                  _ticketTypes.add(TicketType(
                    name: nameCtrl.text,
                    price: double.tryParse(priceCtrl.text) ?? 0,
                    available: int.tryParse(availableCtrl.text) ?? 50,
                    benefits: benefitCtrl.text,
                  ));
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateEvent() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon lengkapi semua data')),
      );
      return;
    }

    if (_ticketTypes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimal harus ada 1 jenis tiket')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final provider = Provider.of<EventSpaceProvider>(context, listen: false);

    String imageUrl = widget.event.imageUrl;

    if (_posterImage != null) {
      final uploadedUrl = await provider.uploadImageToCloudinary(_posterImage!);
      if (uploadedUrl != null) {
        imageUrl = uploadedUrl;
      }
    }

    final updatedEvent = Event(
      id: widget.event.id,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      location: _locationController.text.trim(),
      date: _eventDate ?? widget.event.date,
      time: _eventTime?.format(context) ?? widget.event.time,
      priceFrom:
          _ticketTypes.map((t) => t.price).reduce((a, b) => a < b ? a : b),
      imageUrl: imageUrl,
      organizer: widget.event.organizer,
      totalTickets: _ticketTypes.fold(0, (sum, t) => sum + t.available),
      soldTickets: widget.event.soldTickets,
      ticketTypes: List.from(_ticketTypes),
    );

    provider.updateEvent(updatedEvent);

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Event berhasil diperbarui')),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Event')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Nama Event
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Nama Event *'),
              validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
            ),

            // Deskripsi
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Deskripsi Event'),
            ),

            // Lokasi
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(labelText: 'Lokasi / Venue *'),
              validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
            ),

            const SizedBox(height: 16),

            // Kategori
            DropdownButtonFormField<String>(
              initialValue: _category,
              items: _categories
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
              onChanged: (val) => setState(() => _category = val!),
              decoration: const InputDecoration(labelText: 'Kategori'),
            ),

            const SizedBox(height: 16),

            // Tanggal Event
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_eventDate == null
                  ? 'Pilih Tanggal Event *'
                  : DateFormat('dd MMMM yyyy').format(_eventDate!)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _eventDate ?? DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) setState(() => _eventDate = picked);
              },
            ),

            // Waktu Mulai
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_eventTime == null
                  ? 'Pilih Waktu Mulai'
                  : _eventTime!.format(context)),
              trailing: const Icon(Icons.access_time),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime:
                      _eventTime ?? const TimeOfDay(hour: 19, minute: 0),
                );
                if (picked != null) setState(() => _eventTime = picked);
              },
            ),

            const SizedBox(height: 16),

            // Upload Poster
            const Text('Poster Event (opsional)',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey),
                ),
                child: _posterImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_posterImage!, fit: BoxFit.cover),
                      )
                    : const Center(child: Text('Tap untuk ganti poster')),
              ),
            ),

            const SizedBox(height: 24),

            // Jenis Tiket
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Jenis Tiket *',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: _addTicketType,
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (_ticketTypes.isEmpty)
              const Text('Belum ada jenis tiket',
                  style: TextStyle(color: Colors.orange)),

            ..._ticketTypes.map((type) => Card(
                  child: ListTile(
                    title: Text('${type.name} - Rp ${type.price}'),
                    subtitle:
                        Text('${type.available} tiket • ${type.benefits}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () =>
                          setState(() => _ticketTypes.remove(type)),
                    ),
                  ),
                )),

            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _isLoading ? null : _updateEvent,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }
}
