import 'dart:math' as math;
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
  late final TextEditingController _meterController;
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
    _meterController = TextEditingController(text: t?.meterReading ?? '');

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
    _meterController.dispose();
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
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
            datePickerTheme: DatePickerThemeData(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              headerBackgroundColor: AppColors.primary,
              headerForegroundColor: Colors.white,
              todayBorder: const BorderSide(color: AppColors.primary, width: 1.5),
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
      if (paid > fullRent) return;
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
        meterReading: _meterController.text.trim(),
        notes: widget.tenant?.notes ?? '',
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
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(76),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            systemOverlayStyle: SystemUiOverlayStyle.dark,
            toolbarHeight: 74,
            leadingWidth: 64,
            leading: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Center(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F6FC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.9),
                      ),
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isEditing ? 'Kirayedar Edit Karein' : 'Naya Kirayedar Add',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17.5,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isEditing
                      ? 'Details & rent update karein'
                      : 'Room kab liya, bijli meter & rent bharein',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 26),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // SECTION 1: Compact Tenant, Room & Electricity Card (2 fields per row)
              _buildCushionedSection(
                title: 'Kirayedar, Room & Bijli',
                icon: Icons.badge_outlined,
                iconBg: AppColors.primaryLight,
                iconColor: AppColors.primary,
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildInputField(
                            controller: _nameController,
                            label: 'Naam *',
                            hint: 'Rahul Sharma',
                            icon: Icons.person_outline_rounded,
                            validator: (val) =>
                                (val == null || val.trim().isEmpty)
                                    ? 'Naam zaroori hai'
                                    : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildInputField(
                            controller: _phoneController,
                            label: 'Mobile (10 Digit)',
                            hint: '9876543210',
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            formatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            validator: (val) {
                              final phone = val?.trim() ?? '';
                              if (phone.isNotEmpty && phone.length != 10) {
                                return '10 digit daalein';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 11),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildInputField(
                            controller: _roomNameController,
                            label: 'Room / Bed',
                            hint: 'Room 101',
                            icon: Icons.meeting_room_outlined,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildInputField(
                            controller: _meterController,
                            label: 'Bijli Meter (Unit)',
                            hint: 'e.g. 1420',
                            icon: Icons.electric_bolt_rounded,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            formatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d*'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // SECTION 2: Room Aane Ki Tarikh & Billing Cycle Card
              _buildCushionedSection(
                title: 'Room Aane Ki Tarikh & Cycle',
                icon: Icons.calendar_month_rounded,
                iconBg: const Color(0xFFE0F2FE),
                iconColor: const Color(0xFF0284C7),
                child: _buildCalendarSection(),
              ),
              const SizedBox(height: 12),

              // SECTION 3: Rent & Payment Details Card (2 fields in 1 row)
              _buildCushionedSection(
                title: 'Kiraya / Rent Hisab',
                icon: Icons.account_balance_wallet_outlined,
                iconBg: AppColors.successBg,
                iconColor: AppColors.successText,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildInputField(
                            controller: _fullRentController,
                            label: 'Pura Kiraya (₹) *',
                            hint: 'e.g. 2300',
                            icon: Icons.receipt_long_outlined,
                            keyboardType: TextInputType.number,
                            formatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator: (val) {
                              final n = double.tryParse(val?.trim() ?? '');
                              if (n == null || n <= 0) {
                                return 'Kiraya daalein';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildInputField(
                            controller: _paidAmountController,
                            label: 'Abhi Diya (₹)',
                            hint: 'e.g. 500',
                            icon: Icons.currency_rupee_rounded,
                            keyboardType: TextInputType.number,
                            formatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator: (val) {
                              final rent = double.tryParse(
                                    _fullRentController.text.trim(),
                                  ) ??
                                  0.0;
                              final enteredPaid =
                                  double.tryParse(val?.trim() ?? '') ?? 0.0;
                              if (rent > 0 && enteredPaid > rent) {
                                return '₹${rent.toStringAsFixed(0)} se zyada nahi';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),

                    // Quick Paid Amount Shortcut Pills
                    if (fullRent > 0) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildQuickActionChip(
                            label: 'Pura Jama (₹${fullRent.toStringAsFixed(0)})',
                            icon: Icons.done_all_rounded,
                            isSelected: paid == fullRent,
                            accentColor: AppColors.successText,
                            bgColor: AppColors.successBg,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              _paidAmountController.text =
                                  fullRent.toStringAsFixed(0);
                            },
                          ),
                          _buildQuickActionChip(
                            label: 'Aadha (₹${(fullRent / 2).round()})',
                            icon: Icons.pie_chart_outline_rounded,
                            isSelected: (paid - (fullRent / 2).round()).abs() < 1,
                            accentColor: AppColors.primary,
                            bgColor: AppColors.primaryLight,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              _paidAmountController.text =
                                  (fullRent / 2).round().toString();
                            },
                          ),
                          _buildQuickActionChip(
                            label: 'Abhi ₹0 Diya',
                            icon: Icons.schedule_rounded,
                            isSelected: paid == 0,
                            accentColor: AppColors.warningText,
                            bgColor: AppColors.warningBg,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              _paidAmountController.clear();
                            },
                          ),
                        ],
                      ),
                    ],

                    // Live Recessed Payment Breakdown Tray
                    if (fullRent > 0) ...[
                      const SizedBox(height: 14),
                      _buildLiveRentPreview(fullRent, paid, remaining),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Hyper-Liquid Animated Submit Button
              _LiquidSubmitButton(
                label: isEditing ? 'Changes Save Karein' : 'Kirayedar Add Karein',
                icon: isEditing
                    ? Icons.check_circle_outline_rounded
                    : Icons.person_add_alt_1_rounded,
                onPressed: _saveKirayedar,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCushionedSection({
    required String title,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xFFF6F9FE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.95),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.96),
            blurRadius: 10,
            offset: const Offset(-4, -4),
          ),
          BoxShadow(
            color: const Color(0xFFC4D0E2).withValues(alpha: 0.55),
            blurRadius: 16,
            offset: const Offset(5, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: iconColor.withValues(alpha: 0.2)),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildCalendarSection() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final firstOfMonth = DateTime(now.year, now.month, 1);

    final isToday = _isSameDay(_checkInDate, today);
    final isYesterday = _isSameDay(_checkInDate, yesterday);
    final isFirstOfMonth = _isSameDay(_checkInDate, firstOfMonth);

    final DateTime nextDuePreview;
    if (widget.tenant != null &&
        _isSameDay(_checkInDate, widget.tenant!.checkInDate)) {
      nextDuePreview = widget.tenant!.nextDueDate;
    } else {
      nextDuePreview = BillingCycleHelper.addOneMonth(_checkInDate);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main Tactile Calendar Picker Tile
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            HapticFeedback.selectionClick();
            _pickCheckInDate();
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5FC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.22),
                width: 1.3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.9),
                  blurRadius: 6,
                  offset: const Offset(-2, -2),
                ),
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(2, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Crisp Calendar Day Flip Badge
                Container(
                  width: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(13),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.14),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        decoration: const BoxDecoration(
                          gradient: AppColors.appBarGradient,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(13),
                          ),
                        ),
                        child: Text(
                          DateFormat('MMM').format(_checkInDate).toUpperCase(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Text(
                          DateFormat('dd').format(_checkInDate),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Room Kab Aaye (Aane Ki Tarikh)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateFormat('dd MMMM, yyyy').format(_checkInDate),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.autorenew_rounded,
                            size: 12,
                            color: AppColors.primary.withValues(alpha: 0.85),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'Agla Rent Due: ${DateFormat('dd MMM yyyy').format(nextDuePreview)}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.25),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_calendar_rounded,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Badlein',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 11),
        // Quick Date Selection Pills
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildQuickActionChip(
              label: 'Aaj (${DateFormat('d MMM').format(today)})',
              icon: Icons.today_rounded,
              isSelected: isToday,
              accentColor: AppColors.primary,
              bgColor: AppColors.primaryLight,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _checkInDate = today);
              },
            ),
            _buildQuickActionChip(
              label: 'Kal (${DateFormat('d MMM').format(yesterday)})',
              icon: Icons.history_rounded,
              isSelected: isYesterday,
              accentColor: const Color(0xFF0284C7),
              bgColor: const Color(0xFFE0F2FE),
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _checkInDate = yesterday);
              },
            ),
            _buildQuickActionChip(
              label: '1 Tarikh (${DateFormat('d MMM').format(firstOfMonth)})',
              icon: Icons.event_available_rounded,
              isSelected: isFirstOfMonth,
              accentColor: const Color(0xFF6D28D9),
              bgColor: const Color(0xFFEDE9FE),
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _checkInDate = firstOfMonth);
              },
            ),
          ],
        ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _buildQuickActionChip({
    required String label,
    required IconData icon,
    required bool isSelected,
    required Color accentColor,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? bgColor : const Color(0xFFF3F6FC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? accentColor.withValues(alpha: 0.45)
                : AppColors.border,
            width: isSelected ? 1.4 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.14),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? accentColor : AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? accentColor : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveRentPreview(
    double fullRent,
    double paid,
    double remaining,
  ) {
    final isOverPaid = paid > fullRent;
    final isFullPaid = !isOverPaid && remaining <= 0;
    final ratio = fullRent > 0 ? (paid / fullRent).clamp(0.0, 1.0) : 0.0;
    final accentColor = isOverPaid
        ? AppColors.danger
        : (isFullPaid ? AppColors.success : AppColors.warning);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: isOverPaid
            ? AppColors.dangerBg
            : (isFullPaid
                ? AppColors.successBg.withValues(alpha: 0.72)
                : const Color(0xFFFFF8E7)),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  isOverPaid
                      ? 'Jama amount pura kiraya (₹${fullRent.toStringAsFixed(0)}) se zyada hai!'
                      : '₹${fullRent.toStringAsFixed(0)} me se ₹${paid.toStringAsFixed(0)} jama',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: isOverPaid ? 12 : 13,
                    color: isOverPaid
                        ? AppColors.dangerText
                        : (isFullPaid
                            ? AppColors.successText
                            : AppColors.textPrimary),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  isOverPaid
                      ? '+₹${(paid - fullRent).toStringAsFixed(0)} Zyada'
                      : (isFullPaid
                          ? 'Full Paid ✓'
                          : '₹${remaining.toStringAsFixed(0)} Baki'),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: isOverPaid
                        ? AppColors.dangerText
                        : (isFullPaid
                            ? AppColors.successText
                            : AppColors.dangerText),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: ratio),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 7,
                  backgroundColor: Colors.white.withValues(alpha: 0.9),
                  valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                );
              },
            ),
          ),
        ],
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
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        isDense: true,
        labelText: label,
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
        floatingLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary.withValues(alpha: 0.60),
        ),
        helperText: helperText,
        helperMaxLines: 2,
        helperStyle: const TextStyle(
          fontSize: 10.5,
          color: AppColors.textSecondary,
        ),
        errorStyle: const TextStyle(fontSize: 10.5),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 8, right: 6),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.16),
              ),
            ),
            child: Icon(icon, color: AppColors.primary, size: 15.5),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 34),
        prefixText: prefixText,
        filled: true,
        fillColor: const Color(0xFFF3F6FC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: const Color(0xFFD5DFEE).withValues(alpha: 0.9),
            width: 1.2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.3),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.8),
        ),
      ),
      validator: validator,
    );
  }
}

/// Full-width Liquid Glass Submit Button with flowing dual-layer waves,
/// floating pearl bubbles, crystal dome highlight, and jelly press feedback.
class _LiquidSubmitButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _LiquidSubmitButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  State<_LiquidSubmitButton> createState() => _LiquidSubmitButtonState();
}

class _LiquidSubmitButtonState extends State<_LiquidSubmitButton>
    with TickerProviderStateMixin {
  late final AnimationController _liquidController;
  late final AnimationController _rippleController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _liquidController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void dispose() {
    _liquidController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        setState(() => _isPressed = true);
        _rippleController.forward(from: 0);
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutCubic,
        child: AnimatedBuilder(
          animation: Listenable.merge([_liquidController, _rippleController]),
          builder: (context, child) {
            final t = _liquidController.value;
            final angle = t * 2 * math.pi;
            final pulse = 0.5 + 0.5 * math.sin(angle);
            final w1 = math.sin(angle) * 3.5;
            final w2 = math.cos(angle) * 3.5;

            return Container(
              padding: const EdgeInsets.all(2.2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(22 + w1),
                  topRight: Radius.circular(22 - w2),
                  bottomRight: Radius.circular(22 + w1),
                  bottomLeft: Radius.circular(22 - w2),
                ),
                gradient: SweepGradient(
                  transform: GradientRotation(angle * 0.5),
                  colors: const [
                    Color(0xFFFFFFFF),
                    Color(0xFF7DD3FC),
                    Color(0xFF3B82F6),
                    Color(0xFFFFFFFF),
                    Color(0xFFA5B4FC),
                    Color(0xFFFFFFFF),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.9),
                    blurRadius: 10,
                    offset: const Offset(-2, -2),
                  ),
                  BoxShadow(
                    color: const Color(0xFF0EA5E9).withValues(
                      alpha: _isPressed ? 0.25 : (0.30 + pulse * 0.12),
                    ),
                    blurRadius: _isPressed ? 10 : (20 + pulse * 6),
                    offset: Offset(0, _isPressed ? 4 : 9),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20 + w1),
                  topRight: Radius.circular(20 - w2),
                  bottomRight: Radius.circular(20 + w1),
                  bottomLeft: Radius.circular(20 - w2),
                ),
                child: CustomPaint(
                  painter: _SubmitLiquidPainter(
                    progress: t,
                    rippleProgress: _rippleController.isAnimating
                        ? _rippleController.value
                        : 0.0,
                  ),
                  child: SizedBox(
                    height: 54,
                    child: child,
                  ),
                ),
              ),
            );
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  shape: BoxShape.circle,
                ),
                child: Icon(widget.icon, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.2,
                  shadows: [
                    Shadow(
                      color: Color(0x660F172A),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubmitLiquidPainter extends CustomPainter {
  final double progress;
  final double rippleProgress;

  const _SubmitLiquidPainter({
    required this.progress,
    required this.rippleProgress,
  });

  static const _bubbles = [
    (xFactor: 0.14, radius: 3.2, phase: 0.08),
    (xFactor: 0.30, radius: 2.3, phase: 0.42),
    (xFactor: 0.52, radius: 3.6, phase: 0.71),
    (xFactor: 0.72, radius: 2.5, phase: 0.25),
    (xFactor: 0.88, radius: 3.1, phase: 0.60),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final angle = progress * 2 * math.pi;

    // 1. Ice-crystal top dome background
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE0F2FE), Color(0xFFBAE6FD), Color(0xFF38BDF8)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect),
    );

    // 2. Back turquoise-indigo wave
    final backWave = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 3) {
      final y = size.height * 0.17 +
          math.sin((x / size.width) * 2.5 * math.pi + angle) * 4.8 +
          math.cos((x / size.width) * 1.4 * math.pi - angle * 2) * 2.2;
      backWave.lineTo(x, y);
    }
    backWave
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(
      backWave,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF38BDF8).withValues(alpha: 0.85),
            const Color(0xFF4F46E5).withValues(alpha: 0.88),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect),
    );

    // 3. Swirling glowing fluid blob
    final blobX = size.width * (0.50 + 0.36 * math.sin(angle));
    final blobY = size.height * (0.58 + 0.12 * math.cos(angle * 2));
    canvas.drawCircle(
      Offset(blobX, blobY),
      size.height * 0.62,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF22D3EE).withValues(alpha: 0.62),
            const Color(0xFF22D3EE).withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(blobX, blobY),
            radius: size.height * 0.62,
          ),
        ),
    );

    // 4. Front cobalt-azure wave + glowing white meniscus crest
    final frontWave = Path()..moveTo(0, size.height);
    final crest = Path();
    for (double x = 0; x <= size.width; x += 3) {
      final y = size.height * 0.25 +
          math.sin((x / size.width) * 3.0 * math.pi - angle * 2) * 4.2 +
          math.cos((x / size.width) * 1.6 * math.pi + angle) * 2.0;
      frontWave.lineTo(x, y);
      if (x == 0) {
        crest.moveTo(x, y);
      } else {
        crest.lineTo(x, y);
      }
    }
    frontWave
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(
      frontWave,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF2563EB).withValues(alpha: 0.86),
            const Color(0xFF1D4ED8).withValues(alpha: 0.90),
            const Color(0xFF0284C7).withValues(alpha: 0.88),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect),
    );

    canvas.drawPath(
      crest,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // 5. Floating translucent bubbles
    for (final b in _bubbles) {
      final t = (b.phase + progress) % 1.0;
      final y = size.height * (0.94 - t * 0.78);
      final x = size.width * b.xFactor +
          math.sin(t * 2 * math.pi + b.phase * 9) * 4.0;
      final fade = math.sin(t * math.pi).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(x, y),
        b.radius,
        Paint()..color = Colors.white.withValues(alpha: 0.34 * fade),
      );
      canvas.drawCircle(
        Offset(x, y),
        b.radius,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.62 * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
    }

    // 6. Tap splash ripple
    if (rippleProgress > 0.0 && rippleProgress < 1.0) {
      final fade = (1.0 - rippleProgress).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(size.width * 0.5, size.height * 0.5),
        size.width * 0.7 * rippleProgress,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.38 * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0 * fade,
      );
    }

    // 7. Top 3D glass highlight dome
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.36),
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.5),
            Colors.white.withValues(alpha: 0.0),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.36)),
    );
  }

  @override
  bool shouldRepaint(covariant _SubmitLiquidPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.rippleProgress != rippleProgress;
}
