import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/utils/date_keys.dart';
import '../models/bmi_model.dart';
import '../repositories/health_repository.dart';

/// State and actions for the BMI calculator and history.
class BmiViewModel extends ChangeNotifier {
  BmiViewModel({required String uid, HealthRepository? repository})
      : _uid = uid,
        _repository = repository ?? HealthRepository() {
    _subscription = _repository.watchBmi(uid).listen(
      (records) {
        _records = records;
        _isLoaded = true;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object _) {
        _isLoaded = true;
        _errorMessage = 'Could not load your BMI history.';
        notifyListeners();
      },
    );
  }

  final String _uid;
  final HealthRepository _repository;
  StreamSubscription<List<BmiModel>>? _subscription;

  List<BmiModel> _records = [];
  bool _isLoaded = false;
  String? _errorMessage;

  bool get isLoaded => _isLoaded;
  String? get errorMessage => _errorMessage;

  /// All records, newest first.
  List<BmiModel> get records => _records;

  BmiModel? get latest => _records.firstOrNull;

  /// The record before the latest one, used to show the change.
  BmiModel? get previous => _records.length > 1 ? _records[1] : null;

  /// Change in BMI since the previous record (null if not enough data).
  double? get change {
    final last = latest;
    final before = previous;
    if (last == null || before == null) return null;
    return double.parse((last.bmi - before.bmi).toStringAsFixed(1));
  }

  /// Height from the latest record, to pre-fill the calculator.
  double? get lastHeight => latest?.heightCm;

  // ---------- CRUD ----------

  /// Create (new ID) or update (same ID). Today's new records use the
  /// current time; other dates keep the original time or use midday.
  void save({
    BmiModel? original,
    required DateTime date,
    required double heightCm,
    required double weightKg,
  }) {
    final DateTime measuredAt;
    if (original == null && DateKeys.isSameDay(date, DateKeys.today())) {
      measuredAt = DateTime.now();
    } else {
      final time = original?.measuredAt;
      measuredAt = DateTime(date.year, date.month, date.day,
          time?.hour ?? 12, time?.minute ?? 0);
    }

    _repository.saveBmi(
      _uid,
      BmiModel(
        id: original?.id ?? _repository.newBmiId(_uid),
        measuredAt: measuredAt,
        heightCm: heightCm,
        weightKg: weightKg,
      ),
    );
  }

  void delete(BmiModel record) => _repository.deleteBmi(_uid, record.id);

  /// Used by the Undo button after a delete.
  void restore(BmiModel record) => _repository.saveBmi(_uid, record);

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}