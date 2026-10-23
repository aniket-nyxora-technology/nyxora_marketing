import '../../../models/nyxora_models.dart' as legacy;
import 'lead_models.dart';

class LeadMapper {
  static Lead fromLegacyCapturedLead(legacy.MarketingCapturedLead legacyLead) {
    LeadStatus status = LeadStatus.New;
    final statusStr = (legacyLead.status ?? '').toLowerCase();
    if (statusStr.contains('contact')) {
      status = LeadStatus.Contacted;
    } else if (statusStr.contains('qualif')) {
      status = LeadStatus.Qualified;
    } else if (statusStr.contains('propos') || statusStr.contains('quote')) {
      status = LeadStatus.Proposal;
    } else if (statusStr.contains('won') || statusStr.contains('closed') || statusStr.contains('converted')) {
      status = LeadStatus.Won;
    } else if (statusStr.contains('lost') || statusStr.contains('drop')) {
      status = LeadStatus.Lost;
    }

    LeadSource source = LeadSource.manual;
    final sourceStr = (legacyLead.source ?? '').toLowerCase();
    if (sourceStr.contains('meta') || sourceStr.contains('facebook') || sourceStr.contains('instagram')) {
      source = LeadSource.meta;
    } else if (sourceStr.contains('indiamart')) {
      source = LeadSource.indiamart;
    } else if (sourceStr.contains('justdial')) {
      source = LeadSource.justdial;
    } else if (sourceStr.contains('web') || sourceStr.contains('site')) {
      source = LeadSource.website;
    }

    DateTime createdAt;
    try {
      createdAt = DateTime.parse(legacyLead.createdAt);
    } catch (_) {
      createdAt = DateTime.now();
    }

    DateTime updatedAt;
    try {
      updatedAt = DateTime.parse(legacyLead.updatedAt);
    } catch (_) {
      updatedAt = DateTime.now();
    }

    return Lead(
      id: legacyLead.id.toString(),
      name: legacyLead.name,
      phone: legacyLead.phone,
      email: legacyLead.email,
      source: source,
      campaign: legacyLead.marketingCampaignId?.toString(),
      adSet: null,
      ad: null,
      formAnswers: legacyLead.company != null ? {'company': legacyLead.company} : {},
      sourceDetails: {'priority': legacyLead.priority, 'expectedValue': legacyLead.expectedValue},
      status: status,
      score: legacyLead.priority?.toLowerCase() == 'high' ? 85 : 50,
      assignedTo: legacyLead.createdById?.toString(),
      createdAt: createdAt,
      lastActivityAt: updatedAt,
      notes: legacyLead.followUpNotes != null
          ? [
              LeadNote(
                id: 'note_${legacyLead.id}',
                text: legacyLead.followUpNotes!,
                author: 'System',
                createdAt: updatedAt,
              )
            ]
          : [],
      followUps: legacyLead.followUpDate != null
          ? [
              FollowUp(
                id: 'fu_${legacyLead.id}',
                dueDate: DateTime.tryParse(legacyLead.followUpDate!) ?? DateTime.now().add(const Duration(days: 1)),
                note: legacyLead.followUpNotes ?? 'Follow up required',
              )
            ]
          : [],
    );
  }
}
