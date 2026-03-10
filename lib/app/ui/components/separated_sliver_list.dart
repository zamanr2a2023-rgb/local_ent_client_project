import 'package:flutter/material.dart';

class SeparatedSliverList extends StatelessWidget {
  const SeparatedSliverList({
    required this.itemCount,
    required this.itemBuilder,
    required this.separatorBuilder,
    super.key,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final IndexedWidgetBuilder separatorBuilder;

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final itemIndex = index ~/ 2;
          if (index.isOdd) {
            return separatorBuilder(context, itemIndex);
          }
          return itemBuilder(context, itemIndex);
        },
        childCount: itemCount == 0 ? 0 : itemCount * 2 - 1,
      ),
    );
  }
}
