import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../Utils/date_formatter.dart';
import '../../../../core/widgets/cards/offer_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import '../../data/models/all_offers_model.dart';
import '../../services/all_offers_services.dart';
import 'offer_detail_employer.dart';

class AllOffers extends StatefulWidget {
  const AllOffers({Key? key}) : super(key: key);

  @override
  State<AllOffers> createState() => _AllOffersState();
}

class _AllOffersState extends State<AllOffers> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool isLoading = true;
  List<MyOffer> offers = [];

  @override
  void initState() {
    super.initState();
    fetchOffers();
  }

  Future<void> fetchOffers() async {
    final data = await MyOfferService.fetchOffers();
    if (!mounted) return;

    setState(() {
      offers = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor,
      drawer: const Sidebar(),
      body: Column(
        children: [
          /// Header
          AppHeader(
            onMenuTap: () => _scaffoldKey.currentState!.openDrawer(),
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationScreen(),
                ),
              );
            },
            onLanguageTap: () {},
          ),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
              padding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle("All ", "Offers"),
                  const SizedBox(height: 12),

                  if (offers.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Text("No offers found"),
                      ),
                    ),

                  ...offers.map((offer) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          // TODO: open offer details
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OfferDetailEmployer(contractId: offer.contractId,
                              ),
                            ),
                          );
                        },
                        child: OfferCard(
                          title: offer.projectTitle,
                          budget: offer.budget,
                          date: DateFormatter.formatDateTime(
                              offer.contractDate),
                          status: offer.statusText,
                          statusBg: _statusBg(offer.contractStatus),
                          statusColor: _statusColor(offer.contractStatus),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Helpers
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

  Color _statusBg(String status) {
    switch (status) {
      case "0": // Pending
        return const Color(0xFFFDE6BF);
      case "1": // Approved
        return const Color(0xFFD7EECE);
      case "2": // Rejected
        return const Color(0xFFF8D7DA);
      default:
        return Colors.grey.shade300;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case "0": // Pending
        return const Color(0xFFFFA91D);
      case "1": // Approved
        return const Color(0xFF64BE43);
      case "2": // Rejected
        return const Color(0xFFD32F2F);
      default:
        return Colors.black54;
    }
  }

}
