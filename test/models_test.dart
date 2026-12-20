import 'package:campusswap/models/app_user.dart';
import 'package:campusswap/models/chat_message.dart';
import 'package:campusswap/models/listing.dart';
import 'package:campusswap/models/review.dart';
import 'package:flutter_test/flutter_test.dart';

// Simple checks that the models convert to and from maps and do not
// crash on missing fields. (Full testing is part of Step 4.)
void main() {
  test('Listing survives a round trip through toMap/fromMap', () {
    final listing = Listing(
      id: 'abc',
      title: 'Calculus Book',
      price: 150,
      category: 'Books',
      condition: 'Good',
      description: 'Good condition',
      sellerId: 'u1',
      sellerName: 'Duru',
      createdAt: DateTime(2026, 12, 1),
    );

    final copy = Listing.fromMap(listing.toMap(), 'abc');
    expect(copy.title, 'Calculus Book');
    expect(copy.price, 150);
    expect(copy.sellerId, 'u1');
    expect(copy.createdAt, DateTime(2026, 12, 1));
  });

  test('Listing.fromMap handles null and missing fields', () {
    final listing = Listing.fromMap(null, 'x');
    expect(listing.title, 'Untitled');
    expect(listing.price, 0);
    expect(listing.sold, false);

    final fromString = Listing.fromMap({'price': '250'}, 'y');
    expect(fromString.price, 250);
  });

  test('Review rating is kept between 1 and 5', () {
    expect(Review.fromMap({'rating': 9}, 'r').rating, 5);
    expect(Review.fromMap({}, 'r').authorName, 'Anonymous');
  });

  test('AppUser falls back to email prefix for the name', () {
    final user = AppUser.fromMap({'email': 'duru@sabanciuniv.edu'}, 'u1');
    expect(user.name, 'duru');
  });

  test('ChatMessage is an offer only when offerPrice is set', () {
    expect(ChatMessage.fromMap({'text': 'hi'}, 'm1').isOffer, false);
    final offer = ChatMessage.fromMap({'offerPrice': 200}, 'm2');
    expect(offer.isOffer, true);
    expect(offer.offerPrice, 200);
  });
}
