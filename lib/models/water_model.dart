import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/utils/date_keys.dart';
import 'model_utils.dart';

/// One drink of water: users/{uid}/water_records/{autoId}.
/// The day's total is the sum of all records with that day's dateKey.
class WaterModel {
  final String id;
  final DateTime consumedAt;
  final int amountMl;
  final bool isPending;

  const WaterModel({
    required this.id,
    required this.consumedAt,
    required this.amountMl,
    this.isPending = false,
  });

  DateTime get date => DateKeys.startOfDay(consumedAt);

  String get dateKey => DateKeys.of(consumedAt);

  Map<String, dynamic> toMap() => {
        'date': Timestamp.fromDate(consumedAt),
        'dateKey': dateKey,
        'amountMl': amountMl,
      };

  factory WaterModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? const <String, dynamic>{};
    return WaterModel(
      id: doc.id,
      consumedAt: readTimestamp(map['date']) ?? readDay(map),
      amountMl: readInt(map['amountMl']),
      isPending: doc.metadata.hasPendingWrites,
    );
  }
}