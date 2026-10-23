import 'package:flutter/material.dart';
import '../models/lead_models.dart';

class LeadStatusHelper {
  static Color getStatusColor(LeadStatus status, ColorScheme colorScheme) {
    switch (status) {
      case LeadStatus.New:
        return Colors.blue;
      case LeadStatus.Contacted:
        return Colors.amber.shade800;
      case LeadStatus.Qualified:
        return Colors.purple;
      case LeadStatus.Proposal:
        return Colors.orange;
      case LeadStatus.Won:
        return Colors.green;
      case LeadStatus.Lost:
        return Colors.red;
    }
  }

  static String getStatusLabel(LeadStatus status) {
    switch (status) {
      case LeadStatus.New:
        return 'New';
      case LeadStatus.Contacted:
        return 'Contacted';
      case LeadStatus.Qualified:
        return 'Qualified';
      case LeadStatus.Proposal:
        return 'Proposal';
      case LeadStatus.Won:
        return 'Won';
      case LeadStatus.Lost:
        return 'Lost';
    }
  }

  static Color getSourceColor(LeadSource source) {
    switch (source) {
      case LeadSource.meta:
        return const Color(0xFF1877F2);
      case LeadSource.indiamart:
        return const Color(0xFFE53935);
      case LeadSource.justdial:
        return const Color(0xFFFF9800);
      case LeadSource.website:
        return const Color(0xFF4CAF50);
      case LeadSource.manual:
        return const Color(0xFF607D8B);
    }
  }

  static IconData getSourceIcon(LeadSource source) {
    switch (source) {
      case LeadSource.meta:
        return Icons.facebook;
      case LeadSource.indiamart:
        return Icons.storefront;
      case LeadSource.justdial:
        return Icons.phone_in_talk;
      case LeadSource.website:
        return Icons.language;
      case LeadSource.manual:
        return Icons.person_add;
    }
  }

  static String getSourceLabel(LeadSource source) {
    switch (source) {
      case LeadSource.meta:
        return 'Meta Ads';
      case LeadSource.indiamart:
        return 'IndiaMART';
      case LeadSource.justdial:
        return 'JustDial';
      case LeadSource.website:
        return 'Website';
      case LeadSource.manual:
        return 'Manual';
    }
  }

  static String formatTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inSeconds < 60) {
      return 'Received just now';
    } else if (difference.inMinutes < 60) {
      return 'Received ${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return 'Received ${difference.inHours} hr ago';
    } else {
      return 'Received ${difference.inDays} days ago';
    }
  }
}
