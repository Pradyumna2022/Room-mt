import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/utils/billing_cycle_helper.dart';
import 'package:rentmt/features/tenants/data/models/tenant_model.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_bloc.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_event.dart';

class AddEditTenantScreen extends StatefulWidget {
  final TenantModel? tenant;
  const AddEditTenantScreen({super.key, this.tenant});

  @override
  State<AddEditTenantScreen> createState() => _AddEditTenantScreenState();
}

class _AddEditTenantScreenState extends State<AddEditTenantScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _roomNameController;
  late final TextEditingController _fullRentController;
  late final TextEditingController _paidAmountController;

  DateTime _checkInDate = DateTime.now();

  bool get isEditing => widget.tenant != null;

  @override
  void initState() {
    super.initState();
    final t = widget.tenant;
    _nameController = TextEditingController(text: t?.name ?? '');
    _phoneController = TextEditingController(text: t?.phone ?? '');
    _roomNameController = TextEditingController(text: t?.roomNumber ?? '');

    final initialFullRent = t != null
        ? (t.monthlyRent > 0 ? t.monthlyRent : t.paidAmount)
        : 0.0;
    _fullRentController = TextEditingController(
      text: initialFullRent > 0 ? initialFullRent.toStringAsFixed(0) : '',
    );
    _paidAmountController = TextEditingController(
      text: t != null && t.paidAmount > 0 ? t.paidAmount.toStringAsFixed(0) : '',
    );

    if (t != null) {
      _checkInDate = t.checkInDate;
    }

    _fullRentController.addListener(_onAmountChanged);
    _paidAmountController.addListener(_onAmountChanged);
  }

  void _onAmountChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _fullRentController.removeListener(_onAmountChanged);
    _paidAmountController.removeListener(_onAmountChanged);
    _nameController.dispose();
    _phoneController.dispose();
    _roomNameController.dispose();
    _fullRentController.dispose();
    _paidAmountController.dispose();
    super.dispose();
  }

  Future<void> _pickCheckInDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkInDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _checkInDate = picked;
      });
    }
  }

  void _saveKirayedar() {
    if (_formKey.currentState!.validate()) {
      final fullRent = double.tryParse(_fullRentController.text.trim()) ?? 0.0;
      final paid = double.tryParse(_paidAmountController.text.trim()) ?? 0.0;
      final due = (fullRent - paid).clamp(0.0, 999999.0);
      final room = _roomNameController.text.trim();

      // Keep existing due date if editing and check-in date wasn't changed
      final DateTime nextDueDate;
      if (widget.tenant != null &&
          widget.tenant!.checkInDate.year == _checkInDate.year &&
          widget.tenant!.checkInDate.month == _checkInDate.month &&
          widget.tenant!.checkInDate.day == _checkInDate.day) {
        nextDueDate = widget.tenant!.nextDueDate;
      } else {
        nextDueDate = BillingCycleHelper.addOneMonth(_checkInDate);
      }

      final kirayedar = TenantModel(
        id: widget.tenant?.id ?? '',
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        roomId: room,
        roomNumber: room,
        monthlyRent: fullRent,
        securityDeposit: 0.0,
        checkInDate: _checkInDate,
        lastPaidDate: paid > 0
            ? (widget.tenant?.lastPaidDate ?? DateTime.now())
            : widget.tenant?.lastPaidDate,
        nextDueDate: nextDueDate,
        paidAmount: paid,
        dueAmount: due,
        notes: '',
        createdAt: widget.tenant?.createdAt ?? DateTime.now(),
      );

      if (isEditing) {
        context.read<TenantBloc>().add(UpdateTenantEvent(kirayedar));
      } else {
        context.read<TenantBloc>().add(AddTenantEvent(kirayedar));
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isEditing
                      ? 'Kirayedar details update ho gayi!'
                      : 'Kirayedar ${kirayedar.name} add ho gaye!',
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullRent = double.tryParse(_fullRentController.text.trim()) ?? 0.0;
    final paid = double.tryParse(_paidAmountController.text.trim()) ?? 0.0;
    final remaining = (fullRent - paid).clamp(0.0, 999999.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Kirayedar Edit Karein' : 'Naya Kirayedar Add Karein',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.appBarGradient,
          ),
        ),
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Full Name
              _buildInputField(
                controller: _nameController,
                label: 'Kirayedar ka Pura Naam',
                hint: 'e.g. Rahul Sharma',
                icon: Icons.person_outline,
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? 'Naam daalna zaroori hai' : null,
              ),
              const SizedBox(height: 16),

              // Mobile Number (Optional - No validation)
              _buildInputField(
                controller: _phoneController,
                label: 'Mobile Number (Optional)',
                hint: 'Phone number daalein (zaroori nahi)',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                formatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
              ),
              const SizedBox(height: 16),

              // Room / Bed Name (Optional)
              _buildInputField(
                controller: _roomNameController,
                label: 'Room / Bed Name (Optional)',
                hint: 'e.g. Room 101, Bed A-1',
                icon: Icons.meeting_room_outlined,
                helperText: 'Kis room me reh rahe hain (khali bhi chhod sakte hain)',
              ),
              const SizedBox(height: 16),

              // Check-in Date Picker
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _pickCheckInDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined,
                              color: AppColors.primary, size: 20),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Check-in Date (Kab se aaye hain)',
                                style: TextStyle(
                                    fontSize: 11, color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                DateFormat('dd MMMM, yyyy').format(_checkInDate),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Icon(Icons.edit_calendar, size: 20, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Full Rent Input
              _buildInputField(
                controller: _fullRentController,
                label: 'Full Room Rent / Pura Kiraya (₹)',
                hint: 'Type full rent (e.g. 2300)',
                icon: Icons.receipt_long_outlined,
                helperText: 'Room ka ek mahine ka pura kiraya',
                keyboardType: TextInputType.number,
                formatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (val) {
                  final n = double.tryParse(val?.trim() ?? '');
                  if (n == null || n <= 0) {
                    return 'Full rent daalna zaroori hai (e.g. 2300)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Paid Amount Input
              _buildInputField(
                controller: _paidAmountController,
                label: 'Abhi Kitna Diya / Paid Amount (₹)',
                hint: 'Type paid amount (e.g. 500)',
                icon: Icons.currency_rupee,
                helperText: 'Aate hi kitne paise jama kiye (baad me bhi jod sakte hain)',
                keyboardType: TextInputType.number,
                formatters: [FilteringTextInputFormatter.digitsOnly],
              ),

              // Live Payment Preview Box
              if (fullRent > 0) ...[
                const SizedBox(height: 16),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: remaining <= 0 ? AppColors.successBg : AppColors.warningBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: remaining <= 0
                          ? AppColors.success.withValues(alpha: 0.35)
                          : AppColors.warning.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '₹${fullRent.toStringAsFixed(0)} me se ₹${paid.toStringAsFixed(0)} jama',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                              color: remaining <= 0
                                  ? AppColors.successText
                                  : AppColors.textPrimary,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              remaining <= 0
                                  ? 'Full Paid ✓'
                                  : '₹${remaining.toStringAsFixed(0)} Baki',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: remaining <= 0
                                    ? AppColors.successText
                                    : AppColors.dangerText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 28),

              // Submit Button with Gradient
              Container(
                height: 52,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _saveKirayedar,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(isEditing ? Icons.check : Icons.person_add,
                          color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        isEditing ? 'Changes Save Karein' : 'Kirayedar Add Karein',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? helperText,
    String? prefixText,
    TextInputType? keyboardType,
    List<TextInputFormatter>? formatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: formatters,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        prefixText: prefixText,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
        ),
      ),
      validator: validator,
    );
  }
}
