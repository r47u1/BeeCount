import 'dart:io';

import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';

import '../data/db.dart' as db;
import '../pages/category/editor/bindings/category_icon_draft.dart';
import '../services/custom_icon_service.dart';
import 'account_type_utils.dart';

/// Curated built-in icons for customizable account icons.
const Map<String, IconData> kAccountBuiltInIcons = {
  'wallet': Icons.account_balance_wallet_outlined,
  'payments': Icons.payments_outlined,
  'savings': Icons.savings_outlined,
  'attach_money': Icons.attach_money,
  'currency_exchange': Icons.currency_exchange,
  'monetization_on': Icons.monetization_on_outlined,
  'account_balance': Icons.account_balance_outlined,
  'credit_card': Icons.credit_card,
  'credit_score': Icons.credit_score,
  'contactless': Icons.contactless_outlined,
  'card_membership': Icons.card_membership_outlined,
  'receipt_long': Icons.receipt_long_outlined,
  'trending_up': Icons.trending_up,
  'show_chart': Icons.show_chart,
  'candlestick_chart': Icons.candlestick_chart_outlined,
  'currency_bitcoin': Icons.currency_bitcoin,
  'pie_chart': Icons.pie_chart_outline,
  'diamond': Icons.diamond_outlined,
  'home': Icons.home_outlined,
  'apartment': Icons.apartment_outlined,
  'directions_car': Icons.directions_car_outlined,
  'two_wheeler': Icons.two_wheeler_outlined,
  'flight': Icons.flight_outlined,
  'work': Icons.work_outline,
  'school': Icons.school_outlined,
  'health_and_safety': Icons.health_and_safety_outlined,
  'shield': Icons.shield_outlined,
  'storefront': Icons.storefront_outlined,
  'shopping_bag': Icons.shopping_bag_outlined,
  'laptop': Icons.laptop_outlined,
  'devices': Icons.devices_outlined,
  'star': Icons.star_outline,
};

IconData? getAccountBuiltInIcon(String? key) =>
    key == null ? null : kAccountBuiltInIcons[key];

/// Selected icon draft returned by [showAccountIconPickerSheet].
class AccountIconSelection {
  final String iconType; // 'default' | 'material' | 'custom'
  final String? icon;
  final String? customIconPath;
  final File? pickedImageFile;

  const AccountIconSelection({
    required this.iconType,
    this.icon,
    this.customIconPath,
    this.pickedImageFile,
  });

  const AccountIconSelection.useDefault()
      : iconType = 'default',
        icon = null,
        customIconPath = null,
        pickedImageFile = null;

  const AccountIconSelection.material(String iconKey)
      : iconType = 'material',
        icon = iconKey,
        customIconPath = null,
        pickedImageFile = null;

  const AccountIconSelection.customFile(File file)
      : iconType = 'custom',
        icon = null,
        customIconPath = null,
        pickedImageFile = file;
}

/// Renders an account's custom icon (image file or built-in Material icon)
/// with automatic fallback to [AccountTypeIcon].
class AccountDisplayIcon extends StatelessWidget {
  final String type;
  final String? icon;
  final String iconType;
  final String? customIconPath;
  final File? previewFile;
  final double size;
  final Color? color;
  final bool monochrome;

  const AccountDisplayIcon({
    super.key,
    required this.type,
    this.icon,
    this.iconType = 'default',
    this.customIconPath,
    this.previewFile,
    this.size = 20,
    this.color,
    this.monochrome = false,
  });

  factory AccountDisplayIcon.fromAccount(
    db.Account account, {
    Key? key,
    double size = 20,
    Color? color,
    bool monochrome = false,
  }) =>
      AccountDisplayIcon(
        key: key,
        type: account.type,
        icon: account.icon,
        iconType: account.iconType,
        customIconPath: account.customIconPath,
        size: size,
        color: color,
        monochrome: monochrome,
      );

  @override
  Widget build(BuildContext context) {
    if (previewFile != null && iconType == 'custom') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: Image.file(
          previewFile!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
      );
    }

    if (iconType == 'custom' &&
        customIconPath != null &&
        customIconPath!.isNotEmpty) {
      final syncPath = CustomIconService.resolveIconPathSync(customIconPath!);
      if (syncPath != null) {
        final file = File(syncPath);
        if (file.existsSync()) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.24),
            child: Image.file(
              file,
              width: size,
              height: size,
              fit: BoxFit.cover,
              gaplessPlayback: true,
            ),
          );
        }
      }
      return _CachedAccountImageIcon(
        relativePath: customIconPath!,
        size: size,
        fallback: AccountTypeIcon(
          type: type,
          size: size,
          color: color,
          monochrome: monochrome,
        ),
      );
    }

    if (iconType == 'material') {
      final iconData = getAccountBuiltInIcon(icon);
      if (iconData != null) {
        final resolvedColor = monochrome && color != null
            ? color!
            : (color ?? getColorForAccountType(type, Theme.of(context).colorScheme.primary));
        return Icon(iconData, size: size, color: resolvedColor);
      }
    }

    return AccountTypeIcon(
      type: type,
      size: size,
      color: color,
      monochrome: monochrome,
    );
  }
}

/// Caches the path resolution [Future] so parent rebuilds never flash the
/// fallback icon.
class _CachedAccountImageIcon extends StatefulWidget {
  const _CachedAccountImageIcon({
    required this.relativePath,
    required this.size,
    required this.fallback,
  });

  final String relativePath;
  final double size;
  final Widget fallback;

  @override
  State<_CachedAccountImageIcon> createState() =>
      _CachedAccountImageIconState();
}

class _CachedAccountImageIconState extends State<_CachedAccountImageIcon> {
  late Future<String> _resolvedFuture;

  @override
  void initState() {
    super.initState();
    _resolvedFuture = CustomIconService().resolveIconPath(widget.relativePath);
  }

  @override
  void didUpdateWidget(covariant _CachedAccountImageIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.relativePath != widget.relativePath) {
      _resolvedFuture =
          CustomIconService().resolveIconPath(widget.relativePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _resolvedFuture,
      builder: (context, snapshot) {
        final resolved = snapshot.data;
        if (resolved != null && File(resolved).existsSync()) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(widget.size * 0.24),
            child: Image.file(
              File(resolved),
              width: widget.size,
              height: widget.size,
              fit: BoxFit.cover,
              gaplessPlayback: true,
            ),
          );
        }
        return widget.fallback;
      },
    );
  }
}

/// Opens a bottom sheet letting the user choose:
/// - default account-type icon
/// - a custom image cropped from gallery
/// - a built-in Material icon
Future<AccountIconSelection?> showAccountIconPickerSheet(
  BuildContext context, {
  required String accountType,
  required String currentIconType,
  String? currentIcon,
  String? currentCustomIconPath,
  File? currentPreviewFile,
}) {
  final primary = Theme.of(context).colorScheme.primary;
  return showBeeSheet<AccountIconSelection>(
    context,
    title: 'Account Icon',
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(
                    context,
                    const AccountIconSelection.useDefault(),
                  ),
                  icon: AccountTypeIcon(type: accountType, size: 18),
                  label: const Text('Default'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () async {
                    final file =
                        await CategoryIconPicker().pick(context, primary);
                    if (file != null && context.mounted) {
                      Navigator.pop(
                        context,
                        AccountIconSelection.customFile(file),
                      );
                    }
                  },
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                  label: const Text('Upload Image'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 6,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: kAccountBuiltInIcons.length,
            itemBuilder: (context, index) {
              final entry = kAccountBuiltInIcons.entries.elementAt(index);
              final selected =
                  currentIconType == 'material' && currentIcon == entry.key;
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => Navigator.pop(
                  context,
                  AccountIconSelection.material(entry.key),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: selected
                        ? primary.withValues(alpha: 0.16)
                        : Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest
                            .withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(12),
                    border: selected
                        ? Border.all(color: primary, width: 1.5)
                        : null,
                  ),
                  child: Icon(
                    entry.value,
                    size: 22,
                    color: selected
                        ? primary
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ),
  );
}
