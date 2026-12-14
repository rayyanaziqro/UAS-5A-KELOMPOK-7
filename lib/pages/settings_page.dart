import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _reminderEnabled = true;
  bool _promoEnabled = false;

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar Akun'),
        content: const Text('Yakin ingin keluar dari akun WOPADEL?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Berhasil keluar dari sesi akun')),
              );
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Pengingat Jadwal Main'),
            subtitle: const Text('Notifikasi sebelum waktu booking dimulai'),
            value: _reminderEnabled,
            onChanged: (val) => setState(() => _reminderEnabled = val),
          ),
          SwitchListTile(
            title: const Text('Info Promo & Turnamen'),
            subtitle: const Text('Kabar diskon lapangan dan event padel'),
            value: _promoEnabled,
            onChanged: (val) => setState(() => _promoEnabled = val),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Tentang WOPADEL'),
            subtitle: Text('Versi 1.0.0'),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: _confirmLogout,
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Keluar Akun', style: TextStyle(color: Colors.red)),
            ),
          ),
        ],
      ),
    );
  }
}
