import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:instagram/firebase_options.dart';
import 'package:instagram/providers/user_provider.dart';
import 'package:instagram/responsive/mobileScreen.dart';
import 'package:instagram/responsive/responsive.dart';
import 'package:instagram/responsive/webScreen.dart';
import 'package:instagram/screens/login/widgets/login_screen.dart';
import 'package:instagram/screens/signUp/signUp_Screen.dart';
import 'package:instagram/utils/colors.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (context) => UserProvider())],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: mobileBackGroundColor,
        ),
        title: 'Instagram',
        home: StreamBuilder(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.active) {
              if (snapshot.hasData) {
                return   ResponsiveLayOuts(
          webScreenLayOut: Mobilescreenlayout(),
          mobileScreenLayOut: Mobilescreenlayout(),
        );;
              } else if (snapshot.hasError) {
                return Center(child: Text('${snapshot.error}'));
              }
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              Center(child: const CircularProgressIndicator(strokeWidth: 4));
            }
            return LoginScreen();
          },
        ),
      ),
    );
  }
}
