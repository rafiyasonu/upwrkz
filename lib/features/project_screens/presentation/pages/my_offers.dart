import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../Utils/date_formatter.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/bid_card.dart';
import '../../../../core/widgets/cards/offer_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import '../../data/models/offer_model.dart';
import '../../services/my_offers_service.dart';
import 'offer_details.dart';

class MyOffers extends StatefulWidget {
  const MyOffers({Key? key}) : super(key: key);

  @override
  State<MyOffers> createState() => _MyOffersState();
}

class _MyOffersState extends State<MyOffers>
    with SingleTickerProviderStateMixin {

  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final MyOffersService _service = MyOffersService();

  bool isLoading = true;
  List<OfferModel> offers = [];

  @override
  void initState() {
    super.initState();
    _loadOffers();
  }

  Future<void> _loadOffers() async {
    final result = await _service.fetchMyOffers();
    setState(() {
      offers = result;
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
                  const SizedBox(height: 20),

                  // Invitation for Bids
                  _sectionTitle("My ", "Offers"),
                  const SizedBox(height: 10),
                  if (isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (offers.isEmpty)
                    const Center(child: Text("No offers found"))
                  else
                    Column(
                      children: offers.map((item) {
                        final isApproved = item.contractStatus == "1";

                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ContractDetails(
                                  offer: item, // pass data (recommended)
                                ),
                              ),
                            );
                          },
                          child: OfferCard(
                            title: item.projectTitle,
                            budget: item.isHourly
                                ? "\$${item.contractAmount}/hr"
                                : "\$${item.contractAmount}",
                            date: DateFormatter.formatDateTime(item.contractDate),
                            status: isApproved ? "Approved" : "Pending",
                            statusBg: isApproved
                                ? const Color(0xFFD7EECE)
                                : const Color(0xFFFDE6BF),
                            statusColor: isApproved
                                ? const Color(0xFF64BE43)
                                : const Color(0xFFFFA91D),
                          ),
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


