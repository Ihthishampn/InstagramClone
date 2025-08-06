import 'package:flutter/material.dart';
import 'package:instagram/resources/auth_methods.dart';
import 'package:instagram/responsive/mobileScreen.dart';
import 'package:instagram/responsive/responsive.dart';
import 'package:instagram/responsive/webScreen.dart';
import 'package:instagram/screens/login/widgets/button_custom.dart';
import 'package:instagram/screens/login/widgets/create_button.dart';
import 'package:instagram/screens/signUp/signUp_Screen.dart';
import 'package:instagram/utils/colors.dart';
import 'package:instagram/utils/constants.dart';
import 'package:instagram/utils/utils.dart';
import 'package:instagram/widgets/Custom_textField.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordNameController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordNameController.dispose();
    super.dispose();
  }

  void loginUser() async {
    final email = emailController.text.trim();
    final password = passwordNameController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      showSnackBar("Please enter both email and password", context);
      return;
    }

    setState(() => _isLoading = true);

    String res = await AuthMethods().login(email: email, password: password);

    if (res == 'success') {
      showSnackBar("Login successful!", context);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ResponsiveLayOuts(
                webScreenLayOut: Webscreenlayout(),
                mobileScreenLayOut: Mobilescreenlayout(),
              )),
      );
    } else {
      showSnackBar(_friendlyFirebaseError(res), context);
    }

    setState(() => _isLoading = false);
  }

  String _friendlyFirebaseError(String error) {
    if (error.contains("user-not-found"))
      return "No user found for this email.";
    if (error.contains("wrong-password")) return "Incorrect password.";
    if (error.contains("invalid-email"))
      return "Please enter a valid email address.";
    if (error.contains("too-many-requests"))
      return "Too many login attempts. Try again later.";
    return "Something went wrong. Please try again.";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: SafeArea(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                const SizedBox(height: 100),
                Image.asset(instagramLogotext, color: primaryColor, width: 180),
                const SizedBox(height: 60),
        
                Custumtextfeild(
                  keyboardtype: TextInputType.emailAddress,
                  textController: emailController,
                  hinttext: 'Enter your email',
                ),
                const SizedBox(height: 12),
                Custumtextfeild(
                  keyboardtype: TextInputType.visiblePassword,
                  textController: passwordNameController,
                  obstr: true,
                  hinttext: 'Password',
                ),
                const SizedBox(height: 12),
        
                _isLoading
                    ? const CircularProgressIndicator(strokeWidth: 4)
                    : LoginButtonCustom(buttonClick: loginUser, name: 'Login'),
        
                const SizedBox(height: 20),
                
                const SizedBox(height: 60),
                CreateButton(
                  buttonclick: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => SignUpScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
