import 'package:flutter/material.dart';
import 'package:fskado/Screen/batch_detail_screen.dart';
import 'package:get/get.dart';
import '../Controller/batch_controller.dart';
import '../Utility/AppSnackbar.dart';
import '../Utility/DialogHelper.dart';

class BatchListScreen extends StatefulWidget {

  const BatchListScreen({super.key});

  @override
  State<BatchListScreen> createState() => _BatchListScreenState();
}

class _BatchListScreenState extends State<BatchListScreen> {
  final BatchController controller = Get.put(BatchController());

  @override
  void initState() {
    controller.fetchBatches();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {


    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue[900],
        title: const Text("Batch Management",style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 20)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [



          IconButton(
            icon: const Icon(Icons.add,size: 30,),
            tooltip: 'Add Batch',
            onPressed: () => showAddBatchDialog(controller),
          ),
        ],
      ),


      body: Obx(() {

        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: Colors.deepPurple,
              strokeWidth: 4,
            ),
          );
        }

        if (controller.batches.isEmpty) {
          return Center(
            child: Text("No batches available",style: TextStyle(color: Colors.grey[900], fontWeight: FontWeight.w600, fontSize: 17)),
          );
        }

        return ListView.builder(
          itemCount: controller.batches.length,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          itemBuilder: (context, index) {
            final batch = controller.batches[index];
            return GestureDetector(
              onLongPress: (){
                DialogHelper.showConfirmationDialog(
                  title: "Delete Batch",
                  message: "Are you sure you want to delete this ${batch['name']} Batch's? This cannot be undone.",
                  confirmText: "Delete",
                  cancelText: "Cancel",
                  confirmColor: Colors.red,
                  icon: Icons.delete_forever,
                  iconBgColor: Colors.red.shade50,
                  onConfirm: () {
                    controller.deleteBatch(batch['id']);
                  },
                );

              },
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.indigo,
                    child: Icon(Icons.school, color: Colors.white),
                  ),
                  title: Text(
                    batch['name'],
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  subtitle: Text("ID: ${batch['id']}"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                   Get.to(()=> BatchDetailScreen(batchId: batch['id'], batchName: batch['name']));
                  },
                ),
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.redAccent,
        onPressed: () => showAddBatchDialog(controller),
        icon: const Icon(Icons.add,color: Colors.white,size: 22,),
        label: const Text("Add Batch",style: TextStyle(color: Colors.white,fontSize: 13,fontWeight: FontWeight.w500),),
      ),
    );
  }

  /// ****************************************************/////

  void showAddBatchDialog(BatchController controller) {
    final TextEditingController nameController = TextEditingController();

    Get.defaultDialog(
      titlePadding: const EdgeInsets.only(top: 20),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      title: "🎓 Add New Batch",
      radius: 18,
      backgroundColor: Colors.white,
      titleStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepPurple),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Divider(color: Colors.grey,),

          const SizedBox(height: 20,),

          const Text(
            "Enter Your Batch Name:",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Material(
            elevation: 2,
            borderRadius: BorderRadius.circular(12),
            shadowColor: Colors.deepPurple.withOpacity(0.1),
            child: TextField(
              controller: nameController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.badge_rounded, color: Colors.deepPurple),
                hintText: "Enter batch name",
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                hintStyle: TextStyle(color: Colors.grey[500]),
              ),
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 8,
                shadowColor: Colors.deepPurple.withOpacity(0.3),
              ),
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isNotEmpty) {
                  controller.addBatch(name);
                  nameController.clear();
                  Get.back();
                  AppSnackbar.show(
                    title: "✅ Success",
                    message: "Batch '$name' added successfully",
                    type: SnackbarType.success,
                  );
                } else {
                  AppSnackbar.show(
                    title: "❌ Error",
                    message: "Please enter a batch name",
                    type: SnackbarType.error,
                  );
                }
              },
              icon: const Icon(Icons.save_alt_rounded, size: 22, color: Colors.white),
              label: const Text(
                "Save",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
