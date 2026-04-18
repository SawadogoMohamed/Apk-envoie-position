import 'package:shared_preferences/shared_preferences.dart';

class BusStorage {
  static const _keyBusId = 'selected_bus_id';

  /// Sauvegarder le bus sélectionné
  static Future<void> saveBus(int busId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyBusId, busId);
  }

  /// Récupérer le bus sauvegardé
  static Future<int?> getSavedBus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyBusId);
  }

  /// Supprimer le bus sauvegardé (pour changer de bus)
  static Future<void> clearBus() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyBusId);
  }
}
