// Backwards-compatible wrapper around AppTitleLabel.
// New code should import app_components.dart directly.
import 'package:flutter/material.dart';
import 'package:repair_man_test/ui/app_components.dart';

class TitleHeading extends StatelessWidget {
  final String title;
  const TitleHeading({super.key, required this.title});

  @override
  Widget build(BuildContext context) => AppTitleLabel(title);
}
