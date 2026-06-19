class BranchInfo {
  final String name;
  final String address;
  final String imageUrl;

  const BranchInfo({
    required this.name,
    required this.address,
    required this.imageUrl,
  });
}

class BookingData {
  BranchInfo branch;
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
    required this.branch,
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
    BranchInfo? branch,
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

// Mock branches
const List<BranchInfo> mockBranches = [
  BranchInfo(
    name: 'Grand Buffet - Quận 1 (Vincom Center)',
    address: 'Hẻm 45 Lê Thánh Tôn, Bến Nghé, Quận 1',
    imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuClLjj7bTU1lc-4ZxhrJeZb1xx47vyKLJtvHKGkDQTLY-TLutkcROnZRWU5mFH0BBEag7CPeh660iA9Ut7_7Gji_r4NP5dzHrz12XJqmNgjY8ECQTq2BwAg6Wau-FvfKG5-EvknmyQF-B4BCUIZHTX22yesZF8Pmf2oTaBpS7vG-JVnOu6_wRn99jFjrAH95zvvjtRw5-o_JWJeR7UTAJsEOfdrV8MAHFAlmscZfenp2gq_UR4eAkx_2XNqe_YdZzPwhGMXGMjtn-',
  ),
  BranchInfo(
    name: 'Grand Buffet - Landmark 81',
    address: 'Tầng 77, Landmark 81, TP. Hồ Chí Minh',
    imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCg01Sgcd9480ovuDOj4NPEnGXwPfhyp5qPy9eBSpQ7XKyOZ49JlaKrn8uYyqeQbr1LJf5kjduiRNMNFG_rEcsYGwuzDDSEEazVe2v0rDP5qDGfeoYkgGouVIhd13nr8xuDGaUqp1viFSHATV5CM28YcJZSghKL6AvdZN3uRGXlM4TR3iBBiel9lAtwP_uaMafalrpLJBw4l_WLytUWWeRsh4ggWn-1WFGHvUe6OIYKKDXjwf2OFV9nAHXOaummsyCfbCp0KJycXpDQ',
  ),
  BranchInfo(
    name: 'Grand Buffet - Diamond Plaza',
    address: 'Diamond Plaza, 34 Lê Duẩn, Bến Nghé, Quận 1',
    imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCLeHFCiKiyw3ahLKaWFtnwLEfLpVH59GAfQQ6BnNaCgjvVJHBu6_TfKFj3l7pbJH6Dl81kfOPzWyc-UbciSEedNvkATnLE4-zBuLJIvAOWZX0k0lglNwv_aqfFHL-0cr7mpUzhC9v4tLPvlrBgWwE3Jzo3lbyPVjn0j33xIX_KR8uQEdYeV-ZE2lm7khc88zu-sIQjaCmweBdegf25MYiMs7pt1L2slTCmV6JGLSsS7TCyv73cER69Kgwv9NS4YjEG3IS-Y6fY6dBt',
  ),
];
