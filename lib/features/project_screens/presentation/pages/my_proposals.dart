import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../Utils/date_formatter.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/bid_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import '../../data/models/proposal_model.dart';
import '../../services/my_proposals_service.dart';

class MyProposals extends StatefulWidget {
  const MyProposals({Key? key}) : super(key: key);

  @override
  State<MyProposals> createState() => _MyProposalsState();
}

class _MyProposalsState extends State<MyProposals>
    with SingleTickerProviderStateMixin {

  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final MyProposalsService _service = MyProposalsService();

  bool isLoading = true;
  List<ProposalModel> proposals = [];

  @override
  void initState() {
    super.initState();
    _loadProposals();
  }

  Future<void> _loadProposals() async {
    final result = await _service.fetchMyProposals();
    setState(() {
      proposals = result;
      isLoading = false;
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor, // green background
      drawer: const Sidebar(),
      body: Column(
        children: [

          // --- REUSABLE HEADER ---
          AppHeader(
            onMenuTap: () {
              _scaffoldKey.currentState!.openDrawer(); // <<< OPEN SIDEBAR
            },
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationScreen(),
                ),
              );
            },
            onLanguageTap: () {
              // Open language selection popup
            },
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 25),

                  // Invitation for Bids
                  _sectionTitle("My ", "Proposals"),
                  const SizedBox(height: 10),

                  if (isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (proposals.isEmpty)
                    const Center(child: Text("No proposals found"))
                  else
                    Column(
                      children: proposals.map((item) {
                        return BidCard(
                          title: item.title,
                          posted: "Posted on ${DateFormatter.formatDateTime(item.postedDate)}",
                          date: DateFormatter.formatDateTime(item.bidDate),
                          tag1: item.isHourly ? "Hourly" : "Fixed",
                          tag1Bg: item.isHourly
                              ? const Color(0xFFFDE6BF)
                              : const Color(0xFFD7EECE),
                          tag1Color: item.isHourly
                              ? const Color(0xFFFFA91D)
                              : const Color(0xFF64BE43),
                          tag2: item.isHired ? "Hired" : "Pending",
                          tag2Bg: item.isHired
                              ? const Color(0xFFD7EECE)
                              : const Color(0xFFFDE6BF),
                          tag2Color: item.isHired
                              ? const Color(0xFF64BE43)
                              : const Color(0xFFFFA91D),
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom navigation with centered action button
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: selectedIndex,
        items: navItems,
        onItemSelected: (index) {
          setState(() => selectedIndex = index);
        },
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
            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
          )
        ],
      ),
    );
  }

}


