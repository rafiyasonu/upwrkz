import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../Utils/auth_user.dart';
import '../../../features/contract/data/models/invoice_model.dart';

class InvoiceTab extends StatefulWidget {
  final bool isHourly;

  const InvoiceTab({Key? key, required this.isHourly}) : super(key: key);

  @override
  State<InvoiceTab> createState() => _InvoiceTabState();
}

class _InvoiceTabState extends State<InvoiceTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AuthUser _auth = AuthUser();

  bool isLoading = true;

  List<InvoiceModel> allInvoices = [];
  List<InvoiceModel> pendingInvoices = [];
  List<InvoiceModel> invoicedInvoices = [];
  List<InvoiceModel> rejectedInvoices = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _fetchInvoices();
  }

  Future<void> _fetchInvoices() async {
    setState(() => isLoading = true);

    final res = await _auth.callApi(
      method: "GET",
      api: "/user/invoice",
      data: {
        "page": "1",           // ✅ STRING
        "contract_id": "2",    // ✅ STRING
        "show": "all",
      },
    );

    if (res != null && res['status'] == 1) {
      final list = res['response']?['data']?['list'] ?? [];

      allInvoices = list
          .map<InvoiceModel>((e) => InvoiceModel.fromJson(e))
          .toList();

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
        padding: EdgeInsets.zero,
        dividerColor: Colors.transparent,
        indicatorPadding: EdgeInsets.zero,
        labelPadding: const EdgeInsets.symmetric(horizontal: 10),
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.black87,
        tabs: const [
          Tab(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text("All"),
            ),
          ),
          Tab(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text("Pending"),
            ),
          ),
          Tab(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text("Invoice"),
            ),
          ),
          Tab(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text("Rejected"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceListItem({
    required String invoiceNumber,
    required String status,
    required String total,
    required String date,
    required Color statusColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(invoiceNumber,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(date,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: statusColor),
                ),
              ),
              const SizedBox(height: 6),
              Text(total,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceList(List<InvoiceModel> list) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (list.isEmpty) {
      return const Center(child: Text("No invoices found"));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (_, index) {
        final invoice = list[index];

        return _buildInvoiceListItem(
          invoiceNumber: invoice.invoiceNumber,
          status: _getStatusText(invoice.invoiceStatus),
          total: "\$${invoice.total}",
          date: invoice.invoiceDate,
          statusColor: _getStatusColor(invoice.invoiceStatus),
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