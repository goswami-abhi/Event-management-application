import 'package:event_management_system_firebase/import_export.dart';

class EditEventBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EditEventController>(() => EditEventController());
  }
}
