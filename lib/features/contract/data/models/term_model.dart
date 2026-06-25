class TermResponse {
  final int status;
  final TermData? data;

  TermResponse({required this.status, this.data});

  factory TermResponse.fromJson(Map<String, dynamic> json) {
    return TermResponse(
      status: json['status'] ?? 0,
      data: json['response']?['data'] != null
          ? TermData.fromJson(json['response']['data'])
          : null,
    );
  }
}

class TermData {
  final ContractDetails contractDetails;
  final int isOwner;
  final int pendingContract;

  TermData({
    required this.contractDetails,
    required this.isOwner,
    required this.pendingContract,
  });

  factory TermData.fromJson(Map<String, dynamic> json) {
    return TermData(
      contractDetails: ContractDetails.fromJson(json['contractDetails']),
      isOwner: json['is_owner'] ?? 0,
      pendingContract: json['pending_contract'] ?? 0,
    );
  }
}

class ContractDetails {
  final String projectTitle;
  final String contractTitle;
  final String contractAmount;
  final bool isHourly;
  final String contractDate;
  final String description;
  final String maxHourLimit;
  final bool allowManualHour;
  final String projectId;
  final String bidId;
  final Owner owner;
  final Contractor contractor;
  final String isPause;
  final String isContractEnded;
  final dynamic contractEndDate;

  ContractDetails({
    required this.projectTitle,
    required this.contractTitle,
    required this.contractAmount,
    required this.isHourly,
    required this.contractDate,
    required this.description,
    required this.maxHourLimit,
    required this.allowManualHour,
    required this.projectId,
    required this.bidId,
    required this.owner,
    required this.contractor,
    required this.isPause,
    required this.isContractEnded,
    required this.contractEndDate,
  });

  factory ContractDetails.fromJson(Map<String, dynamic> json) {
    return ContractDetails(
      projectTitle: json['project_title'] ?? '',
      contractTitle: json['contract_title'] ?? '',
      contractAmount: json['contract_amount'] ?? '',
      isHourly: json['is_hourly'] == "1",
      contractDate: json['contract_date'] ?? '',
      description: json['contract_details'] ?? '',
      maxHourLimit: json['max_hour_limit'] ?? '',
      allowManualHour: json['allow_manual_hour'] == "1",
      projectId: json['project_id'] ?? '',
      bidId: json['bid_id'] ?? '',
      owner: Owner.fromJson(json['owner']),
      contractor: Contractor.fromJson(json['contractor']),
      isPause: json['is_pause']?.toString() ?? '',
      isContractEnded: json['is_contract_ended']?.toString() ?? '',
      contractEndDate: json['contract_end_date'],
    );
  }
}

class Owner {
  final String memberName;
  final String organizationName;
  final String? logo;
  final OwnerStatistics? statistics;

  Owner({
    required this.memberName,
    required this.organizationName,
    this.logo,
    this.statistics,
  });

  factory Owner.fromJson(Map<String, dynamic> json) {
    return Owner(
      memberName: json['member_name'] ?? '',
      organizationName: json['organization_name'] ?? '',
      logo: json['logo'],
      statistics: json['statistics'] != null
          ? OwnerStatistics.fromJson(json['statistics'])
          : null,
    );
  }
}

class OwnerStatistics {
  final String avgRating;

  OwnerStatistics({required this.avgRating});

  factory OwnerStatistics.fromJson(Map<String, dynamic> json) {
    return OwnerStatistics(
      avgRating: json['avg_rating']?.toString() ?? '0.0',
    );
  }
}

class Contractor {
  final String memberName;
  final String heading;
  final String avgRating;
  final String? logo;

  Contractor({
    required this.memberName,
    required this.heading,
    required this.avgRating,
    this.logo,
  });

  factory Contractor.fromJson(Map<String, dynamic> json) {
    return Contractor(
      memberName: json['member_name'] ?? '',
      heading: json['member_heading'] ?? '',
      avgRating: json['avg_rating'] ?? '',
      logo: json['logo'],
    );
  }
}
