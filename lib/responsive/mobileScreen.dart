import 'package:flutter/material.dart';
import 'package:instagram/screens/AddPostScreen/AddPostScreen.dart';
import 'package:instagram/screens/home/home_screen.dart';
import 'package:instagram/screens/notification/notification.dart';
import 'package:instagram/screens/profile/profile_screen.dart';
import 'package:instagram/screens/search/search_screen.dart';
import 'package:instagram/utils/colors.dart';

class Mobilescreenlayout extends StatefulWidget {
  const Mobilescreenlayout({super.key});

  @override
  State<Mobilescreenlayout> createState() => _MobilescreenlayoutState();
}

class _MobilescreenlayoutState extends State<Mobilescreenlayout> {
  int _page = 0;
  late PageController pageController;

  @override
  void initState() {
    // TODO: implement initState
    pageController = PageController();
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    pageController.dispose();
    super.dispose();
  }

  void navigationTapped(int page) {
    pageController.jumpToPage(page);
  }

  void onPagechanged(int page) {
    setState(() {
      _page = page;
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_page != 0) {
          setState(() {
            _page = 0;
            pageController.jumpToPage(0);
          });
          return false; // don't pop the app
        }
        return true; // allow default back if already on home
      },
      child: Scaffold(
        body: PageView(
          onPageChanged: onPagechanged,
          controller: pageController,
          physics: NeverScrollableScrollPhysics(),
          children: [
            HomeScreen(),
            SearchScreen(),
            Addpostscreen(
              onCancel: () {
                setState(() {
                  _page = 0;
                  pageController.jumpToPage(_page);
                });
              },
            ),
      NotificationSCreen()  ,     
   ProfileScreen(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: mobileBackGroundColor,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              label: 'Home',
              icon: Icon(
                Icons.home,
                color: _page == 0 ? primaryColor : secondaryColor,
              ),
            ),
            BottomNavigationBarItem(
              label: 'Search',
              icon: Icon(
                Icons.search,
                color: _page == 1 ? primaryColor : secondaryColor,
              ),
            ),
            BottomNavigationBarItem(
              label: 'Add Post',
              icon: Icon(
                Icons.add_circle,
                color: _page == 2 ? primaryColor : secondaryColor,
              ),
            ),
            BottomNavigationBarItem(
              label: 'Notification',
              icon: Icon(
                Icons.favorite,
                color: _page == 3 ? primaryColor : secondaryColor,
              ),
            ),
            BottomNavigationBarItem(
              label: 'Profile',
              icon: Icon(
                Icons.person,
                color: _page == 4 ? primaryColor : secondaryColor,
              ),
            ),
          ],
          onTap: navigationTapped,
        ),
      ),
    );
  }
}
