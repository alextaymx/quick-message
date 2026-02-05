import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/contact_model.dart';
import '../services/storage_service.dart';

/// State for the message screen
class MessageState {
  final String phoneNumber;
  final String message;
  final bool isLoading;
  final String? error;
  
  MessageState({
    this.phoneNumber = '',
    this.message = '',
    this.isLoading = false,
    this.error,
  });
  
  MessageState copyWith({
    String? phoneNumber,
    String? message,
    bool? isLoading,
    String? error,
  }) {
    return MessageState(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      message: message ?? this.message,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notifier for managing message state
class MessageNotifier extends StateNotifier<MessageState> {
  MessageNotifier() : super(MessageState());
  
  void setPhoneNumber(String phoneNumber) {
    state = state.copyWith(phoneNumber: phoneNumber, error: null);
  }
  
  void setMessage(String message) {
    state = state.copyWith(message: message, error: null);
  }
  
  void setLoading(bool isLoading) {
    state = state.copyWith(isLoading: isLoading);
  }
  
  void setError(String? error) {
    state = state.copyWith(error: error, isLoading: false);
  }
  
  void reset() {
    state = MessageState();
  }
  
  /// Save current phone number to recent contacts
  Future<void> saveToRecents() async {
    if (state.phoneNumber.isNotEmpty) {
      final contact = ContactModel(
        phoneNumber: state.phoneNumber,
      );
      await StorageService.saveRecentContact(contact);
    }
  }
}

/// Provider for message state
final messageProvider = StateNotifierProvider<MessageNotifier, MessageState>((ref) {
  return MessageNotifier();
});

/// Provider for recent contacts
final recentContactsProvider = FutureProvider<List<ContactModel>>((ref) async {
  return await StorageService.getRecentContacts();
});
