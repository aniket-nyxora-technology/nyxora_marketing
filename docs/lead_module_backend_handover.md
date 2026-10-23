# Lead Module Backend Handover Document

This document details the architectural contracts, repository interfaces, data mapping specifications, and staged rollout checklist for the automated lead inbox and analytics module ("Nyxora Marketing").

---

## 1. Abstract Repository Interfaces & Screen Mapping

### A. `LeadRepository`
- **`Future<List<Lead>> getLeads()`**
  - *Used by*: `LeadState`, `LeadInboxScreen`, `PipelineScreen`
  - *Request*: `GET /api/v1/leads` (Headers: Authorization token)
  - *Response*: JSON array of lead objects.
- **`Future<Lead> getLeadById(String id)`**
  - *Used by*: `LeadDetailScreen`
  - *Request*: `GET /api/v1/leads/{id}`
  - *Response*: Single lead JSON object.
- **`Future<void> updateLeadStatus(String leadId, LeadStatus newStatus)`**
  - *Used by*: `LeadState`, `LeadActionSheets`, `PipelineScreen`
  - *Request*: `PATCH /api/v1/leads/{leadId}/status` (Body: `{"status": "Qualified"}`)
  - *Response*: `200 OK`
- **`Future<void> markLeadAsRead(String leadId)`**
  - *Used by*: `LeadState`
  - *Request*: `POST /api/v1/leads/{leadId}/read`
  - *Response*: `200 OK`
- **`Future<void> addNote(String leadId, String noteText, String author)`**
  - *Used by*: `LeadState`, `LeadActionSheets`
  - *Request*: `POST /api/v1/leads/{leadId}/notes` (Body: `{"text": "...", "author": "..."}`)
  - *Response*: `201 Created`
- **`Future<void> addFollowUp(String leadId, DateTime dueDate, String note)`**
  - *Used by*: `LeadState`, `ScheduleFollowUpSheet`
  - *Request*: `POST /api/v1/leads/{leadId}/followups` (Body: `{"dueDate": "ISO8601", "note": "..."}`)
  - *Response*: `201 Created`
- **`Future<void> updateFollowUp(String leadId, FollowUp updated)`**
  - *Used by*: `LeadState`, `FollowUpsScreen`
  - *Request*: `PUT /api/v1/leads/{leadId}/followups/{updated.id}`
  - *Response*: `200 OK`
- **`Future<void> assignLead(String leadId, String? teamMemberId)`**
  - *Used by*: `LeadState`, `LeadActionSheets`
  - *Request*: `PATCH /api/v1/leads/{leadId}/assign` (Body: `{"assignedTo": "team_1"}`)
  - *Response*: `200 OK`
- **`Future<void> mergeLeads(String keepId, String removeId)`**
  - *Used by*: `LeadState`, `LeadDuplicateWidgets`
  - *Request*: `POST /api/v1/leads/merge` (Body: `{"keepId": "...", "removeId": "..."}`)
  - *Response*: `200 OK`
- **`Future<List<MessageTemplate>> getMessageTemplates()`**
  - *Used by*: `BroadcastMessengerScreen`
  - *Request*: `GET /api/v1/marketing/templates`
  - *Response*: JSON array of message templates.

### B. `NotificationRepository`
- **`Future<List<AppNotificationItem>> getNotifications()`**
  - *Used by*: `LeadState`, `NotificationCenterScreen`
  - *Request*: `GET /api/v1/notifications`
  - *Response*: JSON array of notification items.
- **`Future<void> markAsRead(String notificationId)`**
  - *Used by*: `LeadState`, `NotificationCenterScreen`
  - *Request*: `POST /api/v1/notifications/{notificationId}/read`
  - *Response*: `200 OK`

### C. `AnalyticsRepository`
- **`Future<List<CampaignStats>> getCampaignStats()`**
  - *Used by*: `LeadState`, `RoasCplScreen`
  - *Request*: `GET /api/v1/analytics/campaigns`
  - *Response*: JSON array of campaign performance metrics.
- **`Future<FunnelStats> getFunnelStats({LeadSource? source})`**
  - *Used by*: `LeadState`, `ConversionFunnelScreen`
  - *Request*: `GET /api/v1/analytics/funnel?source={source}`
  - *Response*: `{"impressions": 120000, "clicks": 8350, "leads": 45, "qualified": 18, "won": 6}`
- **`Future<Map<String, int>> getWeeklyTargets()`**
  - *Used by*: `LeadState`, `SalesLeaderboardScreen`
  - *Request*: `GET /api/v1/analytics/targets`
  - *Response*: `{"team_1": 5, "team_2": 4, "team_3": 6, "team_4": 4}`

### D. `TeamRepository`
- **`Future<List<TeamMember>> getTeamMembers()`**
  - *Used by*: `LeadState`, `LeadActionSheets`
  - *Request*: `GET /api/v1/team`
  - *Response*: JSON array of team members.

### E. `VisitRepository`
- **`Future<List<Visit>> getTodaysVisits()`**
  - *Used by*: `VisitPlannerScreen`
  - *Request*: `GET /api/v1/visits/today`
  - *Response*: JSON array of scheduled client visits.

---

## 2. Source-Specific Data Mapping (`LeadSource.sourceDetails`)

Each lead integration source populates `sourceDetails` and core `Lead` properties as follows:

| Source | Core Lead Fields Filled | `sourceDetails` Key-Value Mappings |
| :--- | :--- | :--- |
| **Meta Lead Ads** | `name`, `phone`, `email`, `campaign`, `adSet`, `ad`, `createdAt` | `{'campaign': '...', 'adSet': '...', 'ad': '...', 'formAnswers': {...}, 'leadgenId': '...'}` |
| **IndiaMART** | `name`, `phone`, `email`, `createdAt`, `dealValue` | `{'productEnquired': '...', 'quantity': '...', 'city': '...', 'company': '...', 'enquiryMessage': '...'}` |
| **JustDial** | `name`, `phone`, `email`, `createdAt` | `{'searchedKeyword': '...', 'city': '...', 'area': '...', 'businessCategory': '...'}` |

---

## 3. `LeadMapper.fromLegacyCapturedLead` Specifications

`LeadMapper.fromLegacyCapturedLead` currently provides safe fallbacks for legacy map records. For backend production readiness, it requires:
1. Validating and normalizing E.164 phone numbers (e.g., handling Indian +91 prefixes).
2. Parsing ISO 8601 timestamps with robust fallback to `DateTime.now()` if missing.
3. Extracting UTM parameters (`utm_source`, `utm_medium`, `utm_campaign`) into `sourceDetails`.
4. Sanitizing user input strings against XSS / injection payloads.

---

## 4. Play Store Staged-Rollout Checklist

1. **Flag Activation (`LeadFeatureFlags`)**:
   - Verify `LeadFeatureFlags.showAdvancedLeads` is configured to return `true` internally or via remote config for staging tests.
2. **Version Bump**:
   - Increment `pubspec.yaml` version code (e.g., `1.0.0+4`).
3. **Internal Testing Track (Alpha/Beta)**:
   - Deploy debug/release APK/AAB to Google Play Console Internal Testing track.
   - Run end-to-end smoke tests on leads inbox, filters, pipeline, dashboard, ROAS/CPL, funnel, leaderboard, broadcast, dormant leads, visit planner, reports, and rules.
4. **Staged Rollout Percentage**:
   - Release to 1% of production users on Day 1.
   - Monitor ANRs, crash reports (Firebase/Crashlytics), and backend webhook ingestion rates on Day 2.
   - Scale rollout to 5% $\to$ 20% $\to$ 50% $\to$ 100% over 2 weeks if metrics remain stable.
