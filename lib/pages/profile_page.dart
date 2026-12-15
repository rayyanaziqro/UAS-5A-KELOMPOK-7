import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'booking_form_page.dart';
import 'booking_history_page.dart';
import 'booking_store.dart';
import '../models/booking_history_model.dart';

class ProfilePage extends StatefulWidget {
  final VoidCallback? onGoToBooking;
  final VoidCallback? onGoToHistory;
  final Future<void> Function()? onLogout;

  const ProfilePage({
    super.key,
    this.onGoToBooking,
    this.onGoToHistory,
    this.onLogout,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const _orange = Color(0xFFFF6B00);
  static const _muted = Colors.white70;
  static final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  late final Future<SharedPreferences> _preferences;

  @override
  void initState() {
    super.initState();
    _preferences = SharedPreferences.getInstance();
  }

  void _openBooking() {
    final callback = widget.onGoToBooking;
    if (callback != null) {
      callback();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BookingFormPage()),
    );
  }

  void _openHistory() {
    final callback = widget.onGoToHistory;
    if (callback != null) {
      callback();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BookingHistoryPage()),
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Anda perlu login kembali untuk membuka profil.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final callback = widget.onLogout;
    if (callback != null) {
      await callback();
      return;
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.clear();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'WOPADEL',
      applicationVersion: '1.0.0',
      children: const [Text('Aplikasi pemesanan lapangan padel WOPADEL.')],
    );
  }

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

  Widget _buildProfileHeader({
    required String name,
    required String email,
    required String role,
    required bool hasSession,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFF2A180B), Color(0xFF1E1E1E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: _orange.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: _orange,
            child: Text(
              name.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _muted, fontSize: 13),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _orange.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    hasSession ? role : 'Mode tamu',
                    style: const TextStyle(
                      color: _orange,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(List<BookingHistoryModel> bookings) {
    final completed = bookings
        .where((booking) => booking.status == 'Selesai')
        .length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: _StatisticItem(
                icon: Icons.event_note_outlined,
                value: '${bookings.length}',
                label: 'Total booking',
              ),
            ),
            Container(width: 1, height: 44, color: Colors.white12),
            Expanded(
              child: _StatisticItem(
                icon: Icons.check_circle_outline,
                value: '$completed',
                label: 'Selesai',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenu() {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.add_circle_outline, color: _orange),
            title: const Text('Form Booking Lapangan'),
            subtitle: const Text('Pilih lapangan, tanggal, dan jam main'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _openBooking,
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: const Icon(Icons.history, color: _orange),
            title: const Text('Semua Riwayat Booking'),
            subtitle: const Text('Lihat detail seluruh pemesanan'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _openHistory,
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: const Icon(Icons.info_outline, color: _orange),
            title: const Text('Bantuan & Tentang'),
            subtitle: const Text('Informasi aplikasi WOPADEL'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showAbout,
          ),
        ],
      ),
    );
  }

  Widget _buildBookingItem(BookingHistoryModel booking) {
    final statusColor = _statusColor(booking.status);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.sports_tennis, color: _orange, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    booking.courtName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    booking.status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${booking.dateLabel} • ${booking.timeSlot}',
              style: const TextStyle(color: _muted, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Kode: ${booking.id}',
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
                Text(
                  _currencyFormat.format(booking.price),
                  style: const TextStyle(
                    color: _orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingHistory(List<BookingHistoryModel> bookings) {
    if (bookings.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2E2E2E)),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.event_busy_outlined,
              color: Colors.white54,
              size: 36,
            ),
            const SizedBox(height: 8),
            const Text(
              'Belum ada riwayat booking',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            const Text(
              'Booking lapangan pertamamu sekarang.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _openBooking,
              icon: const Icon(Icons.add),
              label: const Text('Mulai Booking'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        ...bookings.take(3).map(_buildBookingItem),
        if (bookings.length > 3)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _openHistory,
              child: const Text('Lihat semua riwayat'),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: FutureBuilder<SharedPreferences>(
        future: _preferences,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _orange),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Gagal memuat profil: ${snapshot.error}'),
            );
          }

          final preferences = snapshot.data!;
          final savedName = preferences.getString('userName')?.trim() ?? '';
          final name = savedName.isEmpty ? 'Pemain WOPADEL' : savedName;
          final savedEmail = preferences.getString('userEmail')?.trim() ?? '';
          final email = savedEmail.isEmpty
              ? 'Email belum tersedia'
              : savedEmail;
          final savedRole = preferences.getString('userRole')?.trim() ?? '';
          final role = switch (savedRole.toLowerCase()) {
            'admin' => 'Admin WOPADEL',
            'user' => 'Member WOPADEL',
            _ => savedRole.isEmpty ? 'Member WOPADEL' : savedRole,
          };
          final hasSession = preferences.getInt('userId') != null;

          return ValueListenableBuilder<List<BookingHistoryModel>>(
            valueListenable: BookingStore.bookings,
            builder: (context, bookings, _) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildProfileHeader(
                  name: name,
                  email: email,
                  role: role,
                  hasSession: hasSession,
                ),
                const SizedBox(height: 16),
                _buildStatistics(bookings),
                const SizedBox(height: 24),
                const Text(
                  'Menu Akun',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildMenu(),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Riwayat Booking',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: _openHistory,
                      child: const Text('Lihat semua'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _buildBookingHistory(bookings),
                if (hasSession) ...[
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _confirmLogout,
                    icon: const Icon(Icons.logout, color: Colors.redAccent),
                    label: const Text(
                      'Keluar dari Akun',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatisticItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatisticItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFFF6B00), size: 21),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}
