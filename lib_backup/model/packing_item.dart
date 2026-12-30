/// One line of a packing checklist (US33 camping, US34 day hike).
class PackingItem {
  final String id;
  final String name;
  final String category;
  final bool isCustom; // added by the user, not from the template
  bool isPacked;

  PackingItem({
    required this.id,
    required this.name,
    required this.category,
    this.isPacked = false,
    this.isCustom = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'isPacked': isPacked,
        'isCustom': isCustom,
      };

  factory PackingItem.fromMap(Map<String, dynamic> m) => PackingItem(
        id: (m['id'] ?? '') as String,
        name: (m['name'] ?? '') as String,
        category: (m['category'] ?? '') as String,
        isPacked: (m['isPacked'] ?? false) as bool,
        isCustom: (m['isCustom'] ?? false) as bool,
      );
}
