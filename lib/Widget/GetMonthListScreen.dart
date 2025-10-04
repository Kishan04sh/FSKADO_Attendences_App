import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Screen/ViewAttendancesScreen.dart';

class GetMonthListScreen extends StatefulWidget {
  final String batchId;
  final String batchName;

  const GetMonthListScreen({super.key, required this.batchId, required this.batchName});

  @override
  State<GetMonthListScreen> createState() => _GetMonthListScreenState();
}

class _GetMonthListScreenState extends State<GetMonthListScreen> {
  late Future<List<String>> _monthFuture;

  @override
  void initState() {
    super.initState();
    _monthFuture = getAvailableMonths();
  }

  Future<List<String>> getAvailableMonths() async {
    final doc = await FirebaseFirestore.instance
        .collection('attendance')
        .doc(widget.batchId)
        .get();

    if (doc.exists) {
      final keys = doc.data()!.keys.toList();
      keys.sort((a, b) => b.compareTo(a));
      return keys;
    } else {
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo.shade900,
        title: Text(
          "Attendance Records ${widget.batchName}",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 2,
      ),
      body: FutureBuilder<List<String>>(
        future: _monthFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                "No attendance months found.",
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }

          final months = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
            itemCount: months.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final month = months[index];

              return Material(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {

                    Get.to(()=> ViewAttendancesScreen(batchId: widget.batchId, monthKey: month,));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month,
                            color: Colors.indigo, size: 26),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            month,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded,
                            size: 18, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
