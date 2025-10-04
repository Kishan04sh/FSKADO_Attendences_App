
import 'package:flutter/material.dart';
import 'package:fskado/Controller/View_Attendances_Controller.dart';
import 'package:get/get.dart';
import '../Utility/DialogHelper.dart';

class ViewAttendancesScreen extends StatefulWidget {
  final String batchId;
  final String monthKey;

  const ViewAttendancesScreen({
    super.key,
    required this.batchId,
    required this.monthKey,
  });

  @override
  State<ViewAttendancesScreen> createState() => _ViewAttendancesScreenState();
}

class _ViewAttendancesScreenState extends State<ViewAttendancesScreen> {
  final ViewAttendancesController controller = Get.put(ViewAttendancesController());

  @override
  void initState() {
    super.initState();
    controller.loadAttendance(widget.batchId, widget.monthKey);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.indigo[900],
        title: Text(
          "Attendance - ${widget.monthKey}",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 20),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 2,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.studentAttendance.isEmpty) {
          return Center(
            child: Text(
              "No attendance data found.",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade800),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(6.0),
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
            elevation: 4,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade100,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.table_chart, color: Colors.indigo),
                      SizedBox(width: 10),
                      Text(
                        "Student Attendance Table",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.indigo),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, thickness: 1),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(Colors.indigo.shade50),
                        columnSpacing: 20,
                        columns: [
                          const DataColumn(label: Text("EID", style: TextStyle(fontWeight: FontWeight.bold))),
                          const DataColumn(label: Text("Name", style: TextStyle(fontWeight: FontWeight.bold))),
                          ...controller.allDates.map((d) => DataColumn(
                            label: Text(d, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          )),
                          const DataColumn(label: Text("T.Present",style: TextStyle(fontWeight: FontWeight.bold))),
                          const DataColumn(label: Text("T.Absent",style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                        rows: controller.studentAttendance.entries.map((entry) {
                          final eid = entry.key;
                          final dateMap = entry.value;
                          final name = controller.studentNames[eid] ?? "";

                          int presentCount = 0;
                          int absentCount = 0;
                          List<String> absentDates = [];

                          for (var d in controller.allDates) {
                            if (dateMap[d] == true) {
                              presentCount++;
                            } else {
                              absentCount++;
                              absentDates.add(d);
                            }
                          }

                          return DataRow(cells: [
                            DataCell(Text(eid, style: const TextStyle(fontWeight: FontWeight.w500))),
                            DataCell(
                              InkWell(
                                onTap: () {
                                  showAttendanceToggleDialog(
                                    context: context,
                                    name: name,
                                    eid: eid,
                                    batchId: widget.batchId,
                                    monthKey: widget.monthKey,
                                    presentCount: presentCount,
                                    absentCount: absentCount,
                                    presentDates: dateMap.entries.where((e) => e.value == true).map((e) => e.key).toList(),
                                    absentDates: dateMap.entries.where((e) => e.value == false).map((e) => e.key).toList(),
                                  );
                                },
                                child: Text(
                                  name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                    color: Colors.blue[900],
                                  ),
                                ),
                              ),
                            ),
                            ...controller.allDates.map((d) {
                              final present = dateMap[d] ?? false;
                              return DataCell(
                                Center(
                                  child: Icon(
                                    present ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                    color: present ? Colors.green : Colors.redAccent,
                                    size: 20,
                                  ),
                                ),
                              );
                            }),
                            DataCell(Center(child: Text("$presentCount", style: const TextStyle(fontWeight: FontWeight.w500,color: Colors.green)))),
                            DataCell(Center(child: Text("$absentCount", style: const TextStyle(fontWeight: FontWeight.w500,color: Colors.red)))),
                          ]);
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}


