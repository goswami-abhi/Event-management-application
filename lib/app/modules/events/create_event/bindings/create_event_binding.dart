import 'package:event_management_system_firebase/import_export.dart';

class CreateEventBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CreateEventController>(() => CreateEventController());
  }
}
