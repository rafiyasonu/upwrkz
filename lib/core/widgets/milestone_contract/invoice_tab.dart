import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

class InvoiceTab extends StatefulWidget {
  final bool isHourly;

  const InvoiceTab({Key? key, required this.isHourly}) : super(key: key);

  @override
  State<InvoiceTab> createState() => _InvoiceTabState();
}

class _InvoiceTabState extends State<InvoiceTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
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
        // Use a SizedBox with expanded height instead of Expanded
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.6, // Adjust this as needed
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildAllInvoices(),
              _buildPendingInvoices(),
              _buildInvoicedTab(),
              _buildRejectedInvoices(),
            ],
          ),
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
        padding: EdgeInsets.zero, // 👈 removes left & right margin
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

  Widget _buildAllInvoices() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            _buildPendingHeader(
              count: 97,
              amount: "\$9.60",
              date: "2026-01-21 06:50:14",
            ),
            const SizedBox(height: 16),
            _buildInvoiceCard(
              date: "2026-01-25",
              startTime: "09:37",
              endTime: "11:37",
              duration: "2hr 0min",
              description: "Work session - Project Development",
              rate: "\$50/hr",
              amount: "\$100.00",
              status: "Completed",
              statusColor: Colors.green,
            ),
            const SizedBox(height: 12),
            _buildInvoiceCard(
              date: "2026-01-24",
              startTime: "14:00",
              endTime: "16:30",
              duration: "2hr 30min",
              description: "Client Meeting & Requirements",
              rate: "\$50/hr",
              amount: "\$125.00",
              status: "Pending",
              statusColor: Colors.orange,
            ),
            const SizedBox(height: 12),
            _buildInvoiceCard(
              date: "2026-01-21",
              startTime: "06:50",
              endTime: "14:50",
              duration: "8hr 0min",
              description: "Full day development work",
              rate: "\$50/hr",
              amount: "\$400.00",
              status: "Pending",
              statusColor: Colors.orange,
            ),
            const SizedBox(height: 12),
            _buildInvoiceCard(
              date: "2026-01-20",
              startTime: "09:00",
              endTime: "13:00",
              duration: "4hr 0min",
              description: "UI/UX Design session",
              rate: "\$45/hr",
              amount: "\$180.00",
              status: "Invoiced",
              statusColor: Colors.blue,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingInvoices() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildPendingHeader(
              count: 97,
              amount: "\$9.60",
              date: "2026-01-21 06:50:14",
            ),
            const SizedBox(height: 16),
            _buildInvoiceCard(
              date: "2026-01-21",
              startTime: "06:50",
              endTime: "14:50",
              duration: "8hr 0min",
              description: "Full day development work",
              rate: "\$50/hr",
              amount: "\$400.00",
              status: "Pending",
              statusColor: Colors.orange,
              isLatest: true,
            ),
            const SizedBox(height: 12),
            _buildInvoiceCard(
              date: "2026-01-20",
              startTime: "09:00",
              endTime: "17:00",
              duration: "8hr 0min",
              description: "UI/UX Design implementation",
              rate: "\$45/hr",
              amount: "\$360.00",
              status: "Pending",
              statusColor: Colors.orange,
            ),
            const SizedBox(height: 12),
            _buildInvoiceCard(
              date: "2026-01-19",
              startTime: "10:30",
              endTime: "18:30",
              duration: "8hr 0min",
              description: "Backend API development",
              rate: "\$55/hr",
              amount: "\$440.00",
              status: "Pending",
              statusColor: Colors.orange,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoicedTab() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInvoiceCard(
              date: "2026-01-25",
              startTime: "09:37",
              endTime: "11:37",
              duration: "2hr 0min",
              description: "Work session - Project Development",
              rate: "\$50/hr",
              amount: "\$100.00",
              status: "Invoiced",
              statusColor: Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildInvoiceCard(
              date: "2026-01-20",
              startTime: "09:00",
              endTime: "13:00",
              duration: "4hr 0min",
              description: "UI/UX Design session",
              rate: "\$45/hr",
              amount: "\$180.00",
              status: "Invoiced",
              statusColor: Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildInvoiceCard(
              date: "2026-01-14",
              startTime: "10:00",
              endTime: "16:00",
              duration: "6hr 0min",
              description: "Previous project completion",
              rate: "\$50/hr",
              amount: "\$300.00",
              status: "Paid",
              statusColor: Colors.green,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildRejectedInvoices() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              "No rejected invoices",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "All your invoices are currently approved",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingHeader({
    required int count,
    required String amount,
    required String date,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.orange.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: Count and "Pending" text
                Row(
                  children: [
                    Text(
                      "$count",
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.orange,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Pending",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.orange,
                            height: 1.0,
                          ),
                        ),
                        Text(
                          amount,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.orange,
                            height: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Date row
                Text(
                  "Date: $date",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Text(
              "$count",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceCard({
    required String date,
    required String startTime,
    required String endTime,
    required String duration,
    required String description,
    required String rate,
    required String amount,
    required String status,
    required Color statusColor,
    bool isLatest = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: isLatest ? Colors.orange.withOpacity(0.3) : Colors.grey.shade200,
          width: isLatest ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    date,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  if (isLatest) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        "Latest",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withOpacity(0.3)),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildTimeInfo("Start", startTime),
              const SizedBox(width: 16),
              _buildTimeInfo("End", endTime),
              const SizedBox(width: 16),
              _buildTimeInfo("Duration", duration),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Colors.grey),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Rate",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    rate,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    "Amount",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    amount,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}