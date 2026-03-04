import 'dart:async';

import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import '../../../../Utils/date_formatter.dart';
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

class _MyOffersState extends State<MyOffers> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  final RefreshController _refreshController = RefreshController();

  final MyOffersService _service = MyOffersService();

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
      backgroundColor: AppColors.backgroundColor,
      drawer: const Sidebar(),
      body: Column(
        children: [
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
                    const SizedBox(height: 20),
                    _sectionTitle("My ", "Offers"),
                    const SizedBox(height: 10),

                    if (isLoading)
                      Container(
                        height: 300,
                        alignment: Alignment.center,
                        child: const CircularProgressIndicator(),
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
                            const Text(
                              "No offers found",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _refreshOffers,
                              child: const Text(
                                "Refresh",
                                style: TextStyle(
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
                                DateTime.tryParse(item.contractDate) ?? DateTime.now();

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => OfferDetails(offer: item),
                                    ),
                                  );
                                },
                                child: OfferCard(
                                  title: item.projectTitle,

                                  /// NEW: contractAmount instead of budget
                                  contractAmount: item.isHourly
                                      ? "\$${item.contractAmount}/hr"
                                      : "\$${item.contractAmount}",


                                  /// Keep your formatter (expects String)
                                  date: DateFormatter.formatDateTime(item.contractDate),

                                  status: statusUI["label"],
                                  statusBg: statusUI["bg"],
                                  statusColor: statusUI["color"],
                                ),
                              ),
                            );
                          }).toList(),

                          if (isLoadMore)
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),

                          if (currentPage >= totalPage && offers.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              alignment: Alignment.center,
                              child: Text(
                                "No more offers",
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