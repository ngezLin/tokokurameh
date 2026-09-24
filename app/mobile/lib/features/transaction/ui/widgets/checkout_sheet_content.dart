import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/transaction_provider.dart';
import '../../models/transaction_models.dart';
import '../../../../core/theme/notification_helper.dart';
import '../../../cash_session/providers/cash_session_provider.dart';
import '../../../history/ui/history_screen.dart';
import '../../../../services/printer/printer_service.dart';
import '../../../dashboard/providers/dashboard_provider.dart';
import '../../../item/providers/item_provider.dart';

class CheckoutSheetContent extends ConsumerStatefulWidget {
  const CheckoutSheetContent({super.key});

  @override
  ConsumerState<CheckoutSheetContent> createState() =>
      _CheckoutSheetContentState();
}

class _CheckoutSheetContentState extends ConsumerState<CheckoutSheetContent> {
  late TextEditingController _paymentAmountController;
  late TextEditingController _discountController;
  late TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    final state = ref.read(transactionProvider);
    _paymentAmountController = TextEditingController(
      text: state.finalTotal.toStringAsFixed(0),
    );
    _discountController = TextEditingController(
      text: state.discount > 0 ? state.discount.toStringAsFixed(0) : '',
    );
    _noteController = TextEditingController(text: state.note ?? '');

    // Set initial values in notifier
    Future.microtask(() {
      ref.read(transactionProvider.notifier).setPaymentAmount(state.finalTotal);
      ref.read(transactionProvider.notifier).setPaymentType('cash');
    });
  }

  @override
  void dispose() {
    _paymentAmountController.dispose();
    _discountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transactionProvider);
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Payment Method',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Payment type chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children:
                      [
                        'cash',
                        'qris',
                        'transfer',
                        'debit',
                        'credit',
                        'kasbon',
                      ].map((type) {
                        final isSelected = state.paymentType == type;
                        final isKasbon = type == 'kasbon';
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              isKasbon ? 'KASBON / HUTANG' : type.toUpperCase(),
                              style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected && isKasbon
                                    ? const Color(0xFFB45309)
                                    : null,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: isKasbon
                                ? const Color(0xFFFEF3C7)
                                : null,
                            onSelected: (val) {
                              if (val) {
                                ref
                                    .read(transactionProvider.notifier)
                                    .setPaymentType(type);
                                if (type == 'kasbon') {
                                  ref
                                      .read(transactionProvider.notifier)
                                      .setPaymentAmount(0);
                                  _paymentAmountController.text = '0';
                                } else if (type != 'cash') {
                                  ref
                                      .read(transactionProvider.notifier)
                                      .setPaymentAmount(state.finalTotal);
                                  _paymentAmountController.text = state
                                      .finalTotal
                                      .toStringAsFixed(0);
                                }
                              }
                            },
                          ),
                        );
                      }).toList(),
                ),
              ),
              if (state.paymentType == 'kasbon') ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: Color(0xFFD97706),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Kasbon reduces stock but is not added to incoming cash/revenue. Payment will be collected manually later.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.amber[900],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              // Note text field
              TextField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: state.paymentType == 'kasbon'
                      ? 'Customer Name / Kasbon Note (Recommended)'
                      : 'Transaction Note (Optional)',
                  hintText: state.paymentType == 'kasbon'
                      ? 'e.g. Pak Budi (08123456789)'
                      : null,
                  prefixIcon: const Icon(Icons.notes),
                ),
                onChanged: (val) {
                  ref.read(transactionProvider.notifier).setNote(val);
                },
              ),
              const SizedBox(height: 16),
              // Discount text field
              TextField(
                controller: _discountController,
                decoration: const InputDecoration(
                  labelText: 'Additional Discount (Rp)',
                  prefixIcon: Icon(Icons.discount_outlined),
                ),
                keyboardType: TextInputType.number,
                onChanged: (val) {
                  final discount = double.tryParse(val) ?? 0;
                  ref.read(transactionProvider.notifier).setDiscount(discount);

                  // If payment type is not cash, update paymentAmount to finalTotal automatically
                  if (state.paymentType != 'cash') {
                    final newTotal = state.totalBeforeDiscount - discount;
                    ref
                        .read(transactionProvider.notifier)
                        .setPaymentAmount(newTotal);
                    _paymentAmountController.text = newTotal.toStringAsFixed(0);
                  }
                },
              ),
              const SizedBox(height: 16),
              // Real cash input field
              if (state.paymentType == 'cash') ...[
                TextField(
                  controller: _paymentAmountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Cash Received',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) {
                    final amt = double.tryParse(val) ?? 0;
                    ref
                        .read(transactionProvider.notifier)
                        .setPaymentAmount(amt);
                  },
                ),
                const SizedBox(height: 12),
                // Quick payment buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 40),
                        ),
                        onPressed: () {
                          ref
                              .read(transactionProvider.notifier)
                              .setPaymentAmount(state.finalTotal);
                          _paymentAmountController.text = state.finalTotal
                              .toStringAsFixed(0);
                        },
                        child: const Text('Exact'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 40),
                        ),
                        onPressed: () {
                          ref
                              .read(transactionProvider.notifier)
                              .setPaymentAmount(50000);
                          _paymentAmountController.text = '50000';
                        },
                        child: const Text('50k'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 40),
                        ),
                        onPressed: () {
                          ref
                              .read(transactionProvider.notifier)
                              .setPaymentAmount(100000);
                          _paymentAmountController.text = '100000';
                        },
                        child: const Text('100k'),
                      ),
                    ),
                  ],
                ),
              ],
              const Divider(height: 32),
              // Calculations summary
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Purchase'),
                  Text(
                    currencyFormat.format(state.finalTotal),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              if (state.paymentType == 'cash') ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Change'),
                    Text(
                      currencyFormat.format(state.change),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: state.change >= 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed:
                    (state.paymentType == 'cash' && state.change < 0) ||
                        state.isSubmitting
                    ? null
                    : () async {
                        final sessionState = ref.read(cashSessionProvider);
                        if (state.paymentType == 'cash' &&
                            sessionState.isCashSessionEnabled) {
                          final sessionNotifier = ref.read(
                            cashSessionProvider.notifier,
                          );
                          await sessionNotifier.checkActiveSession();
                          final updatedSessionState = ref.read(
                            cashSessionProvider,
                          );
                          if (!updatedSessionState.isOpen && context.mounted) {
                            _showOpenSessionDialog(context);
                            return;
                          }
                        }

                        final notifier = ref.read(transactionProvider.notifier);
                        final result = await notifier.checkout();
                        if (result.success && context.mounted) {
                          ref.invalidate(historyProvider);
                          ref.invalidate(paginatedHistoryProvider);
                          ref.invalidate(dashboardStatsProvider);
                          ref.invalidate(itemsProvider);
                          Navigator.pop(context); // Close checkout sheet
                          _showSuccessDialog(context, result);
                        } else if (context.mounted) {
                          showTopSnackBar(
                            context,
                            result.errorMessage ?? 'Checkout failed.',
                            backgroundColor: Colors.red[700],
                          );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: state.paymentType == 'kasbon'
                      ? const Color(0xFFD97706)
                      : Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: state.isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        state.paymentType == 'kasbon'
                            ? 'CONFIRM KASBON'
                            : 'CONFIRM PAYMENT',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showOpenSessionDialog(BuildContext sheetContext) {
    final cashController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isSubmitting = false;

    showDialog(
      context: sheetContext,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (statefulContext, setState) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.lock_open, color: Color(0xFF00AA5B)),
                  SizedBox(width: 8),
                  Text(
                    'Open Cashier Shift',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cash drawer is closed. Enter the initial cash float in drawer to start shift.',
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: cashController,
                      keyboardType: TextInputType.number,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: 'Initial Cash (Rupiah)',
                        prefixText: 'Rp ',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Please enter initial cash';
                        }
                        if (double.tryParse(val) == null) {
                          return 'Must be a number';
                        }
                        if (double.parse(val) < 0) {
                          return 'Cannot be less than 0';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setState(() => isSubmitting = true);
                          final startingCash = double.parse(
                            cashController.text.trim(),
                          );
                          final success = await ref
                              .read(cashSessionProvider.notifier)
                              .openSession(startingCash);
                          setState(() => isSubmitting = false);
                          if (success && statefulContext.mounted) {
                            Navigator.pop(
                              dialogContext,
                            ); // Close open session dialog
                            showTopSnackBar(
                              sheetContext,
                              'Cashier Shift Opened Successfully!',
                            );

                            // Re-trigger checkout since they successfully opened the session!
                            final result = await ref
                                .read(transactionProvider.notifier)
                                .checkout();
                            if (result.success && sheetContext.mounted) {
                              ref.invalidate(historyProvider);
                              ref.invalidate(paginatedHistoryProvider);
                              ref.invalidate(dashboardStatsProvider);
                              ref.invalidate(itemsProvider);
                              Navigator.pop(
                                sheetContext,
                              ); // Close checkout sheet
                              _showSuccessDialog(sheetContext, result);
                            } else if (sheetContext.mounted) {
                              showTopSnackBar(
                                sheetContext,
                                result.errorMessage ?? 'Checkout failed.',
                                backgroundColor: Colors.red[700],
                              );
                            }
                          } else if (statefulContext.mounted) {
                            final err =
                                ref.read(cashSessionProvider).error ??
                                'Failed to open shift.';
                            showTopSnackBar(
                              statefulContext,
                              err,
                              backgroundColor: Colors.red[700],
                            );
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Open Shift'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSuccessDialog(BuildContext context, CheckoutResult result) {
    final txData = result.transactionData;
    if (txData == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Consumer(
          builder: (dialogContext, ref, _) {
            final currencyFormat = NumberFormat.currency(
              locale: 'id_ID',
              symbol: 'Rp ',
              decimalDigits: 0,
            );
            final paymentType = txData['payment_type'] ?? 'cash';
            final total = (txData['total'] as num?)?.toDouble() ?? 0.0;
            final payment = (txData['payment'] as num?)?.toDouble() ?? 0.0;
            final change = (txData['change'] as num?)?.toDouble() ?? 0.0;

            final printer = ref.watch(printerServiceProvider);
            final isConnected =
                printer.status == PrinterStatus.connected &&
                printer.connectedPrinter != null;
            String statusText = 'Disconnected';
            Color? statusBg = Colors.grey[100];
            Color? statusColor = Colors.grey[700];

            if (printer.status == PrinterStatus.connected) {
              statusText = 'Connected';
              statusBg = Colors.green[50];
              statusColor = Colors.green[700];
            } else if (printer.status == PrinterStatus.connecting) {
              statusText = 'Connecting';
              statusBg = Colors.blue[50];
              statusColor = Colors.blue[700];
            } else if (printer.status == PrinterStatus.printing) {
              statusText = 'Printing';
              statusBg = Colors.purple[50];
              statusColor = Colors.purple[700];
            } else if (printer.status == PrinterStatus.error) {
              statusText = 'Error';
              statusBg = Colors.red[50];
              statusColor = Colors.red[700];
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: Colors.green,
                    size: 28,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Transaction Successful',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Transaction saved successfully.'),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Purchase:'),
                      Text(
                        currencyFormat.format(total),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  if (paymentType == 'kasbon') ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Payment Method:'),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade100,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'KASBON / HUTANG',
                            style: TextStyle(
                              color: Colors.amber.shade900,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (paymentType == 'cash') ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Cash Received:'),
                        Text(currencyFormat.format(payment)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Change:'),
                        Text(
                          currencyFormat.format(change),
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.print,
                          color: isConnected ? Colors.green : Colors.grey,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Transaction Printer:',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                printer.connectedPrinter?.name ??
                                    printer.receiptPrinter?.name ??
                                    'Not Connected',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 12,
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              actions: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.share, size: 18),
                        label: const Text('Share'),
                        onPressed: () async {
                          await ref
                              .read(printerServiceProvider)
                              .shareReceipt(txData);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.print, size: 18),
                        label: const Text('Print'),
                        onPressed: () async {
                          final printer = ref.read(printerServiceProvider);
                          if (printer.connectedPrinter != null ||
                              printer.receiptPrinter != null) {
                            final success = await printer.printReceipt(txData);
                            if (dialogContext.mounted) {
                              showTopSnackBar(
                                dialogContext,
                                success
                                    ? 'Receipt printed successfully!'
                                    : 'Failed to print: ${printer.lastError}',
                                backgroundColor: success
                                    ? null
                                    : Colors.red[700],
                              );
                            }
                          } else {
                            showTopSnackBar(
                              dialogContext,
                              '⚠️ Printer is not connected! Please connect a printer from the Transaction menu.',
                              backgroundColor: Colors.amber[800],
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext); // Close dialog
                    },
                    child: const Text(
                      'Close / New Transaction',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
