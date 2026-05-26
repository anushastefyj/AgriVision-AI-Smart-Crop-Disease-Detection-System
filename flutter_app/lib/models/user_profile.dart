// ============================================================================
// models/user_profile.dart — User Profile data model
// ============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String phoneNumber;
  final String? name;
  final String? location;
  final String preferredLanguage;
  final DateTime createdAt;

  const UserProfile({
    required this.uid,
    required this.phoneNumber,
    this.name,
    this.location,
    this.preferredLanguage = 'telugu',
    required this.createdAt,
  });

  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserProfile(
      uid: doc.id,
      phoneNumber: data['phone_number'] ?? '',
      name: data['name'],
      location: data['location'],
      preferredLanguage: data['preferred_language'] ?? 'telugu',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'phone_number': phoneNumber,
      'name': name,
      'location': location,
      'preferred_language': preferredLanguage,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  UserProfile copyWith({
    String? name,
    String? location,
    String? preferredLanguage,
  }) {
    return UserProfile(
      uid: uid,
      phoneNumber: phoneNumber,
      name: name ?? this.name,
      location: location ?? this.location,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      createdAt: createdAt,
    );
  }
}
