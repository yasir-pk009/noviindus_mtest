import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/lists_provider.dart';
import '../../services/api_client.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' as pdf_color;
import 'package:pdf/widgets.dart' as pw;
import 'dart:io';

const Color kGreen = Color(0xFF0B6B3D);
const Color kChipGrey = Color(0xFFF3F3F3);
const Color kDivider = Color(0xFFE9E9E9);
const Color kError = Color(0xFFD32F2F);

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  int paymentIndex = 0; // 0 cash, 1 card, 2 upi
  bool _isSubmitting = false;

  // Controllers for collecting user inputs
  final TextEditingController nameController = TextEditingController();
  final TextEditingController whatsappController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController totalAmountController = TextEditingController();
  final TextEditingController discountAmountController =
      TextEditingController();
  final TextEditingController advanceAmountController = TextEditingController();
  final TextEditingController balanceAmountController = TextEditingController();
  final TextEditingController treatmentDateController = TextEditingController();
  final TextEditingController treatmentTimeHourController =
      TextEditingController();
  final TextEditingController treatmentTimeMinuteController =
      TextEditingController();

  String? selectedLocation; // static locations
  String? selectedBranchId;
  String? selectedBranchName;
  String? selectedTreatmentId;
  String? selectedTreatmentName;
  int selectedMaleCount = 0;
  int selectedFemaleCount = 0;

  // Error messages
  String? locationError;
  String? branchError;
  String? treatmentError;

  static const List<String> kStaticLocations = <String>[
    'Kochi',
    'Trivandrum',
    'Kozhikode',
    'Kottayam',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ListsProvider lists = context.read<ListsProvider>();
      lists.fetchBranches();
      lists.fetchTreatments();
    });

    // Add listeners for automatic balance calculation
    totalAmountController.addListener(_calculateBalance);
    discountAmountController.addListener(_calculateBalance);
    advanceAmountController.addListener(_calculateBalance);
  }

  void _calculateBalance() {
    final double total = double.tryParse(totalAmountController.text) ?? 0.0;
    final double discount =
        double.tryParse(discountAmountController.text) ?? 0.0;
    final double advance = double.tryParse(advanceAmountController.text) ?? 0.0;

    final double balance = total - discount - advance;
    balanceAmountController.text = balance.toStringAsFixed(2);
  }

  @override
  void dispose() {
    nameController.dispose();
    whatsappController.dispose();
    addressController.dispose();
    totalAmountController.dispose();
    discountAmountController.dispose();
    advanceAmountController.dispose();
    balanceAmountController.dispose();
    treatmentDateController.dispose();
    treatmentTimeHourController.dispose();
    treatmentTimeMinuteController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
      return 'Name can only contain letters and spaces';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'WhatsApp number is required';
    }
    final String cleanPhone = value.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanPhone.length != 10) {
      return 'Phone number must be 10 digits';
    }
    if (!RegExp(r'^[6-9]').hasMatch(cleanPhone)) {
      return 'Phone number must start with 6, 7, 8, or 9';
    }
    return null;
  }

  String? _validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Address is required';
    }
    if (value.trim().length < 10) {
      return 'Address must be at least 10 characters';
    }
    return null;
  }

  String? _validateAmount(
    String? value,
    String fieldName, {
    bool allowZero = true,
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    final double? amount = double.tryParse(value.trim());
    if (amount == null) {
      return 'Please enter a valid amount';
    }
    if (!allowZero && amount <= 0) {
      return '$fieldName must be greater than 0';
    }
    if (amount < 0) {
      return '$fieldName cannot be negative';
    }
    if (amount > 999999) {
      return '$fieldName is too large';
    }
    return null;
  }

  String? _validateTotalAmount(String? value) {
    final String? basicValidation = _validateAmount(
      value,
      'Total amount',
      allowZero: false,
    );
    if (basicValidation != null) return basicValidation;

    final double total = double.parse(value!.trim());
    final double discount =
        double.tryParse(discountAmountController.text.trim()) ?? 0.0;
    final double advance =
        double.tryParse(advanceAmountController.text.trim()) ?? 0.0;

    if (total < discount + advance) {
      return 'Total amount must be greater than discount + advance';
    }
    return null;
  }

  String? _validateDiscountAmount(String? value) {
    final String? basicValidation = _validateAmount(value, 'Discount amount');
    if (basicValidation != null) return basicValidation;

    final double discount = double.parse(value!.trim());
    final double total =
        double.tryParse(totalAmountController.text.trim()) ?? 0.0;

    if (discount > total) {
      return 'Discount cannot be greater than total amount';
    }
    return null;
  }

  String? _validateAdvanceAmount(String? value) {
    final String? basicValidation = _validateAmount(value, 'Advance amount');
    if (basicValidation != null) return basicValidation;

    final double advance = double.parse(value!.trim());
    final double total =
        double.tryParse(totalAmountController.text.trim()) ?? 0.0;
    final double discount =
        double.tryParse(discountAmountController.text.trim()) ?? 0.0;

    if (advance > total - discount) {
      return 'Advance cannot be greater than total - discount';
    }
    return null;
  }

  String? _validateTimeHour(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Hour is required';
    }
    final int? hour = int.tryParse(value.trim());
    if (hour == null) {
      return 'Please enter a valid hour';
    }
    if (hour < 1 || hour > 12) {
      return 'Hour must be between 1 and 12';
    }
    return null;
  }

  String? _validateTimeMinute(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Minute is required';
    }
    final int? minute = int.tryParse(value.trim());
    if (minute == null) {
      return 'Please enter a valid minute';
    }
    if (minute < 0 || minute > 59) {
      return 'Minute must be between 0 and 59';
    }
    return null;
  }

  bool _validateCustomFields() {
    bool isValid = true;

    // Validate location
    if (selectedLocation == null) {
      setState(() => locationError = 'Please select a location');
      isValid = false;
    } else {
      setState(() => locationError = null);
    }

    // Validate branch
    if (selectedBranchId == null) {
      setState(() => branchError = 'Please select a branch');
      isValid = false;
    } else {
      setState(() => branchError = null);
    }

    // Validate treatment
    if (selectedTreatmentId == null) {
      setState(() => treatmentError = 'Please add at least one treatment');
      isValid = false;
    } else if (selectedMaleCount == 0 && selectedFemaleCount == 0) {
      setState(() => treatmentError = 'Please add at least one patient');
      isValid = false;
    } else {
      setState(() => treatmentError = null);
    }

    // Validate treatment date
    if (treatmentDateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Treatment date is required')),
      );
      isValid = false;
    }

    return isValid;
  }

  Future<void> _generateAndOpenPdf() async {
    final pw.Document doc = pw.Document();

    final String name = nameController.text.trim();
    final String phone = whatsappController.text.trim();
    final String address = addressController.text.trim();
    final String total = totalAmountController.text.trim();
    final String discount = discountAmountController.text.trim();
    final String advance = advanceAmountController.text.trim();
    final String balance = balanceAmountController.text.trim();
    final String date = treatmentDateController.text.trim();
    final String hour = treatmentTimeHourController.text.trim();
    final String minute = treatmentTimeMinuteController.text.trim();
    final String time =
        (hour.isNotEmpty && minute.isNotEmpty) ? '$hour:$minute' : '';

    doc.addPage(
      pw.Page(
        pageFormat: pdf_color.PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                pw.Text(
                  'KUMARAKOM',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                    color: pdf_color.PdfColors.green800,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  'Patient Details',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                pw.SizedBox(height: 8),
                _row('Name', name),
                _row('Address', address),
                _row('WhatsApp Number', phone),
                _row('Location', selectedLocation ?? ''),
                _row('Branch', selectedBranchName ?? ''),
                _row('Treatment', selectedTreatmentName ?? ''),
                _row('Male', selectedMaleCount.toString()),
                _row('Female', selectedFemaleCount.toString()),
                pw.SizedBox(height: 16),
                pw.Divider(),
                pw.SizedBox(height: 8),
                _row('Treatment Date', date),
                _row('Treatment Time', time),
                pw.SizedBox(height: 16),
                pw.Divider(),
                pw.SizedBox(height: 16),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: <pw.Widget>[
                    pw.Text(
                      'Total Amount',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Text(
                      '₹$total',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ],
                ),
                pw.SizedBox(height: 6),
                _row('Discount', '₹$discount'),
                _row('Advance', '₹$advance'),
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: <pw.Widget>[
                    pw.Text(
                      'Balance',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        color: pdf_color.PdfColors.green800,
                      ),
                    ),
                    pw.Text(
                      '₹$balance',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        color: pdf_color.PdfColors.green800,
                      ),
                    ),
                  ],
                ),
                pw.Spacer(),
                pw.Center(
                  child: pw.Text(
                    'Thank you for choosing us',
                    style: pw.TextStyle(
                      color: pdf_color.PdfColors.green800,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    final Directory dir = await getApplicationDocumentsDirectory();
    final File file = File(
      '${dir.path}/invoice_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
    await file.writeAsBytes(await doc.save());
    await OpenFilex.open(file.path);
  }

  static pw.Widget _row(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: <pw.Widget>[
          pw.SizedBox(
            width: 140,
            child: pw.Text(
              label,
              style: const pw.TextStyle(color: pdf_color.PdfColors.grey700),
            ),
          ),
          pw.Expanded(child: pw.Text(value, style: const pw.TextStyle())),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    // Validate form and custom fields
    final bool isFormValid = _formKey.currentState?.validate() ?? false;
    final bool areCustomFieldsValid = _validateCustomFields();

    if (!isFormValid || !areCustomFieldsValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix all validation errors'),
          backgroundColor: kError,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final String name = nameController.text.trim();
      final String phone = whatsappController.text.trim();
      final String address = addressController.text.trim();
      final String date = treatmentDateController.text.trim();
      final String hour = treatmentTimeHourController.text.trim();
      final String minute = treatmentTimeMinuteController.text.trim();

      // Parse amounts as doubles - this is crucial!
      final double total =
          double.tryParse(totalAmountController.text.trim()) ?? 0.0;
      final double discount =
          double.tryParse(discountAmountController.text.trim()) ?? 0.0;
      final double advance =
          double.tryParse(advanceAmountController.text.trim()) ?? 0.0;
      final double balance =
          double.tryParse(balanceAmountController.text.trim()) ?? 0.0;

      // Format date and time according to API requirement: 01/02/2024-10:24 AM
      final String dateTimeStr =
          '$date-${hour.padLeft(2, '0')}:${minute.padLeft(2, '0')} AM';

      final String payment =
          <int, String>{0: 'Cash', 1: 'Card', 2: 'UPI'}[paymentIndex] ?? 'Cash';

      // Build treatment lists according to API requirements
      // Make sure these are properly formatted strings, not just the count
      final String maleList =
          (selectedTreatmentId == null || selectedMaleCount == 0)
              ? ''
              : List<String>.filled(
                selectedMaleCount,
                selectedTreatmentId!,
              ).join(',');

      final String femaleList =
          (selectedTreatmentId == null || selectedFemaleCount == 0)
              ? ''
              : List<String>.filled(
                selectedFemaleCount,
                selectedTreatmentId!,
              ).join(',');

      final String treatmentsList =
          (selectedTreatmentId == null)
              ? ''
              : List<String>.filled(
                selectedMaleCount + selectedFemaleCount,
                selectedTreatmentId!,
              ).join(',');

      // Prepare the form data with correct data types
      final Map<String, dynamic> form = <String, dynamic>{
        'name': name,
        'excecutive': 'Jithesh',
        'payment': payment,
        'phone': phone,
        'address': address,
        'total_amount': total, // Now sending as double
        'discount_amount': discount, // Now sending as double
        'advance_amount': advance, // Now sending as double
        'balance_amount': balance, // Now sending as double
        'date_nd_time': dateTimeStr,
        'id': '',
        'male': maleList, // Comma-separated treatment IDs
        'female': femaleList, // Comma-separated treatment IDs
        'branch': selectedBranchId ?? '',
        'treatments': treatmentsList, // Comma-separated treatment IDs
      };

      // Debug: Print the form data to console
      print('Submitting form data: $form');
      form.forEach((key, value) {
        print('$key: $value (${value.runtimeType})');
      });

      // Additional validation before sending
      if (selectedTreatmentId == null) {
        throw Exception('No treatment selected');
      }

      if (selectedBranchId == null || selectedBranchId!.isEmpty) {
        throw Exception('No branch selected');
      }

      if (selectedMaleCount == 0 && selectedFemaleCount == 0) {
        throw Exception('No patients added');
      }

      await ApiClient.instance.postForm('PatientUpdate', form);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration saved successfully!'),
          backgroundColor: kGreen,
        ),
      );

      await _generateAndOpenPdf();

      // Navigate back or clear form
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;

      // Enhanced error handling with more details
      String errorMessage = 'Registration failed';

      if (e.toString().contains('500')) {
        errorMessage = 'Server error. Please check your data and try again.';
      } else if (e.toString().contains('400')) {
        errorMessage = 'Invalid data. Please check all fields.';
      } else if (e.toString().contains('network')) {
        errorMessage = 'Network error. Please check your connection.';
      } else if (e.toString().contains('treatment')) {
        errorMessage = 'Please select a valid treatment.';
      } else if (e.toString().contains('branch')) {
        errorMessage = 'Please select a valid branch.';
      } else if (e.toString().contains('patients')) {
        errorMessage = 'Please add at least one patient.';
      }

      print('API Error: ${e.toString()}');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: kError,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Details',
            textColor: Colors.white,
            onPressed: () {
              showDialog(
                context: context,
                builder:
                    (context) => AlertDialog(
                      title: const Text('Error Details'),
                      content: Text(e.toString()),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
              );
            },
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              const _Header(title: 'Register'),
              const Divider(height: 1, color: kDivider),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const _Label('Name'),
                      _ValidatedField(
                        hint: 'Enter your full name',
                        controller: nameController,
                        validator: _validateName,
                      ),
                      const SizedBox(height: 16),
                      const _Label('Whatsapp Number'),
                      _ValidatedField(
                        hint: 'Enter your Whatsapp number',
                        keyboardType: TextInputType.phone,
                        controller: whatsappController,
                        validator: _validatePhone,
                      ),
                      const SizedBox(height: 16),
                      const _Label('Address'),
                      _ValidatedField(
                        hint: 'Enter your full address',
                        controller: addressController,
                        validator: _validateAddress,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      const _Label('Location'),
                      _LocationDropdown(
                        value: selectedLocation,
                        onChanged:
                            (String? v) => setState(() {
                              selectedLocation = v;
                              locationError = null;
                            }),
                        hasError: locationError != null,
                      ),
                      if (locationError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            locationError!,
                            style: const TextStyle(color: kError, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 16),
                      const _Label('Branch'),
                      Consumer<ListsProvider>(
                        builder: (
                          BuildContext context,
                          ListsProvider lists,
                          Widget? _,
                        ) {
                          return _BranchDropdown(
                            isLoading: lists.isLoadingBranches,
                            items:
                                lists.branches
                                    .map(
                                      (BranchItem b) =>
                                          DropdownMenuItem<String>(
                                            value: b.id,
                                            child: Text(b.name),
                                          ),
                                    )
                                    .toList(),
                            value: selectedBranchId,
                            onChanged: (String? id) {
                              setState(() {
                                selectedBranchId = id;
                                selectedBranchName =
                                    lists.branches
                                        .firstWhere(
                                          (BranchItem b) => b.id == id,
                                        )
                                        .name;
                                branchError = null;
                              });
                            },
                            hasError: branchError != null,
                          );
                        },
                      ),
                      if (branchError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            branchError!,
                            style: const TextStyle(color: kError, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 16),
                      const _Label('Treatments'),
                      _TreatmentCard(
                        treatmentName: selectedTreatmentName,
                        male: selectedMaleCount,
                        female: selectedFemaleCount,
                        hasError: treatmentError != null,
                      ),
                      if (treatmentError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            treatmentError!,
                            style: const TextStyle(color: kError, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 8),
                      _AddTreatmentButton(
                        onSaved: (
                          String id,
                          String name,
                          int male,
                          int female,
                        ) {
                          setState(() {
                            selectedTreatmentId = id;
                            selectedTreatmentName = name;
                            selectedMaleCount = male;
                            selectedFemaleCount = female;
                            treatmentError = null;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      const _Label('Total Amount'),
                      _ValidatedField(
                        hint: 'Enter total amount',
                        controller: totalAmountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: _validateTotalAmount,
                      ),
                      const SizedBox(height: 16),
                      const _Label('Discount Amount'),
                      _ValidatedField(
                        hint: 'Enter discount amount',
                        controller: discountAmountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: _validateDiscountAmount,
                      ),
                      const SizedBox(height: 16),
                      const _Label('Payment Option'),
                      Row(
                        children: <Widget>[
                          _RadioChip(
                            label: 'Cash',
                            selected: paymentIndex == 0,
                            onTap: () => setState(() => paymentIndex = 0),
                          ),
                          _RadioChip(
                            label: 'Card',
                            selected: paymentIndex == 1,
                            onTap: () => setState(() => paymentIndex = 1),
                          ),
                          _RadioChip(
                            label: 'UPI',
                            selected: paymentIndex == 2,
                            onTap: () => setState(() => paymentIndex = 2),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const _Label('Advance Amount'),
                      _ValidatedField(
                        hint: 'Enter advance amount',
                        controller: advanceAmountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: _validateAdvanceAmount,
                      ),
                      const SizedBox(height: 16),
                      const _Label('Balance Amount'),
                      _FilledField(
                        hint: 'Balance will be calculated automatically',
                        controller: balanceAmountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        enabled: false,
                      ),
                      const SizedBox(height: 16),
                      const _Label('Treatment Date'),
                      _DateField(controller: treatmentDateController),
                      const SizedBox(height: 16),
                      const _Label('Treatment Time'),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _ValidatedField(
                              hint: 'Hour (1-12)',
                              keyboardType: TextInputType.number,
                              controller: treatmentTimeHourController,
                              validator: _validateTimeHour,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ValidatedField(
                              hint: 'Minutes (0-59)',
                              keyboardType: TextInputType.number,
                              controller: treatmentTimeMinuteController,
                              validator: _validateTimeMinute,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _isSubmitting ? Colors.grey : kGreen,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child:
                        _isSubmitting
                            ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                            : const Text(
                              'Save',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ValidatedField extends StatelessWidget {
  const _ValidatedField({
    required this.hint,
    this.keyboardType,
    this.controller,
    this.validator,
    this.maxLines = 1,
    this.enabled = true,
  });

  final String hint;
  final TextInputType? keyboardType;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final int maxLines;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      maxLines: maxLines,
      enabled: enabled,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: enabled ? kChipGrey : Colors.grey[200],
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: kDivider),
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: kGreen, width: 1.2),
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        errorBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: kError, width: 1.2),
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: kError, width: 1.2),
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        disabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: kDivider),
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back),
          ),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          Stack(
            children: const <Widget>[
              Padding(
                padding: EdgeInsets.only(right: 8),
                child: Icon(Icons.notifications_none_rounded),
              ),
              Positioned(right: 2, top: 2, child: _RedDot()),
            ],
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}

class _FilledField extends StatelessWidget {
  const _FilledField({
    required this.hint,
    this.keyboardType,
    this.controller,
    this.enabled = true,
  });

  final String hint;
  final TextInputType? keyboardType;
  final TextEditingController? controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      enabled: enabled,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: enabled ? kChipGrey : Colors.grey[200],
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: kDivider),
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: kGreen, width: 1.2),
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        disabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: kDivider),
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),
    );
  }
}

class _LocationDropdown extends StatelessWidget {
  const _LocationDropdown({
    required this.value,
    required this.onChanged,
    this.hasError = false,
  });

  final String? value;
  final ValueChanged<String?> onChanged;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      items:
          _RegisterPageState.kStaticLocations
              .map(
                (String l) =>
                    DropdownMenuItem<String>(value: l, child: Text(l)),
              )
              .toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        filled: true,
        fillColor: kChipGrey,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: hasError ? kError : kDivider),
          borderRadius: const BorderRadius.all(Radius.circular(10)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: hasError ? kError : kGreen, width: 1.2),
          borderRadius: const BorderRadius.all(Radius.circular(10)),
        ),
      ),
    );
  }
}

class _BranchDropdown extends StatelessWidget {
  const _BranchDropdown({
    required this.items,
    required this.value,
    required this.onChanged,
    required this.isLoading,
    this.hasError = false,
  });

  final List<DropdownMenuItem<String>> items;
  final String? value;
  final ValueChanged<String?> onChanged;
  final bool isLoading;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        DropdownButtonFormField<String>(
          value: value,
          items: items,
          onChanged: onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: kChipGrey,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: hasError ? kError : kDivider),
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: hasError ? kError : kGreen,
                width: 1.2,
              ),
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
          ),
        ),
        if (isLoading)
          const Positioned(
            right: 12,
            top: 12,
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
      ],
    );
  }
}

class _DateField extends StatefulWidget {
  const _DateField({required this.controller});

  final TextEditingController controller;

  @override
  State<_DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<_DateField> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final DateTime now = DateTime.now();

        // Parse existing date if available
        DateTime? initialDate;
        if (widget.controller.text.isNotEmpty) {
          try {
            final parts = widget.controller.text.split('/');
            if (parts.length == 3) {
              final day = int.parse(parts[0]);
              final month = int.parse(parts[1]);
              final year = int.parse(parts[2]);
              initialDate = DateTime(year, month, day);

              // Validate that the parsed date is within bounds
              final firstDate = DateTime(now.year - 1);
              final lastDate = DateTime(now.year + 2);
              if (initialDate.isBefore(firstDate) ||
                  initialDate.isAfter(lastDate)) {
                initialDate = now;
              }
            }
          } catch (e) {
            // If parsing fails, use current date
            initialDate = now;
          }
        }

        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: initialDate ?? now,
          firstDate: DateTime(now.year - 1),
          lastDate: DateTime(now.year + 2),
          // Add these properties for better UX
          helpText: 'Select Treatment Date',
          cancelText: 'Cancel',
          confirmText: 'Select',
          fieldLabelText: 'Enter Date',
          fieldHintText: 'dd/mm/yyyy',
          errorFormatText: 'Enter valid date',
          errorInvalidText: 'Enter date in valid range',
          // Customize the date picker appearance
          builder: (BuildContext context, Widget? child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: kGreen, // Header background color
                  onPrimary: Colors.white, // Header text color
                  surface: Colors.white, // Calendar background
                  onSurface: Colors.black, // Calendar text
                ),
                dialogTheme: DialogThemeData(backgroundColor: Colors.white),
              ),
              child: child!,
            );
          },
        );

        if (picked != null) {
          // Format date as DD/MM/YYYY
          final formattedDate =
              '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
          widget.controller.text = formattedDate;

          // Trigger form validation if needed
          if (context.mounted) {
            // This will trigger any listeners attached to the controller
            widget.controller.notifyListeners();
            setState(() {});
          }
        }
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: kChipGrey,
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          border: const Border.fromBorderSide(BorderSide(color: kDivider)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                widget.controller.text.isEmpty
                    ? 'Select treatment date'
                    : widget.controller.text,
                style: TextStyle(
                  color:
                      widget.controller.text.isEmpty
                          ? Colors.grey[600]
                          : Colors.black,
                  fontSize: 16,
                ),
              ),
            ),
            const Icon(Icons.calendar_today_rounded, size: 20, color: kGreen),
          ],
        ),
      ),
    );
  }
}

class _RadioChip extends StatelessWidget {
  const _RadioChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: <Widget>[
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? kGreen : Colors.black45,
            ),
            const SizedBox(width: 6),
            Text(label),
          ],
        ),
      ),
    );
  }
}

class _TreatmentCard extends StatelessWidget {
  const _TreatmentCard({
    this.treatmentName,
    required this.male,
    required this.female,
    this.hasError = false,
  });

  final String? treatmentName;
  final int male;
  final int female;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: hasError ? Border.all(color: kError, width: 1.2) : null,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  treatmentName ?? 'No treatment selected',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color:
                        treatmentName == null ? Colors.grey[600] : Colors.black,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (treatmentName != null)
                InkWell(
                  onTap: () {},
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFDEAEA),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Colors.redAccent,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              _CountPill(label: 'Male', count: male),
              const SizedBox(width: 8),
              _CountPill(label: 'Female', count: female),
              const Spacer(),
              if (treatmentName != null) const Icon(Icons.edit, color: kGreen),
            ],
          ),
        ],
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: const BoxDecoration(
        color: kChipGrey,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Row(
        children: <Widget>[
          Text(label),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
            child: Text('$count'),
          ),
        ],
      ),
    );
  }
}

typedef OnTreatmentSaved =
    void Function(String id, String name, int male, int female);

class _AddTreatmentButton extends StatelessWidget {
  const _AddTreatmentButton({required this.onSaved});

  final OnTreatmentSaved onSaved;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          builder:
              (BuildContext context) => _AddTreatmentSheet(onSaved: onSaved),
        );
      },
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Color(0xFFE3F1E9),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        child: const Text(
          '+ Add Treatments',
          style: TextStyle(color: kGreen, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _AddTreatmentSheet extends StatefulWidget {
  const _AddTreatmentSheet({required this.onSaved});

  final OnTreatmentSaved onSaved;

  @override
  State<_AddTreatmentSheet> createState() => _AddTreatmentSheetState();
}

class _AddTreatmentSheetState extends State<_AddTreatmentSheet> {
  int male = 0;
  int female = 0;
  String? treatmentId;
  String? treatmentName;
  String? treatmentError;

  bool _validateTreatmentSelection() {
    if (treatmentId == null) {
      setState(() => treatmentError = 'Please select a treatment');
      return false;
    }
    if (male == 0 && female == 0) {
      setState(() => treatmentError = 'Please add at least one patient');
      return false;
    }
    setState(() => treatmentError = null);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Choose Treatment',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Consumer<ListsProvider>(
            builder: (BuildContext context, ListsProvider lists, Widget? _) {
              return DropdownButtonFormField<String>(
                isExpanded: true,
                value: treatmentId,
                items:
                    lists.treatments
                        .map(
                          (TreatmentItem t) => DropdownMenuItem<String>(
                            value: t.id,
                            child: Text(t.name),
                          ),
                        )
                        .toList(),
                onChanged: (String? v) {
                  setState(() {
                    treatmentId = v;
                    treatmentName =
                        (v == null)
                            ? null
                            : lists.treatments
                                .firstWhere((TreatmentItem t) => t.id == v)
                                .name;
                    treatmentError = null;
                  });
                },
                decoration: InputDecoration(
                  filled: true,
                  fillColor: kChipGrey,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: treatmentError != null ? kError : kDivider,
                    ),
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: treatmentError != null ? kError : kGreen,
                      width: 1.2,
                    ),
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                  ),
                ),
              );
            },
          ),
          if (treatmentError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                treatmentError!,
                style: const TextStyle(color: kError, fontSize: 12),
              ),
            ),
          const SizedBox(height: 20),
          const Text(
            'Add Patients',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _CounterRow(
            label: 'Male',
            value: male,
            onDec: () => setState(() => male = male > 0 ? male - 1 : 0),
            onInc: () => setState(() => male++),
          ),
          const SizedBox(height: 12),
          _CounterRow(
            label: 'Female',
            value: female,
            onDec: () => setState(() => female = female > 0 ? female - 1 : 0),
            onInc: () => setState(() => female++),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: kGreen,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
              onPressed: () {
                if (_validateTreatmentSelection()) {
                  widget.onSaved(treatmentId!, treatmentName!, male, female);
                  Navigator.of(context).pop();
                }
              },
              child: const Text(
                'Save',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CounterRow extends StatelessWidget {
  const _CounterRow({
    required this.label,
    required this.value,
    required this.onDec,
    required this.onInc,
  });

  final String label;
  final int value;
  final VoidCallback onDec;
  final VoidCallback onInc;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Container(
            height: 56,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: const BoxDecoration(
              color: kChipGrey,
              borderRadius: BorderRadius.all(Radius.circular(10)),
              border: Border.fromBorderSide(BorderSide(color: kDivider)),
            ),
            child: Text(label),
          ),
        ),
        const SizedBox(width: 12),
        _RoundIconButton(icon: Icons.remove, onTap: onDec),
        const SizedBox(width: 12),
        Container(
          width: 58,
          height: 48,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.all(Radius.circular(10)),
            border: Border.fromBorderSide(BorderSide(color: kDivider)),
          ),
          alignment: Alignment.center,
          child: Text(
            '$value',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 12),
        _RoundIconButton(icon: Icons.add, onTap: onInc),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 52,
        height: 52,
        decoration: const BoxDecoration(color: kGreen, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}

class _RedDot extends StatelessWidget {
  const _RedDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: Colors.red,
        shape: BoxShape.circle,
      ),
    );
  }
}
