# CampusSwap — CS310 Group 37 — Step 3

CampusSwap is a second-hand marketplace for Sabancı University students.
In Step 3 the app uses **Firebase Authentication** and **Cloud Firestore**
for all data, **Provider** for shared state and **Shared Preferences** for
user settings.

## Team
- Duru Bilgin (34325)
- Cansu Yıldırım (33981)
- Orkun Güzel (34524)

## Requirements
- Flutter version used: **3.47.7** (stable channel, Dart 3.13.5)
- An Android emulator or iOS simulator

## Run
```bash
flutter pub get
flutter run
```
The Firebase configuration files (`lib/firebase_options.dart`,
`android/app/google-services.json`) are in the repository, so the app runs
against our Firebase project without extra setup. A test account is given in
the submission PDF (not in this repository).

### Email verification code (EmailJS)
Sign-up sends a 6-digit code to the user's email with the EmailJS REST API
(`lib/services/email_code_service.dart`, `http` package). The EmailJS service
ID, template ID and **public** key are in that file; no private key is used.
To use your own EmailJS account, create a Gmail service and a template whose
"To Email" is `{{to_email}}` and whose content contains `{{passcode}}`, then
replace the three IDs. Existing accounts log in with email and password only.

## Using your own Firebase project (optional)
1. Create a Firebase project and enable **Authentication → Email/Password**
   and **Cloud Firestore**.
2. Install the CLI: `dart pub global activate flutterfire_cli`
3. Run `flutterfire configure` in the project folder. It regenerates
   `lib/firebase_options.dart` and `android/app/google-services.json`.
4. Copy the contents of `firestore.rules` into Firestore → Rules and publish.
5. Make sure `minSdk` in `android/app/build.gradle(.kts)` is at least 23.

## Project structure
```
lib/
  main.dart            Firebase init, providers, AuthGate
  models/              Listing, Review, AppUser, Chat, ChatMessage (+ fromMap/toMap)
  services/            All Firebase / SharedPreferences code
  providers/           Auth, Listing, Favorites, Review, Chat, Settings (Provider)
  screens/             UI screens (use models and providers only)
  widgets/             ListingTile, loading / empty / error views
  utils/               Colors, constants and small UI helpers
firestore.rules        Security rules used in the Firebase console
```

## Data
| Collection | Fields | Notes |
|---|---|---|
| `users/{uid}` | name, email, phone, createdAt | Created on sign-up |
| `users/{uid}/favorites/{listingId}` | listingId, createdAt | Private to each user |
| `listings/{id}` | title, price, category, condition, description, imageUrl, sellerId, sellerName, sellerEmail, sold, buyerEmail, createdAt | Full CRUD |
| `reviews/{listingId_authorId}` | listingId, listingTitle, sellerId, sellerName, authorId, authorName, rating, comment, createdAt | One review per buyer per listing |
| `chats/{listingId_buyerId}` | listingId, listingTitle, sellerId, sellerName, buyerId, buyerName, participants, lastMessage, updatedAt | One chat per buyer per listing |
| `chats/{chatId}/messages/{id}` | senderId, senderName, text, offerPrice, offerStatus, createdAt | Text messages and price offers |

REST API: EmailJS `POST https://api.emailjs.com/api/v1.0/email/send` (status code checked, 15 s timeout).

Shared Preferences keys: `dark_mode` (theme) and `home_category` (selected
category chip on the home screen).

## Features (Step 3)
- Sign-up email verification with a 6-digit code (EmailJS REST API)
- Sign up, log in and log out with Firebase Authentication; clear error
  messages; the session is kept after restart
- Create, read, update and delete listings in Firestore; mark as sold
- Favorites saved per user in Firestore
- Seller reviews saved in Firestore, only the recorded buyer can review
- Chat with the seller about a listing; send price offers that the
  seller can accept or reject (Messages icon in the app bar)
- Dark mode and home category filter restored after restart
- Loading, empty and error states on every data screen; SnackBar feedback
