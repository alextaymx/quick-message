import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'dart:async';
import 'screens/message_screen.dart';
import 'providers/share_provider.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late StreamSubscription _intentDataStreamSubscription;

  @override
  void initState() {
    super.initState();
    _initShareIntent();
  }

  void _initShareIntent() {
    // For sharing while app is already running (Android)
    _intentDataStreamSubscription = ReceiveSharingIntent.getTextStream().listen(
      (String value) {
        // Handle shared text when app is already running
        if (value.isNotEmpty) {
          // Update share provider with the shared text
          // This will be picked up by the MessageScreen
          print('Received shared text (stream): $value');
        }
      },
      onError: (err) {
        print('Error receiving shared text stream: $err');
      },
    );

    // For sharing when app is launched via share (Android/iOS)
    ReceiveSharingIntent.getInitialText().then((String? value) {
      if (value != null && value.isNotEmpty) {
        print('Received shared text (initial): $value');
        // The shared text will be handled by ShareProvider in the app
      }
    });
  }

  @override
  void dispose() {
    _intentDataStreamSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WhatsApp Quick Message',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF25D366), // WhatsApp green
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
        ),
        cardTheme: CardTheme(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
      ),
      home: const ShareAwareMessageScreen(),
    );
  }
}

/// Wrapper screen that handles share intents
class ShareAwareMessageScreen extends ConsumerStatefulWidget {
  const ShareAwareMessageScreen({super.key});

  @override
  ConsumerState<ShareAwareMessageScreen> createState() => _ShareAwareMessageScreenState();
}

class _ShareAwareMessageScreenState extends ConsumerState<ShareAwareMessageScreen> {
  late StreamSubscription _intentDataStreamSubscription;

  @override
  void initState() {
    super.initState();
    
    // Listen for shared text while app is running
    _intentDataStreamSubscription = ReceiveSharingIntent.getTextStream().listen(
      (String value) {
        if (value.isNotEmpty) {
          ref.read(shareProvider.notifier).setSharedText(value);
        }
      },
      onError: (err) {
        print('Error in share stream: $err');
      },
    );

    // Get initial shared text (when app is launched via share)
    ReceiveSharingIntent.getInitialText().then((String? value) {
      if (value != null && value.isNotEmpty) {
        ref.read(shareProvider.notifier).setSharedText(value);
      }
    });
  }

  @override
  void dispose() {
    _intentDataStreamSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const MessageScreen();
  }
}
