import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../Utils/amount_formatter.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/invoice_list_card.dart';
import '../../../../core/widgets/cards/offer_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../../core/widgets/title/section_title.dart';
import '../../../finance screens/data/models/invoice_model.dart';
import '../../../finance screens/services/invoice_service.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class Invoice extends StatefulWidget {
  const Invoice({Key? key}) : super(key: key);

  @override
  State<Invoice> createState() => _InvoiceState();
}

class _InvoiceState extends State<Invoice> {
  int selectedIndex = 0;
  final navItems = buildNavItems();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int tabIndex = 0; // 0 = All, 1 = In Progress, 2 = Completed

  final InvoiceService _invoiceService = InvoiceService();

  bool isLoading = false;
  List<InvoiceModel> allInvoices = [];

  @override
  void initState() {
    super.initState();
    _loadInvoices();
  }

  Future<void> _loadInvoices() async {
    setState(() => isLoading = true);

    allInvoices = await _invoiceService.fetchInvoices();

    setState(() => isLoading = false);
  }

  List<InvoiceModel> get filteredInvoices {
    if (tabIndex == 0) return allInvoices; // All

    if (tabIndex == 1) {
      // Pending
      return allInvoices.where((e) => e.invoiceStatus == "0").toList();
    }

    if (tabIndex == 2) {
      // Paid
      return allInvoices.where((e) => e.invoiceStatus == "1").toList();
    }

    // Rejected
    return allInvoices.where((e) => e.invoiceStatus == "2").toList();
  }

  Future<void> _openInvoice(String url) async {
    final Uri uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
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
            padding: const EdgeInsetsGeometry.fromSTEB(15, 38, 15, 30),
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
                  "Invoice List",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),

              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// ---------- TAB BAR ----------
                  _buildTabs(),

                  const SizedBox(height: 20),

                  /// ---------- TAB CONTENT ----------
                  _buildTabContent(),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ---------------- TAB BAR DESIGN ----------------
  Widget _buildTabs() {
    return Container(
      height: 45,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          _tabItem("All", 0),
          _verticalDivider(),
          _tabItem("Pending", 1),
          _verticalDivider(),
          _tabItem("Paid", 2),
          _verticalDivider(),
          _tabItem("Rejected", 3),
        ],
      ),
    );
  }

  Widget _tabItem(String title, int index) {
    final bool isActive = tabIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => tabIndex = index),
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

  /// ---------------- TAB CONTENT ----------------
  Widget _buildTabContent() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (filteredInvoices.isEmpty) {
      return const Center(child: Text("No invoices found"));
    }

    return Column(
      children: [
        ...filteredInvoices.map((invoice) {
          return GestureDetector(
            onTap: () => _openInvoice(invoice.invoiceUrl),
            child: InvoiceListCard(
              title: "Invoice #${invoice.invoiceNumber}",
              budget: AmountFormatter.withCurrency(invoice.total),
              date: DateFormatter.formatDateTime(invoice.invoiceDate),
              status: invoice.statusText,
              statusBg: _statusBg(invoice.statusText),
              statusColor: _statusColor(invoice.statusText),
            ),
          );
        }).toList(),

        const SizedBox(height: 10),
        const Center(
          child: Text(
            "Load more..",
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ),
      ],
    );
  }

  Color _statusBg(String status) {
    switch (status) {
      case "Paid":
        return const Color(0xFFD7EECE);
      case "Rejected":
        return const Color(0xFFF8D7DA);
      default:
        return const Color(0xFFFDE6BF); // Pending
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case "Paid":
        return const Color(0xFF64BE43);
      case "Rejected":
        return Colors.red;
      default:
        return const Color(0xFFFFA91D);
    }
  }
}
