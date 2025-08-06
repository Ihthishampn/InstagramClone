import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:instagram/providers/user_provider.dart';
import 'package:instagram/resources/auth_methods.dart';
import 'package:instagram/resources/posts_methods.dart';
import 'package:instagram/responsive/mobileScreen.dart';
import 'package:instagram/utils/colors.dart';
import 'package:instagram/utils/utils.dart';
import 'package:provider/provider.dart';

class Addpostscreen extends StatefulWidget {
  final VoidCallback onCancel;
  const Addpostscreen({super.key, required this.onCancel});

  @override
  State<Addpostscreen> createState() => _AddpostscreenState();
}

class _AddpostscreenState extends State<Addpostscreen> {
  bool isLoading = false;
  final TextEditingController captionController = TextEditingController();
  bool isFirstTime = true;
  var _image;

  void addPost(String uid, String username, String profImg) async {
    setState(() {
      isLoading = true;
    });
    try {
      print('Starting post upload...');
      String res = await PostsMethods().uplodPost(
        captionController.text,
        _image,
        uid,
        username,
        profImg,
      );
      if (res == 'success') {

        showSnackBar('Post is uploded...', context);
        Navigator.pushReplacement(
  context,
  MaterialPageRoute(builder: (context) => const Mobilescreenlayout()),
);
      } else {
        showSnackBar(res, context);
        Navigator.pushReplacement(
  context,
  MaterialPageRoute(builder: (context) => const Mobilescreenlayout()),
);
      }
    } catch (e) {
      showSnackBar(e.toString(), context);
      Navigator.pushReplacement(
  context,
  MaterialPageRoute(builder: (context) => const Mobilescreenlayout()),
);
    }
    setState(() {
      isLoading = false;
    });
  }

  
selectImage() async {
  Uint8List? im;

  if (kIsWeb) {
    // Web compatible image picking
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      im = await pickedFile.readAsBytes();
    }
  } else {
    // Mobile/desktop
    im = await pickImage(ImageSource.gallery);
  }

  if (im != null) {
    setState(() {
      _image = im;
    });
  } else {
    if (isFirstTime) {
      widget.onCancel(); // only pop on first time
    }
  }
  isFirstTime = false;
}

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      selectImage();
    });
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    captionController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Uploading your post...',
              style: TextStyle(
                fontSize: 18,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: 300,
              child: const LinearProgressIndicator(
                color: Colors.blue,
                backgroundColor: Colors.white24,
                minHeight: 5,
              ),
            ),
          ],
        ),
      )
        : Scaffold(
          appBar: AppBar(
            backgroundColor: mobileBackGroundColor,
            actions: [
             
              TextButton(
                onPressed: () {
                  final user =
                      Provider.of<UserProvider>(
                        context,
                        listen: false,
                      ).getUser!;
                  addPost(user.uid, user.username, user.photoUrl);
                  captionController.clear();
                  setState(() {
                    _image = null;
                  });
                },
                child: Text(
                  'Post',
                  style: TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
              ),
            ],
            title: Text(
              'New Post',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28),
            ),
          ),
          backgroundColor: mobileBackGroundColor,
          body:
              _image != null
                  ? SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: Image.memory(_image, fit: BoxFit.fitHeight),
                        ),
                        SizedBox(height: 7),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: TextField(
                                controller: captionController,
                                decoration: InputDecoration(
                                  hintText: 'Write a caption...',
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                ),
                                maxLines: 1,
                              ),
                            ),

                            TextButton(
                              onPressed: () {
                                selectImage();
                              },
                              child: Text(
                                'Change Image',
                                style: TextStyle(
                                  color: const Color.fromARGB(
                                    255,
                                    108,
                                    125,
                                    139,
                                  ),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                  : Center(child: CircularProgressIndicator()),
        );
  }
}
