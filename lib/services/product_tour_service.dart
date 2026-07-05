import 'package:shared_preferences/shared_preferences.dart';

/// Persists whether the in-app product tour was completed or skipped.
class ProductTourService {
  ProductTourService._();

  static const _seekerKey = 'product_tour_seeker_v1_done';
  static const _ownerKey = 'product_tour_owner_v1_done';

  static Future<bool> shouldShowSeekerTour() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(_seekerKey) ?? false);
  }

  static Future<bool> shouldShowOwnerTour() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(_ownerKey) ?? false);
  }

  static Future<void> markSeekerTourDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seekerKey, true);
  }

  static Future<void> markOwnerTourDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_ownerKey, true);
  }

  /// Dev / support: reset tours for testing.
  static Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_seekerKey);
    await prefs.remove(_ownerKey);
  }
}
