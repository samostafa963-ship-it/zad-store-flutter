import 'package:flutter/material.dart';

class SectionWidget extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const SectionWidget({super.key, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'Tajawal'),
          ),
          TextButton(
            onPressed: onTap,
            child: const Text(
              "عرض الكل",
              style: TextStyle(color: Color(0xFFFF7A00), fontFamily: 'Tajawal'),
            ),
          ),
        ],
      ),
    );
  }
}
