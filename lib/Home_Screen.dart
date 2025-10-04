
import 'package:flutter/material.dart';
import 'package:fskado/Widget/attendencts.dart';
import 'package:fskado/Widget/syllabus_s.dart';
import 'package:get/get.dart';
import 'Widget/AppDrawer.dart';

class HomeScreen extends StatefulWidget {
  final title;
  const HomeScreen({super.key, required this.title});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.blue[900],
        title: Text("${widget.title} Home",style:
        const TextStyle(color: Colors.white,fontWeight: FontWeight.w600,fontSize: 20),),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      drawer:const AppDrawer(),


      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue[200]!, Colors.red[200]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )

        ),
        child: GridView(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),
          children: [

            _buildCard(context, 'Syllabus', 'Course materials', Icons.book, Colors.blue, () {
              Get.to(()=> const SyllabusPanel());
            }),

            _buildCard(context, 'Guest', 'Manage visitors', Icons.person_add, Colors.green, () {
              Get.to(()=> AttendanceScreen());
            }),
            _buildCard(context, 'Reports', 'View performance', Icons.report, Colors.orange, () {

            }),
            _buildCard(context, 'Events', 'Upcoming activities', Icons.event, Colors.purple, () {}),
            _buildCard(context, 'Notice Board', 'Latest updates', Icons.notifications, Colors.red, () {}),
             _buildCard(context, 'Profile', 'Your account', Icons.person, Colors.teal, () {}),
            _buildCard(context, 'Student Details', 'Raised issues', Icons.school, Colors.indigo, () {}),


          ],
        ),
      ),


    );
  }


  /// ////////////////////////////////////////////////////////////////////////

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
