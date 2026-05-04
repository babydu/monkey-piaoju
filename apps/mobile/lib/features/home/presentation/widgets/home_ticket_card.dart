import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/platform/local_image.dart';

class HomeTicketCard extends StatelessWidget {
  const HomeTicketCard({
    super.key,
    required this.title,
    required this.type,
    required this.date,
    required this.tags,
    required this.summary,
    required this.isPrivate,
    required this.imagePath,
    required this.onTap,
  });

  final String title;
  final String type;
  final String date;
  final List<String> tags;
  final String summary;
  final bool isPrivate;
  final String? imagePath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Thumbnail(isPrivate: isPrivate, imagePath: imagePath),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                      if (isPrivate)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCF2EF),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            '隐私',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$type · $date',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: tags.map((tag) => _TagPill(label: tag)).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.isPrivate, required this.imagePath});

  final bool isPrivate;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final hasValidImage = imagePath != null && localImageExists(imagePath!);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 84,
        height: 104,
        color: isPrivate ? const Color(0xFFC7DBD8) : const Color(0xFFDFF7F4),
        child: Stack(
          children: [
            if (hasValidImage)
              Positioned.fill(
                child: Opacity(
                  opacity: isPrivate ? 0.45 : 1,
                  child: buildLocalImage(
                    imagePath!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.description_outlined,
                        size: 44,
                        color: AppColors.primary,
                      );
                    },
                  ),
                ),
              ),
            if (!hasValidImage)
              Positioned.fill(
                child: Opacity(
                  opacity: isPrivate ? 0.45 : 1,
                  child: const Icon(
                    Icons.description_outlined,
                    size: 44,
                    color: AppColors.primary,
                  ),
                ),
              ),
            if (isPrivate)
              const Positioned.fill(
                child: ColoredBox(
                  color: Color(0x55FFFFFF),
                  child: Center(
                    child:
                        Icon(Icons.lock_outline, color: AppColors.textPrimary),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.chipBackground,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
