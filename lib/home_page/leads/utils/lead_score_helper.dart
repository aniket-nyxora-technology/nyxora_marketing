import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import 'lead_status_helper.dart';

enum LeadTemperature { hot, warm, cold }

class ScoreFactor {
  final String label;
  final int points;

  const ScoreFactor(this.label, this.points);
}

/// Sample scoring for the UI phase. Real rules come with the backend.
class LeadScoreHelper {
  static const int hotThreshold = 80;
  static const int warmThreshold = 50;

  static LeadTemperature temperatureOf(int score) {
    if (score >= hotThreshold) return LeadTemperature.hot;
    if (score >= warmThreshold) return LeadTemperature.warm;
    return LeadTemperature.cold;
  }

  static String labelOf(LeadTemperature t) => switch (t) {
    LeadTemperature.hot => 'Hot',
    LeadTemperature.warm => 'Warm',
    LeadTemperature.cold => 'Cold',
  };

  static Color colorOf(LeadTemperature t) => switch (t) {
    LeadTemperature.hot => Colors.deepOrange,
    LeadTemperature.warm => Colors.amber.shade800,
    LeadTemperature.cold => Colors.blue,
  };

  static IconData iconOf(LeadTemperature t) => switch (t) {
    LeadTemperature.hot => Icons.local_fire_department,
    LeadTemperature.warm => Icons.wb_sunny_outlined,
    LeadTemperature.cold => Icons.ac_unit,
  };

  static String adviceOf(LeadTemperature t) => switch (t) {
    LeadTemperature.hot => 'High intent. Call this lead first.',
    LeadTemperature.warm => 'Good potential. Follow up within a day.',
    LeadTemperature.cold => 'Low intent so far. Nurture with a message first.',
  };

  /// Explains the score. The last line balances the list to the lead's real score.
  static List<ScoreFactor> breakdown(Lead lead) {
    final factors = <ScoreFactor>[];

    final sourcePoints = switch (lead.source) {
      LeadSource.website => 20,
      LeadSource.indiamart => 20,
      LeadSource.justdial => 15,
      LeadSource.meta => 10,
      LeadSource.manual => 5,
    };
    factors.add(ScoreFactor('Lead source: ${LeadStatusHelper.getSourceLabel(lead.source)}', sourcePoints));

    if (lead.phone != null && lead.phone!.isNotEmpty) {
      factors.add(const ScoreFactor('Phone number provided', 10));
    }
    if (lead.email != null && lead.email!.isNotEmpty) {
      factors.add(const ScoreFactor('Email provided', 5));
    }
    if (lead.formAnswers.isNotEmpty) {
      factors.add(const ScoreFactor('Filled the lead form', 10));
    }
    if (lead.sourceDetails.length >= 3) {
      factors.add(const ScoreFactor('Detailed enquiry', 10));
    }

    final age = DateTime.now().difference(lead.createdAt);
    if (age < const Duration(hours: 1)) {
      factors.add(const ScoreFactor('Very recent (under 1 hour)', 15));
    } else if (age < const Duration(hours: 24)) {
      factors.add(const ScoreFactor('Recent (under 24 hours)', 10));
    } else if (age < const Duration(hours: 72)) {
      factors.add(const ScoreFactor('Fairly recent (under 3 days)', 5));
    }

    if (lead.notes.any((n) => n.author != 'System')) {
      factors.add(const ScoreFactor('Team has engaged with the lead', 10));
    }
    if (lead.followUps.any((f) => !f.isCompleted)) {
      factors.add(const ScoreFactor('Follow-up scheduled', 5));
    }

    final sum = factors.fold<int>(0, (total, f) => total + f.points);
    final diff = lead.score - sum;
    if (diff != 0) factors.add(ScoreFactor('Other signals (sample)', diff));
    return factors;
  }
}