import 'package:flutter/material.dart';

class BottomActionBar extends StatelessWidget {
  final bool hasSubmittedProposal;
  final VoidCallback onSendProposal;
  final VoidCallback onSaveJob;

  const BottomActionBar({
    super.key,
    required this.hasSubmittedProposal,
    required this.onSendProposal,
    required this.onSaveJob,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 65,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // SAVE JOB BUTTON
          Expanded(
            child: InkWell(
              onTap: onSaveJob,
              child: Center(
                child: Text(
                  "Save Job",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.green,
                  ),
                ),
              ),
            ),
          ),

          // SEND / REVISED PROPOSAL BUTTON
          Expanded(
            child: InkWell(
              onTap: onSendProposal,
              child: Container(
                alignment: Alignment.center,
                color: Colors.green,
                child: Text(
                  hasSubmittedProposal ? "Revised Proposal" : "Send Proposal",
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
