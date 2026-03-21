class CategoryNode {
  final String id;
  final String name;
  final String slug;
  final int depth;
  final String nodeType;
  final bool active;
  final List<CategoryNode> children;

  const CategoryNode({
    required this.id,
    required this.name,
    required this.slug,
    required this.depth,
    required this.nodeType,
    required this.active,
    required this.children,
  });

  factory CategoryNode.fromJson(Map<String, dynamic> json) {
    return CategoryNode(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      depth: (json['depth'] as num?)?.toInt() ?? 0,
      nodeType: json['nodeType'] as String? ?? 'SECTOR',
      active: json['active'] as bool? ?? true,
      children: (json['children'] as List? ?? [])
          .map((e) => CategoryNode.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
