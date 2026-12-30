import '../model/packing_item.dart';

/// US33: a packing checklist saved per user. [listId] is a trip id, or a
/// fixed name such as `camping` for a list that is not tied to a trip.
abstract class PackingRepo {
  /// The saved list. The first time, a copy of the template is created.
  Future<List<PackingItem>> loadOrCreate(
    String userId,
    String listId, {
    required String templateId,
  });

  /// Saves the whole list (ticks, added and removed items).
  Future<void> save(
    String userId,
    String listId,
    List<PackingItem> items, {
    required String templateId,
  });
}
