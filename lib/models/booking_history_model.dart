class BookingHistoryModel {
  final String id;
  final String courtName;
  final String dateLabel;
  final String timeSlot;
  final int price;
  final String status;

  const BookingHistoryModel({
    required this.id,
    required this.courtName,
    required this.dateLabel,
    required this.timeSlot,
    required this.price,
    required this.status,
  });
}
