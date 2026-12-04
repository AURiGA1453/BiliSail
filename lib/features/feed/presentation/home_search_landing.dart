import 'package:material_ui/material_ui.dart';

import '../../../shared/ui/bili_icons.dart';

/// Shown in place of the home recommendation feed when the user turns it off.
///
/// The surrounding workspace keeps its search bar; this view only explains how
/// to continue browsing, so it must not trigger recommendation requests.
final class HomeSearchLanding extends StatelessWidget {
  const HomeSearchLanding({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final bodyStyle = theme.textTheme.bodyMedium?.copyWith(
      color: muted,
      height: 1.6,
    );
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: 64,
                  child: Icon(BiliIcons.search, size: 30, color: muted),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '搜索感兴趣的内容',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Text(
                '首页推荐已关闭，可通过上方搜索栏搜索视频、UP 主、番剧或专栏。',
                textAlign: TextAlign.center,
                style: bodyStyle,
              ),
              const SizedBox(height: 8),
              Text(
                '可在“设置 → 推荐流”中重新开启推荐。',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
