import 'package:flutter/foundation.dart';
import '../../services/api_client.dart';

class PatientItem {
  const PatientItem({
    required this.id,
    required this.name,
    required this.treatment,
    required this.date,
    required this.executive,
    this.phone,
    this.address,
    this.payment,
    this.branch,
    this.price,
    this.totalAmount,
    this.discountAmount,
    this.advanceAmount,
    this.balanceAmount,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.details,
  });
  final String id;
  final String name;
  final String treatment;
  final String date;
  final String executive;
  final String? phone;
  final String? address;
  final String? payment;
  final String? branch;
  final String? price;
  final String? totalAmount;
  final String? discountAmount;
  final String? advanceAmount;
  final String? balanceAmount;
  final bool? isActive;
  final String? createdAt;
  final String? updatedAt;
  final List<PatientDetail>? details;

  static PatientItem fromMap(Map<String, dynamic> m) {
    // Extract treatment name possibly nested under patientdetails_set[0]
    String treatmentName = '';
    final dynamic details = m['patientdetails_set'];
    if (details is List && details.isNotEmpty && details.first is Map) {
      final Map<String, dynamic> first = details.first as Map<String, dynamic>;
      treatmentName =
          (first['treatment_name'] ?? first['treatment'] ?? '').toString();
    }
    if (treatmentName.isEmpty) {
      treatmentName =
          (m['treatment_name'] ?? m['treatment'] ?? m['treatments'] ?? '')
              .toString();
    }

    // Parse details list
    List<PatientDetail>? parsedDetails;
    if (details is List) {
      parsedDetails =
          details
              .whereType<Map<String, dynamic>>()
              .map(PatientDetail.fromMap)
              .toList();
    }

    return PatientItem(
      id: (m['id'] ?? '').toString(),
      name: (m['name'] ?? '').toString(),
      treatment: treatmentName,
      date: (m['created_at'] ?? m['date_nd_time'] ?? '').toString(),
      executive:
          (m['user'] ?? m['excecutive'] ?? m['executive'] ?? '').toString(),
      phone:
          (m['phone'] ?? '').toString().isEmpty
              ? null
              : (m['phone'] ?? '').toString(),
      address:
          (m['address'] ?? '').toString().isEmpty
              ? null
              : (m['address'] ?? '').toString(),
      payment:
          (m['payment'] ?? '').toString().isEmpty
              ? null
              : (m['payment'] ?? '').toString(),
      branch: m['branch']?.toString(),
      price: m['price']?.toString(),
      totalAmount: m['total_amount']?.toString(),
      discountAmount: m['discount_amount']?.toString(),
      advanceAmount: m['advance_amount']?.toString(),
      balanceAmount: m['balance_amount']?.toString(),
      isActive:
          m['is_active'] is bool
              ? m['is_active'] as bool
              : (m['is_active']?.toString().toLowerCase() == 'true'),
      createdAt: m['created_at']?.toString(),
      updatedAt: m['updated_at']?.toString(),
      details: parsedDetails,
    );
  }
}

class PatientDetail {
  const PatientDetail({
    required this.id,
    this.male,
    this.female,
    this.patient,
    this.treatment,
    this.treatmentName,
  });

  final String id;
  final String? male;
  final String? female;
  final String? patient;
  final String? treatment;
  final String? treatmentName;

  static PatientDetail fromMap(Map<String, dynamic> m) {
    return PatientDetail(
      id: (m['id'] ?? '').toString(),
      male: m['male']?.toString(),
      female: m['female']?.toString(),
      patient: m['patient']?.toString(),
      treatment: m['treatment']?.toString(),
      treatmentName: m['treatment_name']?.toString(),
    );
  }
}

class PatientsProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  List<PatientItem> _patients = <PatientItem>[];
  int _page = 1;
  final int _pageSize = 20;
  bool _hasMore = true;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  List<PatientItem> get patients => _patients;
  bool get hasMore => _hasMore;

  Future<void> fetchPatients({bool reset = true}) async {
    if (reset) {
      _setLoading(true);
      _error = null;
      _page = 1;
      _hasMore = true;
      _patients = <PatientItem>[];
    }
    try {
      final Map<String, dynamic> res = await ApiClient.instance.get(
        'PatientList',
        query: <String, dynamic>{'page': _page, 'page_size': _pageSize},
      );
      debugPrint('PatientList raw response: ' + res.toString());

      // Some APIs wrap payloads differently; try common keys in order
      final dynamic rawList =
          res['patient'] ??
          res['patients'] ??
          res['patient_list'] ??
          res['data'] ??
          res['result'];

      if (rawList is! List) {
        // If API signals failure or message, capture it for UI debugging
        final String apiMessage =
            (res['message'] ?? res['msg'] ?? res['error'] ?? '').toString();
        if (apiMessage.isNotEmpty) {
          _error = apiMessage;
        }
        _patients = <PatientItem>[];
        notifyListeners();
        return;
      }

      final List<dynamic> list = rawList;
      final List<PatientItem> pageItems =
          list
              .map(
                (dynamic e) => PatientItem.fromMap(e as Map<String, dynamic>),
              )
              .toList();

      if (reset || _page == 1) {
        _patients = pageItems;
      } else {
        _patients = <PatientItem>[..._patients, ...pageItems];
      }

      _hasMore = pageItems.length >= _pageSize;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load patients';
      debugPrint('fetchPatients error: ' + e.toString());
      notifyListeners();
    } finally {
      if (reset || _page == 1) {
        _setLoading(false);
      } else {
        _setLoadingMore(false);
      }
    }
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void _setLoadingMore(bool v) {
    _isLoadingMore = v;
    notifyListeners();
  }

  Future<void> fetchNextPage() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;
    _setLoadingMore(true);
    _page += 1;
    await fetchPatients(reset: false);
  }
}
