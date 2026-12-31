import 'package:cloud_firestore/cloud_firestore.dart';

class Prices {
  final int single;
  final int tenCard;
  final int membership;
  final String membershipTerms;

  const Prices({
    required this.single,
    required this.tenCard,
    required this.membership,
    required this.membershipTerms,
  });

  /// Shown until an admin has saved prices in the app
  static const defaults = Prices(
    single: 75,
    tenCard: 700,
    membership: 500,
    membershipTerms: '1 månads bindning',
  );

  factory Prices.fromMap(Map<String, dynamic>? data) {
    if (data == null) return defaults;
    return Prices(
      single: (data['single'] as num?)?.toInt() ?? defaults.single,
      tenCard: (data['tenCard'] as num?)?.toInt() ?? defaults.tenCard,
      membership: (data['membership'] as num?)?.toInt() ?? defaults.membership,
      membershipTerms:
          data['membershipTerms'] as String? ?? defaults.membershipTerms,
    );
  }
}

/// Prices shared by all classes, editable by admins in the app and shown on
/// the website
class PriceService {
  final DocumentReference<Map<String, dynamic>> _doc = FirebaseFirestore
      .instance
      .doc('settings/prices');

  Stream<Prices> streamPrices() =>
      _doc.snapshots().map((snap) => Prices.fromMap(snap.data()));

  Future<void> savePrices(Prices prices) {
    return _doc.set({
      'single': prices.single,
      'tenCard': prices.tenCard,
      'membership': prices.membership,
      'membershipTerms': prices.membershipTerms,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
