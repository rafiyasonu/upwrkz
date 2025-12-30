import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../Utils/date_formatter.dart';
import '../../../../core/session/session.dart';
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

  Map<String, dynamic> getStatusUI(OfferStatus status) {
    switch (status) {
      case OfferStatus.approved:
        return {
          "label": "Approved",
          "bg": const Color(0xFFD7EECE),
          "color": const Color(0xFF64BE43),
        };
      case OfferStatus.rejected:
        return {
          "label": "Rejected",
          "bg": const Color(0xFFFADADA),
          "color": const Color(0xFFD32F2F),
        };
      case OfferStatus.pending:
      default:
        return {
          "label": "Pending",
          "bg": const Color(0xFFFDE6BF),
          "color": const Color(0xFFFFA91D),
        };
    }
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
                MaterialPageRoute(builder: (_) => const NotificationScreen()),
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
                        final statusUI = getStatusUI(item.status);
                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => OfferDetails(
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
                            status: statusUI["label"],
                            statusBg: statusUI["bg"],
                            statusColor: statusUI["color"],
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
}
