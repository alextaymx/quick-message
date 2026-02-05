import 'package:url_launcher/url_launcher.dart';

/// Service for handling WhatsApp integration via wa.me URLs
class WhatsAppService {
  /// Launch WhatsApp with a phone number and optional message
  /// 
  /// [phoneNumber] should be in international format (e.g., 14155551234)
  /// [message] is optional pre-filled message text
  /// 
  /// Returns true if WhatsApp was successfully opened, false otherwise
  static Future<bool> sendMessage({
    required String phoneNumber,
    String? message,
  }) async {
    try {
      // Clean phone number (remove any non-digit characters except +)
      final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      
      // Remove + if present (wa.me doesn't need it)
      final formattedNumber = cleanNumber.replaceAll('+', '');
      
      // Build wa.me URL
      final encodedMessage = message != null && message.isNotEmpty
          ? Uri.encodeComponent(message)
          : '';
      
      final whatsappUrl = encodedMessage.isNotEmpty
          ? 'https://wa.me/$formattedNumber?text=$encodedMessage'
          : 'https://wa.me/$formattedNumber';
      
      final uri = Uri.parse(whatsappUrl);
      
      // Check if URL can be launched
      if (await canLaunchUrl(uri)) {
        return await launchUrl(
          uri,
          mode: LaunchMode.externalApplication, // Force external app
        );
      } else {
        return false;
      }
    } catch (e) {
      print('Error launching WhatsApp: $e');
      return false;
    }
  }
  
  /// Check if WhatsApp is installed on the device
  static Future<bool> isWhatsAppInstalled() async {
    try {
      final uri = Uri.parse('whatsapp://send');
      return await canLaunchUrl(uri);
    } catch (e) {
      print('Error checking WhatsApp installation: $e');
      return false;
    }
  }
}
