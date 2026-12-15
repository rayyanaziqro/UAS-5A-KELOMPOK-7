import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/booking_history_model.dart';
import 'booking_store.dart';

class BookingHistoryPage extends StatelessWidget {
  const BookingHistoryPage({super.key});

  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  Color _statusColor(String status) {
    switch (status) {
      case 'Terkonfirmasi':
        return const Color(0xFF4ADE80);
      case 'Selesai':
        return const Color(0xFF38BDF8);
      case 'Dibatalkan':
        return const Color(0xFFF87171);
      default:
        return const Color(0xFFFBBF24);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Booking')),
      body: ValueListenableBuilder<List<BookingHistoryModel>>(
        valueListenable: BookingStore.bookings,
        builder: (context, items, _) {
          if (items.isEmpty) {
            return const Center(child: Text('Belum ada riwayat booking.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final statusColor = _statusColor(item.status);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.courtName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              item.status,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Kode booking: ${item.id}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      Text(
                        '${item.dateLabel} • ${item.timeSlot}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _currencyFormat.format(item.price),
                        style: const TextStyle(
                          color: Color(0xFFFF6B1A),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
