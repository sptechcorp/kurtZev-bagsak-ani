import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../localization/l10n.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/peso.dart';

/// Farmer bottom sheet to enter the actual scale weight and scale photo
/// before pickup for a weight-priced order line.
Future<Order?> showWeighItemSheet(
  BuildContext context, {
  required String orderId,
  required int itemId,
  required String productName,
  required String unit,
  required double orderedQty,
  OrderService? service,
}) {
  return showModalBottomSheet<Order>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _WeighItemSheet(
      orderId: orderId,
      itemId: itemId,
      productName: productName,
      unit: unit,
      orderedQty: orderedQty,
      service: service ?? OrderService(),
    ),
  );
}

class _WeighItemSheet extends StatefulWidget {
  const _WeighItemSheet({
    required this.orderId,
    required this.itemId,
    required this.productName,
    required this.unit,
    required this.orderedQty,
    required this.service,
  });

  final String orderId;
  final int itemId;
  final String productName;
  final String unit;
  final double orderedQty;
  final OrderService service;

  @override
  State<_WeighItemSheet> createState() => _WeighItemSheetState();
}

class _WeighItemSheetState extends State<_WeighItemSheet> {
  late final TextEditingController _weightCtrl = TextEditingController(
    text: widget.orderedQty.toStringAsFixed(2),
  );
  Uint8List? _photoBytes;
  String _photoName = 'scale.jpg';
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _weightCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 85);
    if (picked == null || !mounted) return;
    final bytes = await picked.readAsBytes();
    setState(() {
      _photoBytes = bytes;
      _photoName = picked.name;
      _error = null;
    });
  }

  Future<void> _submit() async {
    final weight = double.tryParse(_weightCtrl.text.trim());
    if (weight == null || weight <= 0) {
      setState(() => _error = 'Enter a valid weight.');
      return;
    }
    if (_photoBytes == null) {
      setState(() => _error = 'Take or choose a photo on the scale.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final order = await widget.service.weighOrderItem(
        orderId: widget.orderId,
        itemId: widget.itemId,
        actualWeight: weight,
        scalePhotoBytes: _photoBytes!,
        fileName: _photoName,
      );
      if (mounted) Navigator.of(context).pop(order);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.lg + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.scale_outlined, color: AppColors.primaryGreen),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  'Weigh: ${widget.productName}',
                  style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            'Ordered: ${formatAmount(widget.orderedQty, widget.unit)}',
            style: context.text.bodySmall,
          ),
          const SizedBox(height: AppSpace.md),
          TextField(
            controller: _weightCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Actual scale weight (${widget.unit})',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _saving ? null : () => _pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: Text(l10n.photoCamera),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _saving ? null : () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(l10n.photoGallery),
                ),
              ),
            ],
          ),
          if (_photoBytes != null) ...[
            const SizedBox(height: AppSpace.xs),
            Text(l10n.scalePhotoReady(_photoName), style: TextStyle(color: AppColors.primaryGreen)),
          ],
          if (_error != null) ...[
            const SizedBox(height: AppSpace.sm),
            Text(_error!, style: TextStyle(color: AppColors.error)),
          ],
          const SizedBox(height: AppSpace.md),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.saveScaleWeight),
          ),
        ],
      ),
    );
  }
}

/// Buyer card shown when a farmer weighed a heavier pack and awaits approval.
class BuyerWeightApprovalCard extends StatefulWidget {
  const BuyerWeightApprovalCard({
    super.key,
    required this.orderId,
    required this.itemId,
    required this.productName,
    required this.unit,
    required this.orderedQty,
    required this.actualWeight,
    required this.extraAmount,
    required this.onUpdated,
    this.service,
  });

  final String orderId;
  final int itemId;
  final String productName;
  final String unit;
  final double orderedQty;
  final double actualWeight;
  final double extraAmount;
  final ValueChanged<Order> onUpdated;
  final OrderService? service;

  @override
  State<BuyerWeightApprovalCard> createState() => _BuyerWeightApprovalCardState();
}

class _BuyerWeightApprovalCardState extends State<BuyerWeightApprovalCard> {
  bool _busy = false;

  Future<void> _respond(bool approve) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final order = await (widget.service ?? OrderService()).respondToWeightAdjustment(
        orderId: widget.orderId,
        itemId: widget.itemId,
        approve: approve,
      );
      if (mounted) widget.onUpdated(order);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('weight-approval-${widget.itemId}'),
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.warning),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.scale_outlined, color: AppColors.warning, size: 20),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  '${widget.productName}: ${formatAmount(widget.actualWeight, widget.unit)} '
                  '(ordered ${formatAmount(widget.orderedQty, widget.unit)}, +${formatPeso(widget.extraAmount)})',
                  style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryText),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _respond(false),
                  child: Text(l10n.keepOrderedWeight),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: FilledButton(
                  onPressed: _busy ? null : () => _respond(true),
                  child: Text(l10n.approveExtraWeight),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
