import 'package:flutter/material.dart';

/// Metadata describing an offline mini-game shown on the home screen.
class GameInfo {
  const GameInfo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.iconAsset,
    required this.accentColor,
    required this.screenBuilder,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String? iconAsset;
  final Color accentColor;
  final WidgetBuilder screenBuilder;
}
