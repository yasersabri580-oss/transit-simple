import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:transit/core/widgets/app_tokens.dart';
import 'package:transit/core/widgets/primitives/app_button.dart';

enum AppUploadStatus { ready, queued, uploading, completed, failed }

@immutable
class AppUploaderStrings {
  const AppUploaderStrings({
    required this.ready,
    required this.queued,
    required this.uploading,
    required this.uploaded,
    required this.uploadFailed,
    required this.retry,
    required this.remove,
  });

  final String ready;
  final String queued;
  final String uploading;
  final String uploaded;
  final String uploadFailed;
  final String retry;
  final String remove;
}

@immutable
class AppUploadItem {
  const AppUploadItem({
    required this.id,
    required this.name,
    this.mimeType,
    this.sizeLabel,
    this.localBytes,
    this.remoteUrl,
    this.status = AppUploadStatus.ready,
    this.progress = 0,
    this.errorText,
  });

  final String id;
  final String name;
  final String? mimeType;
  final String? sizeLabel;
  final Uint8List? localBytes;
  final String? remoteUrl;
  final AppUploadStatus status;
  final double progress;
  final String? errorText;

  bool get isImage => mimeType?.startsWith('image/') ?? false;
}

class AppCachedImage extends StatelessWidget {
  const AppCachedImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.semanticLabel,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final image = CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (_, __) => ColoredBox(
        color: colors.surfaceContainerHighest,
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      errorWidget: (_, __, ___) => ColoredBox(
        color: colors.errorContainer,
        child: Icon(
          Icons.broken_image_outlined,
          color: colors.onErrorContainer,
        ),
      ),
    );
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.zero,
        child: image,
      ),
    );
  }
}

class DocumentUploader extends StatelessWidget {
  const DocumentUploader({
    super.key,
    required this.label,
    required this.addLabel,
    required this.emptyText,
    required this.items,
    required this.strings,
    this.supportedTypesText,
    this.onPick,
    this.onRemove,
    this.onOpen,
    this.onRetry,
    this.enabled = true,
    this.allowMultiple = true,
  });

  final String label;
  final String addLabel;
  final String emptyText;
  final String? supportedTypesText;
  final List<AppUploadItem> items;
  final AppUploaderStrings strings;
  final VoidCallback? onPick;
  final ValueChanged<AppUploadItem>? onRemove;
  final ValueChanged<AppUploadItem>? onOpen;
  final ValueChanged<AppUploadItem>? onRetry;
  final bool enabled;
  final bool allowMultiple;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.titleSmall),
            ),
            AppButton(
              label: addLabel,
              icon: allowMultiple
                  ? Icons.file_upload_outlined
                  : Icons.attach_file,
              size: AppButtonSize.compact,
              variant: AppButtonVariant.outline,
              onPressed: enabled ? onPick : null,
            ),
          ],
        ),
        if (supportedTypesText != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            supportedTypesText!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        if (items.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              border: Border.all(color: colors.outlineVariant),
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.upload_file_outlined,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(emptyText, textAlign: TextAlign.center),
              ],
            ),
          )
        else
          ...items.map(
            (item) => _UploadTile(
              item: item,
              enabled: enabled,
              onOpen: onOpen,
              onRemove: onRemove,
              onRetry: onRetry,
              strings: strings,
            ),
          ),
      ],
    );
  }
}

class ImageUploader extends StatelessWidget {
  const ImageUploader({
    super.key,
    required this.label,
    required this.addLabel,
    required this.emptyText,
    required this.strings,
    this.item,
    this.onPick,
    this.onRemove,
    this.onOpen,
    this.onRetry,
    this.enabled = true,
  });

  final String label;
  final String addLabel;
  final String emptyText;
  final AppUploadItem? item;
  final AppUploaderStrings strings;
  final VoidCallback? onPick;
  final ValueChanged<AppUploadItem>? onRemove;
  final ValueChanged<AppUploadItem>? onOpen;
  final ValueChanged<AppUploadItem>? onRetry;
  final bool enabled;

  @override
  Widget build(BuildContext context) => DocumentUploader(
    label: label,
    addLabel: addLabel,
    emptyText: emptyText,
    items: item == null ? const [] : [item!],
    strings: strings,
    onPick: onPick,
    onRemove: onRemove,
    onOpen: onOpen,
    onRetry: onRetry,
    enabled: enabled,
    allowMultiple: false,
  );
}

class MultiImageUploader extends StatelessWidget {
  const MultiImageUploader({
    super.key,
    required this.label,
    required this.addLabel,
    required this.emptyText,
    required this.items,
    required this.strings,
    this.onPick,
    this.onRemove,
    this.onOpen,
    this.onRetry,
    this.enabled = true,
  });

  final String label;
  final String addLabel;
  final String emptyText;
  final List<AppUploadItem> items;
  final AppUploaderStrings strings;
  final VoidCallback? onPick;
  final ValueChanged<AppUploadItem>? onRemove;
  final ValueChanged<AppUploadItem>? onOpen;
  final ValueChanged<AppUploadItem>? onRetry;
  final bool enabled;

  @override
  Widget build(BuildContext context) => DocumentUploader(
    label: label,
    addLabel: addLabel,
    emptyText: emptyText,
    items: items,
    strings: strings,
    onPick: onPick,
    onRemove: onRemove,
    onOpen: onOpen,
    onRetry: onRetry,
    enabled: enabled,
  );
}

class _UploadTile extends StatelessWidget {
  const _UploadTile({
    required this.item,
    required this.enabled,
    required this.strings,
    this.onOpen,
    this.onRemove,
    this.onRetry,
  });

  final AppUploadItem item;
  final bool enabled;
  final AppUploaderStrings strings;
  final ValueChanged<AppUploadItem>? onOpen;
  final ValueChanged<AppUploadItem>? onRemove;
  final ValueChanged<AppUploadItem>? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final canOpen =
        item.status == AppUploadStatus.ready ||
        item.status == AppUploadStatus.completed;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: ListTile(
        minLeadingWidth: 48,
        leading: SizedBox.square(dimension: 44, child: _preview(colors)),
        title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(item.errorText ?? item.sizeLabel ?? _statusLabel(item.status)),
            if (item.status == AppUploadStatus.uploading)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxs),
                child: LinearProgressIndicator(
                  value: item.progress.clamp(0, 1),
                ),
              ),
          ],
        ),
        onTap: canOpen && onOpen != null ? () => onOpen!(item) : null,
        trailing: Wrap(
          spacing: AppSpacing.xxs,
          children: [
            if (item.status == AppUploadStatus.failed && onRetry != null)
              IconButton(
                onPressed: enabled ? () => onRetry!(item) : null,
                tooltip: strings.retry,
                icon: const Icon(Icons.refresh_rounded),
              ),
            if (onRemove != null)
              IconButton(
                onPressed: enabled ? () => onRemove!(item) : null,
                tooltip: strings.remove,
                icon: const Icon(Icons.close_rounded),
              ),
          ],
        ),
      ),
    );
  }

  Widget _preview(ColorScheme colors) {
    if (item.isImage && item.localBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.small),
        child: Image.memory(item.localBytes!, fit: BoxFit.cover),
      );
    }
    if (item.isImage && item.remoteUrl != null) {
      return AppCachedImage(
        imageUrl: item.remoteUrl!,
        borderRadius: BorderRadius.circular(AppRadius.small),
      );
    }
    if (item.status == AppUploadStatus.uploading) {
      return CircularProgressIndicator(value: item.progress.clamp(0, 1));
    }
    return Icon(
      item.status == AppUploadStatus.failed
          ? Icons.error_outline
          : Icons.description_outlined,
      color: item.status == AppUploadStatus.failed ? colors.error : null,
    );
  }

  String _statusLabel(AppUploadStatus status) => switch (status) {
    AppUploadStatus.ready => strings.ready,
    AppUploadStatus.queued => strings.queued,
    AppUploadStatus.uploading => strings.uploading,
    AppUploadStatus.completed => strings.uploaded,
    AppUploadStatus.failed => strings.uploadFailed,
  };
}
