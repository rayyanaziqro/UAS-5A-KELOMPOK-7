import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wopadel/models/booking_history_model.dart';
import 'package:wopadel/pages/booking_store.dart';
import 'package:wopadel/pages/profile_page.dart';

void main() {
  testWidgets('profile shows account and booking history actions', (
    tester,
  ) async {
    final previousBookings = BookingStore.bookings.value;
    addTearDown(() => BookingStore.bookings.value = previousBookings);
    BookingStore.bookings.value = [
      const BookingHistoryModel(
        id: 'WPD-1024',
        courtName: 'Court A - Indoor Padel',
        dateLabel: '18 Des 2026',
        timeSlot: '19:00 - 20:00 WITA',
        price: 250000,
        status: 'Terkonfirmasi',
      ),
    ];
    SharedPreferences.setMockInitialValues({
      'userId': 7,
      'userName': 'Ayu Pratama',
      'userEmail': 'ayu@example.com',
      'userRole': 'user',
    });
    var historyOpened = false;
    var loggedOut = false;

    await tester.pumpWidget(
      MaterialApp(
        home: ProfilePage(
          onGoToHistory: () => historyOpened = true,
          onLogout: () async => loggedOut = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ayu Pratama'), findsOneWidget);
    expect(find.text('ayu@example.com'), findsOneWidget);
    expect(find.text('Member WOPADEL'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Court A - Indoor Padel'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Lihat semua'));
    expect(historyOpened, isTrue);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Keluar dari Akun'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
    await tester.pumpAndSettle();
    expect(loggedOut, isTrue);
  });

  testWidgets('profile shows a booking empty state for guests', (tester) async {
    final previousBookings = BookingStore.bookings.value;
    addTearDown(() => BookingStore.bookings.value = previousBookings);
    BookingStore.bookings.value = [];
    SharedPreferences.setMockInitialValues({});
    var bookingOpened = false;

    await tester.pumpWidget(
      MaterialApp(home: ProfilePage(onGoToBooking: () => bookingOpened = true)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pemain WOPADEL'), findsOneWidget);
    expect(find.text('Mode tamu'), findsOneWidget);
    expect(find.text('Keluar dari Akun'), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Mulai Booking'));
    expect(bookingOpened, isTrue);
  });
}
