import 'package:flutter/material.dart';

class ShowProfileSheet extends StatelessWidget {
  const ShowProfileSheet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 20, bottom: 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // USER INFO
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: Image.asset(
                    "assets/images/profileimg.png",
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Rafiya Sheikh",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Mobile App Developer",
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          Divider(color: Colors.grey.shade300, thickness: 1),
          const SizedBox(height: 6),

          _menuItem(
            icon: Icons.settings,
            title: "Settings",
            onTap: () {},
          ),

          _menuItem(
            icon: Icons.description_outlined,
            title: "Projects",
            onTap: () {},
          ),

          _menuItem(
            icon: Icons.logout,
            title: "Logout",
            iconColor: Colors.deepOrange,
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

Widget _menuItem({
  required IconData icon,
  required String title,
  Color iconColor = Colors.black,
  void Function()? onTap,
}) {
  return ListTile(
    leading: Icon(icon, size: 26, color: iconColor),
    title: Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
    onTap: onTap,
  );
}

/// 🚀 GLOBAL FUNCTION
void showProfileSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => const ShowProfileSheet(),
  );
}
