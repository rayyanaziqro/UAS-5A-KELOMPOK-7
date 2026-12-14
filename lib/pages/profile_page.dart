import 'package:flutter/material.dart';

import 'booking_form_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: const Text('Form Booking Lapangan'),
              subtitle: const Text(
                'Pilih lapangan, tanggal, dan jam main',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BookingFormPage(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
