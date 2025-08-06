import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:instagram/resources/auth_methods.dart';
import 'package:instagram/responsive/mobileScreen.dart';
import 'package:instagram/responsive/responsive.dart';
import 'package:instagram/responsive/webScreen.dart';
import 'package:instagram/screens/login/widgets/create_button.dart';
import 'package:instagram/screens/login/widgets/login_screen.dart';
import 'package:instagram/utils/colors.dart';
import 'package:instagram/utils/constants.dart';
import 'package:instagram/utils/utils.dart';
import 'package:instagram/widgets/Custom_textField.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  bool _isLoading = false;
  Uint8List? _image;
  int _currentStep = 0;

  final TextEditingController userNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordNameController = TextEditingController();
  final TextEditingController bioController = TextEditingController();

  void selectImage() async {
    Uint8List im = await pickImage(ImageSource.gallery);
    setState(() {
      _image = im;
    });
  }

  void nextStep() {
    if (_currentStep == 0 && userNameController.text.trim().isEmpty) {
      showSnackBar('Please enter your username', context);
      return;
    }
    if (_currentStep == 1 && emailController.text.trim().isEmpty) {
      showSnackBar('Please enter your email', context);
      return;
    }
    if (_currentStep == 2 && passwordNameController.text.trim().isEmpty) {
      showSnackBar('Please enter your password', context);
      return;
    }
    if (_currentStep == 3 && bioController.text.trim().isEmpty) {
      showSnackBar('Please enter your bio', context);
      return;
    }

    if (_currentStep < 4) {
      setState(() {
        _currentStep++;
      });
    } else {
      signUpUser();
    }
  }

  void previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  void signUpUser() async {
    if (_image == null ||
        userNameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordNameController.text.trim().isEmpty ||
        bioController.text.trim().isEmpty) {
      showSnackBar(
        'Please fill all fields and select a profile picture.',
        context,
      );
      return;
    }

    setState(() => _isLoading = true);

    String result = await AuthMethods().signUp(
      username: userNameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordNameController.text.trim(),
      bio: bioController.text.trim(),
      file: _image!,
    );

    setState(() => _isLoading = false);

    if (result == 'success') {
      showSnackBar('Account created successfully!', context);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ResponsiveLayOuts(
                webScreenLayOut: Webscreenlayout(),
                mobileScreenLayOut: Mobilescreenlayout(),
              )),
      );
      userNameController.clear();
      emailController.clear();
      passwordNameController.clear();
      bioController.clear();
      _image = null;
      setState(() {});
    } else {
      showSnackBar(result, context);
    }
  }

  @override
  void dispose() {
    userNameController.dispose();
    emailController.dispose();
    passwordNameController.dispose();
    bioController.dispose();
    super.dispose();
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildUsernameStep();
      case 1:
        return _buildEmailStep();
      case 2:
        return _buildPasswordStep();
      case 3:
        return _buildBioStep();
      case 4:
        return _buildImageStep();
      default:
        return _buildUsernameStep();
    }
  }

  Widget _buildUsernameStep() {
    return Column(
      children: [
        const Text(
          'Create username',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Pick a username for your new account. You can always change it later.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 40),
        Custumtextfeild(
          keyboardtype: TextInputType.text,
          textController: userNameController,
          hinttext: 'Username',
        ),
      ],
    );
  }

  Widget _buildEmailStep() {
    return Column(
      children: [
        const Text(
          'Add your email',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Enter your email address to continue.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 40),
        Custumtextfeild(
          keyboardtype: TextInputType.emailAddress,
          textController: emailController,
          hinttext: 'Email',
        ),
      ],
    );
  }

  Widget _buildPasswordStep() {
    return Column(
      children: [
        const Text(
          'Create password',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Create a password with at least 6 characters.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 40),
        Custumtextfeild(
          keyboardtype: TextInputType.visiblePassword,
          textController: passwordNameController,
          obstr: true,
          hinttext: 'Password',
        ),
      ],
    );
  }

  Widget _buildBioStep() {
    return Column(
      children: [
        const Text(
          'Add bio',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Tell people a little about yourself.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 40),
        Custumtextfeild(
          keyboardtype: TextInputType.text,
          textController: bioController,
          hinttext: 'Bio',
        ),
      ],
    );
  }

  Widget _buildImageStep() {
    return Column(
      children: [
        const Text(
          'Add profile photo',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Add a profile photo so your friends know it\'s you.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 40),
        GestureDetector(
          onTap: selectImage,
          child: Stack(
            children: [
              _image != null
                  ? CircleAvatar(
                      radius: 80,
                      backgroundImage: MemoryImage(_image!),
                    )
                  : const CircleAvatar(
                      backgroundColor: Color.fromARGB(255, 132, 129, 129),
                      radius: 80,
                      child: Icon(Icons.person, size: 80, color: Colors.white),
                    ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Icon(Icons.camera_alt, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (_image == null)
          TextButton(
            onPressed: selectImage,
            child: const Text(
              'Add Photo',
              style: TextStyle(
                color: Colors.blue,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header with progress indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    IconButton(
                      onPressed: previousStep,
                      icon: const Icon(Icons.arrow_back_ios),
                    ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (_currentStep + 1) / 5,
                      backgroundColor: Colors.grey[300],
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${_currentStep + 1}/5',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      if (_currentStep == 0) ...[
                        Image.asset(instagramLogotext, color: primaryColor, width: 180),
                        const SizedBox(height: 40),
                      ],
                      _buildStepContent(),
                      const SizedBox(height: 60),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom button
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _isLoading
                      ? const CircularProgressIndicator(strokeWidth: 3)
                      : SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: nextStep,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              _currentStep == 4 ? 'Create Account' : 'Next',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                  
                  if (_currentStep == 0)
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Already have an account?',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => LoginScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Click here to Login',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}