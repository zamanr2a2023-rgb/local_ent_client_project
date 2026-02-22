import 'dart:async';

import 'package:flutter/material.dart';

class PostChargeExtensionCountdownText extends StatefulWidget {
  const PostChargeExtensionCountdownText({
    super.key,
    required this.targetAt,
    required this.expiredText,
    this.prefix,
    this.style,
  });

  final DateTime? targetAt;
  final String expiredText;
  final String? prefix;
  final TextStyle? style;

  @override
  State<PostChargeExtensionCountdownText> createState() =>
      _PostChargeExtensionCountdownTextState();
}

class _PostChargeExtensionCountdownTextState
    extends State<PostChargeExtensionCountdownText> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant PostChargeExtensionCountdownText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetAt != widget.targetAt) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _now = DateTime.now();
    if (widget.targetAt == null) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final targetAt = widget.targetAt;
    if (targetAt == null) {
      return Text(widget.expiredText, style: widget.style);
    }
    final remaining = targetAt.difference(_now);
    if (remaining.isNegative || remaining.inSeconds <= 0) {
      return Text(widget.expiredText, style: widget.style);
    }
    final totalSeconds = remaining.inSeconds;
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    final label = widget.prefix == null
        ? '$minutes:$seconds'
        : '${widget.prefix} $minutes:$seconds';
    return Text(label, style: widget.style);
  }
}
