import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:instagram/providers/user_provider.dart';
import 'package:instagram/resources/auth_methods.dart';
import 'package:instagram/screens/home/widgets/post_card.dart';
import 'package:instagram/screens/login/widgets/login_screen.dart';
import 'package:instagram/utils/colors.dart';
import 'package:instagram/utils/constants.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mobileBackGroundColor,
      appBar: AppBar(
        backgroundColor: mobileBackGroundColor,
        centerTitle: false,
        title: Image.asset(instagramLogotext, color: primaryColor, width: 128),
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.send_rounded, color: primaryColor),
          ),
        ],
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance
    .collection('posts')
    .orderBy('datePublished', descending: true)
    .snapshots(),
        builder: (
          context,
          AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
        ) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          return NotificationListener<ScrollNotification>(
            onNotification: (scrollNotification) {
              // You can add scroll effects or animations here if needed.
              return false;
            },
            child: ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, index) {
                return PostCard(snap: docs[index]);
              },
            ),
          );
        },
      ),
    );
  }
}
