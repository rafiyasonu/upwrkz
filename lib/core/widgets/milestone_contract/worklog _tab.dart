import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

/// ---------------- DUMMY MODELS & HELPERS ----------------
/// (ONLY to make file compile – replace with real ones)

class ContractModel {}

class AuthUser {
  Future<Map<String, dynamic>> callApi({
    required String method,
    required String api,
    required Map<String, dynamic> data,
    required bool requireAuth,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    return {"status": 1};
  }
}

final AuthUser _authUser = AuthUser();

/// --------------------------------------------------------

class WorklogsContent extends StatelessWidget {
  WorklogsContent({Key? key}) : super(key: key);

  final TextEditingController reasonController = TextEditingController();

  // ---------------- COMMON DIALOG ----------------

  void _showSuccess(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  // ---------------- CONFIRM ACCEPT ----------------

  void _confirmAccept(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text("Approve Work Log"),
        content: const Text("Are you sure you want to approve this work log?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            onPressed: () async {
              Navigator.pop(context);
              await AcceptContracts(context: context, contractId: 1, projectId: 1);
            },
            child: const Text("Approve" , style: TextStyle(color: Colors.white),
            )
          ),
        ],
      ),
    );
  }

  // ---------------- REJECT BOTTOM SHEET ----------------

  void _openRejectSheet(BuildContext context) {
    reasonController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Reject Work Log",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Enter rejection reason",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancel"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    onPressed: () async {
                      if (reasonController.text.trim().isEmpty) return;
                      Navigator.pop(context);
                      await RejectContracts(
                        context: context,
                        contractId: 1,
                        projectId: 1,
                      );
                    },
                    child: const Text("Submit", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- API METHODS ----------------

  Future<List<ContractModel>> AcceptContracts({
    required BuildContext context,
    required int contractId,
    required int projectId,
  }) async {
    final response = await _authUser.callApi(
      method: "CUSTOM_POST",
      api: "/project/accepted_contracts",
      data: {
        "contract_id": contractId.toString(),
        "project_id": projectId.toString(),
      },
      requireAuth: true,
    );

    if (response["status"] == 1) {
      _showSuccess(context, "Work log approved successfully!");
    }

    return [];
  }

  Future<List<ContractModel>> RejectContracts({
    required BuildContext context,
    required int contractId,
    required int projectId,
  }) async {
    final response = await _authUser.callApi(
      method: "CUSTOM_POST",
      api: "/project/reject_contracts",
      data: {
        "contract_id": contractId.toString(),
        "project_id": projectId.toString(),
        "reason": reasonController.text,
      },
      requireAuth: true,
    );

    if (response["status"] == 1) {
      _showSuccess(context, "Work log rejected successfully!");
    }

    return [];
  }

  // ---------------- BUILD ----------------

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: SizedBox(
        height: 400,
        child: Column(
          children: [
            _worklogsInnerTabs(),
            const SizedBox(height: 10),
            Expanded(
              child: TabBarView(
                children: [
                  _allContent(context),
                  const Center(child: Text("No Pending Work Logs")),
                  const Center(child: Text("No Invoices Generated")),
                  const Center(child: Text("No Rejected Work Logs")),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- TABS ----------------

  Widget _worklogsInnerTabs() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const TabBar(
        isScrollable: true,
        dividerColor: Colors.transparent,
        tabs: [
          Tab(text: "All"),
          Tab(text: "Pending"),
          Tab(text: "Invoice"),
          Tab(text: "Rejected"),
        ],
      ),
    );
  }

  // ---------------- ALL TAB ----------------

  Widget _allContent(BuildContext context) {
    return SingleChildScrollView(
      child: _workLogCard(
        context: context,
        date: "Jan 21, 2026 • 05:45 AM",
        status: "Pending",
        duration: "5hr 5min",
        startDate: "Jan 21, 2026",
        endDate: "Jan 21, 2026",
      ),
    );
  }

  // ---------------- CARD ----------------

  Widget _workLogCard({
    required BuildContext context,
    required String date,
    required String status,
    required String duration,
    required String startDate,
    required String endDate,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(date, style: const TextStyle(fontWeight: FontWeight.w600)),
              _statusChip(status),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _info("Start", startDate),
              Column(
                children: [
                  Text(duration,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary)),
                  const Text("Total Hours",
                      style: TextStyle(fontSize: 12)),
                ],
              ),
              _info("End", endDate),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _openRejectSheet(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text("Reject"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _confirmAccept(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text("Approve",
                      style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange),
      ),
      child: const Text(
        "Pending",
        style: TextStyle(color: Colors.orange, fontSize: 12),
      ),
    );
  }

  Widget _info(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
