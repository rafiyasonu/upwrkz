import 'dart:async';

import 'package:flutter/material.dart';
import 'package:upwrkz/core/localization/t.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/cards/my_offer_card.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import '../../data/models/offer_model.dart';
import '../../services/my_offers_service.dart';
import '../../services/offer_action_service.dart';
import 'offer_details.dart';
import 'package:upwrkz/Utils/sidebar_state.dart';

class MyOffers extends StatefulWidget {
  const MyOffers({super.key});

  @override
  State<MyOffers> createState() => _MyOffersState();
}

class _MyOffersState extends State<MyOffers> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  final RefreshController _refreshController = RefreshController();

  final MyOffersService _service = MyOffersService();
  final OfferActionService _offerActionService =
      OfferActionService(); // ADD THIS

  bool isLoading = true;
  bool isLoadMore = false;

  int currentPage = 1;
  int totalPage = 1;

  List<OfferModel> offers = [];

  @override
  void initState() {
    super.initState();
    _loadOffers();

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _refreshController.dispose();
    debugPrint(
      "🔄 MY_OFFERS DISPOSE CALLED: Incrementing dashboardRefreshNotifier. Current value: ${dashboardRefreshNotifier.value}",
    );
    dashboardRefreshNotifier.value++;
    super.dispose();
  }

  /// 🔹 Initial load
  Future<void> _loadOffers() async {
    setState(() => isLoading = true);

    final result = await _service.fetchMyOffers(page: 1);

    setState(() {
      offers = result.list;
      currentPage = result.currentPage;
      totalPage = result.totalPage;
      isLoading = false;
    });
  }

  /// 🔹 Pull to refresh
  Future<void> _refreshOffers() async {
    final result = await _service.fetchMyOffers(page: 1);

    setState(() {
      offers = result.list;
      currentPage = result.currentPage;
      totalPage = result.totalPage;
    });

    _refreshController.refreshCompleted();
  }

  /// 🔹 Load more on scroll
  Future<void> _loadMoreOffers() async {
    if (isLoadMore || currentPage >= totalPage) return;

    setState(() => isLoadMore = true);

    final nextPage = currentPage + 1;
    final result = await _service.fetchMyOffers(page: nextPage);

    setState(() {
      offers.addAll(result.list);
      currentPage = result.currentPage;
      totalPage = result.totalPage;
      isLoadMore = false;
    });
  }

  /// 🔹 Scroll listener
  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 120 &&
        !isLoadMore &&
        currentPage < totalPage) {
      _loadMoreOffers();
    }
  }

  /// 🔹 Handle Accept Offer
  Future<void> _handleAcceptOffer(OfferModel offer) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(
          child: CircularProgressIndicator(color: Colors.green),
        );
      },
    );

    final success = await _offerActionService.acceptOffer(
      offerId: offer.offerId,
    );

    if (!mounted) return;

    // Close loading dialog
    Navigator.pop(context);

    if (success) {
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'offer_accepted_success',
              fallback: "Offer accepted successfully 🎉",
            ),
          ),
          backgroundColor: Colors.green,
        ),
      );

      // Refresh the list
      _refreshOffers();
    } else {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'offer_accept_failed',
              fallback: "Failed to accept offer. Please try again.",
            ),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// 🔹 Handle Reject Offer
  Future<void> _handleRejectOffer(OfferModel offer) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFFEE2E2),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFEF4444),
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  t('reject_offer', fallback: "Reject Offer"),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  t(
                    'confirm_reject_offer',
                    fallback: "Are you sure you want to reject this offer?",
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6B7280),
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF4B5563),
                          side: const BorderSide(color: Color(0xFFE5E7EB)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: Text(
                          t('cancel', fallback: "Cancel"),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEF4444),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: Text(
                          t('reject', fallback: "Reject"),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirm != true) return;

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(
          child: CircularProgressIndicator(color: Colors.green),
        );
      },
    );

    final success = await _offerActionService.rejectOffer(
      offerId: offer.offerId,
    );

    if (!mounted) return;

    // Close loading dialog
    Navigator.pop(context);

    if (success) {
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'offer_rejected_success',
              fallback: "Offer rejected successfully",
            ),
          ),
          backgroundColor: Colors.orange,
        ),
      );

      // Refresh the list
      _refreshOffers();
    } else {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'offer_reject_failed',
              fallback: "Failed to reject offer. Please try again.",
            ),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Map<String, dynamic> getStatusUI(OfferStatus status) {
    switch (status) {
      case OfferStatus.approved:
        return {
          "label": t('approved', fallback: "Approved"),
          "bg": const Color(0xFFD7EECE),
          "color": const Color(0xFF64BE43),
        };
      case OfferStatus.rejected:
        return {
          "label": t('rejected', fallback: "Rejected"),
          "bg": const Color(0xFFFADADA),
          "color": const Color(0xFFD32F2F),
        };
      case OfferStatus.pending:
      default:
        return {
          "label": t('pending', fallback: "Pending"),
          "bg": const Color(0xFFFDE6BF),
          "color": const Color(0xFFFFA91D),
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Color(0xFFF6F4F1),
      drawer: const Sidebar(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsGeometry.fromSTEB(15, 35, 15, 20),
            child: Row(
              children: [
                /// Back
                GestureDetector(
                  onTap: () {
                    dashboardRefreshNotifier.value++;
                    Navigator.pop(context);
                  },
                  child: const Icon(
                    Icons.arrow_back,
                    size: 24,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(width: 12),

                /// Title
                Text(
                  t('my_offers', fallback: "My Offers"),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const Spacer(),

                /// Notification icon
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      smoothRoute(const NotificationScreen()),
                    );
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        height: 38,
                        width: 38,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF1F5F1A), // dark green background
                        ),
                        child: const Icon(
                          Icons.notifications_none,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),

                      /// Notification Dot
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          height: 13,
                          width: 13,
                          decoration: BoxDecoration(
                            color: const Color(0xFF7ED321), // light green
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshOffers,
              color: Colors.green,
              backgroundColor: Colors.white,
              strokeWidth: 2.5,
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isLoading)
                      Container(
                        height: 300,
                        alignment: Alignment.center,
                        child: const CircularProgressIndicator(
                          color: Colors.green,
                        ),
                      )
                    else if (offers.isEmpty)
                      Container(
                        height: 300,
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.hourglass_empty,
                              size: 60,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              t('no_offers_found', fallback: "No offers found"),
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _refreshOffers,
                              child: Text(
                                t('refresh', fallback: "Refresh"),
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Column(
                        children: [
                          ...offers.map((item) {
                            final statusUI = getStatusUI(item.status);

                            final DateTime parsedDate =
                                DateTime.tryParse(item.contractDate) ??
                                DateTime.now();

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 2),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () async {
                                  final result = await Navigator.push(
                                    context,
                                    smoothRoute(OfferDetails(offer: item)),
                                  );

                                  if (result == true) {
                                    _refreshOffers(); // 👈 refresh list instantly
                                  }
                                },
                                child: MyOfferCard(
                                  title: item.projectTitle,
                                  contractAmount: item.isHourly
                                      ? "\$${item.contractAmount}/hr"
                                      : "\$${item.contractAmount}",
                                  date: DateFormatter.formatDateTime(
                                    item.contractDate,
                                  ),
                                  status: statusUI["label"],
                                  statusBg: statusUI["bg"],
                                  statusColor: statusUI["color"],
                                  isFreelancer: true,
                                  // ADD THESE CALLBACKS
                                  onAccept: item.status == OfferStatus.pending
                                      ? () => _handleAcceptOffer(item)
                                      : null,
                                  onReject: item.status == OfferStatus.pending
                                      ? () => _handleRejectOffer(item)
                                      : null,
                                ),
                              ),
                            );
                          }),

                          if (isLoadMore)
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.green,
                                ),
                              ),
                            ),

                          if (currentPage >= totalPage && offers.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              alignment: Alignment.center,
                              child: Text(
                                t('no_more_offers', fallback: "No more offers"),
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                        ],
                      ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom RefreshController for better control if needed
class RefreshController {
  Completer<void>? _refreshCompleter;

  void refreshCompleted() {
    if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
      _refreshCompleter!.complete();
    }
  }

  void refreshFailed() {
    if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
      _refreshCompleter!.completeError('Refresh failed');
    }
  }

  Future<void> get onRefresh {
    _refreshCompleter = Completer<void>();
    return _refreshCompleter!.future;
  }

  void dispose() {}
}
