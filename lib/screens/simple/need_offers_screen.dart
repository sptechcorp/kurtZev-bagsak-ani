import 'package:flutter/material.dart';

import '../../localization/l10n.dart';
import '../../repositories/needs_repository.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../utils/peso.dart';
import '../../widgets/state_view.dart';

/// Shows farmers' offers on one buyer need and lets the buyer accept them
/// (with the 409 PRICE_CHANGED confirmation dialog if any farmer raised their price).
class NeedOffersScreen extends StatefulWidget {
  const NeedOffersScreen({
    super.key,
    required this.needId,
    required this.title,
    this.repository,
  });

  final int needId;
  final String title;
  final NeedsRepository? repository;

  @override
  State<NeedOffersScreen> createState() => _NeedOffersScreenState();
}

class _NeedOffersScreenState extends State<NeedOffersScreen> {
  NeedsRepository get _repo => widget.repository ?? needsRepository;
  late Future<BuyerNeedDetail> _future = _repo.needDetail(widget.needId);
  bool _submitting = false;

  Future<void> _acceptOffers() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final result = await _repo.decideWithPriceConfirm(
        context,
        needId: widget.needId,
        choice: 'TAKE_PARTIAL',
        transactionMethod: 'PICKUP',
      );
      if (!mounted) return;
      if (result != null) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text(l10n.orderPlacedFromOffers)),
        );
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<BuyerNeedDetail>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return StateView.error(
              title: l10n.needsCouldNotLoad,
              actionLabel: l10n.tryAgain,
              onAction: () => setState(() => _future = _repo.needDetail(widget.needId)),
            );
          }
          final detail = snap.data!;
          final accepted = detail.offers.where((o) => o.status.toUpperCase() == 'ACCEPTED').toList();

          if (detail.offers.isEmpty) {
            return const StateView.empty(title: 'Waiting for farmers to answer your request.');
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpace.lg),
                  itemCount: detail.offers.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpace.sm),
                  itemBuilder: (_, i) {
                    final o = detail.offers[i];
                    return Card(
                      child: ListTile(
                        title: Text(
                          o.sellerName.isNotEmpty ? o.sellerName : o.productName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${formatAmount(o.quantity, detail.need.unit)} × ${formatPeso(o.unitPrice)}',
                        ),
                        trailing: Text(
                          o.status,
                          style: TextStyle(
                            color: o.status.toUpperCase() == 'ACCEPTED'
                                ? AppColors.primaryGreen
                                : AppColors.secondaryText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (accepted.isNotEmpty)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpace.lg),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: FilledButton(
                        key: const ValueKey('need-accept-offers'),
                        onPressed: _submitting ? null : _acceptOffers,
                        child: _submitting
                            ? const CircularProgressIndicator()
                            : Text(l10n.acceptFarmerOffers(accepted.length)),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
