import 'dart:async';
import 'package:event_management_system_firebase/import_export.dart';

class RegisterController extends GetxController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  
  final isPasswordVisible = false.obs;
  final isConfirmPasswordVisible = false.obs;
  final isLoading = false.obs;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  void clearFields() {
    nameController.clear();
    emailController.clear();
    phoneController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
  }


  Future<void> register() async {
    if (nameController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty) {
      Get.snackbar(AppStrings.error, AppStrings.fillAllFields,
          backgroundColor: Colors.red.withOpacity(0.8), colorText: Colors.white);
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      Get.snackbar(AppStrings.error, AppStrings.passwordMismatch,
          backgroundColor: Colors.red.withOpacity(0.8), colorText: Colors.white);
      return;
    }

    try {
      isLoading.value = true;
      
      // 1. Create User in Firebase Auth
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      ).timeout(const Duration(seconds: 20));

      if (userCredential.user != null) {
        // 2. Create User Profile in Firestore
        UserModel newUser = UserModel(
          uid: userCredential.user!.uid,
          name: nameController.text.trim(),
          email: emailController.text.trim(),
          phone: phoneController.text.trim(),
          isActive: true,
          totalEventsCreated: 0,
          totalEventsJoined: 0,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
        );

        await _firestore
            .collection('users')
            .doc(newUser.uid)
            .set(newUser.toMap())
            .timeout(const Duration(seconds: 20));

        
        Get.snackbar(AppStrings.success, AppStrings.registerSuccess,
            backgroundColor: Colors.green.withOpacity(0.8), colorText: Colors.white);
        
        clearFields();
        Get.offAllNamed(Routes.HOME);

      } else {
        Get.snackbar(AppStrings.error, "Failed to create user account",
            backgroundColor: Colors.red.withOpacity(0.8), colorText: Colors.white);
      }

    } on FirebaseAuthException catch (e) {
      Get.snackbar(AppStrings.error, e.message ?? 'Registration failed',
          backgroundColor: Colors.red.withOpacity(0.8), colorText: Colors.white);
    } on TimeoutException {
      Get.snackbar(AppStrings.error, 'Connection timed out. Please try again.',
          backgroundColor: Colors.red.withOpacity(0.8), colorText: Colors.white);
    } catch (e) {
      debugPrint("Registration Error Detail: $e");
      Get.snackbar(AppStrings.error, 'Error: ${e.toString()}',
          backgroundColor: Colors.red.withOpacity(0.8), colorText: Colors.white,
          duration: const Duration(seconds: 5));
    } finally {
      isLoading.value = false;
    }
  }
}
