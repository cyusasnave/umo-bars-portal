import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_page.dart';
import 'package:umo_bars_portal/features/staff/customers/application/customer_detail_providers.dart';
import 'package:umo_bars_portal/features/staff/customers/application/customers_controller.dart';
import 'package:umo_bars_portal/features/staff/customers/presentation/customer_row.dart';
import 'package:umo_bars_portal/features/staff/customers/presentation/detail_sections.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/owner_rows.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/status_tones.dart';

/// An owner's details (Routes.staffCustomer, Canvas 8 CustDetail), pushed
/// with the tab bar kept. Loads every record of the owner (`accountId`) and
/// each record's contacts and payment methods, so the title is the owner's
/// name (names only here, owner decision 1); then Balance(s), Businesses,
/// Subscriptions, Latest invoices and payments, Contacts, Payment methods
/// and Account, each loading and failing on its own. Read-only. Only the
/// records failing with nothing to show gives the error card; a failed
/// reload keeps what is shown under a stale notice.
class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({super.key, required this.accountId, this.seed});

  final String accountId;

  /// The list's OwnerRow, shown until the owner's records reload.
  final Object? seed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final recordsValue = ref.watch(customerOwnerRecordsProvider(accountId));
    final profilesValue = ref.watch(customerProfilesProvider(accountId));
    final seed = this.seed;
    final seeded = seed is OwnerRow && seed.accountId == accountId
        ? List<CustomerRecord>.unmodifiable(
            [...seed.records]
              ..sort((a, b) => a.customerCode.compareTo(b.customerCode)),
          )
        : null;
    final records = recordsValue.value ?? seeded;
    // Riverpod keeps the old error while a retry reloads.
    final recordsFailed = recordsValue.hasError && !recordsValue.isLoading;

    if (records == null) {
      if (recordsFailed) {
        return _StateScaffold(
          child: ErrorStateView(
            error: recordsValue.error!,
            onRetry: () =>
                ref.invalidate(customerOwnerRecordsProvider(accountId)),
            errorTitle: l10n.staffCustomersErrorTitle,
          ),
        );
      }
      return const _StateScaffold(child: _DetailSkeleton());
    }
    if (records.isEmpty) {
      return _StateScaffold(
        child: StateCard(
          variant: StateCardVariant.compact,
          liveRegion: true,
          icon: Symbols.person_off_rounded,
          title: l10n.staffUnknownCustomer,
        ),
      );
    }

    // Until the contacts land the title is the code, as when they fail.
    final profiles = profilesValue.value;
    final owner = OwnerRow(accountId: accountId, records: records);
    final named = profiles == null || profiles.isEmpty
        ? owner
        : OwnerRow(accountId: accountId, records: profiles);
    final rawStatus = ownerStatus(owner);
    final status = enumLabel(rawStatus);
    final sub = records.length > 1
        ? l10n.staffCustomerRecordsOneOwner(records.length)
        : profiles != null && named.contacts.isEmpty
        ? l10n.staffCustomerNoContactSaved
        : named.detailName == records.single.customerCode
        ? null
        : records.single.customerCode;
    final stale = recordsFailed ? recordsValue.error : null;

    final blocks = [
      if (stale != null)
        InlineNotice(
          lead: isOfflineError(stale)
              ? l10n.listRefreshOfflineLead
              : l10n.listRefreshFailedLead,
          body: l10n.staffCustomerRefreshStaleBody,
          actionLabel: l10n.tryAgain,
          onAction: () => unawaited(refreshCustomerDetails(ref, accountId)),
        ),
      ..._sections(context, ref, records, recordsFailed: recordsFailed),
    ];

    return PushedScaffold.slivers(
      title: named.detailName,
      backLabel: l10n.staffCustomerBack,
      spacing: 12,
      subtitleGap: 6,
      onRefresh: () => refreshCustomerDetails(ref, accountId),
      titleFooter: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (status.isNotEmpty)
              StatusChip(label: status, tone: staffStatusTone(rawStatus)),
            if (sub != null)
              Text(
                sub,
                style: UmoType.meta.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
      ),
      slivers: [
        for (final (i, block) in blocks.indexed)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
              child: block,
            ),
          ),
      ],
    );
  }

  List<Widget> _sections(
    BuildContext context,
    WidgetRef ref,
    List<CustomerRecord> records, {
    required bool recordsFailed,
  }) {
    final l10n = context.l10n;
    final profilesValue = ref.watch(customerProfilesProvider(accountId));
    final profiles = profilesValue.value;
    final businesses = ref.watch(staffOwnerBusinessesProvider(accountId));
    final subscriptions = ref.watch(customerSubscriptionsProvider(accountId));
    final invoices = ref.watch(customerInvoicesProvider(accountId));
    final payments = ref.watch(customerPaymentsProvider(accountId));
    final codes = {for (final r in records) r.id: r.customerCode};
    final methods = [
      for (final p in profiles ?? const <CustomerRecord>[]) ...p.paymentMethods,
    ];
    final contacts = [
      for (final p in profiles ?? const <CustomerRecord>[]) ...p.contacts,
    ];
    final subCount = subscriptions.value?.items.length;

    // A settled error only. Sections read after the records fail with them:
    // when they still have rows the page notice already says so, and their
    // retry reloads the records.
    Object? errorOf(AsyncValue<Object?> value, {bool afterRecords = true}) {
      if (value.isLoading) return null;
      if (afterRecords && recordsFailed && value.hasValue) return null;
      return value.error;
    }

    void retry(ProviderOrFamily provider) => ref.invalidate(
      recordsFailed ? customerOwnerRecordsProvider(accountId) : provider,
    );

    return [
      CustomerSection(
        title: records.length > 1
            ? l10n.staffCustomerBalances
            : l10n.staffCustomerBalance,
        emptyText: '',
        rows: [for (final r in records) BalanceRow(record: r)],
      ),
      CustomerSection(
        title: businesses.hasValue
            ? l10n.staffCustomerBusinessesTitle(businesses.requireValue.length)
            : l10n.staffCustomerBusinesses,
        emptyText: l10n.staffCustomerNoBusinesses,
        rows: businesses.value == null
            ? null
            : [
                for (final b in businesses.requireValue)
                  BusinessRow(business: b),
              ],
        error: errorOf(businesses, afterRecords: false),
        onRetry: () => ref.invalidate(staffOwnerBusinessesProvider(accountId)),
      ),
      CustomerSection(
        title: subCount != null && subCount > 1
            ? l10n.staffCustomerSubscriptionsTitle(subCount)
            : l10n.staffCustomerSubscriptionTitle,
        emptyText: l10n.staffCustomerNoSubscriptions,
        rows: subscriptions.value == null
            ? null
            : [
                for (final s in subscriptions.requireValue.items)
                  SubscriptionRow(
                    subscription: s,
                    names: subscriptions.requireValue,
                    codes: codes,
                  ),
              ],
        error: errorOf(subscriptions),
        onRetry: () => retry(customerSubscriptionsProvider(accountId)),
      ),
      CustomerSection(
        title: l10n.staffCustomerLatestInvoices,
        emptyText: l10n.staffCustomerNoInvoices,
        rows: invoices.value == null
            ? null
            : [for (final v in invoices.requireValue) InvoiceRow(invoice: v)],
        error: errorOf(invoices),
        onRetry: () => retry(customerInvoicesProvider(accountId)),
      ),
      CustomerSection(
        title: l10n.staffCustomerLatestPayments,
        emptyText: l10n.staffCustomerNoPayments,
        rows: payments.value == null
            ? null
            : [
                for (final p in payments.requireValue.items)
                  PaymentRow(
                    payment: p,
                    currencyCodes: payments.requireValue.currencyCodes,
                    methods: {for (final m in methods) m.id: m},
                  ),
              ],
        error: errorOf(payments),
        onRetry: () => retry(customerPaymentsProvider(accountId)),
      ),
      CustomerSection(
        title: l10n.staffCustomerContacts,
        emptyText: l10n.staffCustomerNoContacts,
        rows: profiles == null
            ? null
            : [for (final c in contacts) ContactRow(contact: c)],
        error: errorOf(profilesValue),
        onRetry: () => retry(customerProfilesProvider(accountId)),
      ),
      CustomerSection(
        title: l10n.staffCustomerPaymentMethods,
        emptyText: l10n.staffCustomerNoPaymentMethods,
        rows: profiles == null
            ? null
            : [for (final m in methods) PaymentMethodRow(method: m)],
        error: errorOf(profilesValue),
        onRetry: () => retry(customerProfilesProvider(accountId)),
      ),
      CustomerSection(
        title: l10n.staffCustomerAccount,
        emptyText: '',
        rows: _accountRows(context, records),
      ),
    ];
  }

  List<Widget> _accountRows(
    BuildContext context,
    List<CustomerRecord> records,
  ) {
    final l10n = context.l10n;
    final currencies = <String>[];
    for (final r in records) {
      if (r.currency.isNotEmpty && !currencies.contains(r.currency)) {
        currencies.add(r.currency);
      }
    }
    final billing = records.first.billingAddress;
    final shipping = records
        .map((r) => r.shippingAddress)
        .firstWhere((a) => a != null, orElse: () => null);
    final since = OwnerRow(accountId: accountId, records: records).since;
    // Always with the year.
    final withYear = UmoDateFormat(l10n, currentYear: 0);
    return [
      KeyValueRow(label: l10n.staffCustomerAccountId, value: accountId),
      if (currencies.isNotEmpty)
        KeyValueRow(
          label: l10n.staffCustomerCurrency,
          value: currencies.join(', '),
        ),
      if (billing != null)
        KeyValueRow(label: l10n.staffCustomerBillingAddress, value: billing),
      KeyValueRow(
        label: l10n.staffCustomerShippingAddress,
        value: shipping ?? l10n.staffCustomerSameAsBilling,
      ),
      if (since != null)
        KeyValueRow(label: l10n.staffCustomerSince, value: withYear.day(since)),
      for (final r in records)
        if (r.notes case final notes?)
          KeyValueRow(
            label: l10n.staffCustomerNoteFor(r.customerCode),
            value: notes,
          ),
    ];
  }
}

/// The page, the back button and [child] where the title would be: the
/// first load, the error card and an owner without records.
class _StateScaffold extends StatelessWidget {
  const _StateScaffold({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: UmoColors.page,
        body: UmoPage(
          child: Stack(
            children: [
              ListView(
                padding: EdgeInsets.fromLTRB(
                  UmoSpace.gutter,
                  top + 60,
                  UmoSpace.gutter,
                  124,
                ),
                children: [child],
              ),
              Positioned(
                left: 14,
                top: top,
                height: 56,
                child: Center(
                  child: UmoBackButton(label: context.l10n.staffCustomerBack),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The title, chip and two sections in their real shapes.
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: context.l10n.staffCustomerLoadingA11y,
      excludeSemantics: true,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                SizedBox(
                  height: 41,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Skeleton(width: 220, height: 30, radius: 8),
                  ),
                ),
                Skeleton(width: 140, height: 22, radius: 11),
              ],
            ),
          ),
          CustomerSection(title: '', rows: null, emptyText: ''),
          CustomerSection(title: '', rows: null, emptyText: ''),
        ],
      ),
    );
  }
}
