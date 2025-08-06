import 'package:flutter/material.dart';

class Custumtextfeild extends StatelessWidget {
  final bool obstr;
  final TextInputType keyboardtype;
  final String hinttext;
  final TextEditingController textController;
  const Custumtextfeild({
    super.key,
    required this.hinttext,
    required this.textController,
    required this.keyboardtype,  this.obstr = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      keyboardType: keyboardtype,
      obscureText: obstr,
      controller: textController,
      decoration: InputDecoration(
        labelText: hinttext,
        floatingLabelBehavior: FloatingLabelBehavior.auto, // Default
        labelStyle: TextStyle(
          fontSize: 13,
          color: Color.fromARGB(255, 101, 100, 100),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Color.fromARGB(255, 101, 100, 100)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: Color.fromARGB(255, 101, 100, 100),
            width: 2,
          ),
        ),
      ),
    );
  }
}
