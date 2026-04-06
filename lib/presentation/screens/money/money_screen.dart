import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/crystal_shadows.dart';
import '../../widgets/crystal_card.dart';
import '../../../data/models/transaction_model.dart';
import '../../providers/money_provider.dart';
import 'add_transaction_sheet.dart';

class MoneyScreen extends ConsumerWidget {
  const MoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(moneyTransactionsProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: transactionsAsync.when(
        data: (transactions) {
          double balance = 0;
          double income = 0;
          double expense = 0;

          for (var t in transactions) {
            if (t.isIncome) {
              balance += t.amount;
              income += t.amount;
            } else {
              balance -= t.amount;
              expense += t.amount;
            }
          }

          final grouped = _groupByDate(transactions);

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                backgroundColor:
                    Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.95),
                scrolledUnderElevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  background: _BalanceCard(
                    balance: balance,
                    income: income,
                    expense: expense,
                  ),
                ),
                title: const Text('My Wealth',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                centerTitle: true,
              ),
              if (transactions.isEmpty)
                SliverFillRemaining(child: _EmptyState())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final entry = grouped.entries.elementAt(index);
                        return _DateGroup(
                          label: entry.key,
                          transactions: entry.value,
                          onDelete: (t) async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20)),
                                title: const Text('Delete Transaction?'),
                                content: Text(
                                    'Remove "${t.title}" from your records?'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.redAccent,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true && t.id != null) {
                              ref
                                  .read(moneyTransactionsProvider.notifier)
                                  .deleteTransaction(t.id!);
                            }
                          },
                        ).animate().fadeIn(delay: (index * 50).ms).slideY(
                              begin: 0.08,
                              end: 0,
                              delay: (index * 50).ms,
                              duration: 350.ms,
                              curve: Curves.easeOutCubic,
                            );
                      },
                      childCount: grouped.length,
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'money_fab',
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const AddTransactionSheet(),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Map<String, List<MoneyTransaction>> _groupByDate(
      List<MoneyTransaction> transactions) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final map = <String, List<MoneyTransaction>>{};

    for (final t in transactions) {
      final d = t.date;
      final day = DateTime(d.year, d.month, d.day);
      String label;
      if (day == today) {
        label = 'Today';
      } else if (day == yesterday) {
        label = 'Yesterday';
      } else {
        label = DateFormat('MMM d, yyyy').format(d);
      }
      map.putIfAbsent(label, () => []).add(t);
    }
    return map;
  }
}

// ─── Balance Header Card ────────────────────────────────────────────────────

class _BalanceCard extends StatelessWidget {
  final double balance;
  final double income;
  final double expense;

  const _BalanceCard({
    required this.balance,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = balance >= 0;
    // Math: expandedHeight(340) - marginTop(72) - marginBottom(12) = 256 card height
    // padding(16 all) = 224 column → plenty of room
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 72, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: isPositive ? AppGradients.primary : const LinearGradient(
          colors: [Color(0xFFEF4444), Color(0xFFB91C1C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: CrystalShadows.high(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_rounded,
                  color: Colors.white70, size: 16),
              const SizedBox(width: 6),
              const Text('Total Balance',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('NPR',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${isPositive ? '' : '-'}Rs. ${balance.abs().toStringAsFixed(2)}',
            style: GoogleFonts.spaceGrotesk(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SummaryChip(
                  icon: Icons.arrow_circle_down_rounded,
                  label: 'Income',
                  amount: income,
                  color: Colors.greenAccent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryChip(
                  icon: Icons.arrow_circle_up_rounded,
                  label: 'Expense',
                  amount: expense,
                  color: Colors.redAccent.shade100,
                ),
              ),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.1, end: 0, duration: 400.ms, curve: Curves.easeOut);
  }
}

class _SummaryChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final double amount;
  final Color color;
  const _SummaryChip(
      {required this.icon,
      required this.label,
      required this.amount,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
                Text(
                  'Rs. ${amount.toStringAsFixed(0)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

// ─── Date Group ─────────────────────────────────────────────────────────────

class _DateGroup extends StatelessWidget {
  final String label;
  final List<MoneyTransaction> transactions;
  final void Function(MoneyTransaction) onDelete;

  const _DateGroup({
    required this.label,
    required this.transactions,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.hintColor,
              letterSpacing: 0.8,
            ),
          ),
        ),
        ...transactions
            .map((t) => _TransactionTile(t: t, onDelete: onDelete)),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final MoneyTransaction t;
  final void Function(MoneyTransaction) onDelete;

  const _TransactionTile({required this.t, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isIncome = t.isIncome;
    final color = isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return Dismissible(
      key: Key('txn_${t.id}_${t.title}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onDelete(t);
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.redAccent.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: CrystalCard(
          padding: EdgeInsets.zero,
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              isIncome
                  ? Icons.add_chart_rounded
                  : Icons.analytics_outlined,
              color: color,
              size: 22,
            ),
          ),
          title: Text(t.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, letterSpacing: -0.2)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Row(
              children: [
                Icon(Icons.tag_rounded, size: 12, color: theme.hintColor),
                const SizedBox(width: 4),
                Text(
                  t.category,
                  style: TextStyle(color: theme.hintColor, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isIncome ? '+' : '-'}Rs. ${t.amount.toStringAsFixed(0)}',
                style: GoogleFonts.spaceGrotesk(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                DateFormat('hh:mm a').format(t.date),
                style: TextStyle(color: theme.hintColor, fontSize: 10),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

// ─── Empty State ─────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppTheme.primary,
              shape: BoxShape.circle,
              boxShadow: CrystalShadows.low(),
            ),
            child: const Icon(Icons.account_balance_wallet_rounded,
                size: 48, color: Colors.white),
          ),
          const SizedBox(height: 24),
          const Text('No Transactions Yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            'Tap + to log your first income\nor expense.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, height: 1.5),
          ),
        ],
      )
          .animate()
          .fadeIn(duration: 500.ms)
          .scale(begin: const Offset(0.9, 0.9), duration: 500.ms),
    );
  }
}
