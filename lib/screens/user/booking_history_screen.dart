import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../database/database_helper.dart';
import '../../models/booking.dart';
import '../../utils/app_theme.dart';

class BookingHistoryScreen extends StatefulWidget {
  final int userId;

  const BookingHistoryScreen({
    super.key,
    required this.userId,
  });

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  final NumberFormat _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  List<BookingModel> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoading = true);
    final rows = await DatabaseHelper.instance.getUserBookings(widget.userId);
    if (!mounted) return;
    setState(() {
      _bookings = rows;
      _isLoading = false;
    });
  }

  Future<void> _cancelBooking(BookingModel booking) async {
    if (booking.id == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.darkSurface,
        title: const Text('Batalkan Booking?'),
        content: Text(
          'Batalkan booking ${booking.courtName ?? 'Lapangan'} pada ${booking.bookingDate} (${booking.startTime} - ${booking.endTime})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await DatabaseHelper.instance.updateBookingStatus(
      booking.id!,
      'Cancelled',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking berhasil dibatalkan.')),
    );
    _loadBookings();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Confirmed':
        return Colors.greenAccent;
      case 'Cancelled':
        return Colors.redAccent;
      default:
        return AppTheme.primaryOrange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Booking')),
      body: RefreshIndicator(
        onRefresh: _loadBookings,
        color: AppTheme.primaryOrange,
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryOrange),
              )
            : _bookings.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 120),
                      Center(
                        child: Text(
                          'Belum ada riwayat pemesanan.',
                          style: TextStyle(color: AppTheme.textMuted),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _bookings.length,
                    itemBuilder: (context, index) {
                      final b = _bookings[index];
                      final canCancel =
                          b.status == 'Pending' || b.status == 'Confirmed';
                      final color = _statusColor(b.status);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      b.courtName ?? 'Lapangan #${b.courtId}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      b.status,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: color,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tanggal: ${b.bookingDate}',
                                style: const TextStyle(
                                  color: AppTheme.textMuted,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                'Jam: ${b.startTime} - ${b.endTime}',
                                style: const TextStyle(
                                  color: AppTheme.textMuted,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _rupiah.format(b.totalPrice),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryOrange,
                                    ),
                                  ),
                                  if (canCancel)
                                    TextButton(
                                      onPressed: () => _cancelBooking(b),
                                      child: const Text(
                                        'Batalkan',
                                        style: TextStyle(color: Colors.redAccent),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}