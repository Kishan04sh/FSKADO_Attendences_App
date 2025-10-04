// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../Controller/student_controller.dart';
//
//
// class AddStudentScreen extends StatefulWidget {
//   String batchId;
//    AddStudentScreen({super.key, required this.batchId});
//
//   @override
//   State<AddStudentScreen> createState() => _AddStudentScreenState();
// }
//
// class _AddStudentScreenState extends State<AddStudentScreen> {
//
//   final StudentController controller = Get.put(StudentController());
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController rollNoController = TextEditingController();
//
//   @override
//   void initState() {
//     super.initState();
//     controller.fetchStudents(widget.batchId); // Load students on screen open
//   }
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.blue[900],
//         title: const Text("Add Student",style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 20)),
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//
//
//       body: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // --- Title Section ---
//               const Padding(
//                 padding: EdgeInsets.only(bottom: 20),
//                 child: Text(
//                   "Add New Student",
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     color: Colors.deepPurple,
//                   ),
//                 ),
//               ),
//
//
//               // --- Name Field ---
//               _buildTextField(
//                 controller: nameController,
//                 label: "Enter Name",
//                 icon: Icons.person,
//               ),
//               const SizedBox(height: 20),
//
//               // --- Roll Number Field ---
//               _buildTextField(
//                 controller: rollNoController,
//                 label: "Enter Roll Number",
//                 icon: Icons.format_list_numbered,
//                 keyboardType: TextInputType.number,
//               ),
//               const SizedBox(height: 30),
//
//               // --- Add Student Button ---
//               _buildPrimaryButton(
//                 label: "Add Student",
//                 onPressed: () {
//                   final name = nameController.text.trim();
//                   final roll = int.tryParse(rollNoController.text.trim());
//
//                   if (name.isNotEmpty && roll != null) {
//                     controller.addStudent(widget.batchId, name, roll);
//                     nameController.clear();
//                     rollNoController.clear();
//                   } else {
//                     Get.snackbar("Error", "Please enter valid data", backgroundColor: Colors.red, colorText: Colors.white);
//                   }
//                 },
//                 icon: Icons.add,
//               ),
//
//               const SizedBox(height: 40),
//
//
//
//
//
//               Obx(() {
//                 final lastThree = controller.students.reversed.take(3).toList();
//
//                 return lastThree.isEmpty
//                     ? Center(
//                   child: Column(
//                     children: [
//                       const Icon(Icons.person_off, size: 60, color: Colors.grey),
//                       const SizedBox(height: 10),
//                       Text(
//                         "No students added yet",
//                         style: TextStyle(
//                           color: Colors.grey[700],
//                           fontSize: 16,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 )
//                     : Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Padding(
//                       padding: EdgeInsets.only(bottom: 12),
//                       child: Text(
//                         "👨‍🎓 Recently Added",
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.deepPurple,
//                         ),
//                       ),
//                     ),
//
//                     ...lastThree.map((student) {
//                       return Container(
//                         margin: const EdgeInsets.only(bottom: 8),
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(16),
//                           gradient: LinearGradient(
//                             colors: [Colors.deepPurple.shade300, Colors.purple.shade100],
//                             begin: Alignment.topLeft,
//                             end: Alignment.bottomRight,
//                           ),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.deepPurple.withOpacity(0.2),
//                               blurRadius: 8,
//                               offset: const Offset(0, 4),
//                             )
//                           ],
//                         ),
//                         child: ListTile(
//                           contentPadding: const EdgeInsets.symmetric(
//                               vertical: 3, horizontal: 15),
//                           leading: CircleAvatar(
//                             radius: 23,
//                             backgroundColor: Colors.white,
//                             child: Icon(Icons.school,
//                                 color: Colors.deepPurple.shade500, size: 26),
//                           ),
//
//                           title: Text(
//                             student.name,
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.bold,
//                               fontSize: 17,
//                             ),
//                           ),
//
//                           subtitle: Padding(
//                             padding: const EdgeInsets.only(top: 4),
//                             child: Text(
//                               "Roll No: ${student.rollNo}",
//                               style: const TextStyle(
//                                 color: Colors.white70,
//                                 fontSize: 14,
//                               ),
//                             ),
//                           ),
//
//                         ),
//                       );
//                     }),
//                   ],
//                 );
//               }),
//
//
//
//
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//
//
//
//
//   // --- Helper Method for Text Fields ---
//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     TextInputType? keyboardType,
//   }) {
//     return TextField(
//       controller: controller,
//       keyboardType: keyboardType,
//       decoration: InputDecoration(
//         prefixIcon: Icon(icon, color: Colors.deepPurple),
//         labelText: label,
//         labelStyle: const TextStyle(color: Colors.deepPurple),
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
//         ),
//       ),
//     );
//   }
//
//   // --- Helper Method for Primary Button ---
//   Widget _buildPrimaryButton({
//     required String label,
//     required void Function() onPressed,
//     required IconData icon,
//   }) {
//     return ElevatedButton.icon(
//       icon: Icon(icon, size: 20,color: Colors.white,),
//       label: Text(label, style: const TextStyle(fontSize: 16,color: Colors.white)),
//       style: ElevatedButton.styleFrom(
//         backgroundColor: Colors.deepPurple,
//         minimumSize: const Size.fromHeight(50),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       ),
//       onPressed: onPressed,
//     );
//   }
//
//
// }


// // --- Helper Method for Secondary Button ---
// Widget _buildSecondaryButton({
//   required String label,
//   required void Function() onPressed,
//   required IconData icon,
// }) {
//   return ElevatedButton.icon(
//     icon: Icon(icon, size: 20,color: Colors.white,),
//     label: Text(label, style: const TextStyle(fontSize: 16,color: Colors.white)),
//     style: ElevatedButton.styleFrom(
//       backgroundColor: Colors.green,
//       minimumSize: const Size.fromHeight(50),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//     ),
//     onPressed: onPressed,
//   );
// }



// --- Bulk Add from CSV ---
// const Text(
//   "Bulk Add Students from CSV",
//   style: TextStyle(
//     fontWeight: FontWeight.bold,
//     color: Colors.deepPurple,
//   ),
// ),
// const SizedBox(height: 15),
//
// // --- Upload CSV Button ---
// _buildSecondaryButton(
//   label: "Upload CSV",
//   onPressed: (){},
//   icon: Icons.upload_file,
// ),
// const SizedBox(height: 20),

// --- Display Selected CSV File Name ---
// Obx(() {
//   return controller.selectedFileName.isEmpty
//       ? const SizedBox.shrink()
//       : Padding(
//     padding: const EdgeInsets.only(top: 20),
//     child: Row(
//       children: [
//         const Icon(Icons.file_copy, color: Colors.deepPurple),
//         const SizedBox(width: 10),
//         Text(
//           controller.selectedFileName.value,
//           style: const TextStyle(fontSize: 16, color: Colors.black),
//         ),
//       ],
//     ),
//   );
// }),
