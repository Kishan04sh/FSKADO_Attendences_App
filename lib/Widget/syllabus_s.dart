// import 'package:flutter/material.dart';
//
// class SyllabusPanel extends StatefulWidget {
//   const SyllabusPanel({super.key});
//
//   @override
//   _SyllabusPanelState createState() => _SyllabusPanelState();
// }
//
// class _SyllabusPanelState extends State<SyllabusPanel> {
//   List<Map<String, dynamic>> syllabusList = [
//     {'title': '11th Kyu White Belt Syllabus', 'color': Colors.grey[200]},
//     {'title': '10th Kyu Yellow Belt Syllabus', 'color': Colors.yellow},
//     {'title': '9th Kyu Orange Belt Syllabus', 'color': Colors.orange},
//     {'title': '8th Kyu Green Belt Syllabus', 'color': Colors.green},
//     {'title': '7th Kyu Blue Syllabus', 'color': Colors.blue},
//     {'title': '6th Kyu Purple Syllabus', 'color': Colors.purple},
//     {'title': '3th Kyu Brown Syllabus', 'color': Colors.brown[600]},
//     {'title': '2th Kyu Brown Syllabus', 'color': Colors.brown[700]},
//     {'title': '1rd Kyu Brown Syllabus', 'color': Colors.brown[800]},
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Student's Panel", style:
//         TextStyle(color: Colors.white,fontWeight: FontWeight.w600,fontSize: 20),),
//         iconTheme: const IconThemeData(color: Colors.white),
//         backgroundColor: Colors.blue[900],
//       ),
//
//
//       body: ListView.builder(
//         padding: const EdgeInsets.all(8.0),
//         itemCount: syllabusList.length,
//         itemBuilder: (context, index) {
//           return Card(
//             margin: const EdgeInsets.symmetric(vertical: 5),
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//             elevation: 3,
//             color: syllabusList[index]['color'],
//             child: ExpansionTile(
//               iconColor: Colors.white,
//               collapsedIconColor: Colors.white,
//               title: Row(
//                 children: [
//                   const Icon(Icons.assignment, color: Colors.white, size: 30),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: Text(
//                       syllabusList[index]['title'],
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 16,
//                         color: Colors.black,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.all(10.0),
//                   child: Text(
//                     "Details of ${syllabusList[index]['title']} go here...",
//                     style: const TextStyle(color: Colors.white, fontSize: 14),
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class SyllabusPanel extends StatefulWidget {
  const SyllabusPanel({super.key});

  @override
  _SyllabusPanelState createState() => _SyllabusPanelState();
}

class _SyllabusPanelState extends State<SyllabusPanel> {
  List<Map<String, dynamic>> syllabusList = [
    {'title': '11th Kyu White Belt Syllabus', 'color': Colors.grey[200], 'filePath': ''},
    {'title': '10th Kyu Yellow Belt Syllabus', 'color': Colors.yellow, 'filePath': ''},
    {'title': '9th Kyu Orange Belt Syllabus', 'color': Colors.orange, 'filePath': ''},
    {'title': '8th Kyu Green Belt Syllabus', 'color': Colors.green, 'filePath': ''},
    {'title': '7th Kyu Blue Syllabus', 'color': Colors.blue, 'filePath': ''},
    {'title': '6th Kyu Purple Syllabus', 'color': Colors.purple, 'filePath': ''},
    {'title': '3rd Kyu Brown Syllabus', 'color': Colors.brown[600], 'filePath': ''},
    {'title': '2nd Kyu Brown Syllabus', 'color': Colors.brown[700], 'filePath': ''},
    {'title': '1st Kyu Brown Syllabus', 'color': Colors.brown[800], 'filePath': ''},
  ];

  /// Pick a syllabus file and save it to app's directory
  Future<void> pickAndSaveFile(int index) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null) {
      File file = File(result.files.single.path!);
      Directory appDir = await getApplicationDocumentsDirectory();
      String newPath = "${appDir.path}/${result.files.single.name}";

      await file.copy(newPath);

      setState(() {
        syllabusList[index]['filePath'] = newPath;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("File saved at: $newPath"), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("File selection cancelled"), backgroundColor: Colors.red),
      );
    }
  }

  /// Open the saved syllabus file
  void openFile(int index) {
    if (syllabusList[index]['filePath'].isNotEmpty) {
      OpenFile.open(syllabusList[index]['filePath']);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No file available"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student's Panel", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 20)),
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.blue[900],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: syllabusList.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 3,
            color: syllabusList[index]['color'],
            child: ExpansionTile(
              iconColor: Colors.white,
              collapsedIconColor: Colors.white,
              title: Row(
                children: [
                  const Icon(Icons.assignment, color: Colors.white, size: 30),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      syllabusList[index]['title'],
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
                    ),
                  ),
                ],
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    children: [
                      Text(
                        "Details of ${syllabusList[index]['title']} go here...",
                        style: TextStyle(color: Colors.grey[900]!, fontSize: 14),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => pickAndSaveFile(index),
                            icon: const Icon(Icons.upload_file),
                            label: const Text("Save File",style: TextStyle(fontSize: 14,fontWeight: FontWeight.w600),),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5)
                            )),
                          ),


                          // Open File Button
                          ElevatedButton.icon(
                            onPressed: () => openFile(index),
                            icon: const Icon(Icons.open_in_new),
                            label: const Text("Open File",style: TextStyle(fontWeight: FontWeight.w600,fontSize: 14),),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5)
                              )),
                          ),
                        ],
                      )
                      // Save File Button

                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
