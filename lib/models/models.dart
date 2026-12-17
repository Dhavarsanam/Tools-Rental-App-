class AppUser {
  final int? id;
  final String name;
  final String email;
  final String password;
  const AppUser({
    this.id,
    required this.name,
    required this.email,
    required this.password,
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'password': password,
  };
  factory AppUser.fromMap(Map<String, Object?> m) => AppUser(
    id: m['id'] as int?,
    name: m['name'] as String,
    email: m['email'] as String,
    password: m['password'] as String,
  );
}

class Tool {
  final int? id;
  final String name;
  final String category;
  final String brand;
  final String description;
  final String icon;
  final String specs; // "Key:Value;Key:Value"
  final String location;
  final String image; // http(s) URL, asset path or file path; empty = 3D icon
  final double price;
  final double deposit;
  final double rating;
  final int reviews;
  final int palette;
  final bool available;

  const Tool({
    this.id,
    required this.name,
    required this.category,
    required this.brand,
    required this.description,
    required this.icon,
    required this.specs,
    required this.location,
    this.image = '',
    required this.price,
    required this.deposit,
    this.rating = 4.5,
    this.reviews = 0,
    this.palette = 0,
    this.available = true,
  });

  Tool copyWith({
    String? name,
    String? category,
    String? brand,
    String? description,
    String? icon,
    String? specs,
    String? location,
    String? image,
    double? price,
    double? deposit,
    int? palette,
    bool? available,
  }) => Tool(
    id: id,
    name: name ?? this.name,
    category: category ?? this.category,
    brand: brand ?? this.brand,
    description: description ?? this.description,
    icon: icon ?? this.icon,
    specs: specs ?? this.specs,
    location: location ?? this.location,
    image: image ?? this.image,
    price: price ?? this.price,
    deposit: deposit ?? this.deposit,
    rating: rating,
    reviews: reviews,
    palette: palette ?? this.palette,
    available: available ?? this.available,
  );

  List<MapEntry<String, String>> get specList =>
      specs.split(';').where((s) => s.contains(':')).map((s) {
        final i = s.indexOf(':');
        return MapEntry(s.substring(0, i).trim(), s.substring(i + 1).trim());
      }).toList();

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'category': category,
    'brand': brand,
    'description': description,
    'icon': icon,
    'specs': specs,
    'location': location,
    'image': image,
    'price': price,
    'deposit': deposit,
    'rating': rating,
    'reviews': reviews,
    'palette': palette,
    'available': available ? 1 : 0,
  };

  factory Tool.fromMap(Map<String, Object?> m) => Tool(
    id: m['id'] as int?,
    name: m['name'] as String,
    category: m['category'] as String,
    brand: m['brand'] as String,
    description: m['description'] as String,
    icon: m['icon'] as String,
    specs: m['specs'] as String,
    location: m['location'] as String,
    image: (m['image'] as String?) ?? '',
    price: (m['price'] as num).toDouble(),
    deposit: (m['deposit'] as num).toDouble(),
    rating: (m['rating'] as num).toDouble(),
    reviews: m['reviews'] as int,
    palette: m['palette'] as int,
    available: (m['available'] as int) == 1,
  );
}

enum BookingStatus { pending, approved, completed, rejected, cancelled }

class Booking {
  final int? id;
  final int userId;
  final int toolId;
  final DateTime start;
  final DateTime end;
  final int days;
  final double total;
  final BookingStatus status;
  final String payMethod;
  final DateTime createdAt;

  const Booking({
    this.id,
    required this.userId,
    required this.toolId,
    required this.start,
    required this.end,
    required this.days,
    required this.total,
    required this.status,
    required this.payMethod,
    required this.createdAt,
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'userId': userId,
    'toolId': toolId,
    'start': start.toIso8601String(),
    'end': end.toIso8601String(),
    'days': days,
    'total': total,
    'status': status.name,
    'payMethod': payMethod,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Booking.fromMap(Map<String, Object?> m) => Booking(
    id: m['id'] as int?,
    userId: m['userId'] as int,
    toolId: m['toolId'] as int,
    start: DateTime.parse(m['start'] as String),
    end: DateTime.parse(m['end'] as String),
    days: m['days'] as int,
    total: (m['total'] as num).toDouble(),
    status: BookingStatus.values.firstWhere((s) => s.name == m['status']),
    payMethod: m['payMethod'] as String,
    createdAt: DateTime.parse(m['createdAt'] as String),
  );
}
