import 'package:flutter/material.dart';
import 'booking_store.dart';
import '../models/booking_history_model.dart';
import 'booking_history_page.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _playerNameController = TextEditingController();

  final Map<String, int> _courtPrices = const {
    'Court A - Indoor Padel': 250000,
    'Court B - Outdoor Padel': 200000,
    'Court C - VIP Glass Court': 300000,
  };

  final List<String> _timeSlots = const [
    '07:00 - 08:00 WITA',
    '08:00 - 09:00 WITA',
    '16:00 - 17:00 WITA',
    '19:00 - 20:00 WITA',
    '20:00 - 21:00 WITA',
  ];

  String _selectedCourt = 'Court A - Indoor Padel';
  String _selectedTimeSlot = '19:00 - 20:00 WITA';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));

  String _formatDateIndo(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submitBooking() {
    if (!_formKey.currentState!.validate()) return;

    final price = _courtPrices[_selectedCourt] ?? 200000;
    final codeSuffix = (DateTime.now().millisecondsSinceEpoch % 9000) + 1000;

    final newItem = BookingHistoryModel(
      id: 'WPD-$codeSuffix',
      courtName: _selectedCourt,
      dateLabel: _formatDateIndo(_selectedDate),
      timeSlot: _selectedTimeSlot,
      price: price,
      status: 'Terkonfirmasi',
    );

    BookingStore.addBooking(newItem);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Booking $_selectedCourt berhasil dibuat')),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const BookingHistoryPage()),
    );
  }

  @override
  void dispose() {
    _playerNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentPrice = _courtPrices[_selectedCourt] ?? 200000;

    return Scaffold(
      appBar: AppBar(title: const Text('Form Booking Lapangan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Nama Penanggung Jawab / Pemain',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _playerNameController,
              decoration: const InputDecoration(
                hintText: 'Contoh: Dian Safitri',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama pemain wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Pilih Lapangan Padel',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedCourt,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: _courtPrices.keys
                  .map((court) => DropdownMenuItem(value: court, child: Text(court)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedCourt = val);
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Tanggal Main',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(_formatDateIndo(_selectedDate)),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pilih Jam Main',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedTimeSlot,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: _timeSlots
                  .map((slot) => DropdownMenuItem(value: slot, child: Text(slot)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedTimeSlot = val);
              },
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Estimasi Biaya Sewa'),
                    Text(
                      'Rp $currentPrice',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _submitBooking,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Konfirmasi Booking'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
