import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/share_provider.dart';
import 'message_screen.dart';

/// Screen that handles shared content from other apps
class ShareHandlerScreen extends ConsumerWidget {
  final String? sharedText;
  
  const ShareHandlerScreen({super.key, this.sharedText});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Set shared text in provider
    if (sharedText != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(shareProvider.notifier).setSharedText(sharedText);
      });
    }
    
    // Navigate to main message screen
    return const MessageScreen();
  }
}
