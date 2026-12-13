class BookingModel {
  final int? id;
  final int userId;
  final int courtId;
  final String bookingDate; // YYYY-MM-DD
  final String startTime; // HH:00
  final String endTime; // HH:00
  final int totalPrice;
  final String status; // 'Pending', 'Confirmed', 'Cancelled'
  final String? courtName;
  final String? userName;

  BookingModel({
    this.id,
    required this.userId,
    required this.courtId,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.totalPrice,
    this.status = 'Pending',
    this.courtName,
    this.userName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'court_id': courtId,
      'booking_date': bookingDate,
      'start_time': startTime,
      'end_time': endTime,
      'total_price': totalPrice,
      'status': status,
    };
  }

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      id: map['id'],
      userId: map['user_id'],
      courtId: map['court_id'],
      bookingDate: map['booking_date'],
      startTime: map['start_time'],
      endTime: map['end_time'],
      totalPrice: map['total_price'],
      status: map['status'],
      courtName: map['court_name'],
      userName: map['user_name'],
    );
  }
}