
import 'package:event_management_system_firebase/import_export.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SingleChildScrollView(
        child: Container(
          constraints: BoxConstraints(minHeight: Get.height),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(

            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
               const SizedBox(height: 50),
               
               FadeInDown(
                 duration: const Duration(milliseconds: 800),
                 child: Align(
                   alignment: Alignment.center,
                   child: Container(
                     padding: const EdgeInsets.all(16),
                     decoration: BoxDecoration(
                       color: AppTheme.cardColor,
                       borderRadius: BorderRadius.circular(20),
                       boxShadow: [
                         BoxShadow(
                           color: Colors.black.withOpacity(0.2),
                           blurRadius: 20,
                           offset: const Offset(0, 10),
                         ),
                       ],
                     ),
                     child: Icon(
                       Icons.calendar_month_rounded,
                       color: AppTheme.primaryColor,
                       size: 32,
                     ),
                   ),
                 ),
               ),
               
               const SizedBox(height: 30),
               
               FadeInDown(
                 delay: const Duration(milliseconds: 200),
                 duration: const Duration(milliseconds: 800),
                 child: const Text(
                   AppStrings.welcomeBack,
                   textAlign: TextAlign.center,
                   style: TextStyle(
                     fontSize: 28,
                     fontWeight: FontWeight.bold,
                     color: Colors.white,
                   ),
                 ),
               ),
               
               const SizedBox(height: 10),
               
               FadeInDown(
                 delay: const Duration(milliseconds: 300),
                 duration: const Duration(milliseconds: 800),
                 child: Text(
                   AppStrings.signToManage,
                   textAlign: TextAlign.center,
                   style: TextStyle(
                     fontSize: 14,
                     color: AppTheme.subTextColor,
                   ),
                 ),
               ),
               
               const SizedBox(height: 40),
               
               // Form Container
               FadeInUp(
                 delay: const Duration(milliseconds: 400),
                 duration: const Duration(milliseconds: 800),
                 child: Container(
                   padding: const EdgeInsets.all(24),
                   decoration: BoxDecoration(
                     color: AppTheme.cardColor,
                     borderRadius: BorderRadius.circular(24),
                     border: Border.all(color: Colors.white.withOpacity(0.05)),
                     boxShadow: [
                       BoxShadow(
                         color: Colors.black.withOpacity(0.1),
                         blurRadius: 20,
                       ),
                     ],
                   ),
                   child: Column(
                     children: [
                       TextField(
                         controller: controller.emailController,
                         style: const TextStyle(color: Colors.white),
                         decoration: const InputDecoration(
                           hintText: AppStrings.emailAddress,
                           prefixIcon: Icon(Icons.email_outlined),
                         ),
                       ),
                       const SizedBox(height: 20),
                       Obx(() => TextField(
                         controller: controller.passwordController,
                         obscureText: !controller.isPasswordVisible.value,
                         style: const TextStyle(color: Colors.white),
                         decoration: InputDecoration(
                           hintText: AppStrings.password,
                           prefixIcon: const Icon(Icons.lock_outline),
                           suffixIcon: IconButton(
                             icon: Icon(
                               controller.isPasswordVisible.value
                                   ? Icons.visibility_outlined
                                   : Icons.visibility_off_outlined,
                               size: 20,
                             ),
                             onPressed: controller.togglePasswordVisibility,
                           ),
                         ),
                       )),
                       
                       const SizedBox(height: 10),
                       
                       Align(
                         alignment: Alignment.centerRight,
                         child: TextButton(
                           onPressed: () {},
                           child: const Text(
                             AppStrings.forgotPassword,
                             style: TextStyle(color: AppTheme.primaryColor),
                           ),
                         ),
                       ),
                       
                       const SizedBox(height: 20),
                       
                       SizedBox(
                         width: double.infinity,
                         child: Obx(() => ElevatedButton(
                           onPressed: controller.isLoading.value ? null : controller.login,
                           child: controller.isLoading.value 
                             ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                             : const Text(AppStrings.login),
                         )),
                       ),
                       
                       const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 50),
                
                FadeInUp(
                  delay: const Duration(milliseconds: 600),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppStrings.dontHaveAccount,
                        style: TextStyle(color: AppTheme.subTextColor),
                      ),
                      TextButton(
                        onPressed: () => Get.toNamed(Routes.REGISTER),
                        child: const Text(
                          AppStrings.register,
                          style: TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
             ],

          ),
        ),
      ),
    );
  }
}
