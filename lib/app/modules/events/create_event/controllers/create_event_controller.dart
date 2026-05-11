import 'dart:async';
import 'package:event_management_system_firebase/import_export.dart';

class CreateEventController extends GetxController {
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final locationController = TextEditingController();
  final maxPartController = TextEditingController();
  final priceController = TextEditingController();
  
  final Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  final Rx<TimeOfDay?> selectedTime = Rx<TimeOfDay?>(null);
  final RxString selectedCategory = 'General'.obs;
  final RxBool isLoading = false.obs;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void onClose() {
    titleController.dispose();
    descController.dispose();
    locationController.dispose();
    maxPartController.dispose();
    priceController.dispose();
    super.onClose();
  }

  void clearFields() {
    titleController.clear();
    descController.clear();
    locationController.clear();
    maxPartController.clear();
    priceController.clear();
    selectedDate.value = null;
    selectedTime.value = null;
    selectedCategory.value = 'General';
  }


  Future<void> pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.dark(
            primary: AppTheme.primaryColor,
            surface: AppTheme.cardColor,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) selectedDate.value = picked;
  }

  Future<void> pickTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.dark(
            primary: AppTheme.primaryColor,
            surface: AppTheme.cardColor,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) selectedTime.value = picked;
  }

  Future<void> saveEvent() async {
    if (titleController.text.isEmpty || 
        descController.text.isEmpty || 
        locationController.text.isEmpty ||
        selectedDate.value == null ||
        selectedTime.value == null) {
      Get.snackbar(AppStrings.error, AppStrings.fillAllFields,
          backgroundColor: Colors.red.withOpacity(0.8), colorText: Colors.white);
      return;
    }

    try {
      isLoading.value = true;
      final uid = _auth.currentUser!.uid;
      
      // Fetch user name to store in event (denormalization)
      final userDoc = await _firestore.collection('users').doc(uid).get();
      final userName = userDoc.data()?['name'] ?? 'Organizer';

      final event = EventModel(
        title: titleController.text.trim(),
        description: descController.text.trim(),
        location: locationController.text.trim(),
        maxParticipants: int.tryParse(maxPartController.text) ?? 50,
        currentParticipants: 0,
        date: selectedDate.value,
        time: selectedTime.value!.format(Get.context!),
        createdBy: uid,
        creatorName: userName,
        createdAt: DateTime.now(),
        price: double.tryParse(priceController.text) ?? 0.0,
        category: selectedCategory.value,
      );


      // 1. Save Event to Firestore
      final eventRef = await _firestore.collection('events').add(event.toMap()).timeout(const Duration(seconds: 20));
      
      // 2. Increment totalEventsCreated in User profile (Requirement 2.1)
      await _firestore.collection('users').doc(uid).update({
        'totalEventsCreated': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      }).timeout(const Duration(seconds: 10));

      Get.snackbar(AppStrings.success, AppStrings.eventCreated,
          backgroundColor: Colors.green.withOpacity(0.8), colorText: Colors.white);

      // 3. Navigate to details - replace the current Create screen
      Get.offNamed(Routes.EVENT_DETAILS, arguments: EventModel.fromMap(event.toMap(), eventRef.id));

    } on TimeoutException {
      Get.snackbar(AppStrings.error, "Connection timed out. Please try again.",
          backgroundColor: Colors.red.withOpacity(0.8), colorText: Colors.white);
    } catch (e) {
      Get.snackbar(AppStrings.error, e.toString(),
          backgroundColor: Colors.red.withOpacity(0.8), colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}
