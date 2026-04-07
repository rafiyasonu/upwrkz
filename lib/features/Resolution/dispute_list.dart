import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/Resolution/dispute_details.dart';

import '../../core/routes/smooth_route.dart';

class DisputeList extends StatefulWidget {
  const DisputeList({Key? key}) : super(key: key);

  @override
  State<DisputeList> createState() => _DisputeListState();
}

class _DisputeListState extends State<DisputeList> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> disputes = [];
  List<Map<String, dynamic>> filteredDisputes = [];
  bool isLoading = true;
  bool hasError = false;
  String errorMessage = '';
  bool useStaticData = false;

  // Static data matching your image style
  final List<Map<String, dynamic>> staticDisputes = [
    {
      'id': '123-456-789',
      'title': 'Website Development Payment Issue',
      'description':
          'Client hasn\'t paid for the completed website development project',
      'status': 'New',
      'date': 'Jan 21, 2026 • 05:45 AM',
      'amount': '\$12.00',
      'milestone_number': '527',
      'is_new': true,
    },
    {
      'id': '987-654-321',
      'title': 'Mobile App Bug Fixes',
      'description': 'Disagreement over bug fixes completion',
      'status': 'Open',
      'date': 'Jan 20, 2026 • 02:30 PM',
      'amount': '\$25.50',
      'milestone_number': '423',
      'is_new': false,
    },
    {
      'id': '456-789-123',
      'title': 'Logo Design Revision',
      'description':
          'Client requesting additional revisions beyond agreed scope',
      'status': 'In Progress',
      'date': 'Jan 19, 2026 • 11:15 AM',
      'amount': '\$8.75',
      'milestone_number': '315',
      'is_new': false,
    },
    {
      'id': '789-123-456',
      'title': 'Content Writing Delivery Delay',
      'description': 'Freelancer delivered content past deadline',
      'status': 'Resolved',
      'date': 'Jan 18, 2026 • 09:20 PM',
      'amount': '\$15.00',
      'milestone_number': '298',
      'is_new': false,
    },
    {
      'id': '234-567-890',
      'title': 'UI/UX Design Quality',
      'description': 'Client unsatisfied with design quality',
      'status': 'Under Review',
      'date': 'Jan 17, 2026 • 03:45 PM',
      'amount': '\$32.00',
      'milestone_number': '412',
      'is_new': false,
    },
    {
      'id': '567-890-123',
      'title': 'SEO Service Payment',
      'description': 'Payment dispute for monthly SEO services',
      'status': 'New',
      'date': 'Jan 16, 2026 • 10:10 AM',
      'amount': '\$45.25',
      'milestone_number': '389',
      'is_new': true,
    },
    {
      'id': '890-123-567',
      'title': 'Video Editing Project',
      'description': 'Scope change disagreement',
      'status': 'Closed',
      'date': 'Jan 15, 2026 • 07:30 PM',
      'amount': '\$18.50',
      'milestone_number': '276',
      'is_new': false,
    },
    {
      'id': '345-678-901',
      'title': 'Social Media Management',
      'description': 'Performance metrics dispute',
      'status': 'Rejected',
      'date': 'Jan 14, 2026 • 01:25 PM',
      'amount': '\$22.75',
      'milestone_number': '334',
      'is_new': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadDisputes();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDisputes() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final response = await AuthUser().callApi(
        method: "GET",
        api: "/disputes",
        requireAuth: true,
      );

      if (response is Map<String, dynamic> && response["status"] == 1) {
        final List<dynamic> disputeList = response["data"] ?? [];

        setState(() {
          useStaticData = false;
          disputes = disputeList.map((item) {
            return {
              'id': item['id']?.toString() ?? 'N/A',
              'title': item['title']?.toString() ?? 'No Title',
              'description': item['description']?.toString() ?? '',
              'status': item['status']?.toString() ?? 'Open',
              'date': _formatDate(item['created_at']),
              'amount': _formatAmount(item['amount']),
              'milestone_number': item['milestone_number']?.toString() ?? 'N/A',
              'is_new': item['is_new'] ?? false,
            };
          }).toList();
          filteredDisputes = List.from(disputes);
        });
      } else {
        _useStaticData();
      }
    } catch (e) {
      print("API Error: $e");
      _useStaticData();
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _useStaticData() {
    setState(() {
      useStaticData = true;
      disputes = List.from(staticDisputes);
      filteredDisputes = List.from(staticDisputes);
    });
  }

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'Date not available';

    try {
      final date = DateTime.parse(dateString);
      final monthNames = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];

      final month = monthNames[date.month - 1];
      final day = date.day;
      final year = date.year;
      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');
      final amPm = date.hour < 12 ? 'AM' : 'PM';

      return '$month $day, $year • $hour:$minute $amPm';
    } catch (e) {
      return dateString;
    }
  }

  String _formatAmount(dynamic amount) {
    if (amount == null) return '\$0.00';

    if (amount is String) {
      if (amount.startsWith('\$')) return amount;
      return '\$$amount';
    }

    if (amount is num) {
      return '\$${amount.toStringAsFixed(2)}';
    }

    return '\$0.00';
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase().trim();

    if (query.isEmpty) {
      setState(() {
        filteredDisputes = List.from(disputes);
      });
      return;
    }

    setState(() {
      filteredDisputes = disputes.where((dispute) {
        final title = dispute['title']?.toString().toLowerCase() ?? '';
        final description =
            dispute['description']?.toString().toLowerCase() ?? '';
        final id = dispute['id']?.toString().toLowerCase() ?? '';

        return title.contains(query) ||
            description.contains(query) ||
            id.contains(query);
      }).toList();
    });
  }

  void _refreshData() {
    _loadDisputes();
  }

  Widget _buildStatusBadge(String status, bool isNew) {
    if (isNew || status.toLowerCase() == 'new') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green, width: 1),
        ),
        child: Text(
          'New',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.green,
          ),
        ),
      );
    }

    Color statusColor;
    switch (status.toLowerCase()) {
      case 'open':
        statusColor = Colors.blue;
        break;
      case 'in progress':
      case 'under review':
        statusColor = Colors.orange;
        break;
      case 'resolved':
        statusColor = Colors.green;
        break;
      case 'closed':
        statusColor = Colors.grey;
        break;
      case 'rejected':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.blue;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor, width: 1),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: statusColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6F4F1),
      appBar: AppBar(
        backgroundColor: Color(0xFFF6F4F1),
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 40,
        title: Text(
          'Dispute List',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by title or description',
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                  prefixIcon: Icon(Icons.search, color: Colors.grey.shade500),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 0),

          // Dispute List
          Expanded(
            child: isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Loading disputes...',
                          style: TextStyle(color: Colors.black),
                        ),
                      ],
                    ),
                  )
                : filteredDisputes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          color: Colors.grey.shade400,
                          size: 64,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchController.text.isEmpty
                              ? 'No disputes found'
                              : 'No disputes match your search',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _refreshData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Refresh'),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadDisputes,
                    color: AppColors.primary,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: filteredDisputes.length,
                      itemBuilder: (context, index) {
                        final dispute = filteredDisputes[index];
                        return _buildDisputeCard(dispute);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisputeCard(Map<String, dynamic> dispute) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.white, // White card background
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            smoothRoute(
              DisputeDetailsScreen(
                disputeId: dispute['id'],
                contractId: '',
                isApproved: false,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ID and Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ID : ${dispute['id']}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  _buildStatusBadge(
                    dispute['status'],
                    dispute['is_new'] ?? false,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Title
              Text(
                dispute['title'],
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 8),

              // Amount
              Text(
                dispute['amount'],
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 12),

              // Date and Milestone
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    dispute['date'],
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Milestone #${dispute['milestone_number']}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              // Description (collapsed by default)
              if (_searchController.text.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  dispute['description'],
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
