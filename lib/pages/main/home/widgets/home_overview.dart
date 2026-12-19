import 'dart:io' show File;
import 'package:flutter/material.dart';
import '../../../shared/appearance/bindings/page_skin_composition.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../providers/avatar_providers.dart';
import '../../../../providers/budget_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import '../../../../providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../mine/widgets/mine_avatar.dart';
import '../../../../utils/format_money.dart';
import 'home_budget_summary.dart';
import 'home_budget_indicator.dart';
import '../../../../utils/format_utils.dart';
import '../../../../utils/currencies.dart';

final homeBrandVisibleProvider = StateProvider<bool>((ref) => true);
final homeBrandPreferenceInitProvider = FutureProvider<void>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  ref.read(homeBrandVisibleProvider.notifier).state =
      prefs.getBool('v4_home_show_brand') ?? true;
});
Future<void> setHomeBrandVisible(WidgetRef ref, bool value) async {
  await ref.read(homeBrandPreferenceInitProvider.future);
  if (!ref.context.mounted) return;
  ref.read(homeBrandVisibleProvider.notifier).state = value;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('v4_home_show_brand', value);
}

/// Real monthly totals and cached reload values remain in the App adapter.
class HomeOverview extends ConsumerWidget {
  const HomeOverview(
      {super.key,
      required this.onLedgerTap,
      required this.onMonthTap,
      required this.actions,
      this.jumping = false});
  final VoidCallback onLedgerTap, onMonthTap;
  final List<Widget> actions;
  final bool jumping;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.watch(homeBrandPreferenceInitProvider);
    ref.watch(homeSummaryPreferenceInitProvider);
    final style = ref.watch(homeSummaryStyleProvider);
    final fullSummary = style == BeeHomeSummaryStyle.full;
    final id = ref.watch(currentLedgerIdProvider);
    final ledger = ref.watch(currentLedgerProvider).valueOrNull;
    final month = ref.watch(selectedMonthProvider);
    final params = (ledgerId: id, month: month);
    ref.watch(monthlyTotalsProvider(params));
    final (income, expense) =
        ref.watch(lastMonthlyTotalsProvider(params)) ?? (0.0, 0.0);
    final hidden = ref.watch(hideAmountsProvider);
    final currency = ledger?.currency ?? 'SAR';
    final displayName = ref.watch(displayNameProvider).trim();
    final avatarPath = ref.watch(avatarPathProvider).valueOrNull;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 18
            ? 'Good afternoon'
            : 'Good evening';
    final headerTitle = displayName.isEmpty
        ? greeting
        : '$greeting, $displayName';
    final avatarWidget = ClipOval(
      child: SizedBox(
        width: 40,
        height: 40,
        child: avatarPath == null
            ? const MineDefaultAvatar()
            : Image.file(
                File(avatarPath),
                key: ValueKey(avatarPath),
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, __, ___) => const MineDefaultAvatar(),
              ),
      ),
    );
    final compact = ref.watch(compactAmountProvider);
    String amount(double value) => compact
        ? formatDisplayAmount(value,
            currencyCode: currency,
            useCompactFormat: true,
            isChineseLocale:
                Localizations.localeOf(context).languageCode == 'zh',
            signed: false)
        : formatMoneyCompact(value, trimZeros: false);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      V4HomeSkinHeader(
          child: SizedBox(
              height: 64,
              child: Row(
                children: [
                  InkWell(
                    onTap: () => ref.read(bottomTabIndexProvider.notifier).state = 3,
                    borderRadius: BorderRadius.circular(24),
                    child: avatarWidget,
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: () =>
                              ref.read(bottomTabIndexProvider.notifier).state = 3,
                          borderRadius: BorderRadius.circular(6),
                          child: Text(
                            headerTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  height: 1.15,
                                ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        InkWell(
                          onTap: onLedgerTap,
                          borderRadius: BorderRadius.circular(8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  ledger == null
                                      ? l10n.ledgersNew
                                      : translateLedgerName(
                                          context, ledger.name),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Theme.of(context).hintColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 16,
                                color: Theme.of(context).hintColor,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...actions,
                ],
              ))),
      const SizedBox(height: 5),
      BeeSummaryCard(
        style: style,
        budgetIndicator:
            !fullSummary && ref.watch(homeBudgetCardEnabledProvider)
                ? HomeBudgetIndicator(
                    diameter: MediaQuery.sizeOf(context).width < 350 ? 72 : 86)
                : null,
        title:
            '${l10n.homeYear(month.year)} ${l10n.homeMonth('${month.month}')}${jumping ? ' …' : ''}',
        amountLabel: l10n.v4HomeMonthExpense,
        amount: amount(expense),
        prefix: getCurrencySymbol(currency),
        currencyLabel: fullSummary
            ? '${getCurrencyName(currency, context)} · $currency'
            : currency,
        expenseLabel: l10n.v4HomeMonthBalance,
        expense: amount(income - expense),
        incomeLabel: l10n.v4HomeMonthIncome,
        income: amount(income),
        hidden: hidden,
        onContextTap: jumping ? null : onMonthTap,
        privacyLabel: hidden ? l10n.v4AmountsShow : l10n.v4AmountsHide,
        onPrivacyTap: () =>
            ref.read(hideAmountsProvider.notifier).state = !hidden,
        budget: fullSummary &&
                ref.watch(homeBudgetCardEnabledProvider) &&
                ref.watch(budgetOverviewProvider).valueOrNull?.totalBudget !=
                    null
            ? const HomeBudgetSummary()
            : null,
      ),
    ]);
  }
}
