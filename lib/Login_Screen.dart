
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fskado/Home_Screen.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'Screen/Batches_screen.dart';
import 'Utility/AppSnackbar.dart';


class LoginController extends GetxController {
  var selectedTab = 0.obs;
  var isPasswordHidden = true.obs;
  var isLoading = false.obs; // Loading state
  TextEditingController userIdController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  final box = GetStorage();

  // Example to switch tabs
  void changeTab(int index) {
    selectedTab.value = index; // Update the selected tab value
    print("Tab Changed to: ${selectedTab.value}");  // Check if the value is updating
  }


  void login() async {
    String userId = userIdController.text.trim();
    String password = passwordController.text.trim();
    int selectedTabValue = selectedTab.value;

    if (userId.isEmpty || password.isEmpty) {
      AppSnackbar.show(title: "Error", message: "Please enter User ID and Password",
          type:SnackbarType.error );
      return;
    }

    isLoading.value = true; // Show loader
    await Future.delayed(const Duration(seconds: 1)); // Simulating API call

    if (selectedTabValue == 0) {
      // Student Login
      if (userId == "12345" && password == "12345") {
        isLoading.value = false;
        AppSnackbar.show(title: "Success", message: "Student Login Successful",
            type:SnackbarType.success );
        Get.offAll(()=> const HomeScreen(title:"Student"));

      } else {
        isLoading.value = false;
        AppSnackbar.show(title: "Error", message: "Invalid Student Credentials",
            type:SnackbarType.error );
      }
    } else {
      // Teacher Login
      if (userId == "vinay123" && password == "12345") {
        // Save the teacher userId to GetStorage
        isLoading.value = false;
        AppSnackbar.show(title: "Success", message: "Teacher Login Successful",
            type:SnackbarType.success );
        Get.offAll(()=> const BatchListScreen());
      } else {
        isLoading.value = false;
        AppSnackbar.show(title: "Error", message: "Invalid Teacher Credentials",
            type:SnackbarType.error );
      }
    }
  }


}



/// //////////////////////////////////////////////////////////////////////////

class LoginScreen extends StatelessWidget {
  final LoginController controller = Get.put(LoginController());

  LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Get.isDarkMode ? Colors.black : Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: Get.height * 0.10),
              CircleAvatar(
                radius: 75,
                backgroundColor: Colors.grey[50],
                child: Image.asset("assets/img/logo.png", width: 120, height: 120),
              ),
              SizedBox(height: Get.height * 0.05),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildTab("Student", 0),
                  const SizedBox(width: 10),
                  _buildTab("Teacher", 1),
                ],
              ),
              SizedBox(height: Get.height * 0.05),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(width: 1, color: Colors.grey[200]!),
                  borderRadius: BorderRadius.circular(10),
                  color: Get.isDarkMode ? Colors.grey[900] : Colors.grey[50],
                ),
                padding: const EdgeInsets.all(20),
                child: _buildLoginForm(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.selectedTab.value = index,
        child: Obx(() => Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: controller.selectedTab.value == index
                ? Colors.blue[900]
                : Colors.grey[300],
            borderRadius: BorderRadius.circular(5),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              color: controller.selectedTab.value == index ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        )),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      children: [
        Obx(() => Text(
          "${controller.selectedTab.value == 0 ? "Student" : "Teacher"} Login",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.red[800],
          ),
        )),
        SizedBox(height: Get.height * 0.06),
        TextField(
          controller: controller.userIdController,
          decoration: _inputDecoration("User ID", Icons.person),
        ),
        const SizedBox(height: 15),
        Obx(() => TextField(
          controller: controller.passwordController,
          obscureText: controller.isPasswordHidden.value,
          decoration: _inputDecoration("Password", Icons.lock).copyWith(
            suffixIcon: IconButton(
              icon: Icon(
                controller.isPasswordHidden.value ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () => controller.isPasswordHidden.toggle(),
            ),
          ),
        )),
        SizedBox(height: Get.height * 0.05),
        Obx(() => SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: controller.isLoading.value ? null : controller.login,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: Colors.blue[900],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: controller.isLoading.value
                ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(color: Colors.white),
            )
                : const Text(
              "Login",
              style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        )),
      ],
    );
  }

  InputDecoration _inputDecoration(String hintText, IconData icon) {
    return InputDecoration(
      labelText: hintText,
      prefixIcon: Icon(icon, color: Get.theme.iconTheme.color),
      filled: true,
      fillColor: Get.isDarkMode ? Colors.grey[800] : Colors.grey[200],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
    );
  }
}
