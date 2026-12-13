import 'package:flutter/material.dart';

import 'package:bagsak_ani/localization/l10n.dart';
import 'package:bagsak_ani/theme/app_tokens.dart';
import 'package:bagsak_ani/utils/peso.dart';

import '../repositories/payment_repository.dart';
import '../screens/payments/pay_to_account_screen.dart';
import '../services/api_service.dart';

/// What the farmer owes BagsakAni from cash sales (the 10% fee on cash he
/// kept), whether his cash orders are paused, a Pay button, and one month of
/// his SmartPath Delivery subscription (free first month; a seat lists his
/// products first). The subscription is SmartPath's: he pays SmartPath
/// directly and SmartPath checks the payment.
class FarmerOwesCard extends StatefulWidget {
  const FarmerOwesCard({super.key, this.repository});
  final PaymentRepository? repository;

  @override
  State<FarmerOwesCard> createState() => _FarmerOwesCardState();
}

class _FarmerOwesCardState extends State<FarmerOwesCard> {
  Map<String, dynamic>? _status;
  bool _busy = false;
  String _vehicle = 'motorcycle';

  PaymentRepository get _repo => widget.repository ?? paymentRepository;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Map<String, dynamic>? _seat;

  Future<void> _load() async {
    // Each on its own: a failed seat check must not hide what he owes.
    final owed = await _repo.owed().catchError((Object _) => null);
    final seat = await _repo.seat().catchError((Object _) => null);
    if (!mounted) return;
    setState(() {
      _status = owed;
      _seat = seat;
    });
  }

  Future<void> _startFree() async {
    setState(() => _busy = true);
    try {
      await _repo.startFreeSeat(_vehicle);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.seatStarted)));
      await _load();
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// "Dec 31": when his current seat ends, or null when none is on.
  String? _activeUntil() {
    final seat = _seat;
    if (seat == null || seat['active'] != true) return null;
    final now = DateTime.now();
    DateTime? end;
    for (final s in (seat['seats'] as List? ?? const [])) {
      final e = DateTime.tryParse('${(s as Map)['ends_at']}')?.toLocal();
      final st = DateTime.tryParse('${s['starts_at']}')?.toLocal();
      if (e == null || e.isBefore(now) || (st != null && st.isAfter(now))) continue;
      if (end == null || e.isAfter(end)) end = e;
    }
    return end == null ? null : MaterialLocalizations.of(context).formatShortMonthDay(end);
  }

  Future<void> _open(Future<Map<String, dynamic>> Function() start) async {
    setState(() => _busy = true);
    try {
      final payment = await start();
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => PayToAccountScreen(payment: payment)));
      await _load();
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _status;
    if (s == null) return const SizedBox.shrink();
    final owed = double.tryParse('${s['owed']}') ?? 0;
    final text = Theme.of(context).textTheme;
    return Container(
      key: const ValueKey('farmer-owes-card'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpace.md),
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (owed > 0) ...[
          Text(l10n.farmerOwes(formatPeso(owed)), style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          if (s['blocked'] == true)
            Text(l10n.farmerOwesBlocked, style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error)),
          const SizedBox(height: AppSpace.sm),
          ElevatedButton(
            key: const ValueKey('farmer-pay-owed'),
            onPressed: _busy ? null : () => _open(_repo.payWhatIOwe),
            child: Text(l10n.farmerPayWhatIOwe),
          ),
          const SizedBox(height: AppSpace.md),
        ],
        Text(l10n.seatTitle, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppSpace.xxs),
        Text(
          _activeUntil() != null ? l10n.seatActiveUntil(_activeUntil()!) : l10n.seatPerk,
          key: const ValueKey('seat-line'),
          style: text.bodyMedium,
        ),
        const SizedBox(height: AppSpace.sm),
        // Stacked, not side by side: in Filipino the button text is long and
        // an older farmer needs a full-width target.
        if (_activeUntil() == null) Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          DropdownButton<String>(
            isExpanded: true,
            value: _vehicle,
            onChanged: (v) => setState(() => _vehicle = v ?? 'motorcycle'),
            items: [
              DropdownMenuItem(value: 'motorcycle', child: Text(l10n.vehicleMotorcycle)),
              DropdownMenuItem(value: 'tricycle', child: Text(l10n.vehicleTricycle)),
              DropdownMenuItem(value: 'multicab', child: Text(l10n.vehicleMulticab)),
              DropdownMenuItem(value: 'truck', child: Text(l10n.vehicleTruck)),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          SizedBox(
            child: _seat != null && _seat!['trial_used'] != true
                ? ElevatedButton(
                    key: const ValueKey('farmer-free-seat'),
                    onPressed: _busy ? null : _startFree,
                    child: Text(l10n.seatStartFree),
                  )
                : OutlinedButton(
                    key: const ValueKey('farmer-pay-seat'),
                    onPressed: _busy ? null : () => _open(() => _repo.payDeliverySeat(_vehicle)),
                    child: Text(l10n.seatPayMonth(formatPeso(double.tryParse('${s['seat_fee']}') ?? 300))),
                  ),
          ),
        ]),
      ]),
    );
  }
}
