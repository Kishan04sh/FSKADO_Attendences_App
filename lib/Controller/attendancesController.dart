
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fskado/Utility/AppSnackbar.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import '../Modal/Student_Model.dart';




class AttendanceController extends GetxController {
  final box = GetStorage();
  var students = <Student>[].obs;
  var searchQuery = ''.obs;
  var batchId = ''.obs;
  var batchName = ''.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      requestStoragePermission();
      syncAllMonthsFromFirestoreToLocal();
      loadStudentsForBatch(batchId.value);
    });
  }


  /// Call this when batch changes
  void loadStudentsForBatch(String batchId) {
    print("load batchId  $batchId");

    loadStudentsFromFirestore(batchId);

    // Firestore fail hone par local storage se load karo
    String? savedData = box.read('students_$batchId');
    if (savedData != null) {
      print("Data found, decoding...");
      List<dynamic> jsonList = jsonDecode(savedData);
      students.assignAll(jsonList.map((json) => Student.fromJson(json)).toList());
    } else {
      print("No saved data for batchId: $batchId");
      students.clear(); // No data yet
    }
  }


/// *********************************************
  void _saveStudents() {
    if (batchId.value.isNotEmpty) {
      print("save batchId  ${batchId.value}");
      print("Students count: ${students.length}");
      box.write(
        'students_${batchId.value}',
        jsonEncode(students.map((s) => s.toJson()).toList()),
      );

      // Firestore me bhi save karo
      saveStudentsToFirestore();
    }else {
      print("batchId is empty, cannot save students!");
    }
  }

/// ********************************************************

  /// ❌ Inactivate a student - mark as inactive & remove from UI list
  void removeStudent(String eid) {
    final student = students.firstWhereOrNull((s) => s.eid == eid);
    if (student != null) {
      student.isActive.value = false; // 👈 Mark as inactive
      _saveStudents();
      students.refresh();
      AppSnackbar.show(
        title: "Removed",
        message: "${student.name} marked as inactive.",
        type: SnackbarType.info,
      );
    }
  }

  /// ✅ Activate student again
  void activateStudent(String eid) {
    final student = students.firstWhereOrNull((s) => s.eid == eid);
    if (student == null) {
      print("Student not found for eid: $eid");
      return;
    }
    print("Activating student: ${student.name}, isActive before: ${student.isActive.value}");
    student.isActive.value = true;
    student.isPresent.value = true;
    print("isActive after: ${student.isActive.value} isPresent ${student.isPresent.value}");
    _saveStudents();
    students.refresh();
    AppSnackbar.show(
      title: "Activated",
      message: "${student.name} is now active.",
      type: SnackbarType.success,
    );
  }




  /// 🧾 All active students shown in main UI
  List<Student> get filteredStudents => searchQuery.value.isEmpty
      ? students.where((s) => s.isActive.value).toList()
      : students
      .where((s) => s.isActive.value &&
      s.name.toLowerCase().contains(searchQuery.value.toLowerCase()))
      .toList();

  /// 🗑️ All inactive students shown in inactive student screen
  List<Student> get inactiveStudents =>
      students.where((s) => !s.isActive.value).toList();

  /// ******************************************
  Future<void> importFromCSV() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );
    if (result != null) {
      File file = File(result.files.single.path!);
      String fileContent = await file.readAsString();
      List<List<dynamic>> csvTable = const CsvToListConverter().convert(fileContent);


      List<Student> importedStudents = csvTable
          .where((row) => row.length >= 2 && row[0].toString().isNotEmpty && row[1].toString().isNotEmpty)
          .map((row) => Student(
        eid: row[0].toString(),
        name: row[1].toString(),
        isActive: true,
      )).toList();

      if (importedStudents.isNotEmpty) {
        students.assignAll(importedStudents);
        _saveStudents();
        AppSnackbar.show(title: "Success", message: "Student list imported successfully!",
            type:SnackbarType.success );
      } else {
        AppSnackbar.show(title: "Error", message: "No valid data found in CSV file!",
            type:SnackbarType.error );
      }
    }
  }


/// *********************************************************
  void submitAttendance() {
    String date = DateFormat('EEEE, MMM d, yyyy').format(DateTime.now());
    List<String> presentList = [];
    List<String> absentList = [];

    for (int i = 0; i < students.length; i++) {
      final s = students[i];
      bool isPresent = s.isActive.value ? s.isPresent.value : false;

      String status = isPresent ? "✅ Present" : "❌ Absent";
      String entry = "${i + 1}. ${s.name} - $status";

      if (isPresent) {
        presentList.add(entry);
      } else {
        absentList.add(entry);
      }
    }

    String message = "***Today's Attendance ($date):***\n\n"
        "***Present Students:***\n${presentList.join('\n')}\n\n"
        "***Absent Students:***\n${absentList.join('\n')}\n\n"
        "📊 ***Total Present:*** ${presentList.length}\n"
        "📉 ***Total Absent:*** ${absentList.length}";

    _sendMessageOnWhatsApp(message);
  }


  void _sendMessageOnWhatsApp(String message) async {
    Uri uri = Uri.parse("https://wa.me/?text=${Uri.encodeComponent(message)}");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      AppSnackbar.show(title: "Error", message: "Could not open WhatsApp", type:SnackbarType.error );
    }
  }



  Future<void> requestStoragePermission() async {
    if (Platform.isAndroid) {
      if (await Permission.manageExternalStorage.isGranted ||
          await Permission.storage.isGranted) return;

      var status = await Permission.manageExternalStorage.request();
      if (!status.isGranted) {
        AppSnackbar.show(title: "Permission Denied", message: "Storage permission is required",
            type:SnackbarType.error );
      }
    }
  }

  /// *************************************************************


  /// Save students to Firestore under 'batches' collection, doc = batchId
  Future<void> saveStudentsToFirestore() async {
    if (batchId.value.isEmpty) {
      print("batchId is empty, cannot save to Firestore");
      return;
    }
    try {
      final docRef = FirebaseFirestore.instance.collection('batches').doc(batchId.value);

      List<Map<String, dynamic>> studentsJson = students.map((s) => s.toJson()).toList();

      await docRef.set({
        'students': studentsJson,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      print("Students saved to Firestore for batchId: ${batchId.value}");
    } catch (e) {
      print("Error saving students to Firestore: $e");
    }
  }

  /// Load students from Firestore document
  Future<void> loadStudentsFromFirestore(String batchId) async {
    try {
      final docRef = FirebaseFirestore.instance.collection('batches').doc(batchId);
      final docSnap = await docRef.get();

      if (docSnap.exists) {
        final data = docSnap.data();
        if (data != null && data['students'] != null) {
          List<dynamic> studentsList = data['students'];
          students.assignAll(studentsList.map((json) => Student.fromJson(json)).toList());
          students.refresh();
          print("Loaded ${students.length} students from Firestore for batchId: $batchId");

          // Save locally for offline usage
          _saveStudents();
        }
      } else {
        print("No Firestore document found for batchId: $batchId");
      }
    } catch (e) {
      print("Error loading students from Firestore: $e");
    }
  }

/// ************************************************************

  Future<bool> isAttendanceAlreadySaved() async {
    final firestore = FirebaseFirestore.instance;
    // const today = "17-06-2025";
    // const monthKey = "June-2025";
    final String today = DateFormat('dd-MM-yyyy').format(DateTime.now());
    final String monthKey = DateFormat('MMMM-yyyy').format(DateTime.now());

    final batchDocRef = firestore.collection('attendance').doc(batchId.value);
    final docSnap = await batchDocRef.get();

    if (docSnap.exists) {
      final data = docSnap.data();
      if (data != null && data.containsKey(monthKey)) {
        final monthMap = Map<String, dynamic>.from(data[monthKey]);
        return monthMap.containsKey(today); // 👈 Already saved
      }
    }
    return false; // 👈 Not saved
  }



  /// *********************************************************************8


  Future<void> saveAttendanceToFirestore() async {
    final firestore = FirebaseFirestore.instance;
    // const today = "17-06-2025";
    // const monthKey = "June-2025";
    final String today = DateFormat('dd-MM-yyyy').format(DateTime.now());
    final String monthKey = DateFormat('MMMM-yyyy').format(DateTime.now());

    final batchDocRef = firestore.collection('attendance').doc(batchId.value);
    final batchSnap = await batchDocRef.get();

    Map<String, dynamic> updateMap = {};

    if (batchSnap.exists) {
      final data = batchSnap.data();

      if (data != null && data.containsKey(monthKey)) {
        final monthMap = Map<String, dynamic>.from(data[monthKey]);

        // Attendance already exists for today
        if (monthMap.containsKey(today)) {
          print("Attendance already saved for today.");
          return;
        }

        // Merge existing monthMap + today's date
        monthMap[today] = students.map((s) => {
          'eid': s.eid,
          'name': s.name,
          'isPresent': s.isActive.value ? s.isPresent.value : false,
        }).toList();

        updateMap[monthKey] = monthMap;
      } else {
        // Month does not exist, create new with today's data
        updateMap[monthKey] = {
          today: students.map((s) => {
            'eid': s.eid,
            'name': s.name,
            'isPresent': s.isActive.value ? s.isPresent.value : false,
          }).toList()
        };
      }
    } else {
      // Batch document does not exist, create new
      updateMap[monthKey] = {
        today: students.map((s) => {
          'eid': s.eid,
          'name': s.name,
          'isPresent': s.isActive.value ? s.isPresent.value : false,
        }).toList()
      };
    }

    // Save or merge
    await batchDocRef.set(updateMap, SetOptions(merge: true));
    print("Attendance saved successfully for $today in $monthKey.");
  }



/// *************************************************************************

  Future<void> syncAllMonthsFromFirestoreToLocal() async {
    final firestore = FirebaseFirestore.instance;
    final directory = await getExternalStorageDirectory();
    final monthFolderPath = '${directory!.path}/attendance/${batchId.value}';

    final batchDocRef = firestore.collection('attendance').doc(batchId.value);
    final docSnap = await batchDocRef.get();

    if (!docSnap.exists) {
      print("DEBUG: No attendance data found for this batch.");
      return;
    }

    final data = docSnap.data();
    if (data == null || data.isEmpty) {
      print("DEBUG: Attendance data is empty.");
      return;
    }

    for (String monthKey in data.keys) {
      final filePath = '$monthFolderPath/attendance_${monthKey.toUpperCase()}.xlsx';
      final file = File(filePath);

      if (await file.exists()) {
        print("DEBUG: File already exists for $monthKey, skipping...");
        continue;
      }

      final Map<String, dynamic> monthData = Map<String, dynamic>.from(data[monthKey]);

      Excel excel = Excel.createExcel();
      Sheet sheet = excel['Sheet1'];

      // Header Row
      sheet.merge(CellIndex.indexByString("A1"), CellIndex.indexByString("E1"));
      sheet.cell(CellIndex.indexByString("A1"))
        ..value = 'Attendance - Batch Name - ${batchName.value}'
        ..cellStyle = CellStyle(
          bold: true,
          fontSize: 16,
          horizontalAlign: HorizontalAlign.Center,
        );

      // Column Headers
      sheet.appendRow(['SR.NO', 'ID', 'NAME', 'TOTAL P', 'TOTAL A']);
      for (int i = 0; i < 5; i++) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 1)).cellStyle =
            CellStyle(bold: true, horizontalAlign: HorizontalAlign.Center);
      }

      sheet.setColWidth(0, 10);
      sheet.setColWidth(1, 15);
      sheet.setColWidth(2, 40);
      sheet.setColWidth(3, 12);
      sheet.setColWidth(4, 12);

      final List<String> sortedDates = monthData.keys.toList()
        ..sort((a, b) => DateFormat('dd-MM-yyyy').parse(a).compareTo(DateFormat('dd-MM-yyyy').parse(b)));

      for (int i = 0; i < sortedDates.length; i++) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: i + 5, rowIndex: 1))
          ..value = sortedDates[i]
          ..cellStyle = CellStyle(bold: true, horizontalAlign: HorizontalAlign.Center);
        sheet.setColWidth(i + 5, 20);
      }

      Map<String, Map<String, dynamic>> studentMap = {};
      for (var date in sortedDates) {
        final List<dynamic> attendance = monthData[date];
        for (var student in attendance) {
          final eid = student['eid'];
          final name = student['name'];
          final isPresent = student['isPresent'] ?? false;

          if (!studentMap.containsKey(eid)) {
            studentMap[eid] = {'name': name, 'data': <String, bool>{}};
          }
          (studentMap[eid]!['data'] as Map<String, bool>)[date] = isPresent;
        }
      }

      // Prepare daily totals
      Map<String, Map<String, int>> dailyTotals = {};
      for (var date in sortedDates) {
        dailyTotals[date] = {'P': 0, 'A': 0};
      }

      int rowIndex = 2;
      int srNo = 1;
      Map<String, int> totalMap = {'P': 0, 'A': 0};

      studentMap.forEach((eid, value) {
        final name = value['name'];
        final rawData = value['data'] as Map;
        final attendanceData = rawData.map((key, val) =>
            MapEntry(key.toString(), val == true));

        int totalPresent = 0;
        int totalAbsent = 0;

        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex))
          ..value = srNo
          ..cellStyle = CellStyle(horizontalAlign: HorizontalAlign.Center, bold: true);

        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex))
          ..value = eid
          ..cellStyle = CellStyle(horizontalAlign: HorizontalAlign.Center, bold: true);

        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex))
          ..value = name
          ..cellStyle = CellStyle(bold: true, horizontalAlign: HorizontalAlign.Left);

        int colIndex = 5;
        for (var date in sortedDates) {
          final present = attendanceData[date] ?? false;
          final status = present ? 'P' : 'A';
          if (present) {
            totalPresent++;
            dailyTotals[date]!['P'] = dailyTotals[date]!['P']! + 1;
          } else {
            totalAbsent++;
            dailyTotals[date]!['A'] = dailyTotals[date]!['A']! + 1;
          }

          sheet.cell(CellIndex.indexByColumnRow(columnIndex: colIndex, rowIndex: rowIndex))
            ..value = status
            ..cellStyle = CellStyle(
              bold: true,
              fontColorHex: present ? '#008000' : '#FF0000',
              horizontalAlign: HorizontalAlign.Center,
            );
          colIndex++;
        }

        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex))
          ..value = totalPresent
          ..cellStyle = CellStyle(bold: true, horizontalAlign: HorizontalAlign.Center);

        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIndex))
          ..value = totalAbsent
          ..cellStyle = CellStyle(bold: true, horizontalAlign: HorizontalAlign.Center);

        totalMap['P'] = totalMap['P']! + totalPresent;
        totalMap['A'] = totalMap['A']! + totalAbsent;

        rowIndex++;
        srNo++;
      });

      // 🔹 Per-date totals row
      int dailyTotalRowIndex = rowIndex;
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: dailyTotalRowIndex))
        ..value = 'Date-wise Total:'
        ..cellStyle = CellStyle(bold: true, horizontalAlign: HorizontalAlign.Center);

      int colIndex = 5;
      for (var date in sortedDates) {
        final pCount = dailyTotals[date]!['P']!;
        final aCount = dailyTotals[date]!['A']!;
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: colIndex, rowIndex: dailyTotalRowIndex))
          ..value = 'Total: $pCount P || $aCount A'
          ..cellStyle = CellStyle(
            bold: true,
            fontColorHex: '#0000FF',
            horizontalAlign: HorizontalAlign.Center,
          );
        colIndex++;
      }

      final bytes = excel.encode();
      await file.create(recursive: true);
      await file.writeAsBytes(bytes!);
      print("DEBUG: Excel created for $monthKey in formatted style");
    }
  }



  /// ***************************************************************


  Future<void> saveAttendance() async {
    final date = DateFormat('dd-MM-yyyy').format(DateTime.now());
    //const date = "17-06-2025";
    print('DEBUG: Starting saveAttendance for date: $date');

    final lastSavedDate = box.read('last_saved_attendance_date_${batchId.value}');
    print('DEBUG: Last saved attendance date from storage: $lastSavedDate');

    if (await isAttendanceAlreadySaved()) {
      AppSnackbar.show(
        title: "Already Saved",
        message: "Attendance already submitted for today!",
        type: SnackbarType.info,
      );
      return;
    }

    if (lastSavedDate == date) {
      print('DEBUG: Attendance already saved for today, exiting.');
      AppSnackbar.show(
          title: "Already Submitted",
          message: "Attendance already saved for today!",
          type: SnackbarType.info);
      return;
    }

    await requestStoragePermission();
    if (!await Permission.manageExternalStorage.isGranted &&
        !await Permission.storage.isGranted) {
      print('DEBUG: Storage permission not granted, exiting.');
      return;
    }

    final directory = await getExternalStorageDirectory();
    print('DEBUG: External storage directory path: ${directory?.path}');
    //final DateTime testJulyDate = DateTime(2025, 7, 1);
    //final monthName = DateFormat('MMMM').format(testJulyDate);
    final monthName = DateFormat('MMMM-yyyy').format(DateTime.now());
    //final monthName = DateFormat('MMMM').format(DateTime.now());
    final monthFolderPath = '${directory!.path}/attendance/${batchId.value}';
    print('DEBUG: Month folder path: $monthFolderPath');

    final monthDir = Directory(monthFolderPath);
    if (!monthDir.existsSync()) {
      print('DEBUG: Month folder does not exist, creating...');
      monthDir.createSync(recursive: true);
      print('DEBUG: Month folder created.');
    } else {
      print('DEBUG: Month folder already exists.');
    }

    final filePath = '$monthFolderPath/attendance_${monthName.toUpperCase()}.xlsx';
    print('DEBUG: Excel file path: $filePath');

    File file = File(filePath);

    Excel excel;
    Sheet sheet;

    if (file.existsSync()) {
      print('DEBUG: Excel file exists, reading file...');
      final bytes = file.readAsBytesSync();
      excel = Excel.decodeBytes(bytes);
      sheet = excel['Sheet1'];
      print('DEBUG: Excel file loaded, sheet name: Sheet1');
    } else {
      print('DEBUG: Excel file does not exist, creating new Excel file...');
      excel = Excel.createExcel();
      sheet = excel['Sheet1'];

      sheet.merge(CellIndex.indexByString("A1"), CellIndex.indexByString("E1"));
      sheet.cell(CellIndex.indexByString("A1"))
        ..value = 'Attendance - Batch Name - ${batchName.value}'
        ..cellStyle = CellStyle(
          bold: true,
          fontSize: 16,
          horizontalAlign: HorizontalAlign.Center,
        );

      sheet.appendRow(['SR.NO', 'ID', 'NAME', 'TOTAL P', 'TOTAL A']);

      for (int i = 0; i < 5; i++) {
        sheet
            .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 1))
            .cellStyle = CellStyle(bold: true, horizontalAlign: HorizontalAlign.Center);
      }

      sheet.setColWidth(0, 10); // SR.NO
      sheet.setColWidth(1, 15); // ID
      sheet.setColWidth(2, 40); // NAME
      sheet.setColWidth(3, 12); // TOTAL P
      sheet.setColWidth(4, 12); // TOTAL A
      print('DEBUG: New Excel sheet created with headers and styling.');
    }

    // Find or create date column
    int dateColIndex = -1;
    for (int i = 5; i < sheet.maxCols; i++) {
      final val = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 1)).value?.toString();
      if (val == date) {
        dateColIndex = i;
        print('DEBUG: Found existing date column at index $dateColIndex');
        break;
      }
    }

    if (dateColIndex == -1) {
      dateColIndex = sheet.maxCols;
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: dateColIndex, rowIndex: 1))
        ..value = date
        ..cellStyle = CellStyle(bold: true, horizontalAlign: HorizontalAlign.Center);
      sheet.setColWidth(dateColIndex, 20);
      print('DEBUG: Added new date column at index $dateColIndex');
    }

    int presentCount = 0;
    int absentCount = 0;

    for (int i = 0; i < students.length; i++) {
      final student = students[i];
      final rowIndex = i + 2;

      // SR.NO
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex))
        ..value = i + 1
        ..cellStyle = CellStyle(horizontalAlign: HorizontalAlign.Center, bold: true);

      // ID
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex))
        ..value = student.eid
        ..cellStyle = CellStyle(horizontalAlign: HorizontalAlign.Center, bold: true);

      // NAME
      var nameCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex));
      nameCell
        ..value = student.name
        ..cellStyle = CellStyle(
          bold: true,
          horizontalAlign: HorizontalAlign.Left,
        );

      // TOTAL P and A
      final totalPCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex));
      final totalACell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIndex));

      int totalP = int.tryParse(totalPCell.value?.toString() ?? '0') ?? 0;
      int totalA = int.tryParse(totalACell.value?.toString() ?? '0') ?? 0;

      final statusCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: dateColIndex, rowIndex: rowIndex));
      final previousStatus = statusCell.value?.toString();
      final isPresent = student.isActive.value ? student.isPresent.value : false;
      //final isPresent = student.isPresent.value;
      final newStatus = isPresent ? 'P' : 'A';

      if (previousStatus == null) {
        if (isPresent) totalP++;
        else totalA++;
      } else if (previousStatus != newStatus) {
        if (previousStatus == 'P') {
          totalP--;
          totalA++;
        } else {
          totalA--;
          totalP++;
        }
      }

      statusCell
        ..value = newStatus
        ..cellStyle = CellStyle(
          bold: true,
          fontColorHex: isPresent ? '#008000' : '#FF0000',
          horizontalAlign: HorizontalAlign.Center,
        );

      totalPCell
        ..value = totalP
        ..cellStyle = CellStyle(bold: true, horizontalAlign: HorizontalAlign.Center);

      totalACell
        ..value = totalA
        ..cellStyle = CellStyle(bold: true, horizontalAlign: HorizontalAlign.Center);

      if (newStatus == 'P') presentCount++;
      if (newStatus == 'A') absentCount++;

      print('DEBUG: Student ${student.name} (ID: ${student.eid}) attendance marked as $newStatus');
    }



    int totalRowIndex = students.length + 2;
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: dateColIndex, rowIndex: totalRowIndex))
      ..value = 'Total: $presentCount P || $absentCount A'
      ..cellStyle = CellStyle(
        bold: true,
        fontColorHex: '#0000FF',
        horizontalAlign: HorizontalAlign.Center,
      );

    final encoded = excel.encode();
    if (encoded != null) {
      print('DEBUG: Writing Excel data to file...');
      await file.writeAsBytes(encoded);
      print('DEBUG: Excel file saved successfully.');
      box.write('last_saved_attendance_date_${batchId.value}', date);
      print('DEBUG: Updated last saved attendance date in storage.');
      await saveAttendanceToFirestore(); // ✅ Safe to save now
      AppSnackbar.show(title: "Success", message: "Attendance saved for $date",
          type: SnackbarType.success);
    } else {
      print('DEBUG: Excel encode returned null, file not saved.');
    }
  }




}




