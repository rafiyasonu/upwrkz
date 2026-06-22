import 'package:flutter/material.dart';

class OfferCard extends StatelessWidget {
  final String title;
  final String contractAmount;
  final String date;
  final String status;
  final Color statusBg;
  final Color statusColor;
  final String? clientName;
  final String? clientAvatar;

  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  const OfferCard({
    super.key,
    required this.title,
    required this.contractAmount,
    required this.date,
    required this.status,
    required this.statusBg,
    required this.statusColor,
    this.clientName,
    this.clientAvatar,
    this.onAccept,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Decorative Highlight behind Ribbon
            Positioned(
              top: 0,
              left: 14,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                ),
              ),
            ),
            // Hanging Orange Ribbon / Bookmark tag
            Positioned(
              top: 0,
              left: 21,
              child: ClipPath(
                clipper: RibbonClipper(),
                child: Container(
                  width: 15,
                  height: 22,
                  color: const Color(0xFFFD8C00),
                ),
              ),
            ),
            // Card Content
            Padding(
              padding: const EdgeInsets.only(
                top: 15,
                left: 15,
                right: 15,
                bottom: 15,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top Row with Status Chip
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Title
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),

                  // Client info row (Avatar + Name)
                  // Row(
                  //   children: [
                  //     ClipRRect(
                  //       borderRadius: BorderRadius.circular(12),
                  //       child: Container(
                  //         width: 24,
                  //         height: 24,
                  //         color: Colors.grey.shade200,
                  //         child: clientAvatar != null &&
                  //                 clientAvatar!.isNotEmpty
                  //             ? Image.network(
                  //                 clientAvatar!,
                  //                 fit: BoxFit.cover,
                  //                 errorBuilder: (context, error, stackTrace) =>
                  //                     const Icon(
                  //                   Icons.person,
                  //                   size: 16,
                  //                   color: Colors.grey,
                  //                 ),
                  //               )
                  //             : const Icon(
                  //                 Icons.person,
                  //                 size: 16,
                  //                 color: Colors.grey,
                  //               ),
                  //       ),
                  //     ),
                  //     const SizedBox(width: 8),
                  //     Expanded(
                  //       child: Text(
                  //         "Client: ${clientName ?? 'Client'}",
                  //         maxLines: 1,
                  //         overflow: TextOverflow.ellipsis,
                  //         style: const TextStyle(
                  //           fontSize: 13,
                  //           color: Color(0xFF64748B),
                  //           fontWeight: FontWeight.w400,
                  //         ),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  // const SizedBox(height: 10),
                  // Price and Date Row
                  Row(
                    children: [
                      Text(
                        contractAmount,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "•",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        date,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  // Buttons (Decline / Accept)
                  if (status == "Pending")
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: onReject,
                            child: Container(
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  color: const Color(0xFFFF8A80),
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.close,
                                    color: Colors.redAccent,
                                    size: 18,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    "Decline",
                                    style: TextStyle(
                                      color: Colors.redAccent,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: onAccept,
                            child: Container(
                              height: 38,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2E7D32),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    "Accept",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RibbonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height);
    path.lineTo(size.width / 2, size.height - 6);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
