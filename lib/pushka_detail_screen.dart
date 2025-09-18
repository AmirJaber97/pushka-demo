import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:pushka_demo/pushka_state.dart';

class PushkaDetailScreen extends ConsumerStatefulWidget {
  const PushkaDetailScreen({super.key, required this.pushkaId});

  final String pushkaId;

  @override
  ConsumerState<PushkaDetailScreen> createState() => _PushkaDetailScreenState();
}

class _PushkaDetailScreenState extends ConsumerState<PushkaDetailScreen> {
  final _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _amountController.text = "18.00";
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _handleDonation(BuildContext context, double? amount) async {
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter a valid amount."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Text("Processing..."),
          ],
        ),
      ),
    );

    await ref
        .read(pushkaListProvider.notifier)
        .addDonation(widget.pushkaId, amount);

    if (context.mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Success! Thank you for your \$${amount.toStringAsFixed(2)} donation.",
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncPushkaList = ref.watch(pushkaListProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(
          asyncPushkaList.when(
            data: (pushkas) => pushkas
                .firstWhere(
                  (p) => p.id == widget.pushkaId,
                  orElse: () => PushkaModel(
                    id: '',
                    orgName: 'Loading...',
                    currentAmount: 0,
                    goalAmount: 100,
                  ),
                )
                .orgName,
            loading: () => '',
            error: (e, s) => 'Error',
          ),
        ),
        centerTitle: true,
      ),
      body: asyncPushkaList.when(
        data: (pushkaList) {
          final pushka = pushkaList.firstWhere(
            (p) => p.id == widget.pushkaId,
            orElse: () => PushkaModel(
              id: '',
              orgName: 'Not Found',
              currentAmount: 0,
              goalAmount: 0,
            ),
          );

          if (pushka.id.isEmpty) {
            return const Center(child: Text("Could not find this Pushka."));
          }

          final double progress = pushka.currentAmount / pushka.goalAmount;

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    const SizedBox(height: 20),
                    Text(
                      "\$${pushka.currentAmount.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "raised of \$${pushka.goalAmount.toStringAsFixed(2)} goal",
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    LinearPercentIndicator(
                      lineHeight: 20.0,
                      percent: progress > 1.0 ? 1.0 : progress,
                      center: Text("${(progress * 100).toStringAsFixed(0)}%"),
                      barRadius: const Radius.circular(10),
                      progressColor: Colors.blueAccent,
                    ),
                  ],
                ),

                Column(
                  children: [
                    Wrap(
                      spacing: 8.0,
                      alignment: WrapAlignment.center,
                      children: [18.00, 36.00, 54.00, 101.00]
                          .map(
                            (amount) => ActionChip(
                              label: Text("\$${amount.toStringAsFixed(2)}"),
                              onPressed: () {
                                _amountController.text = amount.toStringAsFixed(
                                  2,
                                );
                              },
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _amountController,
                      decoration: const InputDecoration(
                        labelText: "Or enter custom amount",
                        prefixText: "\$",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          final amount = double.tryParse(
                            _amountController.text,
                          );
                          _handleDonation(context, amount);
                        },
                        child: const Text(
                          "Tap to Give",
                          style: TextStyle(fontSize: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('An error occurred: $err')),
      ),
    );
  }
}
