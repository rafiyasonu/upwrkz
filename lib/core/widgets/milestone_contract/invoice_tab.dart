import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../Utils/auth_user.dart';
import '../../../features/contract/data/models/invoice_model.dart';

class InvoiceTab extends StatefulWidget {
  final String contractId;
  final bool isHourly;

  const InvoiceTab({super.key, required this.isHourly, required this.contractId,});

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
      data: {
        "sid": invoiceId,
        "action_type": actionType,
      },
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

        final message = data['message'] ??
            (isAccepted
                ? "Invoice accepted successfully."
                : "Invoice rejected successfully.");

        // ✅ LOG SUCCESS / REJECT MESSAGE
        debugPrint(isAccepted
            ? "✅ INVOICE ACCEPT SUCCESS: $message"
            : "❌ INVOICE REJECT SUCCESS: $message");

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
      final errorMsg = res?['message'] ?? 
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
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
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
          contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 8), // ⬇ reduce gap
          actionsPadding: const EdgeInsets.only(right: 12, bottom: 8), // ⬇ tighter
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
          content: Text(
            message,
            style: const TextStyle(fontSize: 16),
          ),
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

      allInvoices =
          list.map<InvoiceModel>((e) => InvoiceModel.fromJson(e)).toList();

      pendingInvoices =
          allInvoices.where((e) => e.invoiceStatus == "0").toList();

      invoicedInvoices =
          allInvoices.where((e) => e.invoiceStatus == "1").toList();

      rejectedInvoices =
          allInvoices.where((e) => e.invoiceStatus == "2").toList();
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
        const SizedBox(height: 16),
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildInvoiceList(allInvoices),
              _buildInvoiceList(pendingInvoices),
              _buildInvoiceList(invoicedInvoices),
              _buildInvoiceList(rejectedInvoices),
            ],
          )
        ),
      ],
    );
  }

  Widget _buildTopTabs() {
    return Container(
      padding: const EdgeInsets.all(6),
      margin: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,

        // 🔥 THIS is the key
        tabAlignment: TabAlignment.start,

        padding: EdgeInsets.zero,
        labelPadding: const EdgeInsets.symmetric(horizontal: 0),

        dividerColor: Colors.transparent,
        indicatorPadding: EdgeInsets.zero,

        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.black87,
        tabs: const [
          Tab(child: Padding(
            padding: EdgeInsetsGeometry.fromSTEB(18, 0, 15, 0),
            child: Text("All"),
          )),
          Tab(child: Padding(
            padding: EdgeInsetsGeometry.fromSTEB(18, 0, 15, 0),
            child: Text("Pending"),
          )),
          Tab(child: Padding(
            padding: EdgeInsetsGeometry.fromSTEB(18, 0, 15, 0),
            child: Text("Paid"),
          )),
          Tab(child: Padding(
            padding: EdgeInsetsGeometry.fromSTEB(18, 0, 15, 0),
            child: Text("Rejected"),
          )),
        ],
      ),
    );
  }

  Widget _buildInvoiceListItem({
    required String invoiceNumber,
    required String status,
    required String invoiceStatus, // 👈 ADD THIS
    required String total,
    required String date,
    required Color statusColor,
    required String memberType,
    VoidCallback? onView,
    VoidCallback? onAccept,
    VoidCallback? onReject,
  }) {
    return InkWell(
      onTap: onView,
      borderRadius: BorderRadius.circular(12),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// TOP ROW
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    invoiceNumber,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date,
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),

              /// STATUS
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          /// BOTTOM ROW
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                total,
                style:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),

              /// ACTION BUTTONS
              Row(
                children: [
                  _actionButton(
                    icon: Icons.visibility,
                    color: AppColors.primary,
                    onTap: onView,
                    outlined: true,
                  ),

                  if (memberType == 'C' && invoiceStatus == "0") ...[
                    const SizedBox(width: 8),
                    _actionButton(
                      icon: Icons.check,
                      color: Colors.green,
                      onTap: onAccept,
                    ),
                    const SizedBox(width: 8),
                    _actionButton(
                      icon: Icons.close,
                      color: Colors.red,
                      onTap: onReject,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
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
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: outlined ? Colors.transparent : color,
          borderRadius: BorderRadius.circular(8),
          border: outlined ? Border.all(color: color) : null,
        ),
        child: Icon(
          icon,
          size: 18,
          color: outlined ? color : Colors.white,
        ),
      ),
    );
  }

  Widget _buildInvoiceList(List<InvoiceModel> list) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (list.isEmpty) {
      return const Center(child: Text("No invoices found"));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
      itemCount: list.length,
      itemBuilder: (_, index) {
        final invoice = list[index];

        return _buildInvoiceListItem(
          invoiceNumber: invoice.invoiceNumber,
          status: _getStatusText(invoice.invoiceStatus),
          invoiceStatus: invoice.invoiceStatus, // 👈 PASS HERE
          total: "\$${invoice.total}",
          date: invoice.invoiceDate,
          statusColor: _getStatusColor(invoice.invoiceStatus),
          memberType: memberType ?? 'F',
          onView: () => _launchURL(invoice.invoiceUrl),
          onAccept: () {
            _actionInvoice(
              invoiceId: invoice.invoiceId,
              actionType: "accept",
            );
          },
          onReject: () {
            _actionInvoice(
              invoiceId: invoice.invoiceId,
              actionType: "deny",
            );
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

}