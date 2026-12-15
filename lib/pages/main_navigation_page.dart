import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database_helper.dart';
import '../models/booking.dart';
import '../models/court.dart';
import 'booking_store.dart';
import 'booking_form_page.dart';
import 'booking_history_page.dart';
import 'home_page.dart';
import 'profile_page.dart';

class MainNavigationPage extends StatefulWidget {
  final Widget? homeTab;

  const MainNavigationPage({super.key, this.homeTab});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final Set<String> _readNotificationIds = {};

  int _currentIndex = 0;
  String? _selectedCourtName;
  int? _selectedCourtId;
  int _bookingSelectionVersion = 0;
  int? _userId;
  String _userName = 'Pemain';
  String _userEmail = '';
  bool _hasSession = false;
  bool _isLoadingCourts = true;
  String? _courtLoadError;
  List<CourtPreviewItem> _courts = [];

  @override
  void initState() {
    super.initState();
    _loadUserSession();
  }

  Future<void> _loadUserSession() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    final userId = preferences.getInt('userId');
    try {
      final database = DatabaseHelper.instance;
      final courts = await database.getAllCourts();
      final bookings = userId == null
          ? <BookingModel>[]
          : await database.getUserBookings(userId);
      if (!mounted) return;
      BookingStore.replaceBookings(bookings);
      setState(() {
        _userId = userId;
        _hasSession = userId != null;
        _userName = preferences.getString('userName') ?? 'Pemain';
        _userEmail = preferences.getString('userEmail') ?? '';
        _courts = courts.map(_toCourtPreview).toList(growable: false);
        _isLoadingCourts = false;
        _courtLoadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _userId = userId;
        _hasSession = userId != null;
        _userName = preferences.getString('userName') ?? 'Pemain';
        _userEmail = preferences.getString('userEmail') ?? '';
        _isLoadingCourts = false;
        _courtLoadError = error.toString();
      });
    }
  }

  CourtPreviewItem _toCourtPreview(CourtModel court) {
    final category = court.facilities.split('•').first.trim();
    final normalizedName = court.name.toLowerCase();
    final defaultImage = normalizedName.contains('court b')
        ? 'asets/image/lapanganb.jpg'
        : normalizedName.contains('court c')
        ? 'asets/image/lapanganc.jpg'
        : 'asets/image/lapangana.jpg';
    final formattedPrice = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(court.price);

    return CourtPreviewItem(
      courtId: court.id,
      name: court.name,
      category: category.isEmpty ? 'Lapangan Padel' : category,
      pricePerHour: court.price,
      priceLabel: '$formattedPrice / jam',
      description: court.description,
      imageAsset: court.image.isEmpty ? defaultImage : court.image,
      isAvailable: court.status == 'Tersedia',
    );
  }

  Future<void> _refreshUserBookings() async {
    final userId = _userId;
    if (userId == null) return;
    try {
      final bookings = await DatabaseHelper.instance.getUserBookings(userId);
      if (!mounted) return;
      BookingStore.replaceBookings(bookings);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat riwayat booking: $error')),
      );
    }
  }

  void _openBookingTab({CourtPreviewItem? court}) {
    setState(() {
      if (court != null) {
        _selectedCourtName = court.name;
        _selectedCourtId = court.courtId;
        _bookingSelectionVersion++;
      }
      _currentIndex = 1;
    });
  }

  void _openHistoryTab() {
    setState(() => _currentIndex = 2);
    _refreshUserBookings();
  }

  Future<void> _logout() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.clear();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Anda perlu login kembali untuk memesan lapangan.'),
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
    if (confirmed == true && mounted) await _logout();
  }

  void _selectDrawerTab(BuildContext drawerContext, int index) {
    Navigator.of(drawerContext).pop();
    setState(() => _currentIndex = index);
  }

  void _markNotificationsRead(Set<String> bookingIds) {
    setState(() => _readNotificationIds.addAll(bookingIds));
  }

  Widget _buildDrawer() {
    const orange = Color(0xFFFF6B00);
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF3B210E), Color(0xFF1E1E1E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    backgroundColor: orange,
                    child: Icon(Icons.sports_tennis, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'WOPADEL',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _userName,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  if (_userEmail.isNotEmpty)
                    Text(
                      _userEmail,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _drawerItem(
                    icon: Icons.home_outlined,
                    label: 'Beranda',
                    index: 0,
                    onTap: (context) => _selectDrawerTab(context, 0),
                  ),
                  _drawerItem(
                    icon: Icons.add_box_outlined,
                    label: 'Booking',
                    index: 1,
                    onTap: (context) => _selectDrawerTab(context, 1),
                  ),
                  _drawerItem(
                    icon: Icons.history,
                    label: 'Riwayat',
                    index: 2,
                    onTap: (context) => _selectDrawerTab(context, 2),
                  ),
                  _drawerItem(
                    icon: Icons.person_outline,
                    label: 'Profil',
                    index: 3,
                    onTap: (context) => _selectDrawerTab(context, 3),
                  ),
                  const Divider(height: 24),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 8, 20, 10),
                    child: Text(
                      'INFO LAPANGAN',
                      style: TextStyle(
                        color: orange,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const ListTile(
                    leading: Icon(Icons.schedule, color: Colors.white70),
                    title: Text('Jam operasional'),
                    subtitle: Text(
                      'Setiap hari • 24 Jam (00.00–24.00 WITA)',
                      style: TextStyle(color: Colors.white60),
                    ),
                  ),
                  const ListTile(
                    leading: Icon(Icons.sports_tennis, color: Colors.white70),
                    title: Text('Pilih lapangan dan jadwal'),
                    subtitle: Text(
                      'Booking tersedia melalui tab Booking.',
                      style: TextStyle(color: Colors.white60),
                    ),
                  ),
                ],
              ),
            ),
            if (_hasSession) ...[
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: orange),
                title: const Text('Keluar'),
                onTap: () {
                  Navigator.of(context).pop();
                  _confirmLogout();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String label,
    required int index,
    required ValueChanged<BuildContext> onTap,
  }) {
    return Builder(
      builder: (context) => ListTile(
        leading: Icon(icon),
        title: Text(label),
        selected: _currentIndex == index,
        onTap: () => onTap(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      widget.homeTab ??
          HomePage(
            onGoToBooking: () => _openBookingTab(),
            onSelectCourt: (court) => _openBookingTab(court: court),
            onGoToHistory: _openHistoryTab,
            onOpenMenu: () => _scaffoldKey.currentState?.openDrawer(),
            onMarkNotificationsRead: _markNotificationsRead,
            onRefreshBookings: _refreshUserBookings,
            courts: _courts,
            isLoadingCourts: _isLoadingCourts,
            courtLoadError: _courtLoadError,
            readNotificationIds: Set<String>.unmodifiable(_readNotificationIds),
          ),
      BookingFormPage(
        initialCourtName: _selectedCourtName,
        initialCourtId: _selectedCourtId,
        courts: _courts,
        isLoadingCourts: _isLoadingCourts,
        selectionVersion: _bookingSelectionVersion,
        onBookingSuccess: _openHistoryTab,
      ),
      const BookingHistoryPage(),
      ProfilePage(
        onGoToBooking: _openBookingTab,
        onGoToHistory: _openHistoryTab,
        onLogout: _logout,
      ),
    ];

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(),
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 2 || index == 3 || index == 0) {
            _refreshUserBookings();
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box_outlined),
            activeIcon: Icon(Icons.add_box),
            label: 'Booking',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
