import 'package:flutter/foundation.dart';
import '../../services/api_client.dart';

class BranchItem {
  const BranchItem({required this.id, required this.name});
  final String id;
  final String name;
  static BranchItem fromMap(Map<String, dynamic> m) => BranchItem(
    id: (m['id'] ?? '').toString(),
    name: (m['name'] ?? m['branch'] ?? '').toString(),
  );
}

class TreatmentItem {
  const TreatmentItem({required this.id, required this.name});
  final String id;
  final String name;
  static TreatmentItem fromMap(Map<String, dynamic> m) => TreatmentItem(
    id: (m['id'] ?? '').toString(),
    name: (m['name'] ?? m['treatment'] ?? '').toString(),
  );
}

class ListsProvider extends ChangeNotifier {
  bool _isLoadingBranches = false;
  bool _isLoadingTreatments = false;
  List<BranchItem> _branches = <BranchItem>[];
  List<TreatmentItem> _treatments = <TreatmentItem>[];
  String? _error;

  bool get isLoadingBranches => _isLoadingBranches;
  bool get isLoadingTreatments => _isLoadingTreatments;
  List<BranchItem> get branches => _branches;
  List<TreatmentItem> get treatments => _treatments;
  String? get error => _error;

  Future<void> fetchBranches() async {
    _isLoadingBranches = true;
    _error = null;
    notifyListeners();
    try {
      final Map<String, dynamic> res = await ApiClient.instance.get(
        'BranchList',
      );
      final List<dynamic> list =
          (res['branches'] ?? res['data'] ?? <dynamic>[]) as List<dynamic>;
      _branches =
          list
              .map((dynamic e) => BranchItem.fromMap(e as Map<String, dynamic>))
              .toList();
    } catch (_) {
      _error = 'Failed to load branches';
    } finally {
      _isLoadingBranches = false;
      notifyListeners();
    }
  }

  Future<void> fetchTreatments() async {
    _isLoadingTreatments = true;
    _error = null;
    notifyListeners();
    try {
      final Map<String, dynamic> res = await ApiClient.instance.get(
        'TreatmentList',
      );
      final List<dynamic> list =
          (res['treatments'] ?? res['data'] ?? <dynamic>[]) as List<dynamic>;
      _treatments =
          list
              .map(
                (dynamic e) => TreatmentItem.fromMap(e as Map<String, dynamic>),
              )
              .toList();
    } catch (_) {
      _error = 'Failed to load treatments';
    } finally {
      _isLoadingTreatments = false;
      notifyListeners();
    }
  }
}
