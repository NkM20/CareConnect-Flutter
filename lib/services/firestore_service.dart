import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  //  Create Older Adult
  Future<void> createOlderAdult({
    required String name,
    required String dob,
    required String caregiverId,
    required String familyId,
  }) async {
    await _db.collection('olderAdults').add({
      'name': name,
      'dob': dob,
      'caregiverId': caregiverId,
      'familyId': familyId,
      'active': true,
      'createdAt': Timestamp.now(),
    });
  }

  // Create Reminder for Older Adult
  Future<void> createReminder({
    required String olderAdultId,
    required String label,
    required String time,
    required String createdBy,
  }) async {
    await _db.collection('reminders').add({
      'olderAdultId': olderAdultId,
      'label': label,
      'time': time,
      'createdBy': createdBy,
      'createdAt': Timestamp.now(),
    });
  }

  //  Confirm Reminder 
  Future<void> confirmReminder({
    required String reminderId,
    required String olderAdultId,
    required String confirmedBy,
  }) async {
    await _db.collection('confirmations').add({
      'reminderId': reminderId,
      'olderAdultId': olderAdultId,
      'confirmedBy': confirmedBy,
      'confirmedAt': Timestamp.now(),
    });
  }
}
