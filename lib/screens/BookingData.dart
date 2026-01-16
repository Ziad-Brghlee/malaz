class BookingData {
  final String name;
  final String date;
  final int duration;
  final double totalPrice;
  final String status; 
  BookingData({
    required this.name,
    required this.date,
    required this.duration,
    required this.totalPrice,
    this.status = "pending",
  });
}