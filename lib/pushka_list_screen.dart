import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:pushka_demo/pushka_state.dart';

class PushkaListScreen extends ConsumerWidget {
  const PushkaListScreen({super.key});

  void _showCreatePushkaDialog(BuildContext context, WidgetRef ref) {
    final orgNameController = TextEditingController();
    final goalAmountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Create a New Pushka"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: orgNameController,
              decoration: const InputDecoration(labelText: "Organization Name"),
              textCapitalization: TextCapitalization.words,
            ),
            TextField(
              controller: goalAmountController,
              decoration: const InputDecoration(
                labelText: "Goal Amount",
                prefixText: "\$",
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              final orgName = orgNameController.text;
              final goalAmount = double.tryParse(goalAmountController.text);

              if (orgName.isNotEmpty && goalAmount != null && goalAmount > 0) {
                ref
                    .read(pushkaListProvider.notifier)
                    .createPushka(orgName: orgName, goalAmount: goalAmount);
                Navigator.of(context).pop();
              }
            },
            child: const Text("Create"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPushkaList = ref.watch(pushkaListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("My Pushkas")),
      body: asyncPushkaList.when(
        data: (pushkaList) => ListView.builder(
          itemCount: pushkaList.length,
          itemBuilder: (context, index) {
            final pushka = pushkaList[index];
            return PushkaCard(pushka: pushka);
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreatePushkaDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class PushkaCard extends StatelessWidget {
  const PushkaCard({super.key, required this.pushka});

  final PushkaModel pushka;

  @override
  Widget build(BuildContext context) {
    final double progress = pushka.currentAmount / pushka.goalAmount;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: InkWell(
        onTap: () {
          context.push('/pushka/${pushka.id}');
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                pushka.orgName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              LinearPercentIndicator(
                lineHeight: 18.0,
                percent: progress > 1.0 ? 1.0 : progress,
                center: Text("${(progress * 100).toStringAsFixed(0)}%"),
                barRadius: const Radius.circular(9),
                progressColor: Colors.blueAccent,
              ),
              const SizedBox(height: 8),
              Text(
                "\$${pushka.currentAmount.toStringAsFixed(2)} / \$${pushka.goalAmount.toStringAsFixed(2)}",
                style: const TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
