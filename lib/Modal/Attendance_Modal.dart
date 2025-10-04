class AttendanceRecord {
  final String date; // Format: YYYY-MM-DD
  final bool isPresent;

  AttendanceRecord({required this.date, required this.isPresent});

  Map<String, dynamic> toMap() {
    return {
      'isPresent': isPresent,
    };
  }

  factory AttendanceRecord.fromMap(String date, Map<String, dynamic> data) {
    return AttendanceRecord(
      date: date,
      isPresent: data['isPresent'] ?? false,
    );
  }
}
