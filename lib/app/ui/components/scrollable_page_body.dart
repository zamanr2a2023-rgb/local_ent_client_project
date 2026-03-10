import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';

class ScrollablePageBody extends StatelessWidget {
  const ScrollablePageBody({
    required this.header,
    required this.contentSlivers,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.s24,
      AppSpacing.s24,
      AppSpacing.s24,
      0,
    ),
    this.bottomSpacing = AppSpacing.s24,
    this.onRefresh,
    super.key,
  });

  final Widget header;
  final List<Widget> contentSlivers;
  final EdgeInsets padding;
  final double bottomSpacing;
  final RefreshCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final scrollView = CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[
        SliverPadding(
          padding: padding,
          sliver: SliverToBoxAdapter(child: header),
        ),
        ...contentSlivers,
        SliverToBoxAdapter(
          child: SizedBox(height: bottomSpacing),
        ),
      ],
    );

    if (onRefresh == null) {
      return scrollView;
    }

    return RefreshIndicator(
      onRefresh: onRefresh!,
      child: scrollView,
    );
  }
}
