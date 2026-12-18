import 'package:flutter/material.dart';

import '../models/listing.dart';

const primary = Color(0xFF123C83);
const light = Color(0xFFF1F5FB);

// Fixed content (allowed to stay hard-coded).
const categories = ['Books', 'Electronics', 'Furniture', 'Clothing'];
const conditions = ['New', 'Like new', 'Good', 'Fair'];

String priceText(double price) {
  if (price == 0) return 'Free';
  return '${price.toStringAsFixed(0)} TL';
}

bool validEmail(String value) {
  return RegExp(r'^[^@\s]+@sabanciuniv\.edu$')
      .hasMatch(value.trim().toLowerCase());
}

void showSnack(BuildContext context, String message, {bool error = false}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: error ? Colors.red.shade700 : null,
    ),
  );
}

Widget listingImage(Listing item, {double height = 140}) {
  Widget placeholder() {
    return Image.asset(
      'assets/placeholder.png',
      fit: BoxFit.cover,
      width: double.infinity,
      height: height,
    );
  }

  return ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: item.imageUrl.isEmpty
          ? placeholder()
          : Image.network(
              item.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, error, stack) => placeholder(),
            ),
    ),
  );
}
