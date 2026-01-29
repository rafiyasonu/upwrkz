import 'package:flutter/material.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/end_contract_screen.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/make_dispute.dart';
import '../../../Utils/auth_user.dart';
import '../../../features/contract/data/models/overview_model.dart';
import '../buttons/full_width_button.dart';

// 👇 IMPORT YOUR MODELS FILE
// make sure all models are in this file or imported correctly
// import 'workroom_overview_models.dart';

class OverviewTab extends StatefulWidget {
  final String contractId;

  const OverviewTab({super.key, required this.contractId,});

  @override
  State<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<OverviewTab> {
  final AuthUser _auth = AuthUser();

  ContractDetails? contract; // ✅ CORRECT TYPE
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchOverview();
  }

  Future<void> _fetchOverview() async {
    print("contractid: ${widget.contractId}");

    final response = await _auth.callApi(
      method: "GET",
      api: "/workroom/overview",
      extraQuery: {
        "contract_id": widget.contractId, // ✅ FIXED
      },
    );

    debugPrint("OVERVIEW RESPONSE: $response");

    if (response != null && response['status'] == 1) {
      final parsed = WorkroomOverviewResponse.fromJson(response);

      setState(() {
        contract = parsed.data?.contractDetails;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Widget _activityRow(String title, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 15)),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    // 1️⃣ Still loading
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2️⃣ API returned but no contract data
    if (contract == null) {
      return const Center(
        child: Text("Contract details not available"),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// PROFILE CARD
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(15, 15, 0, 0),
                child: CircleAvatar(
                  radius: 22.5,
                  backgroundImage:
                  AssetImage("assets/images/profileimg.png"),
                ),
              ),
              const SizedBox(width: 12),

              /// MAIN CONTENT
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding:
                      const EdgeInsets.fromLTRB(0, 15, 10, 0),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            contract!.contractor.memberName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          GestureDetector(
                            onTapDown: (details) {
                              _showInvoiceMenu(
                                  context, details.globalPosition);
                            },
                            child: const Icon(Icons.more_vert),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding:
                      const EdgeInsets.fromLTRB(0, 0, 10, 0),
                      child: Text(
                        contract!.contractor.memberHeading,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ],
          ),
        ),

        /// STATS CARD
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _activityRow("Total Bill", "\$${contract!.totalBill}"),
              _activityRow(
                  "In Escrow", "\$${contract!.inEscrow ?? 0}"),
              _activityRow(
                  "Amount Paid",
                  "\$${contract!.milestonePaid ?? 0}"),
              _activityRow(
                  "Remaining", "\$${contract!.balanceRemain ?? 0}"),
              _activityRow(
                  "Total Hour", contract!.totalHour),
              _activityRow(
                  "Accepted", contract!.totalApproved),
              _activityRow(
                  "Pending", contract!.totalPending),
              _activityRow(
                  "Yet to Bill", "\$${contract!.yetToBill ?? 0}"),
            ],
          ),
        ),

        const SizedBox(height: 12),

        /// END CONTRACT
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 15, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "End Contract",
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                FullWidthButton(
                  title: "End Contract",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EndContractScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showInvoiceMenu(BuildContext context, Offset position) async {
    final selected = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx,
        position.dy,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      color: Colors.white,
      items: const [
        PopupMenuItem<String>(
          value: "new",
          child: Row(
            children: [
              Icon(Icons.add_business, size: 20, color: Colors.black54),
              SizedBox(width: 6),
              Text(
                "New Contract",
                style: TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: "add",
          child: Row(
            children: [
              Icon(Icons.add, size: 20, color: Colors.black54),
              SizedBox(width: 6),
              Text(
                "Add Fund",
                style: TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: "pause",
          child: Row(
            children: [
              Icon(Icons.pause, size: 20, color: Colors.black54),
              SizedBox(width: 6),
              Text(
                "Pause Contract",
                style: TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (selected == null) return;

    switch (selected) {
      case "close":
        debugPrint("Close Project");
        break;

      case "new":
        debugPrint("New Contract");
        break;

      case "dispute":
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const MakeDispute(),
          ),
        );
        break;
    }
  }
}
