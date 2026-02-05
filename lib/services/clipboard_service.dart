import 'package:flutter/services.dart';

/// Service for handling clipboard operations
class ClipboardService {
  /// Get text from clipboard
  static Future<String?> getClipboardText() async {
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      return clipboardData?.text;
    } catch (e) {
      print('Error reading clipboard: $e');
      return null;
    }
  }
  
  /// Set text to clipboard
  static Future<void> setClipboardText(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (e) {
      print('Error writing to clipboard: $e');
    }
  }
  
  /// Check if clipboard contains text
  static Future<bool> hasClipboardText() async {
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      return clipboardData?.text != null && clipboardData!.text!.isNotEmpty;
    } catch (e) {
      print('Error checking clipboard: $e');
      return false;
    }
  }
}
