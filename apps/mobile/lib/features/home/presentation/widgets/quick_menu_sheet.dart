import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';

class QuickMenuSheet extends StatelessWidget {
  const QuickMenuSheet({
    super.key,
    required this.onOpenSettings,
    this.onOpenRecycleBin,
  });

  final VoidCallback onOpenSettings;
  final VoidCallback? onOpenRecycleBin;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '快捷菜单',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 16),
            const _MenuItem(title: '导入票据', subtitle: '拍照、相册和 PDF 导入'),
            const _MenuItem(title: '批量操作', subtitle: '批量打标签、加入合集和删除'),
            _MenuItem(
              title: '回收站',
              subtitle: '查看 30 天内删除的票据',
              onTap: onOpenRecycleBin,
            ),
            _MenuItem(
              title: '设置',
              subtitle: 'OCR、AI、存储和外观配置',
              onTap: onOpenSettings,
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
