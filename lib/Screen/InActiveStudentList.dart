
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/attendancesController.dart';
import '../Utility/DialogHelper.dart';

class InActivesStudentList extends StatefulWidget {
  final String batchId;
  final String batchName;
  const InActivesStudentList({super.key, required this.batchId, required this.batchName});

  @override
  State<InActivesStudentList> createState() => _InActivesStudentListState();
}

class _InActivesStudentListState extends State<InActivesStudentList> {
  final AttendanceController attendanceController = Get.put(AttendanceController());

  @override
  void initState() {
    super.initState();
    attendanceController.batchId.value = widget.batchId;
    attendanceController.batchName.value = widget.batchName;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      attendanceController.loadStudentsForBatch(widget.batchId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.blue[900],
        elevation: 4,
        title: Text(
          "Inactive Students - ${widget.batchName}".toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 1.0,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: false,
      ),
      body: Obx(() {
        final inactiveList = attendanceController.inactiveStudents;

        if (inactiveList.isEmpty) {
          return Center(
            child: Text(
              "No Inactive Students Found",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          itemCount: inactiveList.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final student = inactiveList[index];
            return Material(
              elevation: 2,
              shadowColor: Colors.black12,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border(
                    left: BorderSide(
                      color: Colors.red.shade600,
                      width: 6,
                    ),
                  ),
                ),
                child: GestureDetector(
                  onLongPress: (){
                    DialogHelper.showConfirmationDialog(
                      title: student.name,
                      message: "Are you sure you want to activate ${student.name}?",
                      confirmText: "Activate",
                      cancelText: "Cancel",
                      confirmColor: Colors.green,
                      icon: Icons.check_circle,              // Green activation icon
                      iconBgColor: Colors.green.shade50,    // Light green background for icon circle
                      onConfirm: () {
                        attendanceController.activateStudent(student.eid);
                      },
                    );
                  },
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 18),
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.red.shade600,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    title: Text(
                      student.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        letterSpacing: 0.4,
                      ),
                    ),
                    subtitle: Container(
                      margin: const EdgeInsets.only(top: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.block,
                            size: 20,
                            color: Colors.red.shade700,
                          ),
                          const SizedBox(width: 8),

                          Text(
                            "INACTIVE",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.red.shade800,
                              letterSpacing: 1.5,
                            ),
                          ),

                          const SizedBox(width: 10),


                          Text(
                            "EID : ${student.eid}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.blue.shade900,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

