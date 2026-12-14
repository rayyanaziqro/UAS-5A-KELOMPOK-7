import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/booking_history_model.dart';
import '../models/court_catalog.dart';
import 'booking_history_page.dart';
import 'booking_store.dart';

class BookingFormPage extends StatefulWidget {
  final String? initialCourtName;
  final int selectionVersion;
  final VoidCallback? onBookingSuccess;

  const BookingFormPage({
    super.key,
    this.initialCourtName,
    this.selectionVersion = 0,
    this.onBookingSuccess,
  });

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  static const Color _orange = Color(0xFFFF6B00);
  static const Color _surface = Color(0xFF1E1E1E);
  static const Color _border = Color(0xFF2E2E2E);
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  final _formKey = GlobalKey<FormState>();
  final _playerNameController = TextEditingController();
  final Set<int> _selectedHours = <int>{};

  late String _selectedCourtName;
  late DateTime _selectedDate;
  bool _showSlotError = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _selectedCourtName = findWopadelCourt(widget.initialCourtName).name;
    _prefillPlayerName();
  }

  @override
  void didUpdateWidget(covariant BookingFormPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final versionChanged = widget.selectionVersion != oldWidget.selectionVersion;
    final courtChanged =
        widget.initialCourtName != oldWidget.initialCourtName &&
        widget.initialCourtName != null;

    if (versionChanged || courtChanged) {
      final nextCourt = findWopadelCourt(widget.initialCourtName).name;
      setState(() {
        _selectedCourtName = nextCourt;
        _pruneBookedSelections();
      });
    }
  }

  Future<void> _prefillPlayerName() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString('userName')?.trim() ?? '';
    if (!mounted || savedName.isEmpty) return;
    if (_playerNameController.text.trim().isEmpty) {
      _playerNameController.text = savedName;
    }
  }

  CourtPreviewItem get _selectedCourt => findWopadelCourt(_selectedCourtName);

  String get _dateLabel => BookingStore.formatDateIndo(_selectedDate);

  void _pruneBookedSelections() {
    final booked = BookingStore.bookedHoursFor(
      courtName: _selectedCourtName,
      dateLabel: _dateLabel,
    );
    _selectedHours.removeAll(booked);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(today) ? today : _selectedDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
        _pruneBookedSelections();
      });
    }
  }

  void _toggleHour(int hour, Set<int> bookedHours) {
    if (bookedHours.contains(hour)) return;
    setState(() {
      if (_selectedHours.contains(hour)) {
        _selectedHours.remove(hour);
      } else {
        _selectedHours.add(hour);
      }
      if (_selectedHours.isNotEmpty) {
        _showSlotError = false;
      }
    });
  }

  void _submitBooking() {
    final formValid = _formKey.currentState!.validate();
    if (_selectedHours.isEmpty) {
      setState(() => _showSlotError = true);
      if (formValid) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pilih minimal 1 jam main terlebih dahulu')),
        );
      }
      return;
    }
    if (!formValid) return;

    final court = _selectedCourt;
    final dateLabel = _dateLabel;
    final bookedHours = BookingStore.bookedHoursFor(
      courtName: court.name,
      dateLabel: dateLabel,
    );

    if (_selectedHours.any(bookedHours.contains)) {
      setState(() {
        _selectedHours.removeAll(bookedHours);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sebagian jam sudah dibooking, silakan pilih jam tersedia.'),
        ),
      );
      return;
    }

    final durationHours = _selectedHours.length;
    final totalPrice = court.pricePerHour * durationHours;
    final formattedSlot = BookingStore.formatTimeSlots(_selectedHours);
    final codeSuffix = (DateTime.now().millisecondsSinceEpoch % 9000) + 1000;

    final newItem = BookingHistoryModel(
      id: 'WPD-$codeSuffix',
      courtName: court.name,
      dateLabel: dateLabel,
      timeSlot: formattedSlot,
      price: totalPrice,
      status: 'Terkonfirmasi',
    );

    BookingStore.addBooking(newItem);

    setState(() {
      _selectedHours.clear();
      _showSlotError = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Booking ${court.name} ($durationHours jam) berhasil dibuat',
        ),
      ),
    );

    if (widget.onBookingSuccess != null) {
      widget.onBookingSuccess!();
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const BookingHistoryPage()),
      );
    }
  }

  @override
  void dispose() {
    _playerNameController.dispose();
    super.dispose();
  }

  Widget _buildCourtSummaryCard(CourtPreviewItem court) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _orange.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 64,
              height: 64,
              child: Image.asset(
                court.imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: const Color(0xFF2A2A2A),
                  alignment: Alignment.center,
                  child: const Icon(Icons.sports_tennis, color: _orange),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  court.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  court.category,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  court.priceLabel,
                  style: const TextStyle(
                    color: _orange,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({
    required Color fillColor,
    required Color borderColor,
    required String label,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: borderColor),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildHourSlotTile({
    required int hour,
    required bool isBooked,
    required bool isSelected,
    required VoidCallback? onTap,
  }) {
    final Color bgColor;
    final Color borderColor;
    final Color titleColor;
    final Color statusColor;
    final String statusText;

    if (isBooked) {
      bgColor = const Color(0xFF2A1818);
      borderColor = Colors.redAccent.withValues(alpha: 0.55);
      titleColor = Colors.white54;
      statusColor = Colors.redAccent;
      statusText = 'Dibooking';
    } else if (isSelected) {
      bgColor = _orange;
      borderColor = _orange;
      titleColor = Colors.white;
      statusColor = Colors.white;
      statusText = 'Dipilih';
    } else {
      bgColor = _surface;
      borderColor = _border;
      titleColor = Colors.white;
      statusColor = const Color(0xFF4ADE80);
      statusText = 'Tersedia';
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                BookingStore.formatHourSlot(hour),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isBooked) ...[
                    Icon(Icons.lock_outline, size: 11, color: statusColor),
                    const SizedBox(width: 3),
                  ] else if (isSelected) ...[
                    Icon(Icons.check_circle, size: 11, color: statusColor),
                    const SizedBox(width: 3),
                  ],
                  Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final court = _selectedCourt;

    return Scaffold(
      appBar: AppBar(title: const Text('Form Booking Lapangan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildCourtSummaryCard(court),
            const SizedBox(height: 16),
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
              key: ValueKey('court_dropdown_${court.name}'),
              initialValue: court.name,
              isExpanded: true,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: kWopadelCourts
                  .map(
                    (c) => DropdownMenuItem(
                      value: c.name,
                      child: Text(
                        '${c.name} (${c.category}) • ${c.priceLabel}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val == null) return;
                setState(() {
                  _selectedCourtName = val;
                  _pruneBookedSelections();
                });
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
              label: Text(_dateLabel),
            ),
            const SizedBox(height: 18),
            ValueListenableBuilder<List<BookingHistoryModel>>(
              valueListenable: BookingStore.bookings,
              builder: (context, bookings, _) {
                final bookedHours = BookingStore.bookedHoursFor(
                  courtName: court.name,
                  dateLabel: _dateLabel,
                  source: bookings,
                );
                final effectiveSelected = _selectedHours
                    .where((h) => !bookedHours.contains(h))
                    .toList()
                  ..sort();
                final durationHours = effectiveSelected.length;
                final totalPrice = court.pricePerHour * durationHours;
                final selectedTimeLabel = durationHours == 0
                    ? 'Belum dipilih'
                    : BookingStore.formatTimeSlots(effectiveSelected);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Pilih Jam Main (24 Jam)',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (durationHours > 0)
                          TextButton(
                            onPressed: () =>
                                setState(() => _selectedHours.clear()),
                            child: const Text('Reset'),
                          ),
                      ],
                    ),
                    const Text(
                      'Pilih satu atau beberapa jam sesuai keinginan (misal 2 jam = biaya 2x lipat).',
                      style: TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 14,
                      runSpacing: 8,
                      children: [
                        _buildLegendItem(
                          fillColor: _surface,
                          borderColor: _border,
                          label: 'Tersedia',
                        ),
                        _buildLegendItem(
                          fillColor: _orange,
                          borderColor: _orange,
                          label: 'Dipilih',
                        ),
                        _buildLegendItem(
                          fillColor: const Color(0xFF2A1818),
                          borderColor: Colors.redAccent.withValues(alpha: 0.55),
                          label: 'Dibooking',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 24,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        mainAxisExtent: 58,
                      ),
                      itemBuilder: (context, hour) {
                        final isBooked = bookedHours.contains(hour);
                        final isSelected =
                            !isBooked && effectiveSelected.contains(hour);
                        return _buildHourSlotTile(
                          hour: hour,
                          isBooked: isBooked,
                          isSelected: isSelected,
                          onTap: isBooked
                              ? null
                              : () => _toggleHour(hour, bookedHours),
                        );
                      },
                    ),
                    if (_showSlotError && durationHours == 0) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'Pilih minimal 1 jam main',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Harga per Jam',
                                  style: TextStyle(color: Colors.white70),
                                ),
                                Text(
                                  _currencyFormat.format(court.pricePerHour),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Durasi Main',
                                  style: TextStyle(color: Colors.white70),
                                ),
                                Text(
                                  '$durationHours jam',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Jam Dipilih',
                                  style: TextStyle(color: Colors.white70),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    selectedTimeLabel,
                                    textAlign: TextAlign.end,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Estimasi Biaya Sewa',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  _currencyFormat.format(totalPrice),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                    color: _orange,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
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
