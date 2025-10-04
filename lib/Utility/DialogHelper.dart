import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../Controller/View_Attendances_Controller.dart';

class DialogHelper {
  static Future<void> showConfirmationDialog({
    String title = 'Are you sure?',
    String message = 'This action cannot be undone.',
    String confirmText = 'Delete',
    String cancelText = 'Cancel',
    Color confirmColor = Colors.red,
    Color iconBgColor = const Color(0xFFFFF0F0),
    IconData icon = Icons.warning_amber_rounded,
    VoidCallback? onConfirm,
  }) async {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon Section
              CircleAvatar(
                radius: 32,
                backgroundColor: iconBgColor,
                child: Icon(icon, size: 40, color: confirmColor),
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 10),

              // Message
              Text(
                message,
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Cancel Button
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: BorderSide(color: Colors.grey.shade400),
                      ),
                      child: Text(cancelText),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Confirm Button
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Get.back(); // Close the dialog
                        if (onConfirm != null) onConfirm();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: confirmColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: Icon(icon, size: 18,color: Colors.white,),
                      label: Text(confirmText,style: const TextStyle(color: Colors.white,fontSize: 14,fontWeight: FontWeight.w500),),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}




/// *************************************************************


void showAttendanceToggleDialog({
  required BuildContext context,
  required String name,
  required String eid,
  required String batchId,
  required String monthKey,
  required int presentCount,
  required int absentCount,
  required List<String> presentDates,
  required List<String> absentDates,
}) {
  String getWeekDay(String dateStr) {
    try {
      final date = DateFormat('dd-MM-yyyy').parse(dateStr);
      return DateFormat('EEEE').format(date);
    } catch (_) {
      return '';
    }
  }

  showDialog(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (context, setState) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          child: DefaultTabController(
            length: 2,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                const Icon(Icons.info_outline, size: 40, color: Colors.indigo),
                const SizedBox(height: 10),
                Text(
                  name,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
                ),
                const SizedBox(height: 4),
                Text("EID: $eid", style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatusItem(Icons.check_circle, "Present", presentDates.length.toString(), Colors.green),
                      _buildStatusItem(Icons.cancel, "Absent", absentDates.length.toString(), Colors.redAccent),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                const TabBar(
                  tabs: [
                    Tab(text: "Present", icon: Icon(Icons.event_available, color: Colors.green)),
                    Tab(text: "Absent", icon: Icon(Icons.event_busy, color: Colors.redAccent)),
                  ],
                  indicatorColor: Colors.indigo,
                ),

                SizedBox(
                  height: 250,
                  child: TabBarView(
                    children: [
                      // PRESENT TAB
                      presentDates.isEmpty
                          ? Center(child: Text("No present dates",style:TextStyle(color: Colors.grey[900]!,fontSize: 13,fontWeight: FontWeight.w500)))
                          : ListView.builder(
                        itemCount: presentDates.length,
                        itemBuilder: (_, i) {
                          final date = presentDates[i];
                          return ListTile(
                            leading: const Icon(Icons.event_available, color: Colors.green),
                            title: Text(date, style: const TextStyle(fontWeight: FontWeight.w500)),
                            subtitle: Text(getWeekDay(date)),
                            trailing: IconButton(
                              icon: const Icon(Icons.cancel, color: Colors.redAccent),
                              tooltip: "Mark as Absent",
                              onPressed: () {
                                DialogHelper.showConfirmationDialog(
                                  title: "Mark as Absent?",
                                  message: "Mark $date as absent for $name?",
                                  confirmColor: Colors.red,
                                  confirmText: "Yes",
                                  cancelText: "No",
                                  icon: Icons.cancel,
                                  iconBgColor: Colors.red.shade50,
                                  onConfirm: () async {
                                    final controller = Get.find<ViewAttendancesController>();
                                    await controller.markSinglePresentAsAbsent(batchId, monthKey, eid, date);

                                    // Update lists
                                    setState(() {
                                      presentDates.remove(date);
                                      absentDates.add(date);
                                    });
                                  },
                                );
                              },
                            ),
                          );
                        },
                      ),

                      // ABSENT TAB
                      absentDates.isEmpty
                          ? Center(child: Text("No absent dates",style:TextStyle(color: Colors.grey[900]!,fontSize: 13,fontWeight: FontWeight.w500)))
                          : ListView.builder(
                        itemCount: absentDates.length,
                        itemBuilder: (_, i) {
                          final date = absentDates[i];
                          return ListTile(
                            leading: const Icon(Icons.event_busy, color: Colors.redAccent),
                            title: Text(date, style: const TextStyle(fontWeight: FontWeight.w500)),
                            subtitle: Text(getWeekDay(date)),
                            trailing: IconButton(
                              icon: const Icon(Icons.check_circle, color: Colors.green),
                              tooltip: "Mark as Present",
                              onPressed: () {
                                DialogHelper.showConfirmationDialog(
                                  title: "Mark as Present?",
                                  message: "Mark $date as present for $name?",
                                  confirmColor: Colors.green,
                                  confirmText: "Yes",
                                  cancelText: "No",
                                  icon: Icons.check_circle,
                                  iconBgColor: Colors.green.shade50,
                                  onConfirm: () async {
                                    final controller = Get.find<ViewAttendancesController>();
                                    await controller.markSingleAbsentAsPresent(batchId, monthKey, eid, date);

                                    // Update lists
                                    setState(() {
                                      absentDates.remove(date);
                                      presentDates.add(date);
                                    });
                                  },
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      label: const Text("Close"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    ),
  );
}




/// ////////////////////////////////////////////////////////////////////////

//
// void showAbsentDetailsDialog({
//   required BuildContext context,
//   required String name,
//   required String eid,
//   required String batchId,
//   required String monthKey,
//   required int presentCount,
//   required int absentCount,
//   required List<String> absentDates,
// }) {
//   String getWeekDay(String dateStr) {
//     try {
//       final date = DateFormat('dd-MM-yyyy').parse(dateStr);
//       return DateFormat('EEEE').format(date);
//     } catch (_) {
//       return '';
//     }
//   }
//
//   showDialog(
//     context: context,
//     builder: (_) => StatefulBuilder(
//       builder: (context, setState) => Dialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         backgroundColor: Colors.white,
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Icon(Icons.info_outline, size: 40, color: Colors.indigo),
//               const SizedBox(height: 10),
//
//               Text(
//                 name,
//                 style: const TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.indigo,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 "EID: $eid",
//                 style: TextStyle(
//                   fontSize: 14,
//                   color: Colors.grey.shade700,
//                 ),
//               ),
//
//               const SizedBox(height: 16),
//
//               Container(
//                 padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//                 decoration: BoxDecoration(
//                   color: Colors.indigo.shade50,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     _buildStatusItem(Icons.check_circle_rounded, "Present", presentCount.toString(), Colors.green),
//                     _buildStatusItem(Icons.cancel_rounded, "Absent", absentCount.toString(), Colors.redAccent),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 16),
//
//               Align(
//                 alignment: Alignment.centerLeft,
//                 child: Text(
//                   "Absent Dates",
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.grey.shade800,
//                   ),
//                 ),
//               ),
//
//               const SizedBox(height: 8),
//               Container(
//                 height: 220,
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade100,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: absentDates.isEmpty
//                     ? const Center(child: Text("No absent dates."))
//                     : ListView.separated(
//                   itemCount: absentDates.length,
//                   separatorBuilder: (_, __) => const Divider(height: 1),
//                   itemBuilder: (_, i) {
//                     final date = absentDates[i];
//                     return ListTile(
//                       leading: const Icon(Icons.event_busy, color: Colors.redAccent),
//                       title: Text(date, style: const TextStyle(fontWeight: FontWeight.w500)),
//                       subtitle: Text(getWeekDay(date)),
//                       trailing: IconButton(
//                         icon: const Icon(Icons.check_circle, color: Colors.green),
//                         tooltip: "Mark as Present",
//                         onPressed: () {
//                           DialogHelper.showConfirmationDialog(
//                             title: "Mark as Present?",
//                             message: "Do you want to mark $date as present for $name?",
//                             confirmText: "Yes",
//                             cancelText: "No",
//                             confirmColor: Colors.green,
//                             icon: Icons.check_circle,
//                             iconBgColor: Colors.green.shade50,
//                             onConfirm: () async {
//                               final controller = Get.find<ViewAttendancesController>();
//                               print("batchId: $batchId  monthKey: $monthKey eid:$eid  date:$date");
//                               await controller.markSingleAbsentAsPresent(batchId, monthKey, eid, date);
//
//                               // Update local UI
//                               setState(() {
//                                 absentDates.remove(date);
//                                 presentCount++;
//                                 absentCount--;
//                               });
//                             },
//                           );
//                         },
//                       ),
//                     );
//                   },
//                 ),
//               ),
//
//               const SizedBox(height: 20),
//
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton.icon(
//                   onPressed: () => Navigator.pop(context),
//                   icon: const Icon(Icons.close),
//                   label: const Text("Close"),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red.shade600,
//                     foregroundColor: Colors.white,
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                     textStyle: const TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                 ),
//               )
//             ],
//           ),
//         ),
//       ),
//     ),
//   );
// }


Widget _buildStatusItem(IconData icon, String label, String count, Color color) {
  return Row(
  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      Icon(icon, color: color, size: 28),
      const SizedBox(width: 5,),
      Text(
        "$label: $count",
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}