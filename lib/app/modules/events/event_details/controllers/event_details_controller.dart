import 'dart:async';
import 'package:event_management_system_firebase/import_export.dart';

class EventDetailsController extends GetxController {
  final Rx<EventModel> event = Rx<EventModel>(Get.arguments);
  final RxBool isLoading = false.obs;
  final RxBool isJoining = false.obs;
  final RxBool hasJoined = false.obs;
  final RxString creatorName = 'Loading...'.obs;
  final RxList<RegistrationModel> registrations = <RegistrationModel>[].obs;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void onInit() {
    super.onInit();
    checkIfJoined();
    fetchCreatorInfo();
    fetchRegistrations();
  }

  void fetchRegistrations() {
    _firestore
        .collection('registrations')
        .where('eventId', isEqualTo: event.value.id)
        .where('status', isEqualTo: 'active')
        .snapshots()
        .listen((snapshot) async {
      final List<RegistrationModel> tempRegs = [];

      for (var doc in snapshot.docs) {
        final reg = RegistrationModel.fromMap(doc.data(), doc.id);

        // Fallback: If name/email is missing (older data), fetch from user profile
        if (reg.userName == null || reg.userEmail == null) {
          try {
            final userDoc = await _firestore.collection('users').doc(reg.userId).get();
            if (userDoc.exists) {
              reg.userName = userDoc.data()?['name'] ?? 'Unknown Member';
              reg.userEmail = userDoc.data()?['email'] ?? '';
            }
          } catch (e) {
            reg.userName ??= 'Unknown Member';
          }
        }
        tempRegs.add(reg);
      }
      registrations.assignAll(tempRegs);
    });
  }



  Future<void> fetchCreatorInfo() async {
    try {
      final userDoc = await _firestore.collection('users').doc(event.value.createdBy).get();
      if (userDoc.exists) {
        creatorName.value = userDoc.data()?['name'] ?? 'Unknown Organizer';
      } else {
        creatorName.value = 'Unknown Organizer';
      }
    } catch (e) {
      creatorName.value = 'Error fetching name';
    }
  }


  void checkIfJoined() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    _firestore
        .collection('registrations')
        .where('eventId', isEqualTo: event.value.id)
        .where('userId', isEqualTo: uid)
        .where('status', isEqualTo: 'active')
        .snapshots()
        .listen((snapshot) {
      hasJoined.value = snapshot.docs.isNotEmpty;
    });
  }

  Future<void> joinEvent() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    if (hasJoined.value) {
      Get.snackbar(AppStrings.info, AppStrings.alreadyJoined,
          backgroundColor: Colors.blue.withOpacity(0.8), colorText: Colors.white);
      return;
    }

    if ((event.value.currentParticipants ?? 0) >= (event.value.maxParticipants ?? 0)) {
      Get.snackbar(AppStrings.error, AppStrings.eventFull,
          backgroundColor: Colors.red.withOpacity(0.8), colorText: Colors.white);
      return;
    }

    try {
      isJoining.value = true;

      // Use a transaction for consistency (Requirement 2.4)
      await _firestore.runTransaction((transaction) async {
        // 1. Check current participants again inside transaction
        final eventDoc = await transaction.get(_firestore.collection('events').doc(event.value.id));
        final remoteEvent = EventModel.fromMap(eventDoc.data()!, eventDoc.id);
        
        if (remoteEvent.currentParticipants! >= remoteEvent.maxParticipants!) {
          throw Exception(AppStrings.eventFull);
        }

        // 2. Fetch current user details for denormalization
        final userDocSnapshot = await transaction.get(_firestore.collection('users').doc(uid));
        final userData = userDocSnapshot.data()!;

        // 3. Create Registration Record
        final reg = RegistrationModel(
          eventId: event.value.id,
          userId: uid,
          userName: userData['name'],
          userEmail: userData['email'],
          status: 'active',
          registeredAt: DateTime.now(),
        );
        transaction.set(_firestore.collection('registrations').doc(), reg.toMap());


        // 3. Increment Event Participants
        transaction.update(eventDoc.reference, {
          'currentParticipants': FieldValue.increment(1),
        });

        // 4. Increment User totalEventsJoined (Requirement 2.4)
        transaction.update(_firestore.collection('users').doc(uid), {
          'totalEventsJoined': FieldValue.increment(1),
        });
      }).timeout(const Duration(seconds: 20));

      hasJoined.value = true;
      Get.snackbar(AppStrings.success, AppStrings.eventJoinSuccess,
          backgroundColor: Colors.green.withOpacity(0.8), colorText: Colors.white);
      
      // Update local event model
      event.update((val) {
        val?.currentParticipants = (val.currentParticipants ?? 0) + 1;
      });

    } catch (e) {
      Get.snackbar(AppStrings.error, e.toString(),
          backgroundColor: Colors.red.withOpacity(0.8), colorText: Colors.white);
    } finally {
      isJoining.value = false;
    }
  }

  Future<void> cancelRegistration() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      isLoading.value = true;

      await _firestore.runTransaction((transaction) async {
        final regDoc = await _firestore
            .collection('registrations')
            .where('eventId', isEqualTo: event.value.id)
            .where('userId', isEqualTo: uid)
            .where('status', isEqualTo: 'active')
            .get();

        if (regDoc.docs.isEmpty) return;

        // 1. Mark Registration as cancelled (Requirement 2.5)
        transaction.update(regDoc.docs.first.reference, {'status': 'cancelled'});

        // 2. Decrement Event Participants
        transaction.update(_firestore.collection('events').doc(event.value.id), {
          'currentParticipants': FieldValue.increment(-1),
        });

        // 3. Decrement User totalEventsJoined
        transaction.update(_firestore.collection('users').doc(uid), {
          'totalEventsJoined': FieldValue.increment(-1),
        });
      }).timeout(const Duration(seconds: 20));

      hasJoined.value = false;
      Get.snackbar(AppStrings.success, "Registration cancelled",
          backgroundColor: Colors.orange.withOpacity(0.8), colorText: Colors.white);
      
      event.update((val) {
        val?.currentParticipants = (val.currentParticipants ?? 0) - 1;
      });
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteEvent() async {

    final uid = _auth.currentUser?.uid;
    if (uid != event.value.createdBy) return; // Requirement 2.8

    Get.dialog(
      AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: const Text(AppStrings.deleteEvent, style: TextStyle(color: Colors.white)),
        content: const Text(AppStrings.deleteConfirm, style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text(AppStrings.cancel)),
          TextButton(
            onPressed: () async {
              try {
                isLoading.value = true;

                // 1. Fetch all active registrations for this event
                final regSnapshot = await _firestore
                    .collection('registrations')
                    .where('eventId', isEqualTo: event.value.id)
                    .get();

                final batch = _firestore.batch();

                // 2. Queue deletion for each registration and decrement participant counts
                for (var regDoc in regSnapshot.docs) {
                  final userId = regDoc.data()['userId'];
                  
                  // Delete the registration record
                  batch.delete(regDoc.reference);
                  
                  // Decrement 'totalEventsJoined' for the participant (Requirement 2.4/2.5)
                  if (userId != null && regDoc.data()['status'] == 'active') {
                    batch.update(_firestore.collection('users').doc(userId), {
                      'totalEventsJoined': FieldValue.increment(-1),
                    });
                  }
                }

                // 3. Delete the event itself
                batch.delete(_firestore.collection('events').doc(event.value.id));

                // 4. Decrement creator's count (Requirement 2.8)
                batch.update(_firestore.collection('users').doc(uid), {
                  'totalEventsCreated': FieldValue.increment(-1),
                });

                // 5. Commit all changes
                await batch.commit().timeout(const Duration(seconds: 20));

                Get.back(); // close confirmation dialog
                Get.back(); // return to dashboard
                
                Get.snackbar(AppStrings.success, "Event and all related registrations deleted",
                    backgroundColor: Colors.green.withOpacity(0.8), colorText: Colors.white);
              } catch (e) {
                Get.snackbar("Error", e.toString());
              } finally {
                isLoading.value = false;
              }
            },

            child: const Text(AppStrings.deleteEvent, style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
