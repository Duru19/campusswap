import 'json_helpers.dart';

/// A second-hand item posted by a student.
/// Stored in the Firestore collection `listings`.
class Listing {
  const Listing({
    required this.id,
    required this.title,
    required this.price,
    required this.category,
    required this.condition,
    required this.description,
    required this.sellerId,
    required this.sellerName,
    this.sellerEmail = '',
    this.imageUrl = '',
    this.sold = false,
    this.buyerEmail = '',
    this.createdAt,
  });

  final String id;
  final String title;
  final double price;
  final String category;
  final String condition;
  final String description;
  final String sellerId;
  final String sellerName;
  final String sellerEmail;
  final String imageUrl;
  final bool sold;
  final String buyerEmail;
  final DateTime? createdAt;

  factory Listing.fromMap(Map<String, dynamic>? map, String id) {
    final data = map ?? const <String, dynamic>{};
    return Listing(
      id: id,
      title: readString(data['title'], 'Untitled'),
      price: readDouble(data['price']),
      category: readString(data['category'], 'Other'),
      condition: readString(data['condition'], 'Good'),
      description: readString(data['description']),
      sellerId: readString(data['sellerId']),
      sellerName: readString(data['sellerName'], 'Unknown seller'),
      sellerEmail: readString(data['sellerEmail']),
      imageUrl: readString(data['imageUrl']),
      sold: readBool(data['sold']),
      buyerEmail: readString(data['buyerEmail']),
      createdAt: readDate(data['createdAt']),
    );
  }

  /// The document id is not stored inside the map.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'price': price,
      'category': category,
      'condition': condition,
      'description': description,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'sellerEmail': sellerEmail,
      'imageUrl': imageUrl,
      'sold': sold,
      'buyerEmail': buyerEmail,
      'createdAt': createdAt?.millisecondsSinceEpoch,
    };
  }

  Listing copyWith({
    String? id,
    String? title,
    double? price,
    String? category,
    String? condition,
    String? description,
    String? imageUrl,
    bool? sold,
    String? buyerEmail,
    DateTime? createdAt,
  }) {
    return Listing(
      id: id ?? this.id,
      title: title ?? this.title,
      price: price ?? this.price,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      description: description ?? this.description,
      sellerId: sellerId,
      sellerName: sellerName,
      sellerEmail: sellerEmail,
      imageUrl: imageUrl ?? this.imageUrl,
      sold: sold ?? this.sold,
      buyerEmail: buyerEmail ?? this.buyerEmail,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
