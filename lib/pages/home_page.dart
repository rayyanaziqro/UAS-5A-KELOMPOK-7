import 'package:flutter/material.dart';

import '../models/booking_history_model.dart';
import 'booking_store.dart';

class CourtPreviewItem {
  final String name;
  final String category;
  final String priceLabel;
  final String description;
  final String imageAsset;

  const CourtPreviewItem({
    required this.name,
    required this.category,
    required this.priceLabel,
    required this.description,
    required this.imageAsset,
  });
}

class HomePage extends StatelessWidget {
  final VoidCallback? onGoToBooking;
  final VoidCallback? onGoToHistory;
  final VoidCallback? onOpenMenu;
  final ValueChanged<Set<String>>? onMarkNotificationsRead;
  final Set<String> readNotificationIds;

  const HomePage({
    super.key,
    this.onGoToBooking,
    this.onGoToHistory,
    this.onOpenMenu,
    this.onMarkNotificationsRead,
    this.readNotificationIds = const {},
  });

  final List<CourtPreviewItem> _courts = const [
    CourtPreviewItem(
      name: 'Court A',
      category: 'Indoor - Premium',
      priceLabel: 'Rp 150.000 / jam',
      description: 'Lapangan indoor dengan kaca panoramic, cocok untuk latihan dan pertandingan. Kategori Indoor - Premium, harga Rp 150.000 per jam.',
      imageAsset: 'asets/image/lapangana.jpg',
    ),
    CourtPreviewItem(
      name: 'Court B',
      category: 'Indoor - Premium',
      priceLabel: 'Rp 150.000 / jam',
      description: 'Lapangan indoor premium dengan pencahayaan merata dan area bermain nyaman. Kategori Indoor - Premium, harga Rp 150.000 per jam.',
      imageAsset: 'asets/image/lapanganb.jpg',
    ),
    CourtPreviewItem(
      name: 'Court C',
      category: 'Outdoor - Standard',
      priceLabel: 'Rp 100.000 / jam',
      description: 'Lapangan outdoor dengan sirkulasi udara terbuka, pas untuk permainan santai. Kategori Outdoor - Standard, harga Rp 100.000 per jam.',
      imageAsset: 'asets/image/lapanganc.jpg',
    ),
  ];

  void _triggerBooking(BuildContext context) {
    if (onGoToBooking != null) {
      onGoToBooking!();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan buka tab Booking untuk memesan lapangan'),
        ),
      );
    }
  }

  Future<void> _showAppInfo(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      builder: (context) => const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WOPADEL',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Pusat booking lapangan padel. Operasional setiap hari, '
                '07.00–22.00 WITA.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showNotifications(BuildContext context) {
    const orange = Color(0xFFFF6B00);
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E1E),
      builder: (sheetContext) => SafeArea(
        child: ValueListenableBuilder<List<BookingHistoryModel>>(
          valueListenable: BookingStore.bookings,
          builder: (context, bookings, _) {
            final unreadBookings = bookings
                .where(
                  (booking) =>
                      _isActiveBooking(booking) &&
                      !readNotificationIds.contains(booking.id),
                )
                .toList();
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Notifikasi',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed:
                              unreadBookings.isEmpty ||
                                  onMarkNotificationsRead == null
                              ? null
                              : () {
                                  onMarkNotificationsRead?.call(
                                    unreadBookings
                                        .map((booking) => booking.id)
                                        .toSet(),
                                  );
                                  Navigator.pop(sheetContext);
                                },
                          child: const Text('Tandai sudah dibaca'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (bookings.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Column(
                          children: [
                            Icon(
                              Icons.notifications_none,
                              size: 40,
                              color: Colors.white38,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Belum ada notifikasi',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Booking atau informasi lapangan akan muncul di sini.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white60),
                            ),
                          ],
                        ),
                      )
                    else
                      ...bookings.map((booking) {
                        final isActive = _isActiveBooking(booking);
                        final isUnread =
                            isActive &&
                            !readNotificationIds.contains(booking.id);
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: orange.withValues(alpha: 0.15),
                            child: Icon(
                              isActive
                                  ? Icons.event_available
                                  : Icons.event_note,
                              color: orange,
                            ),
                          ),
                          title: Text(
                            booking.courtName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            'Booking ${booking.id} • ${booking.dateLabel}\n'
                            '${booking.timeSlot} • ${booking.status}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          isThreeLine: true,
                          trailing: isUnread
                              ? const Icon(Icons.circle, size: 9, color: orange)
                              : null,
                        );
                      }),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                Navigator.pop(sheetContext, 'history'),
                            icon: const Icon(Icons.history),
                            label: const Text('Riwayat'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () =>
                                Navigator.pop(sheetContext, 'booking'),
                            icon: const Icon(Icons.add_box_outlined),
                            label: const Text('Booking'),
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
    ).then((destination) {
      if (!context.mounted) return;
      if (destination == 'history') {
        onGoToHistory?.call();
      } else if (destination == 'booking') {
        _triggerBooking(context);
      }
    });
  }

  bool _isActiveBooking(BookingHistoryModel booking) {
    final status = booking.status.trim().toLowerCase();
    return status != 'selesai' &&
        status != 'dibatalkan' &&
        status != 'cancelled';
  }

  Future<void> _showCourtDetails(
    BuildContext context,
    CourtPreviewItem court,
  ) async {
    const orange = Color(0xFFFF6B00);
    const cardBg = Color(0xFF1E1E1E);
    final shouldBook = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        decoration: const BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white30,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 220,
                    child: Image.asset(
                      court.imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: const Color(0xFF2E2E2E),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.broken_image_outlined,
                          size: 40,
                          color: Colors.white54,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  court.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${court.category} • ${court.priceLabel}',
                  style: const TextStyle(
                    color: orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  court.description,
                  style: const TextStyle(color: Colors.white70, height: 1.5),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(sheetContext).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: orange,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text(
                      'Booking',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (shouldBook == true && context.mounted) {
      _triggerBooking(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFFF6B00);
    const cardBg = Color(0xFF1E1E1E);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Menu',
          icon: const Icon(Icons.menu),
          onPressed: onOpenMenu ?? () => _showAppInfo(context),
        ),
        actions: [
          ValueListenableBuilder<List<BookingHistoryModel>>(
            valueListenable: BookingStore.bookings,
            builder: (context, bookings, _) {
              final hasUnread = bookings.any(
                (booking) =>
                    _isActiveBooking(booking) &&
                    !readNotificationIds.contains(booking.id),
              );
              return IconButton(
                tooltip: 'Notifikasi',
                onPressed: () => _showNotifications(context),
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.notifications_outlined),
                    if (hasUnread)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Semantics(
                          label: 'Notifikasi booking belum dibaca',
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFF6B00),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Hello, Player! 👋',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Let\'s play padel today!',
            style: TextStyle(fontSize: 14, color: Colors.white70),
          ),
          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFF2A180B), Color(0xFF1E1E1E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: orange.withValues(alpha: 0.55)),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Book Your Court',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Now!',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: orange,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Pilih jadwal & lapangan favoritmu dengan cepat.',
                        style: TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Our Courts',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              TextButton.icon(
                onPressed: () => _triggerBooking(context),
                icon: const Text(
                  'See All',
                  style: TextStyle(color: orange, fontWeight: FontWeight.w600),
                ),
                label: const Icon(Icons.arrow_forward, size: 16, color: orange),
              ),
            ],
          ),
          const SizedBox(height: 10),

          ..._courts.map(
            (court) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF2E2E2E)),
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 68,
                      height: 68,
                      child: Image.asset(
                        court.imageAsset,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: cardBg,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.broken_image_outlined,
                            color: Colors.white54,
                          ),
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    court.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${court.category} • ${court.priceLabel}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: orange),
                  onTap: () => _showCourtDetails(context, court),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
