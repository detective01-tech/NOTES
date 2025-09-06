import 'package:flutter/material.dart';

class CustomButtons extends StatelessWidget {
  final String text;
  final Icon icon;
  final Color color;
  final VoidCallback function;
  const CustomButtons({
    super.key,
    required this.icon,
    required this.text,
    required this.function,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      width: 160,
      child: ElevatedButton.icon(
        icon: Container(
          padding: EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(50),
          ),
          child: icon,
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(10),
          ),
        ),

        onPressed: function,
        label: Text(
          text,
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
