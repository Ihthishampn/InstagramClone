import 'package:flutter/material.dart';
import 'package:instagram/utils/colors.dart';

class NotificationSCreen extends StatefulWidget {
  const NotificationSCreen({super.key});

  @override
  State<NotificationSCreen> createState() => _NotificationSCreenState();
}

class _NotificationSCreenState extends State<NotificationSCreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Notification'),backgroundColor: mobileBackGroundColor,),
      body: Center(child: Text('you have no notification yet..'),),);
  }
}