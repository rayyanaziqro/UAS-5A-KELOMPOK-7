class CourtPreviewItem {
  final int? courtId;
  final String name;
  final String category;
  final int pricePerHour;
  final String priceLabel;
  final String description;
  final String imageAsset;
  final bool isAvailable;

  const CourtPreviewItem({
    this.courtId,
    required this.name,
    required this.category,
    required this.pricePerHour,
    required this.priceLabel,
    required this.description,
    required this.imageAsset,
    this.isAvailable = true,
  });
}

const List<CourtPreviewItem> kWopadelCourts = [
  CourtPreviewItem(
    name: 'Court A',
    category: 'Indoor - Premium',
    pricePerHour: 150000,
    priceLabel: 'Rp 150.000 / jam',
    description: 'Lapangan indoor dengan kaca panoramic, cocok untuk latihan dan pertandingan. Kategori Indoor - Premium, harga Rp 150.000 per jam.',
    imageAsset: 'asets/image/lapangana.jpg',
  ),
  CourtPreviewItem(
    name: 'Court B',
    category: 'Indoor - Premium',
    pricePerHour: 150000,
    priceLabel: 'Rp 150.000 / jam',
    description: 'Lapangan indoor premium dengan pencahayaan merata dan area bermain nyaman. Kategori Indoor - Premium, harga Rp 150.000 per jam.',
    imageAsset: 'asets/image/lapanganb.jpg',
  ),
  CourtPreviewItem(
    name: 'Court C',
    category: 'Outdoor - Standard',
    pricePerHour: 100000,
    priceLabel: 'Rp 100.000 / jam',
    description: 'Lapangan outdoor dengan sirkulasi udara terbuka, pas untuk permainan santai. Kategori Outdoor - Standard, harga Rp 100.000 per jam.',
    imageAsset: 'asets/image/lapanganc.jpg',
  ),
];

CourtPreviewItem findWopadelCourt(String? name) {
  if (name != null) {
    final normalized = name.trim().toLowerCase();
    for (final court in kWopadelCourts) {
      if (court.name.toLowerCase() == normalized) {
        return court;
      }
    }
  }
  return kWopadelCourts.first;
}
