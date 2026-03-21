class SupplierReponse {
  final String status;
  final String createdAt;

  const SupplierReponse({required this.status, required this.createdAt});

  factory SupplierReponse.fromJson(Map<String, dynamic> json) => SupplierReponse(
        status: json['status'] as String,
        createdAt: json['createdAt'] as String,
      );
}

class DemandeSummary {
  final String id;
  final String title;
  final String? description;
  final int quantity;
  final String unit;
  final String deadline;
  final String status;
  final String categoryName;
  final String? categoryId;
  final String buyerWilaya;
  final int totalReponses;
  final int disponibleCount;
  final double finalScore;
  final double categoryScore;
  final double proximityScore;
  final double urgencyScore;
  final double? quantityScore;
  final SupplierReponse? supplierResponse;
  final String? createdAt;

  const DemandeSummary({
    required this.id,
    required this.title,
    this.description,
    required this.quantity,
    required this.unit,
    required this.deadline,
    required this.status,
    required this.categoryName,
    this.categoryId,
    required this.buyerWilaya,
    required this.totalReponses,
    required this.disponibleCount,
    required this.finalScore,
    required this.categoryScore,
    required this.proximityScore,
    required this.urgencyScore,
    this.quantityScore,
    this.supplierResponse,
    this.createdAt,
  });

  factory DemandeSummary.fromJson(Map<String, dynamic> json) {
    return DemandeSummary(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unit: json['unit'] as String? ?? '',
      deadline: json['deadline'] as String? ?? '',
      status: json['status'] as String? ?? 'OPEN',
      categoryName: json['categoryName'] as String? ?? '',
      categoryId: json['categoryId']?.toString(),
      buyerWilaya: json['buyerWilaya'] as String? ?? '',
      totalReponses: (json['totalReponses'] as num?)?.toInt() ?? 0,
      disponibleCount: (json['disponibleCount'] as num?)?.toInt() ?? 0,
      finalScore: (json['finalScore'] as num?)?.toDouble() ?? 0,
      categoryScore: (json['categoryScore'] as num?)?.toDouble() ?? 0,
      proximityScore: (json['proximityScore'] as num?)?.toDouble() ?? 0,
      urgencyScore: (json['urgencyScore'] as num?)?.toDouble() ?? 0,
      quantityScore: (json['quantityScore'] as num?)?.toDouble(),
      supplierResponse: json['supplierResponse'] != null
          ? SupplierReponse.fromJson(json['supplierResponse'] as Map<String, dynamic>)
          : null,
      createdAt: json['createdAt'] as String?,
    );
  }
}

class PagedResponse<T> {
  final List<T> content;
  final int totalElements;
  final int totalPages;
  final int page;

  const PagedResponse({
    required this.content,
    required this.totalElements,
    required this.totalPages,
    required this.page,
  });
}
