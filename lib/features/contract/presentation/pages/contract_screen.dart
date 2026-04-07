import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/widgets/milestone_contract/invoice_tab.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/milestone_contract/message_tab.dart';
import '../../../../core/widgets/milestone_contract/milestones_tab.dart';
import '../../../../core/widgets/milestone_contract/overview_tab.dart';
import '../../../../core/widgets/milestone_contract/term_tab.dart';
import '../../../../core/widgets/milestone_contract/worklog _tab.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../freelancer_list/presentation/pages/hire_freelancer.dart';
import 'add_hour_page.dart';

class MilestoneContract extends StatefulWidget {
  final String contractId;
  final String contractName;
  final String? projectId;
  final String? projectTitle;
  final String? memberId;
  final String? contractStatus;

  const MilestoneContract({
    Key? key,
    this.isHourly,
    required this.contractId,
    required this.contractName,
    this.projectId,
    this.projectTitle,
    this.memberId,
    this.contractStatus,
  }) : super(key: key);

  final bool? isHourly;

  @override
  State<MilestoneContract> createState() => _MilestoneContractState();
}

class _MilestoneContractState extends State<MilestoneContract>
    with SingleTickerProviderStateMixin {
  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();
  int tabIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int messageTabIndex = 0;
  int worklogsTabIndex = 0;
  bool get isHourly => widget.isHourly ?? false;
  String memberType = '';
  int _worklogsRefreshCounter = 0;

  // Define tabs based on contract type
  List<String> get tabs {
    if (isHourly) {
      return ["Overview", "Work Logs", "Messages & Files", "Terms", "Invoice"];
    } else {
      return ["Milestone", "Messages & Files", "Terms"];
    }
  }

  @override
  void initState() {
    super.initState();
    _loadMemberType();
  }

  // Load member type from shared preferences
  Future<void> _loadMemberType() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      memberType = prefs.getString('member_type') ?? '';
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final maxIndex = isHourly ? 4 : 2;
    if (tabIndex > maxIndex) {
      setState(() => tabIndex = 0);
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MilestoneContract oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (tabIndex >= tabs.length) {
      setState(() {
        tabIndex = 0;
      });
    }
  }

  Future<void> _navigateToAddHourPage() async {
    final result = await Navigator.push(
      context,
      smoothRoute(AddHourPage(contractId: widget.contractId)),
    );

    // Check if hours were added successfully
    if (result == true) {
      // Increment refresh counter to trigger WorklogsContent refresh
      setState(() {
        _worklogsRefreshCounter++;
      });

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Manual hours added successfully!"),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Color(0xFFF6F4F1),
      drawer: const Sidebar(),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 15),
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

                  /// Title (FIXED)
                  Expanded(
                    child: Text(
                      widget.contractName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                      softWrap: true,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTabs(),
                            const SizedBox(height: 15),
                            _getTabContent(),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // BOTTOM BUTTONS - Only show on Work Logs tab
                  if (isHourly &&
                      widget.contractStatus == "1" &&
                      tabIndex == 1)
                    memberType == 'F'
                        ? _buildFreelancerBottomButton()
                        : _buildBottomButtons(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build bottom button for Freelancer (Add Hour button)
  Widget _buildFreelancerBottomButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        child: _bottomButton(
          text: "Add Hour",
          icon: Icons.add_circle_outline,
          onPressed: _navigateToAddHourPage,
          isFullWidth: true,
        ),
      ),
    );
  }

  void _navigateToAddFund() {
    final TextEditingController amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Fund"),
          content: TextField(
            controller: amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: "Enter amount"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green, // button background
                foregroundColor: Colors.white, // text color
              ),
              onPressed: () {
                final amount = amountController.text.trim();
                if (amount.isEmpty) return;

                Navigator.pop(context);
                _addFund(amount);
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _addFund(String amount) async {
    final auth = AuthUser();

    final response = await auth.callApi(
      method: "POST",
      api: "/workroom/addfundtoescrow",
      data: {
        "cid": widget.contractId,
        "amount": amount,
      },
      requireAuth: true,
    );

    if (response != null && response['status'] == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Fund added successfully"),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to add fund"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _navigateToNewContract() {
    Navigator.push(
      context,
      smoothRoute(
        HireFreelancer(
          projectId: widget.projectId ?? '',
          projectTitle: widget.projectTitle ?? '',
          bidId: '',
          memberId: widget.memberId ?? '',
        ),
      ),
    );
  }

  // Build bottom buttons for Work Logs tab (Client)
  Widget _buildBottomButtons() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300, width: 1)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 10),
        child: Row(
          children: [
            Expanded(
              child: _bottomButton(
                text: "Add Fund",
                icon: Icons.add_circle_outline,
                onPressed: _navigateToAddFund,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _bottomButton(
                text: "New Contract",
                icon: Icons.assignment_outlined,
                onPressed: _navigateToNewContract,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
    bool isFullWidth = false,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: Row(
        mainAxisAlignment: isFullWidth ? MainAxisAlignment.center : MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.black12),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(tabs.length, (index) {
            return Row(
              children: [
                _tabItem(tabs[index], index),
                if (index != tabs.length - 1) _verticalDivider(),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _getTabContent() {
    if (isHourly) {
      switch (tabIndex) {
        case 0:
          return OverviewTab(
            contractId: widget.contractId,
            isHourly: isHourly,
            projectId: widget.projectId,
            projectTitle: widget.projectTitle,
            memberId: widget.memberId,
          );
        case 1:
          return WorklogsContent(
            contractId: widget.contractId,
            key: ValueKey<int>(_worklogsRefreshCounter),
          );
        case 2:
          return MessagesTab(contractId: widget.contractId);
        case 3:
          return TermsTab(contractId: widget.contractId);
        case 4:
          return InvoiceTab(isHourly: isHourly, contractId: widget.contractId);
        default:
          return const SizedBox();
      }
    } else {
      switch (tabIndex) {
        case 0:
          return MilestonesTab(contractId: widget.contractId);
        case 1:
          return MessagesTab(contractId: widget.contractId);
        case 2:
          return TermsTab(contractId: widget.contractId);
        default:
          return const SizedBox();
      }
    }
  }

  Widget _tabItem(String title, int index) {
    final bool isActive = tabIndex == index;

    return GestureDetector(
      onTap: () => setState(() => tabIndex = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? AppColors.primary : Colors.black54,
            ),
          ),
        ),
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(width: 1, height: 25, color: Colors.black12);
  }
}