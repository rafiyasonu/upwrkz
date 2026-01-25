import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

class WorklogsContent extends StatelessWidget {
  const WorklogsContent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: SizedBox(
        height: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _worklogsInnerTabs(),
            const SizedBox(height: 10),

            /// CONTENT
            Expanded(
              child: TabBarView(
                children: [
                  _allContent(),
                  _pendingContent(),
                  _worklogsInvoiceContent(),
                  _rejectedContent(),
                ],
              ),
            ),
          ],
        ),
        
      ),
      
    );
  }

  // -------------------- TABS --------------------

  Widget _worklogsInnerTabs() {
    return Container(
      padding: const EdgeInsets.all(6),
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
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.black87,
        tabs: [
          _worklogTabItem("All"),
          _worklogTabItem("Pending"),
          _worklogTabItem("Invoice"),
          _worklogTabItem("Rejected"),
        ],
      ),
    );
  }

  Widget _worklogTabItem(String text) {
    return Tab(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(text),
      ),
    );
  }

  // -------------------- ALL TAB --------------------

  Widget _allContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _workLogCard(
            date: "Jan 21, 2026 • 05:45 AM",
            status: "Pending",
            duration: "5hr 5min",
            startDate: "Jan 21, 2026",
            endDate: "Jan 21, 2026",
          ),
          const SizedBox(height: 12),
          _workLogCard(
            date: "Jan 20, 2026 • 09:30 AM",
            status: "Approved",
            duration: "3hr 45min",
            startDate: "Jan 20, 2026",
            endDate: "Jan 20, 2026",
          ),
          const SizedBox(height: 12),
          _workLogCard(
            date: "Jan 19, 2026 • 02:15 PM",
            status: "Rejected",
            duration: "2hr 30min",
            startDate: "Jan 19, 2026",
            endDate: "Jan 19, 2026",
          ),
        ],
      ),
    );
  }

  // -------------------- CARD --------------------

  Widget _workLogCard({
    required String date,
    required String status,
    required String duration,
    required String startDate,
    required String endDate,
  }) {
    Color statusColor = status == "Pending"
        ? Colors.orange
        : status == "Approved"
            ? Colors.green
            : Colors.red;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                date,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              _statusChip(status, statusColor),
            ],
          ),

          const SizedBox(height: 12),

          /// INFO
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _info("Start", startDate),
              Column(
                children: [
                  Text(
                    duration,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const Text(
                    "Total Hours",
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
              _info("End", endDate),
            ],
          ),

          const SizedBox(height: 16),

          /// CAPSULE BUTTONS BELOW CARD
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text("Reject"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text("Approve"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _info(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.black54)),
        Text(value,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }

  // -------------------- OTHER TABS --------------------

  Widget _pendingContent() =>
      const Center(child: Text("No Pending Work Logs"));

  Widget _worklogsInvoiceContent() =>
      const Center(child: Text("No Invoices Generated"));

  Widget _rejectedContent() =>
      const Center(child: Text("No Rejected Work Logs"));

  // -------------------- BOTTOM BUTTONS --------------------

}
