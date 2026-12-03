import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/core/utils/format.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
}

class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String message;
  final VoidCallback onRetry;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded,
                size: 44, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: const Text('Coba lagi'),
            ),
            if (secondaryLabel != null) ...[
              const SizedBox(height: 8),
              TextButton(onPressed: onSecondary, child: Text(secondaryLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
  });

  final IconData icon;
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.creamSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: AppColors.secondary),
            ),
            const SizedBox(height: 16),
            Text(title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(message!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Membuat child (mis. EmptyView) tetap bisa di-pull-to-refresh.
class AppScrollableState extends StatelessWidget {
  const AppScrollableState({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: loading ? () {} : onPressed,
        child: loading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: Colors.white),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(label),
                ],
              ),
      ),
    );
  }
}

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.remove_rounded, size: 20),
            onPressed: value > min ? () => onChanged(value - 1) : null,
          ),
          SizedBox(
            width: 30,
            child: Text('$value',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.add_rounded, size: 20),
            onPressed: value < max ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}

/// Gambar jaringan dengan placeholder dan fallback bila URL kosong/rusak.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.borderRadius,
    this.fit = BoxFit.cover,
  });

  final String? url;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxFit fit;

  Widget _box(Widget child) => Container(
        width: width,
        height: height,
        color: AppColors.creamSoft,
        alignment: Alignment.center,
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final fallback = _box(const Icon(Icons.local_cafe_outlined,
        color: AppColors.secondary, size: 28));
    final Widget image = (url == null || url!.isEmpty)
        ? fallback
        : CachedNetworkImage(
            imageUrl: url!,
            width: width,
            height: height,
            fit: fit,
            placeholder: (context, _) => _box(const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.secondary),
            )),
            errorWidget: (context, _, __) => fallback,
          );
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(kRadius),
      child: image,
    );
  }
}

class StoreLogo extends StatelessWidget {
  const StoreLogo({super.key, required this.url, this.size = 44});
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: (url == null || url!.isEmpty)
          ? Container(
              width: size,
              height: size,
              color: AppColors.primary,
              child: Icon(Icons.local_cafe_rounded,
                  color: Colors.white, size: size * 0.5),
            )
          : ProductImage(
              url: url,
              width: size,
              height: size,
              borderRadius: BorderRadius.circular(size),
            ),
    );
  }
}

/// Lokasi gambar logo resmi SeraCafee (file asli, tidak diubah).
const String kAppLogoAsset = 'assets/images/seracafee_logo.png';

/// Logo resmi SeraCafee. Gambar tidak diubah warna/bentuknya dan rasio aslinya
/// selalu terjaga (tidak melar).
///
/// PNG logo punya margin transparan yang lebar (+- 12% kiri/kanan dan +- 20%
/// atas/bawah). Margin kosong itu dipangkas hanya pada tata letak (bukan pada
/// file), supaya [width] benar-benar lebar logo yang terlihat dan logo sejajar
/// dengan teks di sebelahnya. Bila file PNG diganti, sesuaikan dua angka di bawah.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.width = 180});

  /// Lebar logo yang terlihat. Tingginya mengikuti rasio asli.
  final double width;

  static const double _visibleWidthFactor = 0.78;
  static const double _visibleHeightFactor = 0.64;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Align(
        widthFactor: _visibleWidthFactor,
        heightFactor: _visibleHeightFactor,
        child: Image.asset(
          kAppLogoAsset,
          width: width / _visibleWidthFactor,
          fit: BoxFit.contain,
          semanticLabel: 'Logo SeraCafee',
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
              color: foreground, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (status) {
      case 'processing':
        bg = AppColors.softGreen;
        fg = AppColors.secondary;
        break;
      case 'ready':
        bg = AppColors.primary;
        fg = Colors.white;
        break;
      case 'completed':
        bg = AppColors.softGreen;
        fg = AppColors.deepGreen;
        break;
      case 'cancelled':
        bg = AppColors.errorSoft;
        fg = AppColors.error;
        break;
      default:
        bg = AppColors.creamSoft;
        fg = AppColors.warning;
    }
    return StatusChip(
        label: orderStatusLabel(status), background: bg, foreground: fg);
  }
}

class PaymentStatusChip extends StatelessWidget {
  const PaymentStatusChip(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final paid = status == 'paid';
    return StatusChip(
      label: paymentStatusLabel(status),
      background: paid ? AppColors.softGreen : AppColors.creamSoft,
      foreground: paid ? AppColors.deepGreen : AppColors.warning,
    );
  }
}
