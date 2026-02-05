import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/contact_model.dart';

/// Service for handling local storage of recent contacts
class StorageService {
  static const String _recentContactsKey = 'recent_contacts';
  static const int _maxRecentContacts = 10;
  
  /// Save a contact to recent contacts list
  static Future<void> saveRecentContact(ContactModel contact) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> recentContactsJson = 
          prefs.getStringList(_recentContactsKey) ?? [];
      
      // Convert existing contacts from JSON
      final List<ContactModel> recentContacts = recentContactsJson
          .map((json) => ContactModel.fromJson(jsonDecode(json)))
          .toList();
      
      // Remove contact if it already exists (to avoid duplicates)
      recentContacts.removeWhere((c) => c.phoneNumber == contact.phoneNumber);
      
      // Add new contact at the beginning
      recentContacts.insert(0, contact);
      
      // Keep only the most recent contacts
      if (recentContacts.length > _maxRecentContacts) {
        recentContacts.removeRange(_maxRecentContacts, recentContacts.length);
      }
      
      // Convert back to JSON and save
      final updatedJson = recentContacts
          .map((c) => jsonEncode(c.toJson()))
          .toList();
      
      await prefs.setStringList(_recentContactsKey, updatedJson);
    } catch (e) {
      print('Error saving recent contact: $e');
    }
  }
  
  /// Get list of recent contacts
  static Future<List<ContactModel>> getRecentContacts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> recentContactsJson = 
          prefs.getStringList(_recentContactsKey) ?? [];
      
      return recentContactsJson
          .map((json) => ContactModel.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      print('Error loading recent contacts: $e');
      return [];
    }
  }
  
  /// Clear all recent contacts
  static Future<void> clearRecentContacts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_recentContactsKey);
    } catch (e) {
      print('Error clearing recent contacts: $e');
    }
  }
  
  /// Remove a specific contact from recent contacts
  static Future<void> removeRecentContact(String phoneNumber) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> recentContactsJson = 
          prefs.getStringList(_recentContactsKey) ?? [];
      
      final List<ContactModel> recentContacts = recentContactsJson
          .map((json) => ContactModel.fromJson(jsonDecode(json)))
          .toList();
      
      recentContacts.removeWhere((c) => c.phoneNumber == phoneNumber);
      
      final updatedJson = recentContacts
          .map((c) => jsonEncode(c.toJson()))
          .toList();
      
      await prefs.setStringList(_recentContactsKey, updatedJson);
    } catch (e) {
      print('Error removing recent contact: $e');
    }
  }
}
