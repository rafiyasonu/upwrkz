import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../Utils/auth_user.dart';
import '../../../features/contract/data/models/worklog_model.dart';

class WorklogsContent extends StatefulWidget {
  final String contractId;

  const WorklogsContent({Key? key, required this.contractId}) : super(key: key);

  @override
  State<WorklogsContent> createState() => _WorklogsContentState();
}
class _WorklogsContentState extends State<WorklogsContent> {
  final TextEditingController reasonController = TextEditingController();

  final AuthUser _auth = AuthUser();

  bool isLoading = true;
  List<WorkLog> allLogs = [];

  @override
  void initState() {
    super.initState();
    _fetchWorkLogs();
  }

  Future<void> _fetchWorkLogs() async {
    final response = await _auth.callApi(
      method: "GET",
      api: "/workroom/worklog",
      extraQuery: {
        "contract_id": widget.contractId,
        "page": 1,
      },
    );

    debugPrint("WORKLOG RESPONSE: $response");

    if (response != null && response['status'] == 1) {
      final list = response['response']?['data']?['list'] ?? [];

      setState(() {
        allLogs = List<WorkLog>.from(
          list.map((e) => WorkLog.fromJson(e)),
        );
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  List<WorkLog> get pendingLogs =>
      allLogs.where((e) => e.isPending).toList();

  List<WorkLog> get approvedLogs =>
      allLogs.where((e) => e.isApproved).toList();

  List<WorkLog> get rejectedLogs =>
      allLogs.where((e) => e.isRejected).toList();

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
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(
                children: [
                  _workLogList(context, allLogs),
                  _workLogList(context, pendingLogs),
                  _workLogList(context, approvedLogs),
                  _workLogList(context, rejectedLogs),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- TABS ----------------
  Widget _workLogList(BuildContext context, List<WorkLog> logs) {
    if (logs.isEmpty) {
      return const Center(child: Text("No Work Logs"));
    }

    return ListView.builder(
      itemCount: logs.length,
      itemBuilder: (context, index) {
        final log = logs[index];

        return _workLogCard(
          context: context,
          title: log.title,
          details: log.details,
          date: log.regDate,
          status: log.status,
          duration: log.formattedDuration,
          startDate: log.startTime,
          endDate: log.endTime,
          rejectReason: log.rejectReason,
          canApprove: log.isPending,
        );

      },
    );
  }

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

  // ---------------- CARD ----------------

  Widget _workLogCard({
    required BuildContext context,
    required String title,
    required String details,
    required String date,
    required String status,
    required String duration,
    required String startDate,
    required String endDate,
    required String rejectReason,
    required bool canApprove,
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
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(date, style: const TextStyle(fontWeight: FontWeight.w500)),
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
          if (details.isNotEmpty) ...[
            const SizedBox(height: 6),

            // 🔹 Log Details
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                details,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          if (status == "2") ...[
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(
                    color: Colors.red,
                    width: 4,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Submission got rejected",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Reason: ${rejectReason.isNotEmpty ? rejectReason : "Not specified"}",
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          if (canApprove) Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _openRejectSheet(context),
                  child: const Text("Reject"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _confirmAccept(context),
                  child: const Text("Approve"),
                ),
              ),
            ],
          )
        ],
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
