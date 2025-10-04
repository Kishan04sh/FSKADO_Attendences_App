import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_storage/get_storage.dart';

class BatchController extends GetxController {
  var batches = [].obs;
  final batchName = ''.obs;
  var isLoading = false.obs; // Add this
  final box = GetStorage();

  Future<void> addBatch(String name) async {
    final docRef = await FirebaseFirestore.instance.collection('batches').add({
      'name': name,
    });
    batches.add({'id': docRef.id, 'name': name});
    batchName.value = '';
  }

  Future<void> fetchBatches() async {
    isLoading.value = true; // Start loading
    final snapshot = await FirebaseFirestore.instance.collection('batches').get();
    batches.value = snapshot.docs.map((e) => {'id': e.id, 'name': e['name']}).toList();
    isLoading.value = false; // stop loading
  }


  Future<void> deleteBatch(String id) async {
   //await FirebaseFirestore.instance.collection('batches').doc(id).delete();
    final batchDoc = FirebaseFirestore.instance.collection('batches').doc(id);
    final studentsSubcollection = batchDoc.collection('students');

    // Sabhi students documents delete karo
    final studentsSnapshot = await studentsSubcollection.get();
    for (var doc in studentsSnapshot.docs) {
      await doc.reference.delete();
    }

    // Batch document delete karo
    await batchDoc.delete();
    batches.removeWhere((batch) => batch['id'] == id);
    box.remove('students_$id');
    box.remove('last_saved_attendance_date_$id');
  }



}
