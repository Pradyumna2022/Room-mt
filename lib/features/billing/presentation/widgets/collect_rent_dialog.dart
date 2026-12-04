import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/utils/billing_cycle_helper.dart';
import 'package:rentmt/features/billing/data/models/payment_model.dart';
import 'package:rentmt/features/tenants/data/models/tenant_model.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_bloc.dart';
import 'package:rentmt/features/tenants/presentation/bloc/tenant_event.dart';

class CollectRentDialog extends StatefulWidget {
  final TenantModel tenant;
  const CollectRentDialog({super.key, required this.tenant});

  @override
  State<CollectRentDialog> createState() => _CollectRentDialogState();
}

class _CollectRentDialogState extends State<CollectRentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _remarksController;
  String _paymentMode = 'Cash';
  double _enteredAmount = 0.0;
  late bool _advanceNextCycle;

  double get _effectiveDue {
    if (widget.tenant.monthlyRent > 0) {
      return (widget.tenant.monthlyRent - widget.tenant.paidAmount).clamp(0.0, 999999.0);
    }
    return widget.tenant.dueAmount;
  }

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _remarksController = TextEditingController();
    // Pre-enable new 30-day cycle if current rent is already full paid
    _advanceNextCycle = _effectiveDue <= 0;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _submitPayment() {
    if (_formKey.currentState!.validate()) {
      final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
      final payment = PaymentModel(
        id: const Uuid().v4(),
        tenantId: widget.tenant.id,
        tenantName: widget.tenant.name,
        roomId: widget.tenant.roomId,
        roomNumber: widget.tenant.roomNumber,
        amount: amount,
        paymentDate: DateTime.now(),
        paymentMode: _paymentMode,
        cycleStartDate: widget.tenant.checkInDate,
        cycleEndDate: _advanceNextCycle
            ? BillingCycleHelper.addOneMonth(widget.tenant.nextDueDate)
            : widget.tenant.nextDueDate,
        remarks: _remarksController.text.trim(),
      );

      context.read<TenantBloc>().add(
            RecordPaymentEvent(
              payment: payment,
              tenant: widget.tenant,
              advanceCycle: _advanceNextCycle,
            ),
          );

      final updatedPaid = _advanceNextCycle ? amount : (widget.tenant.paidAmount + amount);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '₹${amount.toStringAsFixed(0)} jama ho gaye! Total Jama: ₹${updatedPaid.toStringAsFixed(0)}',
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullRent = widget.tenant.monthlyRent;
    final currentPaid = widget.tenant.paidAmount;
    final currentDue = _effectiveDue;

    final previewPaid = _advanceNextCycle ? _enteredAmount : (currentPaid + _enteredAmount);
    final previewDue = fullRent > 0
        ? (fullRent - previewPaid).clamp(0.0, 999999.0)
        : 0.0;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.successBg,
            child: const Icon(Icons.add_card_rounded, color: AppColors.successText, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.tenant.name,
                  style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (widget.tenant.roomNumber.isNotEmpty)
                  Text(
                    widget.tenant.roomNumber,
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),
        ],
      ),
      content: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current Rent Breakdown Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    if (fullRent > 0) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Pura Kiraya:', style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                          Text(
                            '₹${fullRent.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Abhi Tak Jama:', style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                        Text(
                          '₹${currentPaid.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.successText),
                        ),
                      ],
                    ),
                    if (fullRent > 0) ...[
                      const Divider(height: 12, color: AppColors.border),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Baki Rent:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          Text(
                            currentDue <= 0 ? 'Full Paid ✓' : '₹${currentDue.toStringAsFixed(0)} Baki',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                              color: currentDue <= 0 ? AppColors.successText : AppColors.dangerText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              if (currentDue > 0 && !_advanceNextCycle) ...[
                const SizedBox(height: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    final amtStr = currentDue.toStringAsFixed(0);
                    _amountController.text = amtStr;
                    setState(() {
                      _enteredAmount = currentDue;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.flash_on_rounded, size: 15, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          'Pura Baki Bharein (₹${currentDue.toStringAsFixed(0)})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 14),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Kitne paise jama karne hain (₹)',
                  hintText: 'e.g. 500',
                  prefixIcon: const Icon(Icons.currency_rupee),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: (val) {
                  setState(() {
                    _enteredAmount = double.tryParse(val.trim()) ?? 0.0;
                  });
                },
                validator: (val) {
                  final n = double.tryParse(val ?? '');
                  if (n == null || n <= 0) return 'Sahi amount daalein';
                  final maxAllowed = _advanceNextCycle ? fullRent : currentDue;
                  if (maxAllowed > 0 && n > maxAllowed) {
                    return _advanceNextCycle
                        ? 'Pura kiraya ₹${fullRent.toStringAsFixed(0)} se zyada nahi'
                        : 'Baki rent ₹${currentDue.toStringAsFixed(0)} se zyada nahi';
                  }
                  return null;
                },
              ),

              if (_enteredAmount > 0) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: AppColors.successBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Naya Total Jama:', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                          Text(
                            '₹${previewPaid.toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.successText),
                          ),
                        ],
                      ),
                      if (fullRent > 0)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Naya Baki:', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                            Text(
                              previewDue <= 0 ? 'Full Paid ✓' : '₹${previewDue.toStringAsFixed(0)}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: previewDue <= 0 ? AppColors.successText : AppColors.dangerText,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.primary,
                value: _advanceNextCycle,
                onChanged: (val) {
                  setState(() {
                    _advanceNextCycle = val ?? false;
                  });
                },
                title: const Text(
                  'Agla mahina shuru karein (+1 Month)',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Sirf tab chunein jab naye mahine ka rent le rahe hon',
                  style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                ),
              ),

              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _paymentMode,
                decoration: InputDecoration(
                  labelText: 'Payment Mode',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.payment),
                ),
                items: ['Cash', 'UPI / GPay / PhonePe', 'Bank Transfer', 'Other']
                    .map((mode) => DropdownMenuItem(value: mode, child: Text(mode)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _paymentMode = val);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _remarksController,
                decoration: InputDecoration(
                  labelText: 'Note / Remarks (Optional)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.success,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: _submitPayment,
          child: const Text('Paise Jodein', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
