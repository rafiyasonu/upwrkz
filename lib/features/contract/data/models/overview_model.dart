class WorkroomOverviewResponse {
  final int status;
  final ContractOverviewData? data;

  WorkroomOverviewResponse({
    required this.status,
    this.data,
  });

  factory WorkroomOverviewResponse.fromJson(Map<String, dynamic> json) {
    return WorkroomOverviewResponse(
      status: json['status'] ?? 0,
      data: json['response']?['data'] != null
          ? ContractOverviewData.fromJson(json['response']['data'])
          : null,
    );
  }
}

class ReviewsData {
  final ReviewItem? reviewByMe;
  final ReviewItem? reviewToMe;

  ReviewsData({
    this.reviewByMe,
    this.reviewToMe,
  });

  factory ReviewsData.fromJson(dynamic json) {
    if (json == null || json is! Map) {
      return ReviewsData();
    }

    return ReviewsData(
      reviewByMe: json['review_by_me'] != null
          ? ReviewItem.fromJson(json['review_by_me'])
          : null,
      reviewToMe: json['review_to_me'] != null
          ? ReviewItem.fromJson(json['review_to_me'])
          : null,
    );
  }
}

class ReviewItem {
  final String reviewId;
  final String rating;
  final String review;

  ReviewItem({
    required this.reviewId,
    required this.rating,
    required this.review,
  });

  factory ReviewItem.fromJson(Map<String, dynamic> json) {
    return ReviewItem(
      reviewId: json['review_id']?.toString() ?? '',
      rating: json['average_review']?.toString() ?? '0',
      review: json['review_comments'] ?? '',
    );
  }
}

class ContractOverviewData {
  final ContractDetails? contractDetails;
  final int isOwner;
  final ReviewsData? reviews;
  final int pendingContract;

  ContractOverviewData({
    this.contractDetails,
    required this.isOwner,
    required this.reviews,
    required this.pendingContract,
  });

  factory ContractOverviewData.fromJson(Map<String, dynamic> json) {
    return ContractOverviewData(
      contractDetails: json['contractDetails'] != null
          ? ContractDetails.fromJson(json['contractDetails'])
          : null,
      isOwner: json['is_owner'] ?? 0,
      reviews: json['reviews'] != null
          ? ReviewsData.fromJson(json['reviews'])
          : null,
      pendingContract: json['pending_contract'] ?? 0,
    );
  }
}

class ContractDetails {
  final String projectId;
  final String projectUrl;
  final String projectTitle;
  final String contractId;
  final String contractTitle;
  final String contractAmount;
  final bool isHourly;
  final String contractStatus;
  final String offerBy;
  final String contractDate;
  final String ownerId;
  final String contractorId;
  final String contractDetails;
  final String bidId;
  final dynamic contractAttachment;
  final String maxHourLimit;
  final String allowManualHour;
  final String isContractEnded;
  final dynamic contractEndDate;
  final String isPause;
  final Owner owner;
  final Contractor contractor;
  final String totalBill;
  final dynamic inEscrow;
  final dynamic milestonePaid;
  final dynamic notStarted;
  final String balanceRemain;
  final String totalHour;
  final String totalApproved;
  final String totalPending;
  final String yetToBill;
  final List<ContractMilestone> milestones;
  final List<DisputedMilestone> disputedMilestone;
  final String projectStatus;

  ContractDetails({
    required this.projectId,
    required this.projectUrl,
    required this.projectTitle,
    required this.contractId,
    required this.contractTitle,
    required this.contractAmount,
    required this.isHourly,
    required this.contractStatus,
    required this.offerBy,
    required this.contractDate,
    required this.ownerId,
    required this.contractorId,
    required this.contractDetails,
    required this.bidId,
    required this.contractAttachment,
    required this.maxHourLimit,
    required this.allowManualHour,
    required this.isContractEnded,
    required this.contractEndDate,
    required this.isPause,
    required this.owner,
    required this.contractor,
    required this.totalBill,
    required this.inEscrow,
    required this.milestonePaid,
    required this.notStarted,
    required this.balanceRemain,
    required this.totalHour,
    required this.totalApproved,
    required this.totalPending,
    required this.yetToBill,
    required this.milestones,
    required this.disputedMilestone,
    required this.projectStatus,
  });

  factory ContractDetails.fromJson(Map<String, dynamic> json) {
    return ContractDetails(
      projectId: json['project_id']?.toString() ?? '',
      projectUrl: json['project_url'] ?? '',
      projectTitle: json['project_title'] ?? '',
      contractId: json['contract_id']?.toString() ?? '',
      contractTitle: json['contract_title'] ?? '',
      contractAmount: json['contract_amount']?.toString() ?? '',
      isHourly: json['is_hourly'] == "1" || json['is_hourly'] == 1,
      contractStatus: json['contract_status']?.toString() ?? '',
      offerBy: json['offer_by']?.toString() ?? '',
      contractDate: json['contract_date'] ?? '',
      ownerId: json['owner_id']?.toString() ?? '',
      contractorId: json['contractor_id']?.toString() ?? '',
      contractDetails: json['contract_details'] ?? '',
      bidId: json['bid_id']?.toString() ?? '',
      contractAttachment: json['contract_attachment'],
      maxHourLimit: json['max_hour_limit']?.toString() ?? '',
      allowManualHour: json['allow_manual_hour']?.toString() ?? '',
      isContractEnded: json['is_contract_ended']?.toString() ?? '',
      contractEndDate: json['contract_end_date'],
      isPause: json['is_pause']?.toString() ?? '',
      owner: Owner.fromJson(json['owner']),
      contractor: Contractor.fromJson(json['contractor']),
      totalBill: json['total_bill']?.toString() ?? '0',
      inEscrow: json['in_escrow'],
      milestonePaid: json['milestone_paid'],
      notStarted: json['not_started'],
      balanceRemain: json['balance_remain']?.toString() ?? '0',
      totalHour: json['total_hour']?.toString() ?? '0',
      totalApproved: json['total_approved']?.toString() ?? '0',
      totalPending: json['total_pending']?.toString() ?? '0',
      yetToBill: json['yet_to_bill']?.toString() ?? '0',
      milestones: json['milestone'] is List
          ? (json['milestone'] as List)
          .map((e) => ContractMilestone.fromJson(e))
          .toList()
          : [],
      disputedMilestone: json['disputed_milestone'] is List
          ? (json['disputed_milestone'] as List)
          .map((e) => DisputedMilestone.fromJson(e))
          .toList()
          : [],
      projectStatus: json['project_status']?.toString() ?? '',
    );
  }
}

class Owner {
  final String organizationId;
  final String memberId;
  final String organizationName;
  final String memberName;
  final String? logo;
  final OwnerStatistics? statistics;

  Owner({
    required this.organizationId,
    required this.memberId,
    required this.organizationName,
    required this.memberName,
    this.logo,
    required this.statistics,
  });

  factory Owner.fromJson(Map<String, dynamic> json) {
    return Owner(
      organizationId: json['organization_id'] ?? '',
      memberId: json['member_id'] ?? '',
      organizationName: json['organization_name'] ?? '',
      memberName: json['member_name'] ?? '',
      logo: json['logo'],
      statistics: json['statistics'] != null
          ? OwnerStatistics.fromJson(json['statistics'])
          : null,
    );
  }
}

class OwnerStatistics {
  final String avgRating;
  final String noOfReviews;
  final String totalSpent;

  OwnerStatistics({
    required this.avgRating,
    required this.noOfReviews,
    required this.totalSpent,
  });

  factory OwnerStatistics.fromJson(Map<String, dynamic> json) {
    return OwnerStatistics(
      avgRating: json['avg_rating'] ?? '0',
      noOfReviews: json['no_of_reviews'] ?? '0',
      totalSpent: json['total_spent'] ?? '0',
    );
  }
}

class Contractor {
  final String memberId;
  final String memberName;
  final String memberHeading;
  final String avgRating;
  final String? logo;

  Contractor({
    required this.memberId,
    required this.memberName,
    required this.memberHeading,
    required this.avgRating,
    this.logo,
  });

  factory Contractor.fromJson(Map<String, dynamic> json) {
    return Contractor(
      memberId: json['member_id'] ?? '',
      memberName: json['member_name'] ?? '',
      memberHeading: json['member_heading'] ?? '',
      avgRating: json['avg_rating'] ?? '0',
      logo: json['logo'],
    );
  }
}

class ContractMilestone {
  final String id;
  final String title;
  final String amount;
  final String dueDate;
  final bool isApproved;
  final bool isEscrow;
  final String? approvedDate;

  ContractMilestone({
    required this.id,
    required this.title,
    required this.amount,
    required this.dueDate,
    required this.isApproved,
    required this.isEscrow,
    this.approvedDate,
  });

  factory ContractMilestone.fromJson(Map<String, dynamic> json) {
    return ContractMilestone(
      id: json['contract_milestone_id']?.toString() ?? '',
      title: json['milestone_title'] ?? '',
      amount: json['milestone_amount']?.toString() ?? '0',
      dueDate: json['milestone_due_date'] ?? '',
      isApproved: json['is_approved'] == "1" || json['is_approved'] == 1,
      isEscrow: json['is_escrow'] == "1" || json['is_escrow'] == 1,
      approvedDate: json['approved_date'],
    );
  }
}

class DisputedMilestone {
  final String contractMilestoneId;
  final String milestoneTitle;
  final String milestoneAmount;
  final String milestoneDueDate;
  final bool isApproved;
  final bool isEscrow;
  final String? approvedDate;
  final String projectContractDisputeId;
  final String disputeStatus;
  final String disputeDate;
  final String commissionAmount;
  final String ownerAmount;
  final String contractorAmount;

  DisputedMilestone({
    required this.contractMilestoneId,
    required this.milestoneTitle,
    required this.milestoneAmount,
    required this.milestoneDueDate,
    required this.isApproved,
    required this.isEscrow,
    this.approvedDate,
    required this.projectContractDisputeId,
    required this.disputeStatus,
    required this.disputeDate,
    required this.commissionAmount,
    required this.ownerAmount,
    required this.contractorAmount,
  });

  factory DisputedMilestone.fromJson(Map<String, dynamic> json) {
    return DisputedMilestone(
      contractMilestoneId: json['contract_milestone_id']?.toString() ?? '',
      milestoneTitle: json['milestone_title'] ?? '',
      milestoneAmount: json['milestone_amount']?.toString() ?? '0',
      milestoneDueDate: json['milestone_due_date'] ?? '',
      isApproved: json['is_approved'] == "1" || json['is_approved'] == 1,
      isEscrow: json['is_escrow'] == "1" || json['is_escrow'] == 1,
      approvedDate: json['approved_date'],
      projectContractDisputeId: json['project_contract_dispute_id']?.toString() ?? '',
      disputeStatus: json['dispute_status']?.toString() ?? '',
      disputeDate: json['dispute_date'] ?? '',
      commissionAmount: json['commission_amount']?.toString() ?? '0',
      ownerAmount: json['owner_amount']?.toString() ?? '0',
      contractorAmount: json['contractor_amount']?.toString() ?? '0',
    );
  }
}