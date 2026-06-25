import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../Utils/auth_user.dart';
import '../../../features/contract/data/models/invoice_model.dart';

class InvoiceTab extends StatefulWidget {
  final String contractId;
  final bool isHourly;

  const InvoiceTab({
    super.key,
    required this.isHourly,
    required this.contractId,
  });

  @override
  State<InvoiceTab> createState() => _InvoiceTabState();
}

class _InvoiceTabState extends State<InvoiceTab>
    with SingleTickerProviderStateMixin {
  String? memberType;
  late TabController _tabController;
  final AuthUser _auth = AuthUser();

  bool isLoading = true;

  List<InvoiceModel> allInvoices = [];
  List<InvoiceModel> pendingInvoices = [];
  List<InvoiceModel> invoicedInvoices = [];
  List<InvoiceModel> rejectedInvoices = [];

  Future<void> _actionInvoice({
    required String invoiceId,
    required String actionType, // accept | deny
  }) async {
    const apiUrl = "/workroom/action_invoice";

    // 🔍 LOG REQUEST
    debugPrint("➡️ API CALL");
    debugPrint("URL: $apiUrl");
    debugPrint("Payload: { sid: $invoiceId, action_type: $actionType }");

    final res = await _auth.callApi(
      method: "POST",
      api: apiUrl,
      data: {"sid": invoiceId, "action_type": actionType},
    );

    // 🔍 LOG RAW RESPONSE
    debugPrint("⬅️ API RESPONSE:");
    debugPrint(res.toString());

    if (res != null && res['status'] == 1) {
      final data = res['response']?['data'];

      // 🔍 LOG RESPONSE DATA
      debugPrint("📦 Parsed Data:");
      debugPrint(data.toString());

      if (data != null && data['status'] == 1) {
        final isAccepted = actionType == "accept";

        final message =
            data['message'] ??
            (isAccepted
                ? "Invoice accepted successfully."
                : "Invoice rejected successfully.");

        // ✅ LOG SUCCESS / REJECT MESSAGE
        debugPrint(
          isAccepted
              ? "✅ INVOICE ACCEPT SUCCESS: $message"
              : "❌ INVOICE REJECT SUCCESS: $message",
        );

        _showActionPopup(
          title: isAccepted ? "Invoice Accepted" : "Invoice Rejected",
          message: message,
          color: isAccepted ? Colors.green : Colors.red,
        );

        // 🔄 Refresh list
        _fetchInvoices();
      } else {
        final errorMsg = data?['message'] ?? "Action failed";

        // ❌ LOG FAILURE MESSAGE
        debugPrint("❌ ACTION FAILED: $errorMsg");
        _showError(errorMsg);
      }
    } else {
      // ❌ LOG API ERROR
      final errorMsg =
          res?['message'] ??
          res?['response']?['message'] ??
          "Something went wrong";

      debugPrint("❌ API ERROR: $errorMsg");
      _showError(errorMsg);
    }
  }

  Future<void> _launchURL(String urlString) async {
    if (urlString.isEmpty) {
      _showError("Invoice URL is empty");
      return;
    }

    final Uri url = Uri.parse(urlString);
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        _showError("Could not launch invoice URL");
      }
    } catch (e) {
      _showError("Error launching URL: $e");
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showActionPopup({
    required String title,
    required String message,
    required Color color,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          backgroundColor: Colors.white, // 🎨 background color
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          contentPadding: const EdgeInsets.fromLTRB(
            24,
            16,
            24,
            8,
          ), // ⬇ reduce gap
          actionsPadding: const EdgeInsets.only(
            right: 12,
            bottom: 8,
          ), // ⬇ tighter
          title: Row(
            children: [
              Icon(Icons.check_circle, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          content: Text(message, style: const TextStyle(fontSize: 16)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _initializeMemberType();
    _tabController = TabController(length: 4, vsync: this);
    _fetchInvoices();
  }

  Future<void> _initializeMemberType() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      memberType = prefs.getString('member_type');
    });
  }

  Future<void> _fetchInvoices() async {
    setState(() => isLoading = true);

    final res = await _auth.callApi(
      method: "GET",
      api: "/user/invoice",
      data: {
        "page": "1",
        "contract_id": widget.contractId, // ✅ THIS is what was missing earlier
        "show": "all",
      },
    );

    if (res != null && res['status'] == 1) {
      final list = res['response']?['data']?['list'] ?? [];

      allInvoices = list
          .map<InvoiceModel>((e) => InvoiceModel.fromJson(e))
          .toList();

      pendingInvoices = allInvoices
          .where((e) => e.invoiceStatus == "0")
          .toList();

      invoicedInvoices = allInvoices
          .where((e) => e.invoiceStatus == "1")
          .toList();

      rejectedInvoices = allInvoices
          .where((e) => e.invoiceStatus == "2")
          .toList();
    }

    setState(() => isLoading = false);
  }

  @override
  void didUpdateWidget(covariant InvoiceTab oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.contractId != widget.contractId) {
      _fetchInvoices(); // 🔄 reload when contract changes
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildTopTabs(),
        const SizedBox(height: 0),
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildInvoiceList(
                allInvoices,
                null,
              ), // All -> according to status
              _buildInvoiceList(
                pendingInvoices,
                const Color(0xFFE65100),
              ), // Pending -> Orangish
              _buildInvoiceList(
                invoicedInvoices,
                const Color(0xFF1565C0),
              ), // Paid -> Blueish
              _buildInvoiceList(
                rejectedInvoices,
                const Color(0xFFC62828),
              ), // Rejected -> Redish
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTopTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color.fromARGB(
          255,
          240,
          250,
          241,
        ), // Modern light track background
        borderRadius: BorderRadius.circular(10),
      ),
      child: SizedBox(
        height: 32, // Constrained decreased height
        child: TabBar(
          controller: _tabController,
          isScrollable: false, // Not scrollable
          dividerColor: Colors.transparent,
          labelColor: Colors.white,
          unselectedLabelColor: const Color.fromARGB(255, 64, 72, 84),
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: AppColors.primary,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.2),
                blurRadius: 3,
                offset: const Offset(0, 1.5),
              ),
            ],
          ),
          labelPadding: EdgeInsets.zero,
          tabs: const [
            Tab(text: "All"),
            Tab(text: "Pending"),
            Tab(text: "Paid"),
            Tab(text: "Rejected"),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceListItem({
    required String invoiceNumber,
    required String status,
    required String invoiceStatus,
    required String total,
    required String date,
    required Color statusColor,
    required String memberType,
    required Color themeColor,
    VoidCallback? onView,
    VoidCallback? onAccept,
    VoidCallback? onReject,
  }) {
    final Color badgeBgColor;
    final Color badgeTextColor;
    final Color invoiceNumColor;
    final Widget leftIcon;

    switch (invoiceStatus) {
      case "1": // Paid
        badgeBgColor = const Color(0xFFE8F5E9);
        badgeTextColor = const Color(0xFF2E7D32);
        invoiceNumColor = const Color(0xFF0056C6);
        leftIcon = const Icon(
          Icons.description_outlined,
          color: Color(0xFF2E7D32),
          size: 20,
        );
        break;
      case "2": // Rejected
        badgeBgColor = const Color(0xFFFFEBEE);
        badgeTextColor = const Color(0xFFC62828);
        invoiceNumColor = const Color(0xFFC62828);
        leftIcon = Stack(
          alignment: Alignment.center,
          children: [
            const Icon(
              Icons.description_outlined,
              color: Color(0xFFC62828),
              size: 20,
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(0.5),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cancel,
                  color: Color(0xFFC62828),
                  size: 9,
                ),
              ),
            ),
          ],
        );
        break;
      case "0": // Pending
      default:
        badgeBgColor = const Color(0xFFFFF3E0);
        badgeTextColor = const Color(0xFFE65100);
        invoiceNumColor = const Color(0xFFE65100);
        leftIcon = const Icon(
          Icons.description_outlined,
          color: Color(0xFFE65100),
          size: 20,
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 14, left: 8, right: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left status-colored document icon in a circle
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: badgeBgColor,
              shape: BoxShape.circle,
            ),
            child: Center(child: leftIcon),
          ),
          const SizedBox(width: 14),

          // Middle details column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invoiceNumber,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: invoiceNumColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  total,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),

          // Right status badge and action button
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeBgColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: badgeTextColor,
                  ),
                ),
              ),
              const SizedBox(
                height: 24,
              ), // Spacer between badge and action button
              // Action Buttons
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // View Button (Eye icon)
                  _actionButton(
                    icon: Icons.visibility_outlined,
                    color: const Color(0xFF2E7D32),
                    onTap: onView,
                    outlined: true,
                  ),

                  // Accept / Reject buttons (if Pending and user is Client)
                  if (memberType == 'C' && invoiceStatus == "0") ...[
                    const SizedBox(width: 8),
                    _actionButton(
                      icon: Icons.check,
                      color: const Color(0xFF2E7D32),
                      onTap: onAccept,
                    ),
                    const SizedBox(width: 8),
                    _actionButton(
                      icon: Icons.close,
                      color: const Color(0xFFC62828),
                      onTap: onReject,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required Color color,
    required VoidCallback? onTap,
    bool outlined = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: outlined ? Colors.transparent : color,
          borderRadius: BorderRadius.circular(6),
          border: outlined ? Border.all(color: color, width: 1.2) : null,
        ),
        child: Icon(icon, size: 16, color: outlined ? color : Colors.white),
      ),
    );
  }

  Widget _buildInvoiceList(List<InvoiceModel> list, Color? themeColor) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (list.isEmpty) {
      return const Center(child: Text("No invoices found"));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
      itemCount: list.length,
      itemBuilder: (_, index) {
        final invoice = list[index];
        final cardThemeColor =
            themeColor ?? _getInvoiceThemeColor(invoice.invoiceStatus);

        return _buildInvoiceListItem(
          invoiceNumber: invoice.invoiceNumber,
          status: _getStatusText(invoice.invoiceStatus),
          invoiceStatus: invoice.invoiceStatus,
          total: "\$${invoice.total}",
          date: invoice.invoiceDate,
          statusColor: _getStatusColor(invoice.invoiceStatus),
          memberType: memberType ?? 'F',
          themeColor: cardThemeColor,
          onView: () => _launchURL(invoice.invoiceUrl),
          onAccept: () {
            _actionInvoice(invoiceId: invoice.invoiceId, actionType: "accept");
          },
          onReject: () {
            _actionInvoice(invoiceId: invoice.invoiceId, actionType: "deny");
          },
        );
      },
    );
  }

  String _getStatusText(String status) {
    switch (status) {
      case "0":
        return "Pending";
      case "1":
        return "Paid";
      case "2":
        return "Rejected";
      default:
        return "Unknown";
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "0":
        return Colors.orange;
      case "1":
        return Colors.green;
      case "2":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getInvoiceThemeColor(String status) {
    switch (status) {
      case "0":
        return const Color(0xFFE65100); // Orangish (Pending)
      case "1":
        return const Color(0xFF1565C0); // Blueish (Paid)
      case "2":
        return const Color(0xFFC62828); // Redish (Rejected)
      default:
        return const Color(0xFF2E7D32); // Greenish fallback (All default)
    }
  }
}
