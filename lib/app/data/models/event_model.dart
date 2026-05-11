import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  String? id;
  String? title;
  String? description;
  DateTime? date;
  String? time;
  String? location;
  int? maxParticipants;
  int? currentParticipants;
  String? createdBy;
  String? creatorName;
  DateTime? createdAt;
  double? price;
  String? category;
  String? eventUrl;
  List<String>? tags;

  EventModel({
    this.id,
    this.title,
    this.description,
    this.date,
    this.time,
    this.location,
    this.maxParticipants,
    this.currentParticipants,
    this.createdBy,
    this.creatorName,
    this.createdAt,
    this.price,
    this.category,
    this.eventUrl,
    this.tags,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'date': date != null ? Timestamp.fromDate(date!) : null,
      'time': time,
      'location': location,
      'maxParticipants': maxParticipants ?? 0,
      'currentParticipants': currentParticipants ?? 0,
      'createdBy': createdBy,
      'creatorName': creatorName,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'price': price ?? 0.0,
      'category': category ?? 'General',
      'eventUrl': eventUrl,
      'tags': tags ?? [],
    };
  }

  factory EventModel.fromMap(Map<String, dynamic> map, String id) {
    return EventModel(
      id: id,
      title: map['title'],
      description: map['description'],
      date: (map['date'] as Timestamp?)?.toDate(),
      time: map['time'],
      location: map['location'],
      maxParticipants: map['maxParticipants'],
      currentParticipants: map['currentParticipants'],
      createdBy: map['createdBy'],
      creatorName: map['creatorName'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      price: (map['price'] as num?)?.toDouble(),
      category: map['category'],
      eventUrl: map['eventUrl'],
      tags: map['tags'] != null ? List<String>.from(map['tags']) : [],
    );
  }
}
