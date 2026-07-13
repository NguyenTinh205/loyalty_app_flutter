import '../../../branches/data/models/branch_model.dart';

class BookingData {
  BranchModel? branch;
  DateTime date;
  String timeSlot; // e.g. "11:30"
  bool isEvening;  // true for "Chiều / Tối", false for "Sáng / Trưa"
  int adultCount;
  int childCount;
  String? selectedArea; // e.g. "vip", "window", "main"
  String specialRequests;
  String contactName;
  String contactPhone;
  String contactEmail;

  BookingData({
    this.branch,
    required this.date,
    required this.timeSlot,
    required this.isEvening,
    required this.adultCount,
    required this.childCount,
    this.selectedArea,
    required this.specialRequests,
    required this.contactName,
    required this.contactPhone,
    required this.contactEmail,
  });

  BookingData copyWith({
    BranchModel? branch,
    DateTime? date,
    String? timeSlot,
    bool? isEvening,
    int? adultCount,
    int? childCount,
    String? selectedArea,
    String? specialRequests,
    String? contactName,
    String? contactPhone,
    String? contactEmail,
  }) {
    return BookingData(
      branch: branch ?? this.branch,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      isEvening: isEvening ?? this.isEvening,
      adultCount: adultCount ?? this.adultCount,
      childCount: childCount ?? this.childCount,
      selectedArea: selectedArea ?? this.selectedArea,
      specialRequests: specialRequests ?? this.specialRequests,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
      contactEmail: contactEmail ?? this.contactEmail,
    );
  }
}

