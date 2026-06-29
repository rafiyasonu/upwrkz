import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/features/Resolution/dispute_details.dart';

import '../../core/routes/smooth_route.dart';

class DisputeList extends StatefulWidget {
  const DisputeList({super.key});

  @override
  State<DisputeList> createState() => _DisputeListState();
}

class _DisputeListState extends State<DisputeList> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> disputes = [];
  List<Map<String, dynamic>> filteredDisputes = [];
  bool isLoading = true;
  bool isLoadingMore = false;
  bool hasError = false;
  String errorMessage = '';
  int currentPage = 1;
  int totalPages = 1;
  int totalItems = 0;
  bool hasMoreData = true;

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

  Future<void> _loadDisputes({bool isLoadMore = false}) async {
    if (isLoadMore) {
      if (isLoadingMore || !hasMoreData) return;
      setState(() {
        isLoadingMore = true;
      });
    } else {
      setState(() {
        isLoading = true;
        hasError = false;
        disputes = [];
        filteredDisputes = [];
        currentPage = 1;
        hasMoreData = true;
      });
    }

    try {
      final response = await AuthUser().callApi(
        method: "GET",
        api: "/dispute_list",
        extraQuery: {"page": currentPage.toString()},
        requireAuth: true,
      );

      print("API Response: $response");

      if (response is Map<String, dynamic>) {
        // Handle the nested response structure
        final responseData = response["response"];
        final status = response["status"];

        if (status == 1 && responseData != null) {
          final data = responseData["data"];

          if (data != null) {
            final List<dynamic> disputeList = data["list"] ?? [];
            totalItems = data["total"] ?? 0;
            totalPages = data["total_page"] ?? 1;

            // Parse the disputes
            final newDisputes = disputeList.map((item) {
              // Extract amount from the response if available
              double amount = 0.0;
              if (item['amount'] != null) {
                amount = double.tryParse(item['amount'].toString()) ?? 0.0;
              } else if (item['milestone_amount'] != null) {
                amount =
                    double.tryParse(item['milestone_amount'].toString()) ?? 0.0;
              } else if (item['contract_amount'] != null) {
                amount =
                    double.tryParse(item['contract_amount'].toString()) ?? 0.0;
              }

              return {
                'project_id': item['project_id']?.toString() ?? 'N/A',
                'project_title':
                    item['project_title']?.toString() ??
                    t('no_title', fallback: 'No Title'),
                'contract_id': item['contract_id']?.toString() ?? 'N/A',
                'contract_title': item['contract_title']?.toString() ?? '',
                'milestone_id': item['milestone_id']?.toString() ?? 'N/A',
                'milestone_title':
                    item['milestone_title']?.toString() ??
                    t('no_title', fallback: 'No Title'),
                'last_dispute_date':
                    item['last_dispute_date']?.toString() ?? '',
                'dispute_status': item['dispute_status']?.toString() ?? '0',
                'amount': amount,
              };
            }).toList();

            if (isLoadMore) {
              setState(() {
                disputes.addAll(newDisputes);
                filteredDisputes = List.from(disputes);
              });
            } else {
              setState(() {
                disputes = newDisputes;
                filteredDisputes = List.from(disputes);
              });
            }

            // Check if we have more data to load
            setState(() {
              hasMoreData = currentPage < totalPages;
            });
          } else {
            if (!isLoadMore) {
              setState(() {
                hasError = true;
                errorMessage = 'No data available';
              });
            }
          }
        } else {
          if (!isLoadMore) {
            setState(() {
              hasError = true;
              errorMessage =
                  response['message']?.toString() ?? 'Failed to load disputes';
            });
          }
        }
      } else {
        if (!isLoadMore) {
          setState(() {
            hasError = true;
            errorMessage = 'Invalid response format';
          });
        }
      }
    } catch (e) {
      print("API Error: $e");
      if (!isLoadMore) {
        setState(() {
          hasError = true;
          errorMessage = 'Error loading disputes: ${e.toString()}';
        });
      }
    } finally {
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
    }
  }

  Future<void> _loadMoreDisputes() async {
    if (!hasMoreData || isLoadingMore) return;

    setState(() {
      currentPage++;
    });

    await _loadDisputes(isLoadMore: true);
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
        final title =
            dispute['milestone_title']?.toString().toLowerCase() ?? '';
        final projectTitle =
            dispute['project_title']?.toString().toLowerCase() ?? '';
        final contractTitle =
            dispute['contract_title']?.toString().toLowerCase() ?? '';
        final id = dispute['project_id']?.toString().toLowerCase() ?? '';

        return title.contains(query) ||
            projectTitle.contains(query) ||
            contractTitle.contains(query) ||
            id.contains(query);
      }).toList();
    });
  }

  Future<void> _refreshData() async {
    setState(() {
      currentPage = 1;
      hasMoreData = true;
    });
    await _loadDisputes();
  }

  String _getStatusText(String statusCode) {
    // Only show two statuses: Open for 0, Closed for 1
    switch (statusCode) {
      case '0':
        return 'Open';
      case '1':
        return 'Closed';
      default:
        return 'Open';
    }
  }

  Widget _buildStatusBadge(String statusCode) {
    final statusText = _getStatusText(statusCode);
    final isOpen = statusCode == '0';

    final bgColor = isOpen ? const Color(0xFFEFF6FF) : const Color(0xFFECFDF5);
    final borderColor = isOpen
        ? const Color(0xFFDBEAFE)
        : const Color(0xFFD1FAE5);
    final textColor = isOpen
        ? const Color(0xFF1E40AF)
        : const Color(0xFF047857);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  String _formatAmount(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'Date not available';

    // The API returns date in format "07 Apr, 2026 11:54" or "30 Mar, 2026 14:11"
    // Extract only the date part (remove time)
    List<String> parts = dateString.split(' ');
    if (parts.length >= 3) {
      // Join first 3 parts: "07", "Apr,", "2026" -> "07 Apr, 2026"
      return '${parts[0]} ${parts[1]} ${parts[2]}';
    }

    return dateString;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 253, 252, 250),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 253, 252, 250),
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 50,
        title: Text(
          t('dispute_list', fallback: 'Dispute List'),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: t('search_here', fallback: 'Search Here'),
                  hintStyle: const TextStyle(
                    color: Colors.black26,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(Icons.search, color: Colors.black26),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),

          // Dispute List
          Expanded(
            child: isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          t(
                            'loading_disputes',
                            fallback: 'Loading disputes...',
                          ),
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  )
                : hasError
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.grey.shade400,
                          size: 64,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          errorMessage,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _refreshData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(t('retry', fallback: 'Retry')),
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
                              ? t(
                                  'no_disputes_found',
                                  fallback: 'No disputes found',
                                )
                              : t(
                                  'no_disputes_match_search',
                                  fallback: 'No disputes match your search',
                                ),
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
                          child: Text(t('refresh', fallback: 'Refresh')),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _refreshData,
                    color: AppColors.primary,
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (ScrollNotification scrollInfo) {
                        if (!isLoadingMore &&
                            hasMoreData &&
                            scrollInfo.metrics.pixels >=
                                scrollInfo.metrics.maxScrollExtent - 100) {
                          _loadMoreDisputes();
                        }
                        return false;
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        itemCount:
                            filteredDisputes.length + (hasMoreData ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == filteredDisputes.length) {
                            // Show loader at the bottom
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Center(
                                child: SizedBox(
                                  height: 40,
                                  width: 40,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            );
                          }
                          final dispute = filteredDisputes[index];
                          return _buildDisputeCard(dispute);
                        },
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisputeCard(Map<String, dynamic> dispute) {
    // Format the date - show only date without time
    String displayDate = _formatDate(dispute['last_dispute_date']);

    // Use milestone_title as the main title, fallback to project_title or contract_title
    String displayTitle = dispute['milestone_title']?.isNotEmpty == true
        ? dispute['milestone_title']
        : (dispute['project_title']?.isNotEmpty == true
              ? dispute['project_title']
              : dispute['contract_title'] ?? 'No Title');

    // Format the amount
    String formattedAmount = _formatAmount(dispute['amount'] ?? 0.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            smoothRoute(
              DisputeDetailsScreen(
                disputeId: dispute['milestone_id'],
                contractId: dispute['contract_id'],
                isApproved: dispute['dispute_status'] == '1',
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Top Row: Date & Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        size: 13,
                        color: Colors.black26,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        displayDate,
                        style: const TextStyle(
                          color: Colors.black38,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  _buildStatusBadge(dispute['dispute_status']),
                ],
              ),
              const SizedBox(height: 8),

              // Title
              Text(
                displayTitle,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              // Show project/contract info when searching
              if (_searchController.text.isNotEmpty) ...[
                const SizedBox(height: 6),
                if (dispute['project_title']?.isNotEmpty == true)
                  Text(
                    'Project: ${dispute['project_title']}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black45,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                if (dispute['contract_title']?.isNotEmpty == true &&
                    dispute['project_title'] != dispute['contract_title'])
                  Text(
                    'Contract: ${dispute['contract_title']}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black45,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
              const SizedBox(height: 10),

              const Divider(height: 1, color: Color(0xFFF3F4F6)),
              const SizedBox(height: 10),

              /// Bottom Row: Amount & Action Link
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF5FF),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFF3E8FF)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.payments_outlined,
                          size: 13,
                          color: Color(0xFF7E22CE),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          formattedAmount,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF7E22CE),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        t('view_details', fallback: 'View Details'),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.primary,
                        size: 16,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
