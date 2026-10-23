import 'package:flutter/material.dart';
import 'lead_inbox_screen.dart';

class LeadsHomeScreen extends StatelessWidget {
  final VoidCallback? onOpenDrawer;

  const LeadsHomeScreen({super.key, this.onOpenDrawer});

  @override
  Widget build(BuildContext context) {
    return LeadInboxScreen(onOpenDrawer: onOpenDrawer);
  }
}
