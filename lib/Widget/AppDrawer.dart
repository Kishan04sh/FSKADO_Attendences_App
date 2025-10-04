import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../Login_Screen.dart';

class AppDrawer extends StatefulWidget {
   const AppDrawer({super.key});

  @override
  _AppDrawerState createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  // Static Data
  String name = "John Doe";
  String mobile = "+91 9876543210";

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.blue[900]),
            accountName: Text(name, style: const TextStyle(color: Colors.white)),
            accountEmail: Text(mobile, style: const TextStyle(color: Colors.white)),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.black,
              backgroundImage: AssetImage("assets/img/man.png"),
            ),
          ),


          _buildDrawerItem(
            Icons.contacts,
            "Contact Us",
                () => {},
          ),

          _buildDivider(),

          _buildDrawerItem(
            Icons.support_agent,
            "Help & Support",
                () => {},
          ),

          _buildDivider(),

          _buildDrawerItem(
            Icons.settings,
            "Notification Setting",
                () {},
          ),

          _buildDivider(),

          _buildDrawerItem(
            Icons.support,
            "FAQ",
                () => {},
          ),

          _buildDivider(),

          _buildDrawerItem(Icons.logout, "Logout", () => _showLogoutDialog()),

          _buildDivider(),

          _buildFooterLinks(),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.red[900]),
      title: Text(title, style: const TextStyle(color: Colors.black)),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 11, thickness: 0.4, color: Color(0xFF26A69A));
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.blue[900],
        content: const Text('Are you sure you want to exit?',
            style: TextStyle(color: Colors.white)),
        actions: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5))),
                child: Text('No', style: TextStyle(color:Colors.red[900]!,
                    fontSize: 13,fontWeight: FontWeight.w600)),
                onPressed: () => Get.back(),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5))
                ),
                child: const Text('Yes', style: TextStyle(color: Colors.green,fontWeight: FontWeight.w600,fontSize: 13)),
                onPressed: () {
                  Get.offAll(() => LoginScreen());
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooterLinks() {
    return Padding(
      padding: EdgeInsets.only(top: Get.height * 0.24, left: 25),
      child: Row(
        children: [
          _buildCircle(),
          _buildLink("Terms & Condition", "https://mypremises.in/Term_Conditon.html"),
          _buildCircle(),
          _buildLink("Privacy Policy", "https://mypremises.in/Privacy_Policy.html"),
          _buildCircle(),
          _buildLink("Refund Policy", "https://mypremises.in/Refund_policy.html"),
        ],
      ),
    );
  }

  Widget _buildCircle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: CircleAvatar(backgroundColor: Colors.blue[900], radius: 2),
    );
  }

  Widget _buildLink(String text, String url) {
    return InkWell(
      onTap: () => _launchURL(url),
      child: Text(text, style: const TextStyle(fontSize: 10, color: Color(0xffb76502))),
    );
  }

  void _launchURL(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }
}
