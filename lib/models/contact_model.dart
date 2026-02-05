/// Model representing a contact with phone number
class ContactModel {
  final String phoneNumber;
  final String? countryCode;
  final DateTime lastUsed;
  
  ContactModel({
    required this.phoneNumber,
    this.countryCode,
    DateTime? lastUsed,
  }) : lastUsed = lastUsed ?? DateTime.now();
  
  /// Create ContactModel from JSON
  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      phoneNumber: json['phoneNumber'] as String,
      countryCode: json['countryCode'] as String?,
      lastUsed: DateTime.parse(json['lastUsed'] as String),
    );
  }
  
  /// Convert ContactModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'phoneNumber': phoneNumber,
      'countryCode': countryCode,
      'lastUsed': lastUsed.toIso8601String(),
    };
  }
  
  /// Get display text for the contact
  String get displayText {
    if (countryCode != null) {
      return '$countryCode $phoneNumber';
    }
    return phoneNumber;
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ContactModel && other.phoneNumber == phoneNumber;
  }
  
  @override
  int get hashCode => phoneNumber.hashCode;
}
