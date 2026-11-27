/// Payment options on Payment Methods.
enum PaymentMethod { card, paypal, applePay, googlePay }

/// The card the user added (DEMO, no real payment processing).
///
/// SECURITY: only what is needed to show "Card **** 1234" is kept. The full
/// card number and the CVV are never stored here, in Firestore or in logs.
/// There is deliberately no toMap/fromMap.
class SavedCard {
  const SavedCard({
    required this.holderName,
    required this.last4,
    required this.expiry,
  });

  final String holderName;

  /// Last 4 digits only.
  final String last4;

  /// "MM/YYYY".
  final String expiry;

  /// Never prints anything but the masked number.
  @override
  String toString() => 'SavedCard(**** $last4)';
}
