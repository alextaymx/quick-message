import 'package:flutter_riverpod/flutter_riverpod.dart';

/// State for shared content
class ShareState {
  final String? sharedText;
  final bool isHandled;
  
  ShareState({
    this.sharedText,
    this.isHandled = false,
  });
  
  ShareState copyWith({
    String? sharedText,
    bool? isHandled,
  }) {
    return ShareState(
      sharedText: sharedText ?? this.sharedText,
      isHandled: isHandled ?? this.isHandled,
    );
  }
}

/// Notifier for managing shared content
class ShareNotifier extends StateNotifier<ShareState> {
  ShareNotifier() : super(ShareState());
  
  void setSharedText(String? text) {
    state = ShareState(sharedText: text, isHandled: false);
  }
  
  void markAsHandled() {
    state = state.copyWith(isHandled: true);
  }
  
  void reset() {
    state = ShareState();
  }
}

/// Provider for share state
final shareProvider = StateNotifierProvider<ShareNotifier, ShareState>((ref) {
  return ShareNotifier();
});
