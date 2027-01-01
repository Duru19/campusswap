import 'package:campusswap/screens/search_screen.dart';
import 'package:campusswap/services/recent_search_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';

// Unit tests: recent searches (persistence) and search filtering/sorting.
void main() {
  final service = RecentSearchService();

  test('recent searches: newest first, no duplicates, at most 5', () async {
    SharedPreferences.setMockInitialValues({});
    for (final q in ['book', 'lamp', 'chair', 'desk', 'phone', 'BOOK', 'bag']) {
      await service.add('u1', q);
    }

    final items = await service.load('u1');
    expect(items, ['bag', 'BOOK', 'phone', 'desk', 'chair']);
  });

  test('recent searches are separate for each user', () async {
    SharedPreferences.setMockInitialValues({});
    await service.add('u1', 'calculus');

    expect(await service.load('u1'), ['calculus']);
    expect(await service.load('u2'), isEmpty);
  });

  test('broken saved search data gives an empty list', () async {
    SharedPreferences.setMockInitialValues({'recent_searches_u1': 'oops'});
    expect(await service.load('u1'), isEmpty);
  });

  test('search filters by text and sorts by price', () {
    final items = [
      testListing('1', title: 'Calculus Book', price: 150),
      testListing('2', title: 'Desk Lamp', price: 80),
      testListing('3', title: 'Physics Book', price: 60),
    ];

    final books = filterListings(
      items,
      query: 'book',
      sort: SortOrder.priceLow,
    );
    expect(books.map((i) => i.title), ['Physics Book', 'Calculus Book']);

    final cheap = filterListings(items, maxPrice: 100);
    expect(cheap.length, 2);
  });
}
