import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../database/database_helper.dart';
import '../../models/booking.dart';
import '../../utils/app_theme.dart';

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  List<BookingModel> _allBookings = [];
  bool _isLoading = true;
  String _selectedFilter = 'Semua';

  final List<String> _filters = ['Semua', 'Pending', 'Confirmed', 'Cancelled'];

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadAllBookings();
  }

  Future<void> _loadAllBookings() async {
    setState(() => _isLoading = true);
    try {
      final data = await DatabaseHelper.instance.getAllBookings();
      if (!mounted) return;
      setState(() {
        _allBookings = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat pemesanan: $e')),
      );
    }
  }

  Future<void> _changeStatus(BookingModel booking, String newStatus) async {
    if (booking.id == null) return;
    try {
      await DatabaseHelper.instance.updateBookingStatus(booking.id!, newStatus);
      await _loadAllBookings();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Booking #${booking.id} diubah menjadi $newStatus.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah status: $e')),
      );
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Confirmed':
        return const Color(0xFF4ADE80);
      case 'Cancelled':
        return const Color(0xFFF87171);
      default:
        return const Color(0xFFFBBF24);
    }
  }

  List<BookingModel> get _filteredBookings {
    if (_selectedFilter == 'Semua') return _allBookings;
    return _allBookings.where((b) => b.status == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredBookings;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Semua Pemesanan'),
      ),
      body: Column(
        children: [
          // Filter Chip Status
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter;
                return ChoiceChip(
                  label: Text(filter),
                  selected: isSelected,
                  selectedColor: AppTheme.primaryOrange,
                  backgroundColor: AppTheme.darkSurface,
                  labelStyle: TextStyle(
                    color: isSelected ? AppTheme.darkBg : AppTheme.textLight,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (_) {
                    setState(() => _selectedFilter = filter);
                  },
                );
              },
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryOrange,
                    ),
                  )
                : items.isEmpty
                    ? Center(
                        child: Text(
                          _selectedFilter == 'Semua'
                              ? 'Belum ada data pemesanan masuk.'
                              : 'Tidak ada pemesanan dengan status $_selectedFilter.',
                          style: const TextStyle(color: AppTheme.textMuted),
                        ),
                      )
                    : RefreshIndicator(
                        color: AppTheme.primaryOrange,
                        onRefresh: _loadAllBookings,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final b = items[index];
                            final badgeColor = _statusColor(b.status);
                            final courtLabel =
                                (b.courtName != null && b.courtName!.isNotEmpty)
                                    ? b.courtName!
                                    : 'Lapangan #${b.courtId}';
                            final userLabel =
                                (b.userName != null && b.userName!.isNotEmpty)
                                    ? b.userName!
                                    : 'User #${b.userId}';

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '$courtLabel • $userLabel',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: badgeColor.withValues(
                                                alpha: 0.15),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            border:
                                                Border.all(color: badgeColor),
                                          ),
                                          child: Text(
                                            b.status,
                                            style: TextStyle(
                                              color: badgeColor,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Jadwal: ${b.bookingDate} (${b.startTime} - ${b.endTime})',
                                      style: const TextStyle(
                                        color: AppTheme.textMuted,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Total: ${_currencyFormat.format(b.totalPrice)}',
                                      style: const TextStyle(
                                        color: AppTheme.primaryOrange,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        if (b.status != 'Confirmed')
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 8,
                                              ),
                                            ),
                                            onPressed: () =>
                                                _changeStatus(b, 'Confirmed'),
                                            child: const Text('Confirm'),
                                          ),
                                        if (b.status != 'Confirmed' &&
                                            b.status != 'Cancelled')
                                          const SizedBox(width: 8),
                                        if (b.status != 'Cancelled')
                                          OutlinedButton(
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor:
                                                  const Color(0xFFF87171),
                                              side: const BorderSide(
                                                color: Color(0xFFF87171),
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 8,
                                              ),
                                            ),
                                            onPressed: () =>
                                                _changeStatus(b, 'Cancelled'),
                                            child: const Text('Cancel'),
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
          ),
        ],
      ),
    );
  }
}
