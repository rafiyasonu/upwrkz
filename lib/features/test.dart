import 'package:flutter/material.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/notification.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';

class AllPosting extends StatefulWidget {
  const AllPosting({Key? key}) : super(key: key);

  @override
  State<AllPosting> createState() => _AllPostingState();
}

class _AllPostingState extends State<AllPosting>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor, // green background
      drawer: const Sidebar(),
      body: Column(
        children: [
          AppHeader(
            onMenuTap: () {
              _scaffoldKey.currentState!.openDrawer(); // <<< OPEN SIDEBAR
            },
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationScreen()),
              );
            },
            onLanguageTap: () {
              // Open language selection popup
            },
          ),
          const SizedBox(height: 20),
          _sectionTitle("My ", "Offers"),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsetsGeometry.fromSTEB(15, 15, 15, 30),
              itemCount: _projects.length,
              itemBuilder: (context, index) {
                final project = _projects[index];
                return _projectCard(context, project);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String normal, String bold) {
    return RichText(
      text: TextSpan(
        text: normal,
        style: const TextStyle(
          fontSize: 22,
          color: Colors.black,
          fontWeight: FontWeight.w600,
        ),
        children: [
          TextSpan(
            text: bold,
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// ------------------ UI PARTS BELOW ------------------

  Widget _projectCard(BuildContext context, Map<String, dynamic> project) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(15, 15, 15, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Title + Type
            Row(
              children: [
                Expanded(
                  child: Text(
                    project['title'],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _typeBadge(project['type']),
              ],
            ),

            const SizedBox(height: 6),

            /// Posted + Status
            Row(
              children: [
                const Icon(Icons.schedule, size: 14, color: Colors.black54),
                const SizedBox(width: 4),
                Text(
                  project['posted'],
                  style: const TextStyle(fontSize: 12, color: Colors.black45),
                ),
              ],
            ),
            Row(
              children: [
                const Icon(Icons.public, size: 14, color: Colors.green),
                const SizedBox(width: 4),
                const Text(
                  "Public - Open",
                  style: TextStyle(fontSize: 12, color: Colors.green),
                ),
              ],
            ),
            const SizedBox(height: 10),

            /// Stats
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    _statItem("Bids", project['bids']),
                    const SizedBox(width: 30),
                    _statItem("Messages", project['messages']),
                    const SizedBox(width: 30),
                    _statItem("Hired", project['hired']),
                  ],
                ),
                GestureDetector(
                  onTapDown: (TapDownDetails details) {
                    _showInvoiceMenu(context, details.globalPosition);
                  },
                  child: const Icon(
                    Icons.more_vert,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            // const SizedBox(height: 3),
            // const Divider(),
            // const SizedBox(height: 1),
            // /// Actions
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   children: [
            //     GestureDetector(
            //         onTap: () {
            //           // Navigator.push(
            //           //   context,
            //           //   MaterialPageRoute(
            //           //     builder: (_) => Profile(),
            //           //     settings: const RouteSettings(name: '/profile'),
            //           //   ),
            //           // );
            //         },
            //         child: Container(
            //           height: 40,
            //           decoration: BoxDecoration(
            //             color: AppColors.primary,
            //             borderRadius: BorderRadius.circular(30),
            //           ),
            //           alignment: Alignment.center,
            //           child: Padding(
            //             padding: const EdgeInsetsGeometry.fromSTEB(20, 0, 20, 0),
            //             child: Text(
            //               "Manage Proposal (${project['proposalCount']})",
            //               style: TextStyle(
            //                 color: Colors.white,
            //                 fontSize: 14,
            //                 fontWeight: FontWeight.w600,
            //               ),
            //             ),
            //           ),
            //         ),
            //       ),
            //     IconButton(
            //       onPressed: () {},
            //       icon: const Icon(Icons.edit_outlined),
            //       color: AppColors.primary,
            //       iconSize: 20,
            //     ),
            //   ],
            // ),
          ],
        ),
      ),
    );
  }

  void _showInvoiceMenu(BuildContext context, Offset position) async {
    final selected = await showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx,
        position.dy,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      color: Colors.white,
      items: [
        PopupMenuItem(
          value: "Manage Proposal",
          child: Row(
            children: [
              Icon(
                Icons.edit_document,
                size: 20,
                color: Colors.black54,
              ),
              const SizedBox(width: 6),
              Text(
                "Manage Proposal",
                style: TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: "Edit Proposal",
          child: Row(
            children: [
              Icon(Icons.edit, size: 20, color: Colors.black54),
              const SizedBox(width: 6),
              Text(
                "Edit Proposal",
                style: TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (selected == null) return;

    if (selected == "view") {
      print("View Invoice");
    } else if (selected == "accept") {
      print("Accept Invoice");
    } else if (selected == "reject") {
      print("Reject Invoice");
    }
  }

  Widget _typeBadge(String type) {
    final isFixed = type == "Fixed";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isFixed ? Colors.green.shade100 : Colors.orange.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        type,
        style: TextStyle(
          fontSize: 11,
          color: isFixed ? Colors.green : Colors.orange,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _statItem(String label, int value) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 0),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }

  /// ------------------ MOCK DATA ------------------

  static final List<Map<String, dynamic>> _projects = [
    {
      "title": "ERP Mobile Application",
      "type": "Hourly",
      "posted": "Posted about 19 days ago",
      "bids": 2,
      "messages": 0,
      "hired": 2,
      "proposalCount": 2,
    },
    {
      "title": "Rollrasen",
      "type": "Hourly",
      "posted": "Posted about 23 days ago",
      "bids": 1,
      "messages": 0,
      "hired": 0,
      "proposalCount": 1,
    },
    {
      "title": "fdff",
      "type": "Hourly",
      "posted": "Posted about 13 days ago",
      "bids": 1,
      "messages": 0,
      "hired": 0,
      "proposalCount": 1,
    },
    {
      "title": "bnhmh",
      "type": "Hourly",
      "posted": "Posted about 26 days ago",
      "bids": 0,
      "messages": 0,
      "hired": 0,
      "proposalCount": 0,
    },
    {
      "title": "kjhu",
      "type": "Fixed",
      "posted": "Posted about 2 months ago",
      "bids": 1,
      "messages": 0,
      "hired": 1,
      "proposalCount": 1,
    },
  ];
}