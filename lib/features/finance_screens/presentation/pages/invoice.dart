import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../Utils/amount_formatter.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/invoice_list_card.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../finance screens/data/models/invoice_model.dart';
import '../../../finance screens/services/invoice_service.dart';

class Invoice extends StatefulWidget {
  const Invoice({super.key});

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
  bool isLoadingMore = false;
  bool hasMoreData = true;
  int currentPage = 1;

  List<InvoiceModel> allInvoices = [];

  // Separate lists for each tab to maintain pagination state
  Map<int, List<InvoiceModel>> tabInvoices = {
    0: [], // All
    1: [], // Pending
    2: [], // Paid
    3: [], // Rejected
  };

  Map<int, int> tabPages = {0: 1, 1: 1, 2: 1, 3: 1};

  Map<int, bool> tabHasMore = {0: true, 1: true, 2: true, 3: true};

  Map<int, bool> tabLoadingMore = {0: false, 1: false, 2: false, 3: false};

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadInvoices();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreInvoices();
    }
  }

  Future<void> _loadInvoices() async {
    setState(() {
      isLoading = true;
      currentPage = 1;
      hasMoreData = true;
    });

    final invoices = await _invoiceService.fetchInvoices(
      page: currentPage,
      show: _getShowParam(),
    );

    setState(() {
      allInvoices = invoices;
      isLoading = false;
      hasMoreData = invoices.length >= 10; // Assuming 10 items per page
    });
  }

  Future<void> _loadMoreInvoices() async {
    if (isLoadingMore || !hasMoreData) return;

    setState(() {
      isLoadingMore = true;
    });

    final nextPage = currentPage + 1;
    final moreInvoices = await _invoiceService.fetchInvoices(
      page: nextPage,
      show: _getShowParam(),
    );

    setState(() {
      if (moreInvoices.isNotEmpty) {
        allInvoices.addAll(moreInvoices);
        currentPage = nextPage;
        hasMoreData = moreInvoices.length >= 10;
      } else {
        hasMoreData = false;
      }
      isLoadingMore = false;
    });
  }

  String _getShowParam() {
    switch (tabIndex) {
      case 1:
        return "pending";
      case 2:
        return "completed";
      case 3:
        return "rejected";
      default:
        return "all";
    }
  }

  List<InvoiceModel> get filteredInvoices {
    return allInvoices;
  }

  Future<void> _openInvoice(String url) async {
    final Uri uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }

  void _onTabChange(int index) {
    setState(() {
      tabIndex = index;
    });

    // Check if we already have data for this tab
    if (tabInvoices[tabIndex]!.isEmpty) {
      _loadInvoicesForTab();
    } else {
      setState(() {
        allInvoices = tabInvoices[tabIndex]!;
        currentPage = tabPages[tabIndex]!;
        hasMoreData = tabHasMore[tabIndex]!;
      });
    }
  }

  Future<void> _loadInvoicesForTab() async {
    setState(() {
      isLoading = true;
    });

    final invoices = await _invoiceService.fetchInvoices(
      page: 1,
      show: _getShowParam(),
    );

    setState(() {
      tabInvoices[tabIndex] = invoices;
      tabPages[tabIndex] = 1;
      tabHasMore[tabIndex] = invoices.length >= 10;
      allInvoices = invoices;
      currentPage = 1;
      hasMoreData = invoices.length >= 10;
      isLoading = false;
    });
  }

  Future<void> _loadMoreForTab() async {
    if (tabLoadingMore[tabIndex]! || !tabHasMore[tabIndex]!) return;

    setState(() {
      tabLoadingMore[tabIndex] = true;
    });

    final nextPage = tabPages[tabIndex]! + 1;
    final moreInvoices = await _invoiceService.fetchInvoices(
      page: nextPage,
      show: _getShowParam(),
    );

    setState(() {
      if (moreInvoices.isNotEmpty) {
        tabInvoices[tabIndex]!.addAll(moreInvoices);
        tabPages[tabIndex] = nextPage;
        tabHasMore[tabIndex] = moreInvoices.length >= 10;
        allInvoices = tabInvoices[tabIndex]!;
      } else {
        tabHasMore[tabIndex] = false;
      }
      tabLoadingMore[tabIndex] = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color.fromARGB(255, 253, 252, 250),
      drawer: const Sidebar(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsGeometry.fromSTEB(15, 40, 15, 30),
            child: Row(
              children: [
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
                const SizedBox(width: 15),
                Text(
                  t('invoice_list', fallback: "Invoice List"),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController, // Add controller
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTabs(),
                  const SizedBox(height: 20),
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
          _tabItem(t('all', fallback: "All"), 0),
          _verticalDivider(),
          _tabItem(t('pending', fallback: "Pending"), 1),
          _verticalDivider(),
          _tabItem(t('paid_invoice', fallback: "Paid"), 2),
          _verticalDivider(),
          _tabItem(t('rejected', fallback: "Rejected"), 3),
        ],
      ),
    );
  }

  Widget _tabItem(String title, int index) {
    final bool isActive = tabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => _onTabChange(index), // Use the new method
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

  Widget _buildTabContent() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (filteredInvoices.isEmpty) {
      return Center(
        child: Text(t('no_invoices_found', fallback: "No invoices found")),
      );
    }

    return Column(
      children: [
        ...filteredInvoices.map((invoice) {
          return GestureDetector(
            onTap: () => _openInvoice(invoice.invoiceUrl),
            child: InvoiceListCard(
              title: t(
                'invoice_hash',
                fallback: "Invoice #${invoice.invoiceNumber}",
              ),
              budget: AmountFormatter.withCurrency(invoice.total),
              date: DateFormatter.formatDateTime(invoice.invoiceDate),
              status: invoice.statusText,
              statusBg: _statusBg(invoice.statusText),
              statusColor: _statusColor(invoice.statusText),
            ),
          );
        }),

        // Show loading indicator at bottom
        if (isLoadingMore || tabLoadingMore[tabIndex]!)
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          ),

        // Show "No more data" message
        if (!hasMoreData && filteredInvoices.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Text(
                t('no_more_invoices', fallback: "No more invoices to load"),
                style: const TextStyle(color: Colors.grey),
              ),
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
        return const Color(0xFFFDE6BF);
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
