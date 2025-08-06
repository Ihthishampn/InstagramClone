import 'package:flutter/material.dart';

class LoginButtonCustom extends StatelessWidget {
  final VoidCallback buttonClick;
  final String name;
  const LoginButtonCustom({
    super.key,
    required this.name,
    required this.buttonClick,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(Colors.blue[900]),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 130)),
      ),

      onPressed: buttonClick,
      child: Text(name, style: TextStyle(color: Colors.white)),
    );
  }
}
