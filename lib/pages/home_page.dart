import 'package:flutter/material.dart';

class CourtPreviewItem {
  final String name;
  final String category;
  final String priceLabel;
  final IconData icon;

  const CourtPreviewItem({
    required this.name,
    required this.category,
    required this.priceLabel,
    required this.icon,
  });
}

class HomePage extends StatelessWidget {
  final VoidCallback? onGoToBooking;

  const HomePage({super.key, this.onGoToBooking});

  final List<CourtPreviewItem> _courts = const [
    CourtPreviewItem(
      name: 'Court A',
      category: 'Indoor - Premium',
      priceLabel: 'Rp 150.000 / jam',
      icon: Icons.sports_tennis,
    ),
    CourtPreviewItem(
      name: 'Court B',
      category: 'Indoor - Premium',
      priceLabel: 'Rp 150.000 / jam',
      icon: Icons.sports_tennis,
    ),
    CourtPreviewItem(
      name: 'Court C',
      category: 'Outdoor - Standard',
      priceLabel: 'Rp 100.000 / jam',
      icon: Icons.stadium_outlined,
    ),
  ];

  void _triggerBooking(BuildContext context) {
    if (onGoToBooking != null) {
      onGoToBooking!();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan buka tab Booking untuk memesan lapangan')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFFF6B00);
    const cardBg = Color(0xFF1E1E1E);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('WOPADEL - Padel Court Booking')),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tidak ada notifikasi baru')),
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
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 18),

          // Banner "Book Your Court Now!"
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
                const SizedBox(width: 12),
                InkWell(
                  onTap: () => _triggerBooking(context),
                  borderRadius: BorderRadius.circular(28),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: orange,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Header "Our Courts" + "See All ->"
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

          // Daftar Lapangan "Our Courts"
          ..._courts.map(
            (court) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF2E2E2E)),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                leading: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: orange.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(court.icon, color: orange, size: 28),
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
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
                trailing: const Icon(Icons.chevron_right, color: orange),
                onTap: () => _triggerBooking(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
