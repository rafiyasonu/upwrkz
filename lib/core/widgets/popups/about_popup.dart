import 'package:flutter/material.dart';

class AboutPopup extends StatelessWidget {
  const AboutPopup({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "About",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(
                    Icons.close,
                    color: Colors.green,
                    size: 22,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            const Text(
              "Hi, I am Mobile App Developer with total "
                  "experience of 3 years. I build apps using Flutter and Dart. "
                  "I am also skilled in HTML, CSS, Wordpress and Figma.",
              style: TextStyle(
                fontSize: 15.5,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
