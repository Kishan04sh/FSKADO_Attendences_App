
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../Utility/AppSnackbar.dart';


class ViewAttendancesController extends GetxController{

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  var isLoading = false.obs;
  var allDates = <String>[].obs;
  var studentNames = <String, String>{}.obs;
  var studentAttendance = <String, Map<String, bool>>{}.obs;

  Future<void> loadAttendance(String batchId, String monthKey) async {
    isLoading.value = true;

    try {
      final doc = await firestore.collection('attendance').doc(batchId).get();

      if (doc.exists && doc.data()!.containsKey(monthKey)) {
        final monthData = Map<String, dynamic>.from(doc.data()![monthKey]);
        allDates.value = monthData.keys.toList()..sort();

        Map<String, Map<String, bool>> attendanceMap = {};
        Map<String, String> namesMap = {};

        for (String date in allDates) {
          List<dynamic> dailyList = monthData[date];
          for (var entry in dailyList) {
            final eid = entry['eid'];
            final name = entry['name'];
            final isPresent = entry['isPresent'] ?? false;

            namesMap[eid] = name;
            attendanceMap.putIfAbsent(eid, () => {});
            attendanceMap[eid]![date] = isPresent;
          }
        }

        studentNames.value = namesMap;
        studentAttendance.value = attendanceMap;
      }
    } catch (e) {
      AppSnackbar.show(title: "Error", message: e.toString(), type:SnackbarType.error );
    }

    isLoading.value = false;
  }

 /// //////////////////////////////////////////////////////////////////////////

  Future<void> markSingleAbsentAsPresent(String batchId, String monthKey, String eid, String date) async {
    try {
      final docRef = firestore.collection('attendance').doc(batchId);
      final snapshot = await docRef.get();

      if (!snapshot.exists || !snapshot.data()!.containsKey(monthKey)) {
        AppSnackbar.show(title: "Error", message: "Attendance data not found", type: SnackbarType.error);
        return;
      }

      final monthData = Map<String, dynamic>.from(snapshot.data()![monthKey]);
      List<dynamic> dayList = List.from(monthData[date]);

      for (int i = 0; i < dayList.length; i++) {
        if (dayList[i]['eid'] == eid) {
          dayList[i]['isPresent'] = true;
        }
      }

      monthData[date] = dayList;
      await docRef.update({monthKey: monthData});

      // Local state update
      final current = studentAttendance[eid];
      if (current != null) {
        current[date] = true;
        studentAttendance[eid] = Map<String, bool>.from(current);
        studentAttendance.refresh();
      }

      AppSnackbar.show(
        title: "Updated",
        message: "$date marked as present for $eid",
        type: SnackbarType.success,
      );
    } catch (e) {
      AppSnackbar.show(title: "Error", message: e.toString(), type: SnackbarType.error);
    }
  }



  /// *****************************************************************
  Future<void> markSinglePresentAsAbsent(String batchId, String monthKey, String eid, String date) async {
    try {
      final docRef = firestore.collection('attendance').doc(batchId);
      final snapshot = await docRef.get();

      if (!snapshot.exists || !snapshot.data()!.containsKey(monthKey)) {
        AppSnackbar.show(title: "Error", message: "Attendance data not found", type: SnackbarType.error);
        return;
      }

      final monthData = Map<String, dynamic>.from(snapshot.data()![monthKey]);
      List<dynamic> dayList = List.from(monthData[date]);
      for (var i = 0; i < dayList.length; i++) {
        if (dayList[i]['eid'] == eid) {
          dayList[i]['isPresent'] = false;
        }
      }
      monthData[date] = dayList;

      await docRef.update({monthKey: monthData});

      // Local State Update
      final current = studentAttendance[eid];
      if (current != null) {
        current[date] = false;
        studentAttendance[eid] = Map<String, bool>.from(current);
        studentAttendance.refresh();
      }

      AppSnackbar.show(title: "Updated", message: "Marked $date as absent for $eid", type: SnackbarType.success);
    } catch (e) {
      AppSnackbar.show(title: "Error", message: e.toString(), type: SnackbarType.error);
    }
  }




}