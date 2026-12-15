import 'package:flutter/foundation.dart';

import '../models/booking.dart';
import '../models/booking_history_model.dart';

class BookingStore {
  BookingStore._();

  static final ValueNotifier<List<BookingHistoryModel>> bookings =
      ValueNotifier<List<BookingHistoryModel>>([]);

  static void addBooking(BookingHistoryModel item) {
    bookings.value = [item, ...bookings.value];
  }

  static void replaceBookings(List<BookingModel> items) {
    bookings.value = items.map(fromDatabaseBooking).toList(growable: false);
  }

  static BookingHistoryModel fromDatabaseBooking(BookingModel booking) {
    final date = DateTime.tryParse(booking.bookingDate);
    final startHour = int.parse(booking.startTime.split(':').first);
    var endHour = int.parse(booking.endTime.split(':').first);
    if (endHour == 0 && startHour > 0) endHour = 24;
    final dateLabel = date == null ? booking.bookingDate : formatDateIndo(date);
    final status = switch (booking.status) {
      'Pending' => 'Menunggu Konfirmasi',
      'Confirmed' => 'Terkonfirmasi',
      'Cancelled' => 'Dibatalkan',
      _ => booking.status,
    };

    return BookingHistoryModel(
      id: booking.id?.toString() ?? '',
      courtName: booking.courtName ?? 'Lapangan #${booking.courtId}',
      dateLabel: dateLabel,
      timeSlot: '${formatHour(startHour)} - ${formatHour(endHour)} WITA',
      price: booking.totalPrice,
      status: status,
    );
  }

  static String formatDateIndo(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  static String formatHour(int hour) {
    final normalized = hour % 24;
    return '${normalized.toString().padLeft(2, '0')}:00';
  }

  static String formatHourSlot(int startHour) {
    return '${formatHour(startHour)} - ${formatHour(startHour + 1)}';
  }

  static String formatTimeSlots(Iterable<int> hours) {
    final sorted = hours.where((h) => h >= 0 && h < 24).toSet().toList()
      ..sort();
    if (sorted.isEmpty) return '';

    final segments = <String>[];
    int runStart = sorted.first;
    int runEnd = sorted.first + 1;

    for (int i = 1; i < sorted.length; i++) {
      final h = sorted[i];
      if (h == runEnd) {
        runEnd = h + 1;
      } else {
        segments.add('${formatHour(runStart)} - ${formatHour(runEnd)}');
        runStart = h;
        runEnd = h + 1;
      }
    }
    segments.add('${formatHour(runStart)} - ${formatHour(runEnd)}');
    return '${segments.join(', ')} WITA';
  }

  static Set<int> parseBookedHours(String timeSlot) {
    final hours = <int>{};
    final cleaned = timeSlot.replaceAll(
      RegExp(r'\bWITA\b', caseSensitive: false),
      '',
    );
    final segments = cleaned.split(',');
    final pattern = RegExp(r'(\d{1,2}):\d{2}\s*[-–]\s*(\d{1,2}):\d{2}');

    for (final segment in segments) {
      final match = pattern.firstMatch(segment.trim());
      if (match == null) continue;
      final start = int.tryParse(match.group(1)!);
      final rawEnd = int.tryParse(match.group(2)!);
      if (start == null || rawEnd == null) continue;
      if (start < 0 || start > 23) continue;

      final effectiveEnd = (rawEnd == 0 && start > 0) ? 24 : rawEnd;
      if (effectiveEnd <= start) continue;

      for (int h = start; h < effectiveEnd && h < 24; h++) {
        hours.add(h);
      }
    }
    return hours;
  }

  static bool _matchesCourt(String bookingCourt, String targetCourt) {
    final a = bookingCourt.trim().toLowerCase();
    final b = targetCourt.trim().toLowerCase();
    return a == b || a.startsWith('$b -') || a.startsWith('$b ');
  }

  static bool _isCancelled(String status) {
    final s = status.trim().toLowerCase();
    return s == 'dibatalkan' || s == 'cancelled';
  }

  static Set<int> bookedHoursFor({
    required String courtName,
    required String dateLabel,
    List<BookingHistoryModel>? source,
  }) {
    final list = source ?? bookings.value;
    final booked = <int>{};
    for (final booking in list) {
      if (_isCancelled(booking.status)) continue;
      if (booking.dateLabel != dateLabel) continue;
      if (!_matchesCourt(booking.courtName, courtName)) continue;
      booked.addAll(parseBookedHours(booking.timeSlot));
    }
    return booked;
  }
}
