import 'package:get/get.dart';


class Student {
  final String eid;
  final String name;
  RxBool isPresent;
  RxBool isActive;

  Student({
    required this.eid,
    required this.name,
    bool isPresent = true,
    bool isActive = true,
  })  : isPresent = isPresent.obs,
        isActive = isActive.obs;

  Map<String, dynamic> toJson() => {
    'eid': eid,
    'name': name,
    'isPresent': isPresent.value,
    'isActive': isActive.value,
  };

  factory Student.fromJson(Map<String, dynamic> json) => Student(
    eid: json['eid'] ?? '',
    name: json['name'],
    isPresent: json['isPresent'] ?? true,
    isActive: json['isActive'] ?? true,
  );
}


/// *****************************************************



/*

class Student {
  final String eid;
  final String name;
  RxBool isPresent;
  RxBool isActive;

  Student({
    required this.eid,
    required this.name,
    bool isPresent = true,
    bool isActive = true,
  })  : isPresent = isPresent.obs,
        isActive = isActive.obs;

  Map<String, dynamic> toJson() => {
    'eid': eid,
    'name': name,
    'isPresent': isPresent.value,
    'isActive': isActive.value,
  };

  factory Student.fromJson(Map<String, dynamic> json) => Student(
    eid: json['eid'] ?? '',
    name: json['name'],
    isPresent: json['isPresent'] ?? true,
    isActive: json['isActive'] ?? true,
  );
}



/// ***********************************************************************/
