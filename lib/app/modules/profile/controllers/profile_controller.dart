import 'package:event_management_system_firebase/import_export.dart';

class ProfileController extends GetxController {
  final nameController = TextEditingController();
  final emailController = TextEditingController(); // To display email
  final phoneController = TextEditingController();
  final bioController = TextEditingController();
  
  final RxBool isLoading = false.obs;
  final Rx<UserModel?> userModel = Rx<UserModel?>(null);

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  void loadUserData() {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      _firestore.collection('users').doc(uid).snapshots().listen((snapshot) {
        if (snapshot.exists) {
          userModel.value = UserModel.fromMap(snapshot.data()!, snapshot.id);
          nameController.text = userModel.value?.name ?? '';
          emailController.text = userModel.value?.email ?? ''; // Set email
          phoneController.text = userModel.value?.phone ?? '';
          bioController.text = userModel.value?.bio ?? '';
        }
      });
    }
  }

  Future<void> updateProfile() async {
    if (nameController.text.isEmpty) {
      Get.snackbar("Error", "Name cannot be empty", backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    try {
      isLoading.value = true;
      final uid = _auth.currentUser?.uid;
      
      await _firestore.collection('users').doc(uid).update({
        'name': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'bio': bioController.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      Get.snackbar("Success", "Profile updated successfully", 
          backgroundColor: Colors.green.withOpacity(0.8), colorText: Colors.white);
      
    } catch (e) {
      Get.snackbar("Error", e.toString(), backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    bioController.dispose();
    super.onClose();
  }
}
