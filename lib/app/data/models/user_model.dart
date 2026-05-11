import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  String? uid;
  String? name;
  String? email;
  String? phone;
  String? profileImage;
  String? bio;
  bool? isActive;
  int? totalEventsCreated;
  int? totalEventsJoined;
  DateTime? createdAt;
  DateTime? updatedAt;
  DateTime? lastLoginAt;

  UserModel({
    this.uid,
    this.name,
    this.email,
    this.phone,
    this.profileImage,
    this.bio,
    this.isActive,
    this.totalEventsCreated,
    this.totalEventsJoined,
    this.createdAt,
    this.updatedAt,
    this.lastLoginAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'profileImage': profileImage,
      'bio': bio,
      'isActive': isActive ?? true,
      'totalEventsCreated': totalEventsCreated ?? 0,
      'totalEventsJoined': totalEventsJoined ?? 0,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : FieldValue.serverTimestamp(),
      'lastLoginAt': lastLoginAt != null ? Timestamp.fromDate(lastLoginAt!) : FieldValue.serverTimestamp(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      uid: id,
      name: map['name'],
      email: map['email'],
      phone: map['phone'],
      profileImage: map['profileImage'],
      bio: map['bio'],
      isActive: map['isActive'],
      totalEventsCreated: map['totalEventsCreated'],
      totalEventsJoined: map['totalEventsJoined'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      lastLoginAt: (map['lastLoginAt'] as Timestamp?)?.toDate(),
    );
  }
}
