import 'package:cloud_firestore/cloud_firestore.dart';

class RegistrationModel {
  String? id;
  String? eventId;
  String? userId;
  String? userName;
  String? userEmail;
  String? status; // active, cancelled
  DateTime? registeredAt;

  RegistrationModel({
    this.id,
    this.eventId,
    this.userId,
    this.userName,
    this.userEmail,
    this.status,
    this.registeredAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'eventId': eventId,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'status': status ?? 'active',
      'registeredAt': registeredAt != null ? Timestamp.fromDate(registeredAt!) : FieldValue.serverTimestamp(),
    };
  }

  factory RegistrationModel.fromMap(Map<String, dynamic> map, String id) {
    return RegistrationModel(
      id: id,
      eventId: map['eventId'],
      userId: map['userId'],
      userName: map['userName'],
      userEmail: map['userEmail'],
      status: map['status'],
      registeredAt: (map['registeredAt'] as Timestamp?)?.toDate(),
    );
  }
}
