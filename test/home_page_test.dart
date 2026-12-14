import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wopadel/pages/home_page.dart';
import 'package:wopadel/pages/main_navigation_page.dart';

void main() {
  testWidgets('court details open and Booking triggers the callback', (
    tester,
  ) async {
    var bookingOpened = false;
    await tester.pumpWidget(
      MaterialApp(home: HomePage(onGoToBooking: () => bookingOpened = true)),
    );

    await tester.tap(find.text('Court A').first);
    await tester.pumpAndSettle();

    expect(find.text('Court A'), findsNWidgets(2));
    expect(
      find.textContaining('Lapangan indoor dengan kaca panoramic'),
      findsOneWidget,
    );
    expect(bookingOpened, isFalse);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Booking'));
    await tester.pumpAndSettle();

    expect(bookingOpened, isTrue);
  });

  testWidgets('main menu opens the drawer and navigates to history', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'userId': 7,
      'userName': 'Rina',
      'userEmail': 'rina@example.com',
    });

    await tester.pumpWidget(const MaterialApp(home: MainNavigationPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('WOPADEL'), findsOneWidget);
    expect(find.text('rina@example.com'), findsOneWidget);
    expect(find.text('Jam operasional'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text('Riwayat')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Booking'), findsOneWidget);
  });

  testWidgets('notifications show active bookings and can be marked read', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'userId': 7});

    await tester.pumpWidget(const MaterialApp(home: MainNavigationPage()));
    await tester.pumpAndSettle();

    expect(
      find.bySemanticsLabel('Notifikasi booking belum dibaca'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('WPD-1024'), findsOneWidget);
    expect(find.textContaining('Terkonfirmasi'), findsOneWidget);

    await tester.tap(find.text('Tandai sudah dibaca'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Notifikasi booking belum dibaca'),
      findsNothing,
    );
  });
}
