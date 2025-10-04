import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../Controller/attendancesController.dart';
import '../Utility/DialogHelper.dart';

class AttendanceByBatchId extends StatefulWidget {
  final String batchId;
  final String batchName;
  const AttendanceByBatchId({super.key, required this.batchId, required this.batchName });
  @override
  State<AttendanceByBatchId> createState() => _AttendanceByBatchIdState();
}

class _AttendanceByBatchIdState extends State<AttendanceByBatchId> {
  final AttendanceController controller = Get.put(AttendanceController());

  @override
  void initState() {
    super.initState();
    controller.batchId.value = widget.batchId;
    controller.batchName.value = widget.batchName;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadStudentsForBatch(widget.batchId);
    });

  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        backgroundColor: Colors.blue[900],
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text(
              widget.batchName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 20),
            ),
            Text(
              DateFormat('EEEE, MMM d, yyyy').format(DateTime.now()),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Colors.white70),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 0),
            child: IconButton(onPressed: (){
              controller.submitAttendance();
            },

              icon: Image.asset(
                'assets/img/whatapp.png',
                width: 28,
                height: 28,
              ),

            ),
          ),


          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ElevatedButton.icon(
              onPressed: controller.importFromCSV,
              icon: const Icon(Icons.file_upload, color: Colors.white),
              label: const Text('Import', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[900],
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 3,
              ),
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          _buildStatusHeader(),
          _buildSearchField(),

          Expanded(
            child: Obx(() => controller.filteredStudents.isEmpty
                ? const Center(child: Text("No students found."))
                : ListView.builder(
              padding: const EdgeInsets.only(top: 5),
              itemCount: controller.filteredStudents.length,
              itemBuilder: (context, index) {
                final student = controller.filteredStudents[index];
                return GestureDetector(
                  onLongPress: (){
                    DialogHelper.showConfirmationDialog(
                      title: student.name,
                      message: "Are you sure you want to mark ${student.name} as inactive? This action cannot be undone.",
                      confirmText: "Remove",
                      cancelText: "Cancel",
                      confirmColor: Colors.red,
                      icon: Icons.delete_forever,
                      iconBgColor: Colors.red.shade50,
                      onConfirm: () {
                        controller.removeStudent(student.eid);
                      },
                    );

                  },
                  child: Card(
                    elevation: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: student.isPresent.value ? Colors.green : Colors.red,
                        child: Text('${index + 1}', style: const TextStyle(color: Colors.white)),
                      ),
                      title: Text(
                        student.name,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
                      ),
                      trailing: Obx(() => Switch(
                        value: student.isPresent.value,
                        activeColor: Colors.green,
                        inactiveThumbColor: Colors.red,
                        onChanged: (value) => student.isPresent.value = value,
                      )),
                    ),
                  ),
                );
              },
            )),
          ),

          const SizedBox(height: 70),
        ],
      ),


      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Get.defaultDialog(
            titlePadding: const EdgeInsets.only(top: 20),
            contentPadding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
            radius: 25,
            backgroundColor: Colors.white,
            title: "Submit Attendance",
            titleStyle: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.blue[800],
              letterSpacing: 0.3,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.2),
                        blurRadius: 15,
                        spreadRadius: 5,
                      )
                    ],
                  ),
                  padding: const EdgeInsets.all(18),
                  child: const Icon(Icons.info_outline_rounded, size: 50, color: Colors.orange),
                ),
                const SizedBox(height: 20),

                const Text(
                  "Are you sure you want to submit today's attendance?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.5,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.cancel, color: Colors.white),
                      label: const Text("Cancel",style: TextStyle(color: Colors.white),),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[600],
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 6,
                        shadowColor: Colors.grey[400],
                      ),
                    ),

                    ElevatedButton.icon(
                      onPressed: () async {
                        try {
                          await controller.saveAttendance();
                          print("Attendance saved. Closing dialog...");
                          Navigator.of(context, rootNavigator: true).pop();
                          controller.loadStudentsForBatch(widget.batchId);

                        } catch (e) {
                          if (Get.isDialogOpen ?? false) Get.back();
                          Get.snackbar(
                            'Error',
                            'Failed to save attendance. Please try again.',
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                        }
                      },


                      icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
                      label: const Text("Submit",style: TextStyle(color: Colors.white),),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[800],
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 6,
                        shadowColor: Colors.blueAccent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        icon: const Icon(Icons.send_rounded, color: Colors.white),
        label: const Text(
          "Submit",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
            letterSpacing: 0.8,
          ),
        ),
        backgroundColor: Colors.blue[800],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 8,
      ),


    );
  }

  /// Header showing present/absent counts
  Widget _buildStatusHeader() {
    return Obx(() {
      final filtered = controller.filteredStudents;

      int presentCount = filtered.where((s) => s.isPresent.value).length;
      int absentCount = filtered.length - presentCount;

      // int presentCount = controller.students.where((s) => s.isPresent.value).length;
      // int absentCount = controller.students.length - presentCount;

      return Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Present: $presentCount',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.green)),
            Text('Absent: $absentCount',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.red)),
          ],
        ),
      );
    });
  }

  /// Search field to filter students
  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: TextField(
        onChanged: (value) => controller.searchQuery.value = value,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          hintText: 'Search student...',
          hintStyle: const TextStyle(color: Colors.grey),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

