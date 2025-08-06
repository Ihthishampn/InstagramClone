import 'package:flutter/material.dart';

class CreateButton extends StatelessWidget {
  final VoidCallback buttonclick;
  const CreateButton({super.key, required this.buttonclick});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 530,
      height: 50,

      child: ElevatedButton(
        onPressed: buttonclick,

        style: ButtonStyle(
          side: WidgetStatePropertyAll(
            BorderSide(color: const Color.fromARGB(255, 45, 86, 157)),
          ),
          backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        ),
        child: Text(
          'Create new account',
          style: TextStyle(color: Color.fromARGB(255, 45, 86, 157)),
        ),
      ),
    );
  }
}
