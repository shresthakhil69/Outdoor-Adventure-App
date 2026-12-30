import '../model/packing_item.dart';

/// US33: the family camping template. A user gets their own copy the first
/// time they open the list, so ticks and added items never change the template.
class PackingTemplates {
  PackingTemplates._();

  static const String campingFamily = 'camping_family';

  static List<PackingItem> campingFamilyItems() => [
        PackingItem(id: 'c1', name: 'Family Tent & Stakes', category: 'Shelter'),
        PackingItem(id: 'c2', name: 'Sleeping Bags for Children', category: 'Bedding'),
        PackingItem(id: 'c3', name: 'Extra Kids Clothes & Jackets', category: 'Clothing'),
        PackingItem(id: 'c4', name: 'Comprehensive First-Aid Kit', category: 'Safety'),
        PackingItem(id: 'c5', name: 'Portable Stove & Fuel', category: 'Cooking'),
        PackingItem(id: 'c6', name: 'Water Filter & Bottles', category: 'Hydration'),
        PackingItem(id: 'c7', name: 'Kids Headlamps & Batteries', category: 'Lighting'),
      ];

  static List<PackingItem> forTemplate(String templateId) {
    switch (templateId) {
      case campingFamily:
        return campingFamilyItems();
      default:
        return [];
    }
  }
}
