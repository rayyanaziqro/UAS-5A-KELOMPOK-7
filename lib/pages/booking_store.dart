import 'package:flutter/foundation.dart';
import '../models/booking_history_model.dart';

class BookingStore {
  BookingStore._();

  static final ValueNotifier<List<BookingHistoryModel>> bookings =
      ValueNotifier<List<BookingHistoryModel>>([
    const BookingHistoryModel(
      id: 'WPD-1024',
      courtName: 'Court A - Indoor Padel',
      dateLabel: '18 Des 2026',
      timeSlot: '19:00 - 20:00 WITA',
      price: 250000,
      status: 'Terkonfirmasi',
    ),
    const BookingHistoryModel(
      id: 'WPD-1019',
      courtName: 'Court B - Outdoor Padel',
      dateLabel: '10 Des 2026',
      timeSlot: '08:00 - 09:00 WITA',
      price: 200000,
      status: 'Selesai',
    ),
  ]);

  static void addBooking(BookingHistoryModel item) {
    bookings.value = [item, ...bookings.value];
  }
}
