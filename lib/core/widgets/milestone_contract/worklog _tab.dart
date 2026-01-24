import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

class WorklogsContent extends StatelessWidget {
  const WorklogsContent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _worklogsInnerTabs(),

          Expanded( // Use Expanded for proper height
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
    );
  }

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
        labelPadding: EdgeInsets.zero,
        indicatorPadding: EdgeInsets.zero,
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(text),
      ),
    );
  }

  Widget _allContent() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.only(top: 10),
        child: Text(
          "No Result",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.red,
          ),
        ),
      ),
    );
  }

  Widget _pendingContent() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.only(top: 10),
        child: Text(
          "No Result Found",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.red,
          ),
        ),
      ),
    );
  }

  Widget _worklogsInvoiceContent() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.only(top: 10),
        child: Text(
          "No Result Found here",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.red,
          ),
        ),
      ),
    );
  }

  Widget _rejectedContent() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.only(top: 10),
        child: Text(
          "No Result Found here now",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.red,
          ),
        ),
      ),
    );
  }
}