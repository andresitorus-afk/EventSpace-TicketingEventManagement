import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/event.dart';
import '../providers/event_space_provider.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  String _category = 'Konser';
  DateTime? _eventDate;
  TimeOfDay? _eventTime;
  File? _posterImage;
  String? _uploadedImageUrl;
  bool _isLoading = false;

  final List<TicketType> _ticketTypes = [];
  final List<String> _categories = ['Konser', 'Pameran', 'Festival', 'Seminar'];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // ─── Image Picker ───────────────────────────────────────────────────────────

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      setState(() => _posterImage = File(pickedFile.path));
    }
  }

  // ─── Tambah Tiket ───────────────────────────────────────────────────────────

  void _addTicketType() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final availableCtrl = TextEditingController();
    final benefitCtrl = TextEditingController();
    final dialogFormKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Jenis Tiket'),
        content: Form(
          key: dialogFormKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Tiket *',
                    hintText: 'Contoh: VIP, Regular',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama wajib diisi'
                      : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: priceCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Harga (Rp) *',
                    hintText: '0 untuk gratis',
                    prefixText: 'Rp ',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'Harga wajib diisi';
                    if (double.tryParse(v) == null)
                      return 'Masukkan angka yang valid';
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: availableCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah Tiket *',
                    hintText: 'Contoh: 100',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'Jumlah wajib diisi';
                    final n = int.tryParse(v);
                    if (n == null || n <= 0) return 'Jumlah harus lebih dari 0';
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: benefitCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Benefit',
                    hintText: 'Contoh: Akses backstage, merchandise',
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (dialogFormKey.currentState!.validate()) {
                setState(() {
                  _ticketTypes.add(TicketType(
                    name: nameCtrl.text.trim(),
                    price: double.tryParse(priceCtrl.text) ?? 0,
                    available: int.tryParse(availableCtrl.text) ?? 50,
                    benefits: benefitCtrl.text.trim(),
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

  void _editTicketType(int index) {
    final ticket = _ticketTypes[index];
    final nameCtrl = TextEditingController(text: ticket.name);
    final priceCtrl =
        TextEditingController(text: ticket.price.toStringAsFixed(0));
    final availableCtrl =
        TextEditingController(text: ticket.available.toString());
    final benefitCtrl = TextEditingController(text: ticket.benefits);
    final dialogFormKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Jenis Tiket'),
        content: Form(
          key: dialogFormKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Tiket *'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama wajib diisi'
                      : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: priceCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Harga (Rp) *',
                    prefixText: 'Rp ',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'Harga wajib diisi';
                    if (double.tryParse(v) == null)
                      return 'Masukkan angka yang valid';
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: availableCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Jumlah Tiket *'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'Jumlah wajib diisi';
                    final n = int.tryParse(v);
                    if (n == null || n <= 0) return 'Jumlah harus lebih dari 0';
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: benefitCtrl,
                  decoration: const InputDecoration(labelText: 'Benefit'),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (dialogFormKey.currentState!.validate()) {
                setState(() {
                  _ticketTypes[index] = TicketType(
                    name: nameCtrl.text.trim(),
                    price: double.tryParse(priceCtrl.text) ?? 0,
                    available: int.tryParse(availableCtrl.text) ?? 50,
                    benefits: benefitCtrl.text.trim(),
                  );
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // ─── Validasi & Simpan ──────────────────────────────────────────────────────
  Future<void> _saveEvent() async {
    debugPrint('=== SAVE EVENT DIPANGGIL ===');

    if (!_formKey.currentState!.validate()) {
      debugPrint('=== VALIDASI FORM GAGAL ===');
      _showSnackBar('Lengkapi semua field yang wajib diisi', isError: true);
      return;
    }
    debugPrint('=== FORM VALID ===');

    if (_eventDate == null) {
      debugPrint('=== TANGGAL NULL ===');
      _showSnackBar('Pilih tanggal event terlebih dahulu', isError: true);
      return;
    }
    debugPrint('=== TANGGAL OK: $_eventDate ===');

    if (_ticketTypes.isEmpty) {
      debugPrint('=== TIKET KOSONG ===');
      _showSnackBar('Tambahkan minimal 1 jenis tiket', isError: true);
      return;
    }
    debugPrint('=== TIKET OK: ${_ticketTypes.length} tiket ===');

    setState(() => _isLoading = true);
    debugPrint('=== LOADING TRUE ===');

    try {
      debugPrint('=== MASUK TRY ===');
      final provider = context.read<EventSpaceProvider>();

      String imageUrl = '';
      if (_posterImage != null) {
        debugPrint('=== UPLOAD GAMBAR MULAI ===');
        final uploaded = await provider.uploadImageToCloudinary(_posterImage!);
        imageUrl = uploaded ?? '';
        debugPrint('=== UPLOAD SELESAI: $imageUrl ===');
      }

      if (!mounted) {
        debugPrint('=== TIDAK MOUNTED SETELAH UPLOAD ===');
        return;
      }

      final timeString = _eventTime != null
          ? '${_eventTime!.format(context)} WIB'
          : '00:00 WIB';

      final eventDateTime = _eventTime == null
          ? _eventDate!
          : DateTime(
              _eventDate!.year,
              _eventDate!.month,
              _eventDate!.day,
              _eventTime!.hour,
              _eventTime!.minute,
            );

      final priceFrom =
          _ticketTypes.map((t) => t.price).reduce((a, b) => a < b ? a : b);
      final totalTickets =
          _ticketTypes.map((t) => t.available).reduce((a, b) => a + b);

      final newEvent = Event(
        id: 'evt_${DateTime.now().millisecondsSinceEpoch}',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        location: _locationController.text.trim(),
        category: _category,
        date: eventDateTime,
        time: timeString,
        imageUrl: imageUrl,
        organizer: 'Saya',
        priceFrom: priceFrom,
        totalTickets: totalTickets,
        soldTickets: 0,
        ticketTypes: _ticketTypes,
      );

      debugPrint('=== EVENT DIBUAT: ${newEvent.title} ===');
      await provider.addEvent(newEvent);
      debugPrint('=== EVENT DITAMBAH KE PROVIDER ===');

      if (!mounted) {
        debugPrint('=== TIDAK MOUNTED SEBELUM POP ===');
        return;
      }

      debugPrint('=== AKAN POP ===');
      Navigator.pop(context, true);
      debugPrint('=== SUDAH POP ===');
    } catch (e, stack) {
      debugPrint('=== ERROR: $e ===');
      debugPrint('=== STACK: $stack ===');
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnackBar('Gagal menyimpan event. Coba lagi.', isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: isError ? 3 : 2),
      ),
    );
  }

  // ─── UI Helpers ─────────────────────────────────────────────────────────────

  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  // ─── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Event Baru'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              onPressed: _saveEvent,
              child: const Text(
                'Simpan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Poster ──
            _buildSectionTitle('Poster Event'),
            const SizedBox(height: 8),
            _buildPosterPicker(),
            const SizedBox(height: 24),

            // ── Info Dasar ──
            _buildSectionTitle('Informasi Event'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Nama Event *',
                hintText: 'Contoh: Jazz Night at Medan',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nama event wajib diisi'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                hintText: 'Ceritakan tentang event ini...',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Lokasi *',
                hintText: 'Contoh: Medan Convention Center',
                prefixIcon: Icon(Icons.location_on_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Lokasi wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _category,
              items: _categories
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
              decoration: const InputDecoration(
                labelText: 'Kategori *',
                prefixIcon: Icon(Icons.category_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            // ── Tanggal & Waktu ──
            _buildSectionTitle('Tanggal & Waktu'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _buildDatePicker()),
                const SizedBox(width: 12),
                Expanded(child: _buildTimePicker()),
              ],
            ),
            const SizedBox(height: 24),

            // ── Tiket ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle('Jenis Tiket *'),
                TextButton.icon(
                  onPressed: _addTicketType,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah'),
                ),
              ],
            ),
            if (_ticketTypes.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        color: Colors.orange.shade700, size: 18),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Tambahkan minimal 1 jenis tiket agar event dapat dipublish.',
                        style: TextStyle(color: Colors.orange),
                      ),
                    ),
                  ],
                ),
              )
            else
              ..._ticketTypes.asMap().entries.map((entry) {
                final i = entry.key;
                final ticket = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        ticket.name.isNotEmpty ? ticket.name[0] : 'T',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(
                      '${ticket.name} — ${_formatCurrency(ticket.price)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${ticket.available} tiket'
                      '${ticket.benefits.isNotEmpty ? ' · ${ticket.benefits}' : ''}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _editTicketType(i),
                          tooltip: 'Edit tiket',
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.red, size: 20),
                          onPressed: () => _confirmDeleteTicket(i),
                          tooltip: 'Hapus tiket',
                        ),
                      ],
                    ),
                  ),
                );
              }),

            const SizedBox(height: 32),

            // ── Tombol Simpan ──
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _saveEvent,
                icon: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.check_circle_outline),
                label: Text(_isLoading ? 'Menyimpan...' : 'Simpan Event'),
                style: ElevatedButton.styleFrom(
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ─── Widget Builders ────────────────────────────────────────────────────────

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildPosterPicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300, width: 1.5),
        ),
        child: _posterImage != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.file(
                      _posterImage!,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() => _posterImage = null),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close,
                            color: Colors.white, size: 16),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit, color: Colors.white, size: 14),
                          SizedBox(width: 4),
                          Text('Ganti',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined,
                      size: 40, color: Colors.grey.shade500),
                  const SizedBox(height: 8),
                  Text('Tap untuk upload poster',
                      style: TextStyle(color: Colors.grey.shade600)),
                  const SizedBox(height: 4),
                  Text('Opsional · JPG, PNG',
                      style:
                          TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                ],
              ),
      ),
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now().add(const Duration(days: 7)),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (picked != null) setState(() => _eventDate = picked);
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today, size: 18, color: Colors.grey.shade600),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _eventDate == null
                    ? 'Tanggal *'
                    : DateFormat('dd MMM yyyy').format(_eventDate!),
                style: TextStyle(
                  color: _eventDate == null
                      ? Colors.grey.shade500
                      : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePicker() {
    return InkWell(
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: const TimeOfDay(hour: 19, minute: 0),
        );
        if (picked != null) setState(() => _eventTime = picked);
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.access_time, size: 18, color: Colors.grey.shade600),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _eventTime == null ? 'Waktu' : _eventTime!.format(context),
                style: TextStyle(
                  color: _eventTime == null
                      ? Colors.grey.shade500
                      : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteTicket(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tiket?'),
        content: Text(
            'Tiket "${_ticketTypes[index].name}" akan dihapus dari daftar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() => _ticketTypes.removeAt(index));
              Navigator.pop(context);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
