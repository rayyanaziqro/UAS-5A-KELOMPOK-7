import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../database/database_helper.dart';
import '../../models/booking.dart';
import '../../models/court.dart';
import '../../utils/app_theme.dart';
import '../auth/login_screen.dart';
import 'admin_bookings_screen.dart';
import 'admin_court_form_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  List<CourtModel> _courts = [];
  List<BookingModel> _bookings = [];
  bool _isLoading = true;
  String _searchQuery = '';

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    try {
      final courts = await DatabaseHelper.instance.getAllCourts();
      final bookings = await DatabaseHelper.instance.getAllBookings();
      if (!mounted) return;
      setState(() {
        _courts = courts;
        _bookings = bookings;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat data admin: $e')),
      );
    }
  }

  Future<void> _confirmAndDeleteCourt(CourtModel court) async {
    if (court.id == null) return;

    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.darkSurface,
        title: const Text('Hapus Lapangan'),
        content: Text(
          'Yakin ingin menghapus "${court.name}"? Data terkait mungkin ikut terpengaruh.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    try {
      await DatabaseHelper.instance.deleteCourt(court.id!);
      await _loadDashboardData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lapangan "${court.name}" berhasil dihapus.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus lapangan: $e')),
      );
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  List<CourtModel> get _filteredCourts {
    if (_searchQuery.trim().isEmpty) return _courts;
    final q = _searchQuery.toLowerCase();
    return _courts.where((c) {
      return c.name.toLowerCase().contains(q) ||
          c.facilities.toLowerCase().contains(q) ||
          c.status.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final int totalCourts = _courts.length;
    final int totalBookings = _bookings.length;
    final int pendingCount =
        _bookings.where((b) => b.status == 'Pending').length;
    final int confirmedCount =
        _bookings.where((b) => b.status == 'Confirmed').length;

    final courtsToShow = _filteredCourts;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Admin Dashboard',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'WOPADEL • Kelola Lapangan & Booking',
              style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
            onPressed: _loadDashboardData,
          ),
          IconButton(
            icon: const Icon(Icons.list_alt, color: AppTheme.primaryOrange),
            tooltip: 'Kelola Semua Booking',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminBookingsScreen()),
              );
              _loadDashboardData();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryOrange,
        foregroundColor: AppTheme.darkBg,
        icon: const Icon(Icons.add),
        label: const Text(
          'Tambah Lapangan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: () async {
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const AdminCourtFormScreen()),
          );
          if (result == true) {
            _loadDashboardData();
          }
        },
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryOrange),
            )
          : RefreshIndicator(
              color: AppTheme.primaryOrange,
              onRefresh: _loadDashboardData,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                children: [
                  // Ringkasan Statistik (2x2 Grid)
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.55,
                    children: [
                      _StatCard(
                        icon: Icons.sports_tennis,
                        label: 'Total Lapangan',
                        value: '$totalCourts',
                        accentColor: AppTheme.primaryOrange,
                      ),
                      _StatCard(
                        icon: Icons.calendar_month,
                        label: 'Total Booking',
                        value: '$totalBookings',
                        accentColor: const Color(0xFF38BDF8),
                      ),
                      _StatCard(
                        icon: Icons.schedule,
                        label: 'Pending',
                        value: '$pendingCount',
                        accentColor: const Color(0xFFFBBF24),
                      ),
                      _StatCard(
                        icon: Icons.check_circle_outline,
                        label: 'Confirmed',
                        value: '$confirmedCount',
                        accentColor: const Color(0xFF4ADE80),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Tombol Akses Cepat Kelola Booking
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primaryOrange,
                        side: const BorderSide(color: AppTheme.primaryOrange),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AdminBookingsScreen(),
                          ),
                        );
                        _loadDashboardData();
                      },
                      icon: const Icon(Icons.assignment_turned_in),
                      label: const Text(
                        'Kelola Status Pemesanan Masuk',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Header Daftar Lapangan
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Daftar Lapangan',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${courtsToShow.length} lapangan',
                        style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Pencarian Lapangan
                  TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: const InputDecoration(
                      hintText: 'Cari nama lapangan, fasilitas, atau status...',
                      prefixIcon: Icon(Icons.search, color: AppTheme.textMuted),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 14),

                  if (courtsToShow.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'Belum ada data lapangan. Tekan "Tambah Lapangan" untuk membuat data baru.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppTheme.textMuted),
                          ),
                        ),
                      ),
                    )
                  else
                    ...courtsToShow.map((court) {
                      final isAvailable = court.status == 'Tersedia';
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          court.name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${_currencyFormat.format(court.price)} / jam',
                                          style: const TextStyle(
                                            color: AppTheme.primaryOrange,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isAvailable
                                          ? const Color(0xFF4ADE80)
                                              .withValues(alpha: 0.15)
                                          : const Color(0xFFFBBF24)
                                              .withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isAvailable
                                            ? const Color(0xFF4ADE80)
                                            : const Color(0xFFFBBF24),
                                      ),
                                    ),
                                    child: Text(
                                      court.status,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: isAvailable
                                            ? const Color(0xFF4ADE80)
                                            : const Color(0xFFFBBF24),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (court.description.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  court.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.textMuted,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                              if (court.facilities.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.verified_outlined,
                                      size: 15,
                                      color: AppTheme.textMuted,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Fasilitas: ${court.facilities}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textMuted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              const Divider(height: 20, color: Color(0xFF27272A)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () async {
                                      final updated =
                                          await Navigator.push<bool>(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              AdminCourtFormScreen(court: court),
                                        ),
                                      );
                                      if (updated == true) {
                                        _loadDashboardData();
                                      }
                                    },
                                    icon: const Icon(Icons.edit, size: 18),
                                    label: const Text('Edit'),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton.icon(
                                    style: TextButton.styleFrom(
                                      foregroundColor: const Color(0xFFF87171),
                                    ),
                                    onPressed: () =>
                                        _confirmAndDeleteCourt(court),
                                    icon: const Icon(Icons.delete_outline,
                                        size: 18),
                                    label: const Text('Hapus'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 12,
                  ),
                ),
                Icon(icon, size: 18, color: accentColor),
              ],
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
