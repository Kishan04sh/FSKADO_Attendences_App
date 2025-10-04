import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file_plus/open_file_plus.dart';
import 'package:share_plus/share_plus.dart';
import '../Utility/AppSnackbar.dart'; // Add this import

class FileController extends GetxController {
  var fileList = <FileData>[].obs;

  // Load files from external storage
  Future<void> loadFiles(String batchId) async {
    final directory = await getExternalStorageDirectory();
    // final directoryPath = '${directory!.path}/';
    final directoryPath = '${directory!.path}/attendance/$batchId/';
    final dir = Directory(directoryPath);

    if (await dir.exists()) {
      final files = dir.listSync().whereType<File>().toList();
      fileList.clear();

      for (var file in files) {
        if (file.path.endsWith(".xlsx")) {
          fileList.add(FileData(fileName: file.uri.pathSegments.last, filePath: file.path));
        }
      }
    }
  }

  // Open file using external app
  Future<void> openFile(FileData fileData) async {
    final result = await OpenFile.open(fileData.filePath);
    debugPrint("Open result: ${result.message}");
  }

  // Delete file
  Future<void> deleteFile(FileData fileData) async {
    final file = File(fileData.filePath);
    if (await file.exists()) {
      await file.delete();
      fileList.remove(fileData); // Update file list after deletion
      AppSnackbar.show(title: "File Deleted", message: "The file was deleted successfully.",
          type:SnackbarType.error);
    }
  }

  // Share file
  Future<void> shareFile(FileData fileData) async {
    await Share.shareXFiles([XFile(fileData.filePath)], text: 'Sharing ${fileData.fileName}');
  }


}



/// ////////////////////////////////////////////////////////////////////////////////////////

class FileManagerScreen extends StatefulWidget {
  final String batchId;
  final String batchName;
  const FileManagerScreen({super.key, required this.batchId, required this.batchName });

  @override
  State<FileManagerScreen> createState() => _FileManagerScreenState();
}

class _FileManagerScreenState extends State<FileManagerScreen> {
  final FileController controller = Get.put(FileController());
 // final AttendanceController attController = Get.put(AttendanceController());

  @override
  void initState() {
    super.initState();
    controller.loadFiles(widget.batchId);
   // attController.syncAllMonthsFromFirestoreToLocal(widget.batchId);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.blue[900],
        title: Text("File ${widget.batchName}".toUpperCase(),style:
        const TextStyle(color: Colors.white,fontWeight: FontWeight.w600,fontSize: 20),),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(
              icon: const Icon(Icons.refresh,size: 25,),
              onPressed:(){
               // attController.syncAllMonthsFromFirestoreToLocal(widget.batchId);
                controller.loadFiles(widget.batchId);
              }
            ),
          ),
        ],
      ),



      body: Padding(padding: const EdgeInsets.symmetric(horizontal: 10,vertical: 5),
        child: Obx(() {
          if (controller.fileList.isEmpty) {
            return Center(child: Text('No files available.',style: TextStyle(fontSize: 16,fontWeight: FontWeight.w600,
                color: Colors.grey[900]),));
          }

          return ListView.builder(
            itemCount: controller.fileList.length,
            padding: const EdgeInsets.symmetric(horizontal: 0,vertical: 2),
            itemBuilder: (context, index) {
              final fileData = controller.fileList[index];
              return GestureDetector(
                onTap: () => controller.openFile(fileData),
                onLongPress: () => _showDeleteDialog(context, fileData),
                child: Container(
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        spreadRadius: 1,
                        blurRadius: 3,
                        offset: const Offset(2, 3), // Shadow position
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    leading: const Icon(Icons.file_present, color: Colors.blue),
                    title: Text(
                      fileData.fileName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Tap to open | Long press to delete',
                      style: TextStyle(color: Colors.grey),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.share_rounded, color: Colors.blue),
                      onPressed: () => controller.shareFile(fileData),
                    ),

                  ),
                ),
              );
            },
          );

        }),


      ),
    );
  }

  void _showDeleteDialog(BuildContext context, FileData fileData) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.delete_forever_rounded, size: 60, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Are you sure?',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'This will permanently delete:\n"${fileData.fileName}"',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[800],
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () =>  Navigator.of(context, rootNavigator: true).pop(),
                      icon: const Icon(Icons.close, color: Colors.grey),
                      label: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.grey),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        controller.deleteFile(fileData);
                        Navigator.of(context, rootNavigator: true).pop();
                      },
                      icon: const Icon(Icons.delete_rounded, color: Colors.white),
                      label: const Text('Delete', style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}



class FileData {
  final String fileName;
  final String filePath;

  FileData({required this.fileName, required this.filePath});
}

