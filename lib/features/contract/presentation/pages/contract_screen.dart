import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/core/widgets/milestone_contract/invoice_tab.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/milestone_contract/message_tab.dart';
import '../../../../core/widgets/milestone_contract/milestones_tab.dart';
import '../../../../core/widgets/milestone_contract/overview_tab.dart';
import '../../../../core/widgets/milestone_contract/term_tab.dart';
import '../../../../core/widgets/milestone_contract/worklog _tab.dart';
import '../../../freelancer_list/presentation/pages/hire_freelancer.dart';
import 'add_hour_page.dart';

class MilestoneContract extends StatefulWidget {
  final String contractId;
  final String contractName;
  final String? projectId;
  final String? projectTitle;
  final String? memberId;
  final String? contractStatus;
  final bool? isHourly;

  // ✅ Add these missing properties
  final String? memberName;
  final String? memberHeading;
  final String? logo;

  const MilestoneContract({
    super.key,
    this.isHourly,
    required this.contractId,
    required this.contractName,
    this.projectId,
    this.projectTitle,
    this.memberId,
    this.contractStatus,
    this.memberName, // ✅ Added
    this.memberHeading, // ✅ Added
    this.logo, // ✅ Added
  });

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
  bool allowManualHour = false;
  bool isLoadingOverview = true;
  bool isOwner = false;

  // Define tabs based on contract type
  List<String> get tabs {
    if (isHourly) {
      return [
        t('overview', fallback: "Overview"),
        t('work_logs', fallback: "Work Logs"),
        t('chatt', fallback: "Chat"),
        t('terms', fallback: "Terms"),
        t('invoice', fallback: "Invoice"),
      ];
    } else {
      return [
        t('milestonee', fallback: "Milestone"),
        t('chatt', fallback: "Chat"),
        t('terms', fallback: "Terms"),
      ];
    }
  }

  int unreadChatCount = 0;

  @override
  void initState() {
    super.initState();
    _loadMemberType();
    _fetchOverview();
    _fetchUnreadChatCount();
  }

  Future<void> _fetchUnreadChatCount() async {
    try {
      final auth = AuthUser();
      final messageRes = await auth.callApi(
        method: "GET",
        api: "/workroom/message",
        data: {"contract_id": widget.contractId},
      );
      if (messageRes != null && messageRes["status"] == 1) {
        final unread =
            int.tryParse(
              messageRes["response"]?["data"]?["active_chat"]?["unread_msg_count"]
                      ?.toString() ??
                  '0',
            ) ??
            0;
        if (mounted) {
          setState(() {
            unreadChatCount = unread;
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching unread chat count: $e");
    }
  }

  Future<void> _fetchOverview() async {
    final auth = AuthUser();
    final response = await auth.callApi(
      method: "GET",
      api: "/workroom/overview",
      extraQuery: {"contract_id": widget.contractId},
    );

    if (response != null && response['status'] == 1) {
      if (mounted) {
        setState(() {
          final data = response['response']?['data'];
          final allowManual = data?['contractDetails']?['allow_manual_hour'];
          allowManualHour = allowManual == "1" || allowManual == 1;
          isOwner = data?['is_owner'] == 1 || data?['is_owner'] == "1";
          isLoadingOverview = false;
        });
      }
    } else {
      if (mounted) {
        setState(() => isLoadingOverview = false);
      }
    }
  }

  // Load member type from shared preferences
  Future<void> _loadMemberType() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        memberType = prefs.getString('member_type') ?? '';
      });
    }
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
      if (mounted) {
        setState(() {
          _worklogsRefreshCounter++;
        });
      }

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t(
                'manual_hours_added_success',
                fallback: "Manual hours added successfully!",
              ),
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 10),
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

                  const SizedBox(width: 20),

                  /// Title
                  Expanded(
                    child: Text(
                      widget.contractName,
                      style: const TextStyle(
                        fontSize: 18,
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
                  if (isHourly && tabIndex == 1)
                    if (memberType == 'F' &&
                        allowManualHour &&
                        widget.contractStatus == "1")
                      _buildFreelancerBottomButton()
                    else if (isOwner)
                      _buildBottomButtons(),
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
          text: t('add_hour', fallback: "Add Hour"),
          icon: Icons.add_circle_outline,
          onPressed: _navigateToAddHourPage,
          isFullWidth: true,
        ),
      ),
    );
  }

  void _navigateToAddFund() {
    final TextEditingController amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          elevation: 8,
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Icon & Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFDCFCE7)),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_outlined,
                          color: AppColors.buttonPrimary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t('add_fund', fallback: "Add Fund"),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              t(
                                'add_fund_subtitle',
                                fallback: "Deposit funds into contract escrow",
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.subtitleColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Text Field
                  TextFormField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return t(
                          'enter_amount',
                          fallback: "Please enter an amount",
                        );
                      }
                      if (double.tryParse(value.trim()) == null ||
                          double.parse(value.trim()) <= 0) {
                        return t(
                          'enter_valid_amount',
                          fallback: "Please enter a valid amount",
                        );
                      }
                      return null;
                    },
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(left: 12, right: 6),
                        child: Text(
                          "\$",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 0,
                        minHeight: 0,
                      ),
                      hintText: "0.00",
                      labelText: t('amount', fallback: "Amount"),
                      labelStyle: const TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.buttonPrimary,
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.error),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            t('cancel', fallback: "Cancel"),
                            style: const TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState?.validate() ?? false) {
                              final amount = amountController.text.trim();
                              Navigator.pop(context);
                              _addFund(amount);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.buttonPrimary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            t('ok', fallback: "Add Fund"),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _addFund(String amount) async {
    final auth = AuthUser();

    final response = await auth.callApi(
      method: "POST",
      api: "/workroom/addfundtoescrow",
      data: {"cid": widget.contractId, "amount": amount},
      requireAuth: true,
    );

    if (!mounted) return;

    if (response != null && response['status'] == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t('fund_added_success', fallback: "Fund added successfully"),
          ),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t('failed_to_add_fund', fallback: "Failed to add fund"),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _navigateToNewContract() {
    // ✅ Now these properties exist on widget
    final memberNameValue = widget.memberName ?? '';
    final memberHeadingValue = widget.memberHeading ?? '';
    final logoValue = widget.logo ?? '';

    Navigator.push(
      context,
      smoothRoute(
        HireFreelancer(
          projectId: widget.projectId ?? '',
          projectTitle: widget.projectTitle ?? '',
          bidId: widget.memberId ?? '',
          memberId: widget.memberId ?? '',
          memberName: memberNameValue,
          memberHeading: memberHeadingValue,
          logo: logoValue,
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
                text: t('add_fund', fallback: "Add Fund"),
                icon: Icons.add_circle_outline,
                onPressed: _navigateToAddFund,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _bottomButton(
                text: t('new_contract', fallback: "New Contract"),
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
        mainAxisAlignment: isFullWidth
            ? MainAxisAlignment.center
            : MainAxisAlignment.center,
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
    final bool shouldScroll = tabs.length > 3;

    return Container(
      width: double.infinity,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: shouldScroll
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: List.generate(tabs.length, (index) {
                  return _tabItem(tabs[index], index, horizontalPadding: 16);
                }),
              ),
            )
          : Row(
              children: List.generate(tabs.length, (index) {
                return Expanded(
                  child: _tabItem(tabs[index], index, horizontalPadding: 2),
                );
              }),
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
          final showAddHourButton =
              memberType == 'F' &&
              allowManualHour &&
              widget.contractStatus == "1";
          return WorklogsContent(
            contractId: widget.contractId,
            key: ValueKey<int>(_worklogsRefreshCounter),
            showAddHourButton: showAddHourButton,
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

  Widget _tabItem(String title, int index, {double horizontalPadding = 16}) {
    final bool isActive = tabIndex == index;
    final bool isMessageTab =
        title.toLowerCase().contains("message") ||
        title.toLowerCase().contains("chat");

    return GestureDetector(
      onTap: () => setState(() => tabIndex = index),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isActive
                        ? const Color(0xFF1B5E20)
                        : const Color(0xFF64748B),
                  ),
                ),
                if (isMessageTab && unreadChatCount > 0)
                  Positioned(
                    top: -6,
                    right: -16,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 14,
                        minHeight: 14,
                      ),
                      child: Center(
                        child: Text(
                          "$unreadChatCount",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            Container(
              height: 3,
              width: 40,
              decoration: BoxDecoration(
                color: isActive ? const Color(0xFF1B5E20) : Colors.transparent,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(3),
                  topRight: Radius.circular(3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(width: 1, height: 25, color: Colors.black12);
  }
}
