import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/widgets/cards/my_offer_card.dart';
import '../../../../core/widgets/cards/offer_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import 'offer_detail_employer.dart';

// ==================== ALL IN ONE FILE ====================

// Model class
class MyOffer {
  final String contractId;
  final String projectTitle;
  final String budget;
  final String contractDate;
  final String contractStatus;
  final String statusText;
  final bool isHourly;

  MyOffer({
    required this.contractId,
    required this.projectTitle,
    required this.budget,
    required this.contractDate,
    required this.contractStatus,
    required this.statusText,
    required this.isHourly,
  });

  factory MyOffer.fromJson(Map<String, dynamic> json) {
    return MyOffer(
      contractId: json['contract_id']?.toString() ?? '',
      projectTitle: json['project_title']?.toString() ?? '',
      budget: json['bid_amount']?.toString() ?? '0',
      contractDate: json['contract_date']?.toString() ?? '',
      contractStatus: json['contract_status']?.toString() ?? '0',
      statusText: _getStatusText(json['contract_status']?.toString() ?? '0'),
      isHourly: json['is_hourly'] == "1",
    );
  }

  static String _getStatusText(String status) {
    switch (status) {
      case '0':
        return 'Pending';
      case '1':
        return 'Approved';
      case '2':
        return 'Rejected';
      default:
        return 'Unknown';
    }
  }
}

// Response class
class AllOffersResponse {
  final List<MyOffer> list;
  final int totalPage;
  final int currentPage;

  AllOffersResponse({
    required this.list,
    required this.totalPage,
    required this.currentPage,
  });
}

// Service class
class AllOffersServices {
  final AuthUser _auth = AuthUser();

  Future<AllOffersResponse> fetchOffers({int page = 1}) async {
    try {
      final response = await _auth.callApi(
        method: "GET",
        api: "/project/offer_client",
        data: {
          "page": page.toString(),
        },
        requireAuth: true,
      );

      if (response != null && response["status"] == 1) {
        final data = response["response"]["data"];
        final list = data["list"] as List;
        final offers = list.map((e) => MyOffer.fromJson(e)).toList();
        
        return AllOffersResponse(
          list: offers,
          totalPage: int.tryParse(data["total_page"]?.toString() ?? "1") ?? 1,
          currentPage: int.tryParse(data["current_page"]?.toString() ?? "1") ?? 1,
        );
      }
      
      return AllOffersResponse(list: [], totalPage: 1, currentPage: 1);
    } catch (e) {
      print("Error fetching offers: $e");
      return AllOffersResponse(list: [], totalPage: 1, currentPage: 1);
    }
  }
}

// Main Widget
class AllOffers extends StatefulWidget {
  const AllOffers({Key? key}) : super(key: key);

  @override
  State<AllOffers> createState() => _AllOffersState();
}

class _AllOffersState extends State<AllOffers> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  final AllOffersServices _service = AllOffersServices();

  bool isLoading = true;
  bool isLoadMore = false;
  bool isRefreshing = false;

  int currentPage = 1;
  int totalPage = 1;
  bool hasMorePages = true;

  List<MyOffer> offers = [];

  @override
  void initState() {
    super.initState();
    _loadOffers();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// 🔹 Initial load (Page 1)
  Future<void> _loadOffers() async {
    setState(() => isLoading = true);

    final result = await _service.fetchOffers(page: 1);

    setState(() {
      offers = result.list;
      currentPage = result.currentPage;
      totalPage = result.totalPage;
      hasMorePages = currentPage < totalPage;
      isLoading = false;
    });
  }

  /// 🔹 Pull to refresh (Reset to Page 1)
  Future<void> _refreshOffers() async {
    setState(() => isRefreshing = true);

    final result = await _service.fetchOffers(page: 1);

    setState(() {
      offers = result.list;
      currentPage = result.currentPage;
      totalPage = result.totalPage;
      hasMorePages = currentPage < totalPage;
      isRefreshing = false;
    });
  }

  /// 🔹 Load more on scroll (Page 2, 3, 4...)
  Future<void> _loadMoreOffers() async {
    if (isLoadMore || !hasMorePages) return;

    setState(() => isLoadMore = true);

    // Load next page (currentPage + 1)
    final nextPage = currentPage + 1;
    print("Loading page: $nextPage");
    
    final result = await _service.fetchOffers(page: nextPage);

    setState(() {
      offers.addAll(result.list);
      currentPage = result.currentPage;
      totalPage = result.totalPage;
      hasMorePages = currentPage < totalPage;
      isLoadMore = false;
    });
  }

  /// 🔹 Scroll listener for infinite scrolling
  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 100 &&
        !isLoadMore &&
        hasMorePages &&
        !isRefreshing) {
      _loadMoreOffers();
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
          /// Header
          Padding(
            padding: const EdgeInsetsGeometry.fromSTEB(15, 25, 15, 20),
            child: Row(
              children: [
                /// Back
                GestureDetector(
                  onTap: () {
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
                const Text(
                  "All Offers",
                  style: TextStyle(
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
                      MaterialPageRoute(
                        builder: (context) => const NotificationScreen(),
                      ),
                    );
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        height: 40,
                        width: 40,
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
                          height: 14,
                          width: 14,
                          decoration: BoxDecoration(
                            color: const Color(0xFF7ED321), // light green
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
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
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Loading state
                    if (isLoading && !isRefreshing)
                      Container(
                        height: 300,
                        alignment: Alignment.center,
                        child: const CircularProgressIndicator(),
                      )

                    // Empty state
                    else if (offers.isEmpty && !isRefreshing)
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

                    // Offers list
                    else
                      Column(
                        children: [
                          ...offers.map((offer) {
                            final DateTime parsedDate =
                                DateTime.tryParse(offer.contractDate) ?? DateTime.now();

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => OfferDetailEmployer(
                                        contractId: offer.contractId,
                                      ),
                                    ),
                                  );
                                },
                                child: MyOfferCard(
                                  title: offer.projectTitle,

                                  /// Budget
                                  contractAmount: offer.isHourly
                                      ? "\$${offer.budget}/hr"
                                      : "\$${offer.budget}",


                                  /// Pass original string (NOT parsedDate)
                                  date: DateFormatter.formatDateTime(offer.contractDate),

                                  status: offer.statusText,
                                  statusBg: _statusBg(offer.contractStatus),
                                  statusColor: _statusColor(offer.contractStatus),
                                  isFreelancer: false,
                                ),
                              ),
                            );
                          }).toList(),

                          // Loading more indicator
                          if (isLoadMore)
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),

                          // End of list indicator
                          if (!hasMorePages && offers.isNotEmpty)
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