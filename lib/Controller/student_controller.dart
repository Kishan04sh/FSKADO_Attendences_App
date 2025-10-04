// import 'package:fskado/Utility/AppSnackbar.dart';
// import 'package:get/get.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../Modal/Student_Model.dart';
//
// class StudentController extends GetxController {
//   var students = <Student>[].obs;
//
//
//   Future<void> fetchStudents(String batchId) async {
//     final snapshot = await FirebaseFirestore.instance
//         .collection('batches')
//         .doc(batchId)
//         .collection('students')
//         .get();
//
//     students.value = snapshot.docs
//         .map((e) => Student.fromMap(e.id, e.data()))
//         .toList();
//   }
//
//   Future<void> addStudent(String batchId, String name, int rollNo) async {
//     // First, check if rollNo already exists
//     final existing = await FirebaseFirestore.instance
//         .collection('batches')
//         .doc(batchId)
//         .collection('students')
//         .where('rollNo', isEqualTo: rollNo)
//         .get();
//
//     if (existing.docs.isNotEmpty) {
//
//       AppSnackbar.show(
//         title: "✅ Duplicate Roll No",
//         message: "A student with this roll number already exists.",
//         type: SnackbarType.info,
//       );
//       return;
//     }
//
//     // Proceed to add student if not duplicate
//     final doc = await FirebaseFirestore.instance
//         .collection('batches')
//         .doc(batchId)
//         .collection('students')
//         .add({'name': name, 'rollNo': rollNo});
//
//     students.add(Student(id: doc.id, name: name, rollNo: rollNo));
//     AppSnackbar.show(
//       title: "✅ Success",
//       message: "Student'$name' added successfully",
//       type: SnackbarType.success,
//     );
//   }
//
//
//
// }
