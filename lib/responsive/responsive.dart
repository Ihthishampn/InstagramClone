import 'package:flutter/material.dart';
import 'package:instagram/providers/user_provider.dart';
import 'package:instagram/responsive/mobileScreen.dart';
import 'package:instagram/responsive/webScreen.dart';
import 'package:instagram/utils/dimention.dart';
import 'package:provider/provider.dart';

class ResponsiveLayOuts extends StatefulWidget {
  final Widget webScreenLayOut;
  final Widget mobileScreenLayOut;
  const ResponsiveLayOuts({
    super.key,
    required this.webScreenLayOut,
    required this.mobileScreenLayOut,
  });

  @override
  State<ResponsiveLayOuts> createState() => _ResponsiveLayOutsState();
}

class _ResponsiveLayOutsState extends State<ResponsiveLayOuts> {
  @override
  void initState() {
    
    addData();
    super.initState();
  }

  addData() async {
    UserProvider _userProvider = Provider.of(context, listen: false);

    
     await _userProvider.refreshUser();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > webScreenSize) {
          return widget.webScreenLayOut;
        } else {
          return widget.mobileScreenLayOut;
        }
      },
    );
  }
}
