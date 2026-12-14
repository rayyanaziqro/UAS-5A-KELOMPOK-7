import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../database/database_helper.dart';
import '../../models/court.dart';
import '../../utils/app_theme.dart';
import '../auth/login_screen.dart';

class UserHomeScreen extends StatefulWidget {
  final int userId;
  final String userName;

  const UserHomeScreen({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  late Future<List<CourtModel>> _courts;

  @override
  void initState() {
    super.initState();
    _courts = DatabaseHelper.instance.getAllCourts();
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  String _getCourtImage(String courtName) {
    final lower = courtName.toLowerCase();
    if (lower.contains('a')) return 'image/lapangana.jpg';
    if (lower.contains('b')) return 'image/lapanganb.jpg';
    if (lower.contains('c')) return 'image/lapanganc.jpg';
    return 'image/lapangana.jpg';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Halo, ${widget.userName}'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: FutureBuilder<List<CourtModel>>(
        future: _courts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Gagal memuat lapangan: ${snapshot.error}'),
            );
          }

          final courts = snapshot.data ?? [];
          if (courts.isEmpty) {
            return const Center(child: Text('Belum ada lapangan.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: courts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final court = courts[index];
              return Card(
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 60,
                      height: 60,
                      child: Image.asset(
                        _getCourtImage(court.name),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  title: Text(court.name),
                  subtitle: Text(court.description),
                  trailing: Text(
                    'Rp${court.price}',
                    style: const TextStyle(
                      color: AppTheme.primaryOrange,
                      fontWeight: FontWeight.bold,
                    ),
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