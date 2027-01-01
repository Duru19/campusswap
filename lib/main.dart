import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/listing_provider.dart';
import 'providers/review_provider.dart';
import 'providers/search_history_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';
import 'services/auth_service.dart';
import 'services/chat_service.dart';
import 'services/email_code_service.dart';
import 'services/favorite_service.dart';
import 'services/listing_service.dart';
import 'services/recent_search_service.dart';
import 'services/review_service.dart';
import 'services/settings_service.dart';
import 'utils/ui_helpers.dart';
import 'widgets/state_views.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Keep a copy of the loaded data on the device, so it is still shown
  // without a connection. Writes made offline are sent later.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  // Load saved settings before the first frame so the theme is right.
  final settings = SettingsProvider(SettingsService());
  await settings.load();

  runApp(CampusSwapApp(settings: settings));
}

class CampusSwapApp extends StatelessWidget {
  const CampusSwapApp({super.key, required this.settings});

  final SettingsProvider settings;

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? scheme.surface : Colors.white,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? scheme.surfaceContainerHighest : light,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(value: settings),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(AuthService(), EmailCodeService()),
        ),
        // These providers start / stop listening when the user changes.
        ChangeNotifierProxyProvider<AuthProvider, ListingProvider>(
          create: (_) => ListingProvider(ListingService(), SettingsService()),
          update: (_, auth, listings) =>
              listings!..updateUser(auth.user?.uid),
        ),
        ChangeNotifierProxyProvider<AuthProvider, FavoritesProvider>(
          create: (_) => FavoritesProvider(FavoriteService()),
          update: (_, auth, favorites) =>
              favorites!..updateUser(auth.user?.uid),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ChatProvider>(
          create: (_) => ChatProvider(ChatService()),
          update: (_, auth, chats) => chats!..updateUser(auth.user),
        ),
        ChangeNotifierProxyProvider<AuthProvider, SearchHistoryProvider>(
          create: (_) => SearchHistoryProvider(RecentSearchService()),
          update: (_, auth, history) =>
              history!..updateUser(auth.user?.uid),
        ),
        ChangeNotifierProvider<ReviewProvider>(
          create: (_) => ReviewProvider(ReviewService()),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'CampusSwap',
            theme: _theme(Brightness.light),
            darkTheme: _theme(Brightness.dark),
            themeMode: settings.themeMode,
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}

/// Shows the login screen or the app depending on the auth state.
/// Because the whole home is replaced, a logged-out user cannot go
/// back to protected screens.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isInitializing) {
      return const Scaffold(body: LoadingView(message: 'Starting...'));
    }
    if (!auth.isSignedIn) return const AuthScreen();
    return const MainShell();
  }
}
