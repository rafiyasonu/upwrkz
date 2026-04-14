import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/features/chatboat/presentation/pages/chat_list_screen.dart';
import 'package:upwrkz/features/freelancer_list/presentation/pages/hire_freelancer.dart';
import 'package:upwrkz/features/profile/presentation/pages/profile.dart';

import '../../../../core/routes/smooth_route.dart';

class ActivityFeedScreen extends StatefulWidget {
  final String projectId;

  const ActivityFeedScreen({super.key, required this.projectId});

  @override
  State<ActivityFeedScreen> createState() => _ActivityFeedScreenState();
}

class _ActivityFeedScreenState extends State<ActivityFeedScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final AuthUser _authUser = AuthUser();

  bool isLoading = true;
  int selectedTab = 0;
  String selectedType = "proposal";

  List<dynamic> bidList = [];

  final List<Map<String, String>> tabs = [
    {"label": "All", "key": "proposal"},
    {"label": "Shortlisted", "key": "shortlisted"},
    {"label": "Interview", "key": "interview"},
    {"label": "Archive", "key": "archive"},
    {"label": "Hire", "key": "hired"},
  ];

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  // ---------------- API : BID LIST ----------------

  Future<void> _loadDetails() async {
    setState(() => isLoading = true);

    try {
      final response = await _authUser.callApi(
        method: "GET",
        api: "/projectdetails/bidlist",
        data: {"project_id": widget.projectId, "type": selectedType},
        requireAuth: true,
      );

      if (response != null && response["status"] == 1) {
        bidList = response["response"]["data"]["bid_list"] ?? [];
      } else {
        bidList = [];
      }
    } catch (e) {
      debugPrint("❌ Error: $e");
      bidList = [];
    }

    setState(() => isLoading = false);
  }

  // ---------------- CLOSE BOTTOM SHEET ----------------

  void _closeBottomSheetIfOpen() {
    Navigator.of(
      context,
      rootNavigator: true,
    ).popUntil((route) => route is! PopupRoute);
  }

  // ---------------- ACTION HANDLER ----------------

  Future<void> _handleAction({
    required String actionKey,
    required String bidId, required String memberId,
  }) async {
    Navigator.pop(context);

    if (actionKey == "hire") {
      Navigator.push(
        context,
        smoothRoute( HireFreelancer(projectId: widget.projectId, bidId: bidId, projectTitle: '',memberId:memberId)),
      );
      return;
    }

    if (actionKey == "messages") {
      Navigator.push(
        context,
        smoothRoute(const ChatListScreen()),
      );
      return;
    }
    try {
      await _authUser.callApi(
        method: "POST",
        api: "/projectdetails/update_propasal",
        data: {
          "project_id": widget.projectId,
          "application_id": bidId,
          "formtype": actionKey,
        },
        requireAuth: true,
      );

      _loadDetails();
    } catch (e) {
      debugPrint("❌ Action Error: $e");
    }
  }

  // ---------------- BOTTOM SHEET ----------------

  void _openBottomSheet({required List actions, required String bidId, required String memberId}) {
    _scaffoldKey.currentState?.showBottomSheet((context) {
      return Container(
        padding: const EdgeInsets.only(bottom: 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(height: 10),
            ...actions.map(
              (action) => ListTile(
                leading: const Icon(Icons.arrow_right),
                title: Text(
                  action["name"],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onTap: () =>
                    _handleAction(actionKey: action["key"], bidId: bidId ,memberId:memberId),
              ),
            ),
          ],
        ),
      );
    }, backgroundColor: Colors.transparent);
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Color(0xFFF6F4F1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Project Applicants",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            _filterTabs(),
            const SizedBox(height: 15),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : bidList.isEmpty
                  ? _emptyState()
                  : _proposalList(),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- FILTER TABS ----------------

  Widget _filterTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = selectedTab == index;

          return GestureDetector(
            onTap: () {
              _closeBottomSheetIfOpen();

              setState(() {
                selectedTab = index;
                selectedType = tabs[index]["key"]!;
              });

              _loadDetails();
            },
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white
                    : AppColors.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: AppColors.primary.withOpacity(0.4)),
              ),
              child: Text(
                tabs[index]["label"]!,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.black : AppColors.primary,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ---------------- LIST ----------------

  Widget _proposalList() {
    return ListView.separated(
      itemCount: bidList.length,
      separatorBuilder: (_, __) => const SizedBox(height: 15),
      itemBuilder: (context, index) {
        return _applicantCard(bidList[index]);
      },
    );
  }

  // ---------------- EMPTY STATE ----------------

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_search_rounded,
              size: 60,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            "No applications found",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            "Try switching tabs or check back later",
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // ---------------- CARD ----------------

  Widget _applicantCard(dynamic bid) {
    // Safely extract values with null checks and defaults
    final String memberId = bid["member_id"]?.toString() ?? "";
    final String logo = bid["logo"]?.toString() ?? "";
    final String isHired = bid["is_hired"]?.toString() ?? "0";
    final String memberName = bid["member_name"]?.toString() ?? "Unknown";
    final String memberHeading = bid["member_heading"]?.toString() ?? "";
    final String hourlyRate = bid["member_hourly_rate"]?.toString() ?? "0";
    final String avgReview = bid["avg_review"]?.toString() ?? "0";
    final String noOfReviews = bid["no_of_reviews"]?.toString() ?? "0";
    final String bidId = bid["bid_id"]?.toString() ?? "";
    final List buttonActions = bid["button_action"] ?? [];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// PROFILE IMAGE + HIRED BADGE
          Column(
            children: [
              GestureDetector(
                onTap: () {
                  if (memberId.isNotEmpty) {
                    Navigator.push(
                      context,
                      smoothRoute(PublicProfile(
                        memberId: memberId,
                        profileId: memberId,
                      )),
                    );
                  }
                },
                child: CircleAvatar(
                  radius: 28,
                  backgroundImage: logo.isNotEmpty
                      ? NetworkImage(logo)
                      : const AssetImage("assets/default_avatar.png") as ImageProvider,
                  child: logo.isEmpty
                      ? const Icon(Icons.person, size: 28, color: Colors.grey)
                      : null,
                ),
              ),
              if (isHired == "1")
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "Hired",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
            ],
          ),

          const SizedBox(width: 14),

          /// DETAILS
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    /// NAME (CLICKABLE)
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (memberId.isNotEmpty) {
                            Navigator.push(
                              context,
                              smoothRoute(PublicProfile(
                                memberId: memberId,
                                profileId: memberId,
                              )),
                            );
                          }
                        },
                        child: Text(
                          memberName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                    /// MORE MENU
                    GestureDetector(
                      onTap: () => _openBottomSheet(
                        actions: buttonActions,
                        bidId: bidId,
                        memberId: memberId,
                      ),
                      child: const Icon(Icons.more_vert),
                    ),
                  ],
                ),

                /// HEADING
                if (memberHeading.isNotEmpty)
                  Text(
                    memberHeading,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),

                const SizedBox(height: 12),

                /// RATE + REVIEWS
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "\$$hourlyRate/hr",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: Colors.orange),
                        const SizedBox(width: 4),
                        Text(
                          avgReview,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          " ($noOfReviews)",
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- MESSAGE SCREEN ----------------

class MessageListScreen extends StatelessWidget {
  final String projectId;
  final String bidId;

  const MessageListScreen({
    super.key,
    required this.projectId,
    required this.bidId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: Center(
        child: Text('Messages for Project: $projectId, Bid: $bidId'),
      ),
    );
  }
}

// ---------------- HIRE SCREEN ----------------

class HireScreen extends StatelessWidget {
  final String projectId;
  final String bidId;

  const HireScreen({super.key, required this.projectId, required this.bidId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hire')),
      body: Center(child: Text('Hire for Project: $projectId, Bid: $bidId')),
    );
  }
}
