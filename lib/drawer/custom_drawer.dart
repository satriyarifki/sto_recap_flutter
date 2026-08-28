import 'package:flutter/material.dart';

class CustomDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.black87,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset('assets/img/icon-maj.png', width: 80),
                SizedBox(height: 10),
                Text("PT Mekar Armada Jaya",
                    style: TextStyle(color: Colors.white, fontSize: 18)),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.summarize),
            title: Text("Preparation"),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
          ListTile(
            leading: Icon(Icons.qr_code_scanner),
            title: Text("Scan TAG"),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/scan');
            },
          ),
          ListTile(
            leading: Icon(Icons.history),
            title: Text("History"),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/history');
            },
          ),
        ],
      ),
    );
  }
}
