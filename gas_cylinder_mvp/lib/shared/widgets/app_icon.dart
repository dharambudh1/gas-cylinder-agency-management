import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

/// Centralized HugeIcons wrapper used across the app.
/// Always uses icons from `package:hugeicons/hugeicons.dart`.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = 22,
    this.color,
  });

  final List<List<dynamic>> icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? IconTheme.of(context).color;
    return HugeIcon(
      icon: icon,
      size: size,
      color: effectiveColor,
    );
  }
}

class AppIcons {
  AppIcons._();

  static const home = HugeIcons.strokeRoundedHome01;
  static const dashboard = HugeIcons.strokeRoundedDashboardSquare01;
  static const parties = HugeIcons.strokeRoundedUserGroup;
  static const stock = HugeIcons.strokeRoundedPackage;
  static const bills = HugeIcons.strokeRoundedInvoice01;
  static const reports = HugeIcons.strokeRoundedAnalytics01;
  static const settings = HugeIcons.strokeRoundedSettings01;
  static const logout = HugeIcons.strokeRoundedLogout01;
  static const give = HugeIcons.strokeRoundedArrowUp01;
  static const take = HugeIcons.strokeRoundedArrowDown01;
  static const delete = HugeIcons.strokeRoundedDelete02;
  static const edit = HugeIcons.strokeRoundedEdit02;
  static const add = HugeIcons.strokeRoundedAdd01;
  static const remove = HugeIcons.strokeRoundedRemove01;
  static const search = HugeIcons.strokeRoundedSearch01;
  static const calendar = HugeIcons.strokeRoundedCalendar03;
  static const note = HugeIcons.strokeRoundedNote01;
  static const check = HugeIcons.strokeRoundedCheckmarkCircle02;
  static const store = HugeIcons.strokeRoundedStore01;
  static const close = HugeIcons.strokeRoundedCancel01;
  static const filter = HugeIcons.strokeRoundedFilterHorizontal;
}
