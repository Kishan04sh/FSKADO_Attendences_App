import 'package:flutter/material.dart';
import 'package:fskado/Screen/AttendancesByBatchId.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../Utility/AppSnackbar.dart';
import '../Widget/Filesystem.dart';
import '../Widget/GetMonthListScreen.dart';
import 'InActiveStudentList.dart';


class BatchDetailScreen extends StatelessWidget {
  final String batchId;
  final String batchName;

  const BatchDetailScreen({super.key, required this.batchId, required this.batchName});

  @override
  Widget build(BuildContext context) {

    final GetStorage box = GetStorage();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue[900],
        title: Text(batchName,style: const
        TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 20)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear,size: 30,),
            tooltip: 'file',
            onPressed: () {
              box.remove('last_saved_attendance_date_$batchId');
              AppSnackbar.show(title: "Cleared", message: "Attendance date cleared for batch $batchId",
                  type:SnackbarType.success );
            },
          ),
        ],
      ),


      body: Container(
        decoration: const BoxDecoration(
        ),
        child: GridView(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),
          children: [


            _buildCard(context, 'Attendance', 'Manage Attendance', Icons.mark_email_read,
                Colors.green, () {
              Get.to(()=> AttendanceByBatchId(batchId:batchId, batchName:batchName));
            }),


            _buildCard(context, 'Attendance Reports', 'View Attendance performance',
                Icons.mark_as_unread,
                Colors.orange, () {
                  Get.to(()=> FileManagerScreen(batchId:batchId, batchName:batchName));
            }),

            _buildCard(context,
                'InActive Student',
                'Deleted student list',
                Icons.person_add_disabled, Colors.indigo, () {
                  Get.to(()=> InActivesStudentList(batchId:batchId, batchName:batchName));
                }),

            _buildCard(context,
                'View Attendance',
                'View Attendance By Months',
                Icons.filter_drama_rounded, Colors.teal, () {
                  Get.to(()=> GetMonthListScreen(batchId:batchId,batchName:batchName));
                }),


          ],
        ),
      ),
    );
  }


  Widget _buildCard(BuildContext context, String title, String subtitle,
      IconData icon, Color iconColor, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(7.0),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 20,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            margin: const EdgeInsets.all(2.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 45.0,
                  child: Icon(icon, size: 55, color: iconColor),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    title,
                    style: TextStyle(
                      color: Colors.red[900],
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(1.0),
                  child: Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}
