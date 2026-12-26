import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/localization/bloc/language_bloc.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';
import 'package:rentmt/core/utils/billing_cycle_helper.dart';
import 'package:rentmt/features/business/data/models/business_type.dart';
import 'package:rentmt/features/business/presentation/bloc/business_bloc.dart';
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
  late final TextEditingController _slotHoursController;
  late final TextEditingController _slotTimingController;
  late final TextEditingController _idProofController;
  late final TextEditingController _extraChargesController;

  DateTime _checkInDate = DateTime.now();
  DateTime _checkOutDate = DateTime.now().add(const Duration(days: 1));
  String _selectedPlanDuration = '1M';
  String _selectedShift = 'morning';
  String _selectedWorkerRole = 'mistri';
  int _guestCount = 1;
  String _bookingStatus = 'checked_in';

  bool get isEditing => widget.tenant != null;

  BusinessType _currentBusinessType(BuildContext context) {
    final s = context.read<BusinessBloc>().state;
    return s is BusinessSelected ? s.type : BusinessType.roomPg;
  }

  DateTime _addMonths(DateTime date, int months) {
    final targetYear = date.year + ((date.month - 1 + months) ~/ 12);
    final targetMonth = ((date.month - 1 + months) % 12) + 1;
    final lastDay = DateTime(targetYear, targetMonth + 1, 0).day;
    final targetDay = date.day > lastDay ? lastDay : date.day;
    return DateTime(targetYear, targetMonth, targetDay);
  }

  int _monthsForPlan(String key) {
    switch (key) {
      case '3M':
        return 3;
      case '6M':
        return 6;
      case '12M':
        return 12;
      default:
        return 1;
    }
  }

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
    _slotHoursController = TextEditingController(text: t?.slotHours ?? '');
    _slotTimingController = TextEditingController(text: t?.slotTiming ?? '');
    _idProofController = TextEditingController(text: t?.idProofNumber ?? '');
    _extraChargesController = TextEditingController(
      text: t != null && t.extraCharges > 0
          ? t.extraCharges.toStringAsFixed(0)
          : '',
    );

    if (t != null) {
      _checkInDate = t.checkInDate;
      _checkOutDate = t.checkOutDate ?? t.checkInDate.add(const Duration(days: 1));
      if (t.planDuration.isNotEmpty) _selectedPlanDuration = t.planDuration;
      if (t.shift.isNotEmpty) _selectedShift = t.shift;
      if (t.workerRole.isNotEmpty) _selectedWorkerRole = t.workerRole;
      _guestCount = t.guestCount > 0 ? t.guestCount : 1;
      if (t.bookingStatus.isNotEmpty) _bookingStatus = t.bookingStatus;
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
    _slotHoursController.dispose();
    _slotTimingController.dispose();
    _idProofController.dispose();
    _extraChargesController.dispose();
    super.dispose();
  }

  Future<void> _pickCheckOutDate() async {
    final p = context.palette;
    final isDark = context.isDark;
    final minOut = _checkInDate.add(const Duration(days: 1));
    final initial = _checkOutDate.isBefore(minOut) ? minOut : _checkOutDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minOut,
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? ColorScheme.dark(
                    primary: AppColors.primary,
                    onPrimary: Colors.white,
                    surface: p.surface,
                    onSurface: p.textPrimary,
                  )
                : const ColorScheme.light(
                    primary: AppColors.primary,
                    onPrimary: Colors.white,
                  ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _checkOutDate = picked);
    }
  }

  Future<void> _pickCheckInDate() async {
    final p = context.palette;
    final isDark = context.isDark;
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkInDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? ColorScheme.dark(
                    primary: AppColors.primary,
                    onPrimary: Colors.white,
                    surface: p.surface,
                    onSurface: p.textPrimary,
                  )
                : ColorScheme.light(
                    primary: AppColors.primary,
                    onPrimary: Colors.white,
                    surface: p.surface,
                    onSurface: p.textPrimary,
                  ),
            datePickerTheme: DatePickerThemeData(
              backgroundColor: p.surface,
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
      final businessType = _currentBusinessType(context);

      // Keep existing due date if editing and check-in date/plan wasn't changed
      final DateTime nextDueDate;
      final bool planChanged = widget.tenant != null &&
          businessType == BusinessType.gym &&
          widget.tenant!.planDuration != _selectedPlanDuration;
      if (widget.tenant != null &&
          !planChanged &&
          widget.tenant!.checkInDate.year == _checkInDate.year &&
          widget.tenant!.checkInDate.month == _checkInDate.month &&
          widget.tenant!.checkInDate.day == _checkInDate.day) {
        nextDueDate = widget.tenant!.nextDueDate;
      } else if (businessType == BusinessType.gym) {
        nextDueDate = _addMonths(
          _checkInDate,
          _monthsForPlan(_selectedPlanDuration),
        );
      } else {
        nextDueDate = BillingCycleHelper.addOneMonth(_checkInDate);
      }

      final extra =
          double.tryParse(_extraChargesController.text.trim()) ?? 0.0;
      final nights = businessType == BusinessType.hotel
          ? _checkOutDate
              .difference(DateTime(
                _checkInDate.year,
                _checkInDate.month,
                _checkInDate.day,
              ))
              .inDays
              .clamp(1, 365)
          : 1;
      final effectiveDue = businessType == BusinessType.hotel
          ? ((fullRent * nights) + extra - paid).clamp(0.0, 9999999.0)
          : due;

      final kirayedar = TenantModel(
        id: widget.tenant?.id ?? '',
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        roomId: businessType == BusinessType.labour ? _selectedWorkerRole : room,
        roomNumber: businessType == BusinessType.labour
            ? context.readL10n.roleLocalized(_selectedWorkerRole)
            : room,
        monthlyRent: fullRent,
        securityDeposit: 0.0,
        checkInDate: _checkInDate,
        lastPaidDate: paid > 0
            ? (widget.tenant?.lastPaidDate ?? DateTime.now())
            : widget.tenant?.lastPaidDate,
        nextDueDate: businessType == BusinessType.hotel
            ? _checkOutDate
            : nextDueDate,
        paidAmount: paid,
        dueAmount: effectiveDue,
        meterReading:
            businessType == BusinessType.roomPg ? _meterController.text.trim() : '',
        notes: widget.tenant?.notes ?? '',
        createdAt: widget.tenant?.createdAt ?? DateTime.now(),
        businessType: businessType.storageKey,
        planDuration:
            businessType == BusinessType.gym ? _selectedPlanDuration : '',
        shift: (businessType == BusinessType.gym ||
                businessType == BusinessType.library)
            ? _selectedShift
            : '',
        lastAttendanceDate: widget.tenant?.lastAttendanceDate ?? '',
        slotHours: businessType == BusinessType.library
            ? _slotHoursController.text.trim()
            : '',
        slotTiming: businessType == BusinessType.library
            ? _slotTimingController.text.trim()
            : '',
        workerRole:
            businessType == BusinessType.labour ? _selectedWorkerRole : '',
        attendanceLog: widget.tenant?.attendanceLog ?? const {},
        checkOutDate: businessType == BusinessType.hotel ? _checkOutDate : null,
        guestCount: businessType == BusinessType.hotel ? _guestCount : 1,
        idProofNumber: businessType == BusinessType.hotel
            ? _idProofController.text.trim()
            : '',
        bookingStatus: businessType == BusinessType.hotel
            ? _bookingStatus
            : 'checked_in',
        extraCharges: businessType == BusinessType.hotel ? extra : 0.0,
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
                  businessType == BusinessType.gym
                      ? (isEditing
                          ? context.readL10n.memberUpdatedSnack
                          : context.readL10n.memberAddedSnack)
                      : businessType == BusinessType.library
                          ? (isEditing
                              ? context.readL10n.studentUpdatedSnack
                              : context.readL10n.studentAddedSnack)
                          : businessType == BusinessType.labour
                              ? (isEditing
                                  ? context.readL10n.labourUpdatedSnack
                                  : context.readL10n.labourAddedSnack)
                              : businessType == BusinessType.hotel
                                  ? (isEditing
                                      ? context.readL10n.bookingUpdatedSnack
                                      : context.readL10n.bookingAddedSnack)
                                  : (isEditing
                                      ? context.readL10n.tenantUpdatedSnack
                                      : context.readL10n.tenantAddedSnack(kirayedar.name)),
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
    final l10n = context.l10n;
    final p = context.palette;
    final isDark = context.isDark;
    final bState = context.watch<BusinessBloc>().state;
    final businessType =
        bState is BusinessSelected ? bState.type : BusinessType.roomPg;
    final fullRent = double.tryParse(_fullRentController.text.trim()) ?? 0.0;
    final paid = double.tryParse(_paidAmountController.text.trim()) ?? 0.0;
    final remaining = (fullRent - paid).clamp(0.0, 999999.0);

    return Scaffold(
      backgroundColor: p.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(76),
        child: Container(
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            systemOverlayStyle:
                isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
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
                      color: p.inputFill,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: p.border.withValues(alpha: 0.9),
                      ),
                    ),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: p.textPrimary,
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
                  businessType == BusinessType.gym
                      ? (isEditing ? l10n.editMemberTitle : l10n.addMemberTitle)
                      : businessType == BusinessType.library
                          ? (isEditing
                              ? l10n.editStudentTitle
                              : l10n.addStudentTitle)
                          : businessType == BusinessType.labour
                              ? (isEditing
                                  ? l10n.editLabourTitle
                                  : l10n.addLabourTitle)
                              : businessType == BusinessType.hotel
                                  ? (isEditing
                                      ? l10n.editBookingTitle
                                      : l10n.addBookingTitle)
                                  : (isEditing
                                      ? l10n.editTenantTitle
                                      : l10n.addTenantTitle),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17.5,
                    color: p.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  businessType == BusinessType.gym
                      ? (isEditing
                          ? l10n.editMemberSubtitle
                          : l10n.addMemberSubtitle)
                      : businessType == BusinessType.library
                          ? (isEditing
                              ? l10n.editStudentSubtitle
                              : l10n.addStudentSubtitle)
                          : businessType == BusinessType.labour
                              ? (isEditing
                                  ? l10n.editLabourSubtitle
                                  : l10n.addLabourSubtitle)
                              : businessType == BusinessType.hotel
                                  ? (isEditing
                                      ? l10n.editBookingSubtitle
                                      : l10n.addBookingSubtitle)
                                  : (isEditing
                                      ? l10n.editTenantSubtitle
                                      : l10n.addTenantSubtitle),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: p.textSecondary,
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
                title: businessType == BusinessType.gym
                    ? l10n.sectionMemberPlanDetails
                    : businessType == BusinessType.library
                        ? l10n.sectionStudentSeatDetails
                        : businessType == BusinessType.labour
                            ? l10n.sectionLabourDetails
                            : businessType == BusinessType.hotel
                                ? l10n.sectionBookingDetails
                                : l10n.sectionTenantRoomMeter,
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
                            label: businessType == BusinessType.gym
                                ? l10n.memberNameLabel
                                : businessType == BusinessType.library
                                    ? l10n.studentNameLabel
                                    : businessType == BusinessType.labour
                                        ? l10n.labourNameLabel
                                        : businessType == BusinessType.hotel
                                            ? l10n.guestNameLabel
                                            : l10n.fieldNameLabel,
                            hint: l10n.fieldNameHint,
                            icon: Icons.person_outline_rounded,
                            validator: (val) =>
                                (val == null || val.trim().isEmpty)
                                    ? context.readL10n.errNameRequired
                                    : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildInputField(
                            controller: _phoneController,
                            label: l10n.fieldMobileLabel,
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
                                return context.readL10n.errMobileTenDigits;
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 11),
                    if (businessType == BusinessType.roomPg)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildInputField(
                              controller: _roomNameController,
                              label: l10n.fieldRoomBedLabel,
                              hint: l10n.fieldRoomBedHint,
                              icon: Icons.meeting_room_outlined,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildInputField(
                              controller: _meterController,
                              label: l10n.fieldMeterLabel,
                              hint: l10n.fieldMeterHint,
                              icon: Icons.electric_bolt_rounded,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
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
                      )
                    else ...[
                      if (businessType == BusinessType.hotel) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildInputField(
                                controller: _roomNameController,
                                label: l10n.fieldRoomBedLabel,
                                hint: l10n.fieldRoomBedHint,
                                icon: Icons.hotel_outlined,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildInputField(
                                controller: _idProofController,
                                label: l10n.idProofLabel,
                                hint: l10n.idProofHint,
                                icon: Icons.badge_outlined,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 11),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            l10n.guestCountLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          children: [1, 2, 3, 4].map((count) {
                            final selected = _guestCount == count;
                            return ChoiceChip(
                              label: Text('$count'),
                              selected: selected,
                              selectedColor: BusinessType.hotel.accentColor,
                              backgroundColor: p.inputFill,
                              labelStyle: TextStyle(
                                color: selected ? Colors.white : p.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                              onSelected: (_) =>
                                  setState(() => _guestCount = count),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 11),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            l10n.bookingStatusLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children:
                              ['checked_in', 'booked', 'checked_out'].map((st) {
                            final selected = _bookingStatus == st;
                            return ChoiceChip(
                              label: Text(l10n.bookingStatusLocalized(st)),
                              selected: selected,
                              selectedColor: BusinessType.hotel.accentColor,
                              backgroundColor: p.inputFill,
                              labelStyle: TextStyle(
                                color: selected ? Colors.white : p.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                              onSelected: (_) =>
                                  setState(() => _bookingStatus = st),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 11),
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: _pickCheckOutDate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 11,
                            ),
                            decoration: BoxDecoration(
                              color: p.inputFill,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: p.border),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.logout_rounded,
                                  color: BusinessType.hotel.accentColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.checkOutDateLabel,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: p.textSecondary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        DateFormat('dd MMMM, yyyy')
                                            .format(_checkOutDate),
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: p.textPrimary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  l10n.changeButton,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: BusinessType.hotel.accentColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 11),
                        _buildInputField(
                          controller: _extraChargesController,
                          label: l10n.extraChargesLabel,
                          hint: '0',
                          icon: Icons.room_service_outlined,
                          keyboardType: TextInputType.number,
                          formatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                      ],
                      if (businessType == BusinessType.library) ...[
                        _buildInputField(
                          controller: _roomNameController,
                          label: l10n.fieldSeatNumberLabel,
                          hint: l10n.fieldSeatHint,
                          icon: Icons.event_seat_outlined,
                        ),
                        const SizedBox(height: 11),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildInputField(
                                controller: _slotHoursController,
                                label: l10n.fieldSlotHoursLabel,
                                hint: l10n.fieldSlotHoursHint,
                                icon: Icons.hourglass_bottom_rounded,
                                keyboardType: TextInputType.number,
                                formatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(2),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: _buildInputField(
                                controller: _slotTimingController,
                                label: l10n.fieldSlotTimingLabel,
                                hint: l10n.fieldSlotTimingHint,
                                icon: Icons.schedule_rounded,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 11),
                      ],
                      if (businessType == BusinessType.labour) ...[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            l10n.workerRoleLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children:
                              ['mistri', 'helper', 'electrician', 'painter']
                                  .map((key) {
                            final selected = _selectedWorkerRole == key;
                            return ChoiceChip(
                              label: Text(l10n.roleLocalized(key)),
                              selected: selected,
                              selectedColor: BusinessType.labour.accentColor,
                              backgroundColor: p.inputFill,
                              labelStyle: TextStyle(
                                color: selected ? Colors.white : p.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                              onSelected: (_) => setState(
                                () => _selectedWorkerRole = key,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 4),
                      ],
                      if (businessType == BusinessType.gym) ...[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            l10n.fieldPlanDurationLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: ['1M', '3M', '6M', '12M'].map((key) {
                            final selected = _selectedPlanDuration == key;
                            return ChoiceChip(
                              label: Text(l10n.planLocalized(key)),
                              selected: selected,
                              selectedColor: AppColors.primary,
                              backgroundColor: p.inputFill,
                              labelStyle: TextStyle(
                                color: selected ? Colors.white : p.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                              onSelected: (_) => setState(
                                () => _selectedPlanDuration = key,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 11),
                      ],
                      if (businessType == BusinessType.gym ||
                          businessType == BusinessType.library) ...[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            l10n.fieldShiftLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: (businessType == BusinessType.library
                                  ? ['morning', 'evening', 'night', 'full_day']
                                  : ['morning', 'evening', 'full_day'])
                              .map((key) {
                            final selected = _selectedShift == key;
                            return ChoiceChip(
                              label: Text(l10n.shiftLocalized(key)),
                              selected: selected,
                              selectedColor: AppColors.primary,
                              backgroundColor: p.inputFill,
                              labelStyle: TextStyle(
                                color: selected ? Colors.white : p.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                              onSelected: (_) => setState(
                                () => _selectedShift = key,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // SECTION 2: Room Aane Ki Tarikh / Join Date & Billing Cycle Card
              _buildCushionedSection(
                title: businessType == BusinessType.roomPg
                    ? l10n.sectionRoomDateCycle
                    : l10n.joinDateLabel,
                icon: Icons.calendar_month_rounded,
                iconBg: const Color(0xFFE0F2FE),
                iconColor: const Color(0xFF0284C7),
                child: _buildCalendarSection(),
              ),
              const SizedBox(height: 12),

              // SECTION 3: Rent / Fee & Payment Details Card (2 fields in 1 row)
              _buildCushionedSection(
                title: businessType == BusinessType.roomPg
                    ? l10n.sectionRentCalc
                    : businessType == BusinessType.labour
                        ? l10n.sectionWageAdvance
                        : businessType == BusinessType.hotel
                            ? l10n.sectionStayBilling
                            : l10n.sectionFeeCalc,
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
                            label: businessType == BusinessType.gym
                                ? l10n.planFeeLabel
                                : businessType == BusinessType.library
                                    ? l10n.monthlyFeeLabel
                                    : businessType == BusinessType.labour
                                        ? l10n.dailyRateLabel
                                        : businessType == BusinessType.hotel
                                            ? l10n.roomRatePerNightLabel
                                            : l10n.fieldFullRentLabel,
                            hint: l10n.fieldFullRentHint,
                            icon: Icons.receipt_long_outlined,
                            keyboardType: TextInputType.number,
                            formatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator: (val) {
                              final n = double.tryParse(val?.trim() ?? '');
                              if (n == null || n <= 0) {
                                return context.readL10n.errRentRequired;
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildInputField(
                            controller: _paidAmountController,
                            label: businessType == BusinessType.labour
                                ? l10n.advanceGivenLabel
                                : l10n.fieldPaidNowLabel,
                            hint: l10n.fieldPaidNowHint,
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
                                return context.readL10n.errPaidExceedsRent(rent);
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
                            label: l10n.chipFullPaidQuick(fullRent),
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
                            label: l10n.chipHalfPaidQuick((fullRent / 2).round()),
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
                            label: l10n.chipZeroPaidQuick,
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

              // Clear High-Contrast Solid Submit Button (matches active business)
              Container(
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: businessType.accentColor.withValues(alpha: 0.34),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: businessType.accentColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: Icon(
                    isEditing
                        ? Icons.check_circle_outline_rounded
                        : Icons.person_add_alt_1_rounded,
                    size: 22,
                  ),
                  label: Text(
                    isEditing
                        ? l10n.saveChangesButton
                        : (businessType == BusinessType.gym
                            ? l10n.addMemberSubmitButton
                            : businessType == BusinessType.library
                                ? l10n.addStudentSubmitButton
                                : businessType == BusinessType.labour
                                    ? l10n.addLabourSubmitButton
                                    : businessType == BusinessType.hotel
                                        ? l10n.addBookingSubmitButton
                                        : l10n.addTenantSubmitButton),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.15,
                    ),
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _saveKirayedar();
                  },
                ),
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
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [p.cardGradientStart, p.cardGradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: context.isDark
              ? p.border
              : Colors.white.withValues(alpha: 0.95),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: p.topHighlightShadow,
            blurRadius: 10,
            offset: const Offset(-4, -4),
          ),
          BoxShadow(
            color: p.bottomDepthShadow,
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
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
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
    final l10n = context.l10n;
    final p = context.palette;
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
              color: p.inputFill,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.25),
                width: 1.3,
              ),
              boxShadow: [
                BoxShadow(
                  color: p.topHighlightShadow,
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
                    color: p.surface,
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
                          style: TextStyle(
                            color: p.textPrimary,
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
                      Text(
                        _currentBusinessType(context) == BusinessType.roomPg
                            ? l10n.roomArrivalDateLabel
                            : l10n.joinDateLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: p.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateFormat('dd MMMM, yyyy').format(_checkInDate),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                          color: p.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.autorenew_rounded,
                            size: 12,
                            color: p.primaryOnSoft,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              l10n.nextRentDueLine(
                                DateFormat('dd MMM yyyy').format(nextDuePreview),
                              ),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: p.primaryOnSoft,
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
                    color: p.surface,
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
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_calendar_rounded,
                        size: 15,
                        color: p.primaryOnSoft,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.changeButton,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: p.primaryOnSoft,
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
              label: l10n.chipToday(DateFormat('d MMM').format(today)),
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
              label: l10n.chipYesterday(DateFormat('d MMM').format(yesterday)),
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
              label: l10n.chipFirstOfMonth(DateFormat('d MMM').format(firstOfMonth)),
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
    final p = context.palette;
    final resolvedBg = context.isDark
        ? accentColor.withValues(alpha: 0.22)
        : bgColor;
    final resolvedText = context.isDark && isSelected
        ? Colors.white
        : (isSelected ? accentColor : p.textPrimary);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? resolvedBg : p.inputFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? accentColor.withValues(alpha: 0.55)
                : p.border,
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
              color: isSelected ? accentColor : p.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: resolvedText,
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
    final l10n = context.l10n;
    final p = context.palette;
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
            ? p.dangerSoftBg
            : (isFullPaid
                ? p.successSoftBg.withValues(alpha: 0.85)
                : p.warningSoftBg.withValues(alpha: 0.85)),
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
                      ? l10n.previewOverpaidWarning(fullRent)
                      : l10n.previewPaidSummary(fullRent, paid),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: isOverPaid ? 12 : 13,
                    color: isOverPaid
                        ? p.dangerOnSoft
                        : (isFullPaid
                            ? p.successOnSoft
                            : p.textPrimary),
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
                  color: p.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  isOverPaid
                      ? l10n.extraAmountBadge(paid - fullRent)
                      : (isFullPaid
                          ? l10n.fullPaidBadge
                          : l10n.dueBadgeAmount(remaining)),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: isOverPaid
                        ? p.dangerOnSoft
                        : (isFullPaid
                            ? p.successOnSoft
                            : p.dangerOnSoft),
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
    final p = context.palette;
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: formatters,
      style: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: p.textPrimary,
      ),
      decoration: InputDecoration(
        isDense: true,
        labelText: label,
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: p.textSecondary,
        ),
        floatingLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: p.primaryOnSoft,
        ),
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: p.textMuted,
        ),
        helperText: helperText,
        helperMaxLines: 2,
        helperStyle: TextStyle(
          fontSize: 10.5,
          color: p.textSecondary,
        ),
        errorStyle: const TextStyle(fontSize: 10.5),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 8, right: 6),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.22),
              ),
            ),
            child: Icon(icon, color: p.primaryOnSoft, size: 15.5),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 34),
        prefixText: prefixText,
        filled: true,
        fillColor: p.inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: p.border,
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
