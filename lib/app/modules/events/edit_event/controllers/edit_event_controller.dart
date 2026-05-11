import 'dart:async';
import 'package:event_management_system_firebase/import_export.dart';

class EditEventController extends GetxController {
  final EventModel event = Get.arguments;
  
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

  @override
  void onInit() {
    super.onInit();
    _loadEventData();
  }

  void _loadEventData() {
    titleController.text = event.title ?? '';
    descController.text = event.description ?? '';
    locationController.text = event.location ?? '';
    maxPartController.text = event.maxParticipants?.toString() ?? '';
    priceController.text = event.price?.toString() ?? '0.0';
    selectedDate.value = event.date;
    selectedCategory.value = event.category ?? 'General';
    
    if (event.time != null) {
      try {
        // Handle time parsing more robustly (e.g. "10:30 AM", "22:15", etc.)
        final timeString = event.time!.toUpperCase();
        final isPM = timeString.contains('PM');
        final isAM = timeString.contains('AM');
        
        // Extract numbers only
        final cleanTime = timeString.replaceAll('AM', '').replaceAll('PM', '').trim();
        final parts = cleanTime.split(':');
        
        if (parts.length >= 2) {
          int hour = int.parse(parts[0]);
          int minute = int.parse(parts[1]);
          
          if (isPM && hour < 12) hour += 12;
          if (isAM && hour == 12) hour = 0;
          
          selectedTime.value = TimeOfDay(hour: hour, minute: minute);
        }
      } catch (e) {
        debugPrint("Error parsing time: $e");
      }
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    descController.dispose();
    locationController.dispose();
    maxPartController.dispose();
    super.onClose();
  }

  Future<void> pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)), // Allow past dates if editing old event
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
      initialTime: selectedTime.value ?? TimeOfDay.now(),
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

  Future<void> updateEvent() async {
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

      final updatedEventMap = {
        'title': titleController.text.trim(),
        'description': descController.text.trim(),
        'location': locationController.text.trim(),
        'maxParticipants': int.tryParse(maxPartController.text) ?? event.maxParticipants,
        'price': double.tryParse(priceController.text) ?? event.price,
        'category': selectedCategory.value,
        'date': Timestamp.fromDate(selectedDate.value!),
        'time': selectedTime.value!.format(Get.context!),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('events')
          .doc(event.id)
          .update(updatedEventMap)
          .timeout(const Duration(seconds: 20));


      Get.snackbar(AppStrings.success, AppStrings.eventUpdated,
          backgroundColor: Colors.green.withOpacity(0.8), colorText: Colors.white);
      
      // 3. Create a fresh model with updated fields for navigation
      final updatedEvent = EventModel.fromMap({
        ...event.toMap(),
        'title': titleController.text.trim(),
        'description': descController.text.trim(),
        'location': locationController.text.trim(),
        'maxParticipants': int.tryParse(maxPartController.text) ?? event.maxParticipants,
        'date': Timestamp.fromDate(selectedDate.value!),
        'time': selectedTime.value!.format(Get.context!),
      }, event.id ?? '');

      // 4. Navigate back to details, replacing the edit screen
      Get.offNamed(Routes.EVENT_DETAILS, arguments: updatedEvent);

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
