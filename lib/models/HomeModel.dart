class HomeModel {
  final String id; // ✅ أضفنا حقل id
  final String title;
  final String city;
  final String gov;
  final double price;
  final String durationType;
  final bool hasWifi;
  final bool hasParking;
  final bool hasAC;
  final List<String> imageUrls;

  HomeModel({
    required this.id, // ✅ أضفنا id للـ constructor
    required this.title,
    required this.city,
    required this.gov,
    required this.price,
    required this.durationType,
    required this.hasWifi,
    required this.hasParking,
    required this.hasAC,
    required this.imageUrls,
  });
}

final List<HomeModel> allHomes = [
  HomeModel(
    id: "1", // ✅ لازم نمرر id لكل عنصر
    title: "Apartment in Al-Maliki with AC",
    city: "Al-Maliki",
    gov: "Damascus",
    price: 300,
    durationType: "Days",
    hasWifi: true,
    hasParking: true,
    hasAC: true,
    imageUrls: [
      "assets/images/home1.jpg",
      "assets/images/home1.jpg",
      "assets/images/home1_2.jpg",
    ],
  ),
  HomeModel(
    id: "2",
    title: "Modern Apartment in Mazzeh",
    city: "Mazzeh",
    gov: "Damascus",
    price: 250,
    durationType: "Months",
    hasWifi: true,
    hasParking: false,
    hasAC: true,
    imageUrls: ["assets/images/home2.jpg"],
  ),
  HomeModel(
    id: "3",
    title: "Affordable Apartment in Baramkeh",
    city: "Baramkeh",
    gov: "Damascus",
    price: 180,
    durationType: "Days",
    hasWifi: false,
    hasParking: true,
    hasAC: false,
    imageUrls: ["assets/images/home3.jpg"],
  ),
  // ... وبنفس الطريقة لباقي العناصر
];
