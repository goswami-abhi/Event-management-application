import 'package:event_management_system_firebase/import_export.dart';

class HomeController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Rx<UserModel?> userModel = Rx<UserModel?>(null);
  final RxList<EventModel> allEvents = <EventModel>[].obs;
  final RxList<EventModel> filteredEvents = <EventModel>[].obs;
  final RxString selectedFilter = 'All'.obs; // All, Created, Joined
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserData();
    fetchEvents();
    
    // Watch for selections to filter events
    ever(selectedFilter, (_) => _filterEvents());
    ever(allEvents, (_) => _filterEvents());
  }

  void _filterEvents() async {
    if (selectedFilter.value == 'All') {
      filteredEvents.value = allEvents;
    } else if (selectedFilter.value == 'Created') {
      filteredEvents.value = allEvents.where((e) => e.createdBy == _auth.currentUser?.uid).toList();
    } else if (selectedFilter.value == 'Joined') {
      // Need to fetch joined event IDs from registrations
      final regs = await _firestore
          .collection('registrations')
          .where('userId', isEqualTo: _auth.currentUser?.uid)
          .where('status', isEqualTo: 'active')
          .get();
      
      final joinedIds = regs.docs.map((doc) => doc.data()['eventId'] as String).toSet();
      filteredEvents.value = allEvents.where((e) => joinedIds.contains(e.id)).toList();
    }
  }


  void fetchUserData() {
    final user = _auth.currentUser;
    if (user != null) {
      _firestore.collection('users').doc(user.uid).snapshots().listen((snapshot) {
        if (snapshot.exists) {
          userModel.value = UserModel.fromMap(snapshot.data()!, snapshot.id);
        }
      });
    }
  }

  void fetchEvents() {
    _firestore
        .collection('events')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      allEvents.value = snapshot.docs.map((doc) => EventModel.fromMap(doc.data(), doc.id)).toList();
    });
  }


  Future<void> logout() async {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: const Text(AppStrings.logout, style: TextStyle(color: Colors.white)),
        content: const Text(AppStrings.logoutConfirm, style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(AppStrings.cancel, style: TextStyle(color: AppTheme.subTextColor)),
          ),
          TextButton(
            onPressed: () async {
              await _auth.signOut();
              Get.offAllNamed(Routes.LOGIN);
            },
            child: const Text(AppStrings.logout, style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
