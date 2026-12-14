import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wopadel/models/booking_history_model.dart';
import 'package:wopadel/pages/booking_form_page.dart';
import 'package:wopadel/pages/booking_store.dart';
import 'package:wopadel/pages/main_navigation_page.dart';

void main() {
  late List<BookingHistoryModel> initialBookings;

  setUp(() {
    initialBookings = List<BookingHistoryModel>.from(BookingStore.bookings.value);
    SharedPreferences.setMockInitialValues({
      'userId': 7,
      'userName': 'Dian',
      'userEmail': 'dian@example.com',
      'userRole': 'user',
    });
  });

  tearDown(() {
    BookingStore.bookings.value = initialBookings;
  });

  testWidgets(
    'selecting a court on Home pre-selects it in Booking with matching price',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: MainNavigationPage()));
      await tester.pumpAndSettle();

      // Pilih Court C (Rp 100.000 / jam) dari Beranda
      await tester.scrollUntilVisible(find.text('Court C'), 200);
      await tester.tap(find.text('Court C'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Booking'));
      await tester.pumpAndSettle();

      final bookingPage = find.byType(BookingFormPage);
      expect(find.text('Form Booking Lapangan'), findsOneWidget);
      expect(
        find.descendant(of: bookingPage, matching: find.text('Court C')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: bookingPage,
          matching: find.text('Rp 100.000 / jam'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bookingPage, matching: find.text('Rp 100.000')),
        findsOneWidget,
      );

      // Kembali ke Beranda dan pilih Court A (Rp 150.000 / jam)
      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Court A').first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Booking'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: bookingPage, matching: find.text('Court A')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: bookingPage,
          matching: find.text('Rp 150.000 / jam'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bookingPage, matching: find.text('Rp 150.000')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'supports 24-hour selection, multi-hour cost multiplier, and booked indicator',
    (tester) async {
      final now = DateTime.now();
      final todayLabel = BookingStore.formatDateIndo(
        DateTime(now.year, now.month, now.day),
      );
      BookingStore.bookings.value = [
        BookingHistoryModel(
          id: 'WPD-9001',
          courtName: 'Court C',
          dateLabel: todayLabel,
          timeSlot: '02:00 - 03:00 WITA',
          price: 100000,
          status: 'Terkonfirmasi',
        ),
        ...initialBookings,
      ];

      await tester.pumpWidget(
        const MaterialApp(
          home: BookingFormPage(initialCourtName: 'Court C'),
        ),
      );
      await tester.pumpAndSettle();

      // Memastikan pilihan jam 24 jam tersedia dari 00:00 hingga 23:00 - 00:00
      final mainScrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('00:00 - 01:00'),
        200,
        scrollable: mainScrollable,
      );
      expect(find.text('00:00 - 01:00'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('23:00 - 00:00'),
        300,
        scrollable: mainScrollable,
      );
      expect(find.text('23:00 - 00:00'), findsOneWidget);

      // Scroll kembali ke slot awal
      await tester.scrollUntilVisible(
        find.text('00:00 - 01:00'),
        -300,
        scrollable: mainScrollable,
      );
      expect(find.text('Dibooking'), findsWidgets);

      // Tap slot 02:00 - 03:00 yang sudah dibooking tidak boleh terpilih
      await tester.tap(find.text('02:00 - 03:00'));
      await tester.pumpAndSettle();
      expect(find.text('0 jam'), findsOneWidget);

      // Pilih 1 jam (00:00 - 01:00) -> Rp 100.000
      await tester.tap(find.text('00:00 - 01:00'));
      await tester.pumpAndSettle();
      expect(find.text('1 jam'), findsOneWidget);
      expect(find.text('Rp 100.000'), findsNWidgets(2));

      // Tambah 1 jam lagi (01:00 - 02:00) -> 2 jam -> Rp 200.000
      await tester.tap(find.text('01:00 - 02:00'));
      await tester.pumpAndSettle();
      expect(find.text('2 jam'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Rp 200.000'),
        200,
        scrollable: mainScrollable,
      );
      expect(find.text('Rp 200.000'), findsOneWidget);
      expect(find.text('00:00 - 02:00 WITA'), findsOneWidget);

      // Konfirmasi booking dan pastikan slot baru langsung ditandai Dibooking
      await tester.scrollUntilVisible(
        find.widgetWithText(FilledButton, 'Konfirmasi Booking'),
        200,
        scrollable: mainScrollable,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Konfirmasi Booking'));
      await tester.pumpAndSettle();

      expect(find.text('Riwayat Booking'), findsOneWidget);
      expect(find.text('00:00 - 02:00 WITA'), findsOneWidget);
      expect(find.text('Rp 200.000'), findsOneWidget);
    },
  );
}
