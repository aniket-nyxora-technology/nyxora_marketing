// ==========================================
// COMMON & AUTH RESPONSES
// ==========================================

class ApiResponse<T> {
final bool success;
final String? message;
final T? data;
final int? count;
final int? total;

ApiResponse({
required this.success,
this.message,
this.data,
this.count,
this.total,
});

factory ApiResponse.fromJson(
Map<String, dynamic> json,
T Function(dynamic json)? fromJsonT,
) {
return ApiResponse<T>(
success: json['success'] as bool? ?? false,
message: json['message'] as String?,
data: json['data'] != null && fromJsonT != null
? fromJsonT(json['data'])
    : json['data'] as T?,
count: json['count'] as int?,
total: json['total'] as int?,
);
}

Map<String, dynamic> toJson(Object? Function(T value)? toJsonT) {
return {
'success': success,
if (message != null) 'message': message,
if (data != null && toJsonT != null) 'data': toJsonT(data as T),
if (count != null) 'count': count,
if (total != null) 'total': total,
};
}
}

class ErrorResponse {
final bool success;
final String message;

ErrorResponse({required this.success, required this.message});

factory ErrorResponse.fromJson(Map<String, dynamic> json) {
return ErrorResponse(
success: json['success'] as bool? ?? false,
message: json['message'] as String? ?? 'An error occurred',
);
}

Map<String, dynamic> toJson() => {'success': success, 'message': message};
}

class AuditEmployee {
final int id;
final String fullName;
final String employeeId;

AuditEmployee({
required this.id,
required this.fullName,
required this.employeeId,
});

factory AuditEmployee.fromJson(Map<String, dynamic> json) {
return AuditEmployee(
id: json['id'] as int? ?? 0,
fullName: json['fullName'] as String? ?? '',
employeeId: json['employeeId'] as String? ?? '',
);
}

Map<String, dynamic> toJson() => {
'id': id,
'fullName': fullName,
'employeeId': employeeId,
};
}

class User {
final int id;
final String name;
final String email;
final String? role;
final String? portal;

User({
required this.id,
required this.name,
required this.email,
this.role,
this.portal,
});

factory User.fromJson(Map<String, dynamic> json) {
return User(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? json['fullName'] as String? ?? '',
email: json['email'] as String? ?? '',
role: json['role'] as String?,
portal: json['portal'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'email': email,
if (role != null) 'role': role,
if (portal != null) 'portal': portal,
};
}

class AuthResponse {
final bool success;
final String? message;
final String? token;
final bool? rememberMe;
final String? expiresIn;
final User? user;
final bool isFirstLogin;
final bool mustChangePassword;

AuthResponse({
required this.success,
this.message,
this.token,
this.rememberMe,
this.expiresIn,
this.user,
this.isFirstLogin = false,
this.mustChangePassword = false,
});

factory AuthResponse.fromJson(Map<String, dynamic> json) {
final data = json['data'] is Map<String, dynamic>
? json['data'] as Map<String, dynamic>
    : const <String, dynamic>{};
final userJson = json['user'] ?? data['user'];
final user = userJson is Map<String, dynamic>
? userJson
    : const <String, dynamic>{};
bool readFirstLoginFlag(String key) =>
json[key] == true || data[key] == true || user[key] == true;

return AuthResponse(
success: json['success'] as bool? ?? false,
message: json['message'] as String?,
token: (json['token'] ?? data['token']) as String?,
rememberMe: (json['rememberMe'] ?? data['rememberMe']) as bool?,
expiresIn: (json['expiresIn'] ?? data['expiresIn']) as String?,
user: userJson is Map<String, dynamic> ? User.fromJson(userJson) : null,
isFirstLogin:
readFirstLoginFlag('isFirstLogin') ||
readFirstLoginFlag('firstLogin'),
mustChangePassword:
readFirstLoginFlag('mustChangePassword') ||
readFirstLoginFlag('requiresPasswordSetup') ||
readFirstLoginFlag('passwordSetupRequired') ||
readFirstLoginFlag('firstLoginRequired'),
);
}

Map<String, dynamic> toJson() => {
'success': success,
if (message != null) 'message': message,
if (token != null) 'token': token,
if (rememberMe != null) 'rememberMe': rememberMe,
if (expiresIn != null) 'expiresIn': expiresIn,
if (user != null) 'user': user!.toJson(),
'isFirstLogin': isFirstLogin,
'mustChangePassword': mustChangePassword,
};
}

// ==========================================
// MARKETING CAMPAIGN & TYPES & OBJECTIVES
// ==========================================

class MarketingCampaign {
final int id;
final String name;
final String code;
final int? productId;
final String? startDate;
final String? endDate;
final double budget;
final String? targetAudience;
final String? region;
final int? channelId;
final int? ownerId;
final String status;
final int? objectiveId;
final double dailyBudget;
final double actualSpend;
final double expectedRevenue;
final double actualRevenue;
final String? approvalStage;
final String? approvalStatus;
final String? campaignType;
final String? createdAt;
final String? updatedAt;
final int? createdById;
final int? updatedById;
final AuditEmployee? createdBy;
final AuditEmployee? updatedBy;

MarketingCampaign({
required this.id,
required this.name,
required this.code,
this.productId,
this.startDate,
this.endDate,
required this.budget,
this.targetAudience,
this.region,
this.channelId,
this.ownerId,
required this.status,
this.objectiveId,
this.dailyBudget = 0,
this.actualSpend = 0,
this.expectedRevenue = 0,
this.actualRevenue = 0,
this.approvalStage,
this.approvalStatus,
this.campaignType,
this.createdAt,
this.updatedAt,
this.createdById,
this.updatedById,
this.createdBy,
this.updatedBy,
});

factory MarketingCampaign.fromJson(Map<String, dynamic> json) {
return MarketingCampaign(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
code: json['code'] as String? ?? '',
productId: json['productId'] as int?,
startDate: json['startDate'] as String?,
endDate: json['endDate'] as String?,
budget: (json['budget'] as num?)?.toDouble() ?? 0.0,
targetAudience: json['targetAudience'] as String?,
region: json['region'] as String?,
channelId: json['channelId'] as int?,
ownerId: json['ownerId'] as int?,
status: json['status'] as String? ?? 'DRAFT',
objectiveId: json['objectiveId'] as int?,
dailyBudget: (json['dailyBudget'] as num?)?.toDouble() ?? 0.0,
actualSpend: (json['actualSpend'] as num?)?.toDouble() ?? 0.0,
expectedRevenue: (json['expectedRevenue'] as num?)?.toDouble() ?? 0.0,
actualRevenue: (json['actualRevenue'] as num?)?.toDouble() ?? 0.0,
approvalStage: json['approvalStage'] as String?,
approvalStatus: json['approvalStatus'] as String?,
campaignType: json['campaignType'] as String?,
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
createdById: json['createdById'] as int?,
updatedById: json['updatedById'] as int?,
createdBy: json['createdBy'] != null
? AuditEmployee.fromJson(json['createdBy'])
    : null,
updatedBy: json['updatedBy'] != null
? AuditEmployee.fromJson(json['updatedBy'])
    : null,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'code': code,
if (productId != null) 'productId': productId,
if (startDate != null) 'startDate': startDate,
if (endDate != null) 'endDate': endDate,
'budget': budget,
if (targetAudience != null) 'targetAudience': targetAudience,
if (region != null) 'region': region,
if (channelId != null) 'channelId': channelId,
if (ownerId != null) 'ownerId': ownerId,
'status': status,
if (objectiveId != null) 'objectiveId': objectiveId,
'dailyBudget': dailyBudget,
'actualSpend': actualSpend,
'expectedRevenue': expectedRevenue,
'actualRevenue': actualRevenue,
if (approvalStage != null) 'approvalStage': approvalStage,
if (approvalStatus != null) 'approvalStatus': approvalStatus,
if (campaignType != null) 'campaignType': campaignType,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
if (createdById != null) 'createdById': createdById,
if (updatedById != null) 'updatedById': updatedById,
if (createdBy != null) 'createdBy': createdBy!.toJson(),
if (updatedBy != null) 'updatedBy': updatedBy!.toJson(),
};
}

class MarketingCampaignType {
final int id;
final String code;
final String name;
final String category;
final String status;
final String? createdAt;
final String? updatedAt;
final AuditEmployee? createdBy;
final AuditEmployee? updatedBy;

MarketingCampaignType({
required this.id,
required this.code,
required this.name,
required this.category,
required this.status,
this.createdAt,
this.updatedAt,
this.createdBy,
this.updatedBy,
});

factory MarketingCampaignType.fromJson(Map<String, dynamic> json) {
return MarketingCampaignType(
id: json['id'] as int? ?? 0,
code: json['code'] as String? ?? '',
name: json['name'] as String? ?? '',
category: json['category'] as String? ?? 'PAID',
status: json['status'] as String? ?? 'ACTIVE',
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
createdBy: json['createdBy'] != null
? AuditEmployee.fromJson(json['createdBy'])
    : null,
updatedBy: json['updatedBy'] != null
? AuditEmployee.fromJson(json['updatedBy'])
    : null,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'code': code,
'name': name,
'category': category,
'status': status,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
if (createdBy != null) 'createdBy': createdBy!.toJson(),
if (updatedBy != null) 'updatedBy': updatedBy!.toJson(),
};
}

class MarketingObjective {
final int id;
final String name;
final String status;
final String createdAt;
final String updatedAt;
final AuditEmployee? createdBy;
final AuditEmployee? updatedBy;

MarketingObjective({
required this.id,
required this.name,
required this.status,
required this.createdAt,
required this.updatedAt,
this.createdBy,
this.updatedBy,
});

factory MarketingObjective.fromJson(Map<String, dynamic> json) {
return MarketingObjective(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
status: json['status'] as String? ?? 'ACTIVE',
createdAt: json['createdAt'] as String? ?? '',
updatedAt: json['updatedAt'] as String? ?? '',
createdBy: json['createdBy'] != null
? AuditEmployee.fromJson(json['createdBy'])
    : null,
updatedBy: json['updatedBy'] != null
? AuditEmployee.fromJson(json['updatedBy'])
    : null,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'status': status,
'createdAt': createdAt,
'updatedAt': updatedAt,
if (createdBy != null) 'createdBy': createdBy!.toJson(),
if (updatedBy != null) 'updatedBy': updatedBy!.toJson(),
};
}

// ==========================================
// LEADS & CAPTURE FORMS
// ==========================================

class MarketingCapturedLead {
final int id;
final String name;
final String? company;
final String? phone;
final String? email;
final String? status;
final String? progress;
final String? source;
final String? priority;
final String? expectedValue;
final String? followUpDate;
final String? followUpNotes;
final List<String> tags;
final int? createdById;
final int? updatedById;
final String createdAt;
final String updatedAt;
final AuditEmployee? createdBy;
final AuditEmployee? updatedBy;
final int? captureFormId;
final int? marketingCampaignId;

MarketingCapturedLead({
required this.id,
required this.name,
this.company,
this.phone,
this.email,
this.status,
this.progress,
this.source,
this.priority,
this.expectedValue,
this.followUpDate,
this.followUpNotes,
this.tags = const [],
this.createdById,
this.updatedById,
required this.createdAt,
required this.updatedAt,
this.createdBy,
this.updatedBy,
this.captureFormId,
this.marketingCampaignId,
});

factory MarketingCapturedLead.fromJson(Map<String, dynamic> json) {
return MarketingCapturedLead(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
company: json['company'] as String?,
phone: json['phone'] as String?,
email: json['email'] as String?,
status: json['status'] as String?,
progress: json['progress'] as String?,
source: json['source'] as String?,
priority: json['priority'] as String?,
expectedValue: json['expectedValue'] as String?,
followUpDate: json['followUpDate'] as String?,
followUpNotes: json['followUpNotes'] as String?,
tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? [],
createdById: json['createdById'] as int?,
updatedById: json['updatedById'] as int?,
createdAt: json['createdAt'] as String? ?? '',
updatedAt: json['updatedAt'] as String? ?? '',
createdBy: json['createdBy'] != null
? AuditEmployee.fromJson(json['createdBy'])
    : null,
updatedBy: json['updatedBy'] != null
? AuditEmployee.fromJson(json['updatedBy'])
    : null,
captureFormId: json['captureFormId'] as int?,
marketingCampaignId: json['marketingCampaignId'] as int?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
if (company != null) 'company': company,
if (phone != null) 'phone': phone,
if (email != null) 'email': email,
if (status != null) 'status': status,
if (progress != null) 'progress': progress,
if (source != null) 'source': source,
if (priority != null) 'priority': priority,
if (expectedValue != null) 'expectedValue': expectedValue,
if (followUpDate != null) 'followUpDate': followUpDate,
if (followUpNotes != null) 'followUpNotes': followUpNotes,
'tags': tags,
if (createdById != null) 'createdById': createdById,
if (updatedById != null) 'updatedById': updatedById,
'createdAt': createdAt,
'updatedAt': updatedAt,
if (createdBy != null) 'createdBy': createdBy!.toJson(),
if (updatedBy != null) 'updatedBy': updatedBy!.toJson(),
if (captureFormId != null) 'captureFormId': captureFormId,
if (marketingCampaignId != null) 'marketingCampaignId': marketingCampaignId,
};
}

class FormFieldItem {
final String id;
final String label;
final String type;
final bool required;

FormFieldItem({
required this.id,
required this.label,
required this.type,
required this.required,
});

factory FormFieldItem.fromJson(Map<String, dynamic> json) {
return FormFieldItem(
id: json['id'] as String? ?? '',
label: json['label'] as String? ?? '',
type: json['type'] as String? ?? 'text',
required: json['required'] as bool? ?? false,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'label': label,
'type': type,
'required': required,
};
}

class MarketingLeadCaptureForm {
final int id;
final String name;
final String slug;
final String? status;
final List<FormFieldItem> fields;
final String createdAt;
final String updatedAt;
final int? createdById;
final int? updatedById;
final AuditEmployee? createdBy;
final AuditEmployee? updatedBy;

MarketingLeadCaptureForm({
required this.id,
required this.name,
required this.slug,
this.status,
this.fields = const [],
required this.createdAt,
required this.updatedAt,
this.createdById,
this.updatedById,
this.createdBy,
this.updatedBy,
});

factory MarketingLeadCaptureForm.fromJson(Map<String, dynamic> json) {
return MarketingLeadCaptureForm(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
slug: json['slug'] as String? ?? '',
status: json['status'] as String?,
fields:
(json['fields'] as List?)
    ?.map((e) => FormFieldItem.fromJson(e as Map<String, dynamic>))
    .toList() ??
[],
createdAt: json['createdAt'] as String? ?? '',
updatedAt: json['updatedAt'] as String? ?? '',
createdById: json['createdById'] as int?,
updatedById: json['updatedById'] as int?,
createdBy: json['createdBy'] != null
? AuditEmployee.fromJson(json['createdBy'])
    : null,
updatedBy: json['updatedBy'] != null
? AuditEmployee.fromJson(json['updatedBy'])
    : null,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'slug': slug,
if (status != null) 'status': status,
'fields': fields.map((e) => e.toJson()).toList(),
'createdAt': createdAt,
'updatedAt': updatedAt,
if (createdById != null) 'createdById': createdById,
if (updatedById != null) 'updatedById': updatedById,
if (createdBy != null) 'createdBy': createdBy!.toJson(),
if (updatedBy != null) 'updatedBy': updatedBy!.toJson(),
};
}

// ==========================================
// CONTENT STUDIO & MEDIA
// ==========================================

class MarketingStudioContent {
final String id;
final String title;
final String status;
final List<String> targetPlatforms;
final String? mediaName;
final String? mediaSize;
final String? mediaType;
final String? mediaUrl;
final String? location;
final String? capturedBy;
final String? captureDate;
final String? deviceOrCamera;
final String? hook;
final String? creator;
final String? audioTrack;
final int? durationSeconds;
final String? format;
final String? director;
final int? durationMinutes;
final String? publishedAt;
final String? caption;
final String? hashtags;
final String? description;
final String? thumbnailUrl;
final String? notes;
final String createdAt;
final String updatedAt;
final int? createdById;
final int? updatedById;
final AuditEmployee? createdBy;
final AuditEmployee? updatedBy;

MarketingStudioContent({
required this.id,
required this.title,
this.status = 'DRAFT',
this.targetPlatforms = const [],
this.mediaName,
this.mediaSize,
this.mediaType,
this.mediaUrl,
this.location,
this.capturedBy,
this.captureDate,
this.deviceOrCamera,
this.hook,
this.creator,
this.audioTrack,
this.durationSeconds,
this.format,
this.director,
this.durationMinutes,
this.publishedAt,
this.caption,
this.hashtags,
this.description,
this.thumbnailUrl,
this.notes,
required this.createdAt,
required this.updatedAt,
this.createdById,
this.updatedById,
this.createdBy,
this.updatedBy,
});

factory MarketingStudioContent.fromJson(Map<String, dynamic> json) {
return MarketingStudioContent(
id: (json['id'] ?? '').toString(),
title: json['title'] as String? ?? '',
status: json['status'] as String? ?? 'DRAFT',
targetPlatforms:
(json['targetPlatforms'] as List?)
    ?.map((e) => e.toString())
    .toList() ??
[],
mediaName: json['mediaName'] as String?,
mediaSize: json['mediaSize'] as String?,
mediaType: json['mediaType'] as String?,
mediaUrl: json['mediaUrl'] as String?,
location: json['location'] as String?,
capturedBy: json['capturedBy'] as String?,
captureDate: json['captureDate'] as String?,
deviceOrCamera: json['deviceOrCamera'] as String?,
hook: json['hook'] as String?,
creator: json['creator'] as String?,
audioTrack: json['audioTrack'] as String?,
durationSeconds: json['durationSeconds'] as int?,
format: json['format'] as String?,
director: json['director'] as String?,
durationMinutes: json['durationMinutes'] as int?,
publishedAt: json['publishedAt'] as String?,
caption: json['caption'] as String?,
hashtags: json['hashtags'] as String?,
description: json['description'] as String?,
thumbnailUrl: json['thumbnailUrl'] as String?,
notes: json['notes'] as String?,
createdAt: json['createdAt'] as String? ?? '',
updatedAt: json['updatedAt'] as String? ?? '',
createdById: json['createdById'] as int?,
updatedById: json['updatedById'] as int?,
createdBy: json['createdBy'] != null
? AuditEmployee.fromJson(json['createdBy'])
    : null,
updatedBy: json['updatedBy'] != null
? AuditEmployee.fromJson(json['updatedBy'])
    : null,
);
}

Map<String, dynamic> toJson() => {
if (id.isNotEmpty) 'id': id,
'title': title,
'status': status,
'targetPlatforms': targetPlatforms,
if (mediaName != null) 'mediaName': mediaName,
if (mediaSize != null) 'mediaSize': mediaSize,
if (mediaType != null) 'mediaType': mediaType,
if (mediaUrl != null) 'mediaUrl': mediaUrl,
if (location != null) 'location': location,
if (capturedBy != null) 'capturedBy': capturedBy,
if (captureDate != null) 'captureDate': captureDate,
if (deviceOrCamera != null) 'deviceOrCamera': deviceOrCamera,
if (hook != null) 'hook': hook,
if (creator != null) 'creator': creator,
if (audioTrack != null) 'audioTrack': audioTrack,
if (durationSeconds != null) 'durationSeconds': durationSeconds,
if (format != null) 'format': format,
if (director != null) 'director': director,
if (durationMinutes != null) 'durationMinutes': durationMinutes,
if (publishedAt != null) 'publishedAt': publishedAt,
if (caption != null) 'caption': caption,
if (hashtags != null) 'hashtags': hashtags,
if (description != null) 'description': description,
if (thumbnailUrl != null) 'thumbnailUrl': thumbnailUrl,
if (notes != null) 'notes': notes,
'createdAt': createdAt,
'updatedAt': updatedAt,
if (createdById != null) 'createdById': createdById,
if (updatedById != null) 'updatedById': updatedById,
if (createdBy != null) 'createdBy': createdBy!.toJson(),
if (updatedBy != null) 'updatedBy': updatedBy!.toJson(),
};
}

// ==========================================
// VISITS & FIELD MARKETING
// ==========================================

class FieldVisit {
final String id;
final String clientName;
final String location;
final String? contactPerson;
final String? purpose;
final String? scheduledDate;
final String status; // PENDING, SUBMITTED, VERIFIED
final String? outcomeNotes;
final String? verifiedLocation;

FieldVisit({
required this.id,
required this.clientName,
required this.location,
this.contactPerson,
this.purpose,
this.scheduledDate,
this.status = 'PENDING',
this.outcomeNotes,
this.verifiedLocation,
});

factory FieldVisit.fromJson(Map<String, dynamic> json) {
return FieldVisit(
id: (json['id'] ?? json['_id'] ?? '').toString(),
clientName: json['clientName'] as String? ?? '',
location: json['location'] as String? ?? '',
contactPerson: json['contactPerson'] as String?,
purpose: json['purpose'] as String?,
scheduledDate: json['scheduledDate'] as String?,
status: json['status'] as String? ?? 'PENDING',
outcomeNotes: json['outcomeNotes'] as String?,
verifiedLocation: json['verifiedLocation'] as String?,
);
}

Map<String, dynamic> toJson() => {
if (id.isNotEmpty) 'id': id,
'clientName': clientName,
'location': location,
if (contactPerson != null) 'contactPerson': contactPerson,
if (purpose != null) 'purpose': purpose,
if (scheduledDate != null) 'scheduledDate': scheduledDate,
'status': status,
if (outcomeNotes != null) 'outcomeNotes': outcomeNotes,
if (verifiedLocation != null) 'verifiedLocation': verifiedLocation,
};
}

// ==========================================
// CHANNELS, PLATFORMS, ACCOUNTS, SOURCES
// ==========================================

class MarketingChannel {
final int id;
final String name;
final String status;
final int accountId;
final int platformId;
final String? link;
final String? createdAt;
final String? updatedAt;
final AuditEmployee? createdBy;
final AuditEmployee? updatedBy;

MarketingChannel({
required this.id,
required this.name,
required this.status,
required this.accountId,
required this.platformId,
this.link,
this.createdAt,
this.updatedAt,
this.createdBy,
this.updatedBy,
});

factory MarketingChannel.fromJson(Map<String, dynamic> json) {
return MarketingChannel(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
status: json['status'] as String? ?? 'ACTIVE',
accountId: json['accountId'] as int? ?? 0,
platformId: json['platformId'] as int? ?? 0,
link: json['link'] as String?,
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
createdBy: json['createdBy'] != null
? AuditEmployee.fromJson(json['createdBy'])
    : null,
updatedBy: json['updatedBy'] != null
? AuditEmployee.fromJson(json['updatedBy'])
    : null,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'status': status,
'accountId': accountId,
'platformId': platformId,
if (link != null) 'link': link,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
if (createdBy != null) 'createdBy': createdBy!.toJson(),
if (updatedBy != null) 'updatedBy': updatedBy!.toJson(),
};
}

class MarketingAccount {
final int id;
final String name;
final String status;
final String? externalAccountId;
final int? platformId;
final String currency;
final String? connectedUser;
final String? lastSync;
final String? integrationType;
final String? createdAt;
final String? updatedAt;

MarketingAccount({
required this.id,
required this.name,
required this.status,
this.externalAccountId,
this.platformId,
this.currency = 'INR',
this.connectedUser,
this.lastSync,
this.integrationType,
this.createdAt,
this.updatedAt,
});

factory MarketingAccount.fromJson(Map<String, dynamic> json) {
return MarketingAccount(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
status: json['status'] as String? ?? 'CONNECTED',
externalAccountId: json['externalAccountId'] as String?,
platformId: json['platformId'] as int?,
currency: json['currency'] as String? ?? 'INR',
connectedUser: json['connectedUser'] as String?,
lastSync: json['lastSync'] as String?,
integrationType: json['integrationType'] as String?,
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'status': status,
if (externalAccountId != null) 'externalAccountId': externalAccountId,
if (platformId != null) 'platformId': platformId,
'currency': currency,
if (connectedUser != null) 'connectedUser': connectedUser,
if (lastSync != null) 'lastSync': lastSync,
if (integrationType != null) 'integrationType': integrationType,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
};
}

class MarketingPlatform {
final int id;
final String name;
final String status;
final String? createdAt;
final String? updatedAt;

MarketingPlatform({
required this.id,
required this.name,
required this.status,
this.createdAt,
this.updatedAt,
});

factory MarketingPlatform.fromJson(Map<String, dynamic> json) {
return MarketingPlatform(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
status: json['status'] as String? ?? 'ACTIVE',
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'status': status,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
};
}

class MarketingLeadSource {
final int id;
final String name;
final String status;
final String? createdAt;
final String? updatedAt;

MarketingLeadSource({
required this.id,
required this.name,
required this.status,
this.createdAt,
this.updatedAt,
});

factory MarketingLeadSource.fromJson(Map<String, dynamic> json) {
return MarketingLeadSource(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
status: json['status'] as String? ?? 'ACTIVE',
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'status': status,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
};
}

// ==========================================
// PROJECTS & LANDING PAGES
// ==========================================

class MarketingProject {
final int id;
final String projectName;
final String? description;
final double? price;
final bool locked;
final String? category;
final int? estimatedHours;
final bool active;
final String createdAt;
final String updatedAt;

MarketingProject({
required this.id,
required this.projectName,
this.description,
this.price,
this.locked = false,
this.category,
this.estimatedHours,
this.active = true,
required this.createdAt,
required this.updatedAt,
});

factory MarketingProject.fromJson(Map<String, dynamic> json) {
return MarketingProject(
id: json['id'] as int? ?? 0,
projectName: json['projectName'] as String? ?? '',
description: json['description'] as String?,
price: (json['price'] as num?)?.toDouble(),
locked: json['locked'] as bool? ?? false,
category: json['category'] as String?,
estimatedHours: json['estimatedHours'] as int?,
active: json['active'] as bool? ?? true,
createdAt: json['createdAt'] as String? ?? '',
updatedAt: json['updatedAt'] as String? ?? '',
);
}

Map<String, dynamic> toJson() => {
'id': id,
'projectName': projectName,
if (description != null) 'description': description,
if (price != null) 'price': price,
'locked': locked,
if (category != null) 'category': category,
if (estimatedHours != null) 'estimatedHours': estimatedHours,
'active': active,
'createdAt': createdAt,
'updatedAt': updatedAt,
};
}

class MarketingLandingPage {
final int id;
final String name;
final String slug;
final int? campaignId;
final int? productId;
final int? formId;
final String? cta;
final String status;
final String createdAt;
final String updatedAt;

MarketingLandingPage({
required this.id,
required this.name,
required this.slug,
this.campaignId,
this.productId,
this.formId,
this.cta,
required this.status,
required this.createdAt,
required this.updatedAt,
});

factory MarketingLandingPage.fromJson(Map<String, dynamic> json) {
return MarketingLandingPage(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
slug: json['slug'] as String? ?? '',
campaignId: json['campaignId'] as int?,
productId: json['productId'] as int?,
formId: json['formId'] as int?,
cta: json['cta'] as String?,
status: json['status'] as String? ?? 'DRAFT',
createdAt: json['createdAt'] as String? ?? '',
updatedAt: json['updatedAt'] as String? ?? '',
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'slug': slug,
if (campaignId != null) 'campaignId': campaignId,
if (productId != null) 'productId': productId,
if (formId != null) 'formId': formId,
if (cta != null) 'cta': cta,
'status': status,
'createdAt': createdAt,
'updatedAt': updatedAt,
};
}

// ==========================================
// TASKS, HELPDESK & ASSETS
// ==========================================

class MarketingTask {
final int id;
final String title;
final String? description;
final String status; // TODO, IN_PROGRESS, COMPLETED
final String? priority; // LOW, MEDIUM, HIGH
final String? dueDate;
final String? completedAt;
final String? updatedAt;

MarketingTask({
required this.id,
required this.title,
this.description,
this.status = 'TODO',
this.priority = 'MEDIUM',
this.dueDate,
this.completedAt,
this.updatedAt,
});

factory MarketingTask.fromJson(Map<String, dynamic> json) {
return MarketingTask(
id: json['id'] as int? ?? json['taskId'] as int? ?? 0,
title: json['title'] as String? ?? '',
description: json['description'] as String?,
status: json['status'] as String? ?? 'TODO',
priority: json['priority'] as String? ?? 'MEDIUM',
dueDate: json['dueDate'] as String?,
completedAt: json['completedAt'] as String?,
updatedAt: json['updatedAt'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'title': title,
if (description != null) 'description': description,
'status': status,
if (priority != null) 'priority': priority,
if (dueDate != null) 'dueDate': dueDate,
if (completedAt != null) 'completedAt': completedAt,
if (updatedAt != null) 'updatedAt': updatedAt,
};
}

class HelpDeskTicket {
final int? id;
final String subject;
final String description;
final String category;
final String priority;

HelpDeskTicket({
this.id,
required this.subject,
required this.description,
this.category = 'General',
this.priority = 'MEDIUM',
});

factory HelpDeskTicket.fromJson(Map<String, dynamic> json) {
return HelpDeskTicket(
id: json['id'] as int?,
subject: json['subject'] as String? ?? '',
description: json['description'] as String? ?? '',
category: json['category'] as String? ?? 'General',
priority: json['priority'] as String? ?? 'MEDIUM',
);
}

Map<String, dynamic> toJson() => {
if (id != null) 'id': id,
'subject': subject,
'description': description,
'category': category,
'priority': priority,
};
}

// ==========================================
// START OF DAY & END OF DAY
// ==========================================

class StartOfDayTask {
final int? id;
final String workDate;
final String title;
final String? description;
final String priority;
final String status;

StartOfDayTask({
this.id,
required this.workDate,
required this.title,
this.description,
this.priority = 'MEDIUM',
this.status = 'TODO',
});

factory StartOfDayTask.fromJson(Map<String, dynamic> json) {
return StartOfDayTask(
id: json['id'] as int?,
workDate: json['workDate'] as String? ?? '',
title: json['title'] as String? ?? '',
description: json['description'] as String?,
priority: json['priority'] as String? ?? 'MEDIUM',
status: json['status'] as String? ?? 'TODO',
);
}

Map<String, dynamic> toJson() => {
if (id != null) 'id': id,
'workDate': workDate,
'title': title,
if (description != null) 'description': description,
'priority': priority,
'status': status,
};
}

class EndOfDayReport {
final String workDate;
final String report;
final String? blockers;

EndOfDayReport({required this.workDate, required this.report, this.blockers});

factory EndOfDayReport.fromJson(Map<String, dynamic> json) {
return EndOfDayReport(
workDate: json['workDate'] as String? ?? '',
report: json['report'] as String? ?? '',
blockers: json['blockers'] as String?,
);
}

Map<String, dynamic> toJson() => {
'workDate': workDate,
'report': report,
if (blockers != null) 'blockers': blockers,
};
}

// ==========================================
// ADS & AD SETS
// ==========================================

class MarketingAdSet {
final int id;
final int campaignId;
final String name;
final String status;
final double budget;
final double actualSpend;

MarketingAdSet({
required this.id,
required this.campaignId,
required this.name,
this.status = 'ACTIVE',
this.budget = 0,
this.actualSpend = 0,
});

factory MarketingAdSet.fromJson(Map<String, dynamic> json) {
return MarketingAdSet(
id: json['id'] as int? ?? 0,
campaignId: json['campaignId'] as int? ?? 0,
name: json['name'] as String? ?? '',
status: json['status'] as String? ?? 'ACTIVE',
budget: (json['budget'] as num?)?.toDouble() ?? 0.0,
actualSpend: (json['actualSpend'] as num?)?.toDouble() ?? 0.0,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'campaignId': campaignId,
'name': name,
'status': status,
'budget': budget,
'actualSpend': actualSpend,
};
}

class MarketingAd {
final int id;
final int adSetId;
final String name;
final String status;
final String? creativeUrl;
final double spend;
final int impressions;
final int clicks;
final int leads;
final int conversions;
final double revenue;

MarketingAd({
required this.id,
required this.adSetId,
required this.name,
this.status = 'ACTIVE',
this.creativeUrl,
this.spend = 0,
this.impressions = 0,
this.clicks = 0,
this.leads = 0,
this.conversions = 0,
this.revenue = 0,
});

factory MarketingAd.fromJson(Map<String, dynamic> json) {
return MarketingAd(
id: json['id'] as int? ?? 0,
adSetId: json['adSetId'] as int? ?? 0,
name: json['name'] as String? ?? '',
status: json['status'] as String? ?? 'ACTIVE',
creativeUrl: json['creativeUrl'] as String?,
spend: (json['spend'] as num?)?.toDouble() ?? 0.0,
impressions: json['impressions'] as int? ?? 0,
clicks: json['clicks'] as int? ?? 0,
leads: json['leads'] as int? ?? 0,
conversions: json['conversions'] as int? ?? 0,
revenue: (json['revenue'] as num?)?.toDouble() ?? 0.0,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'adSetId': adSetId,
'name': name,
'status': status,
if (creativeUrl != null) 'creativeUrl': creativeUrl,
'spend': spend,
'impressions': impressions,
'clicks': clicks,
'leads': leads,
'conversions': conversions,
'revenue': revenue,
};
}

// ==========================================
// EMAIL MARKETING MODELS
// ==========================================

class MarketingEmailCampaign {
final int id;
final String name;
final String audience;
final String template;
final String subject;
final String sender;
final String? scheduledAt;
final String status;
final int? providerId;
final String? createdAt;
final String? updatedAt;

MarketingEmailCampaign({
required this.id,
required this.name,
required this.audience,
required this.template,
required this.subject,
required this.sender,
this.scheduledAt,
this.status = 'DRAFT',
this.providerId,
this.createdAt,
this.updatedAt,
});

factory MarketingEmailCampaign.fromJson(Map<String, dynamic> json) {
return MarketingEmailCampaign(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
audience: json['audience'] as String? ?? '',
template: json['template'] as String? ?? '',
subject: json['subject'] as String? ?? '',
sender: json['sender'] as String? ?? '',
scheduledAt: json['scheduledAt'] as String?,
status: json['status'] as String? ?? 'DRAFT',
providerId: json['providerId'] as int?,
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'audience': audience,
'template': template,
'subject': subject,
'sender': sender,
if (scheduledAt != null) 'scheduledAt': scheduledAt,
'status': status,
if (providerId != null) 'providerId': providerId,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
};
}

class MarketingEmailProvider {
final int id;
final String name;
final int accountId;
final String host;
final int port;
final bool secure;
final String username;
final String fromEmail;
final bool active;
final String? createdAt;
final String? updatedAt;

MarketingEmailProvider({
required this.id,
required this.name,
required this.accountId,
required this.host,
this.port = 587,
this.secure = false,
required this.username,
required this.fromEmail,
this.active = true,
this.createdAt,
this.updatedAt,
});

factory MarketingEmailProvider.fromJson(Map<String, dynamic> json) {
return MarketingEmailProvider(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
accountId: json['accountId'] as int? ?? 0,
host: json['host'] as String? ?? '',
port: json['port'] as int? ?? 587,
secure: json['secure'] as bool? ?? false,
username: json['username'] as String? ?? '',
fromEmail: json['fromEmail'] as String? ?? '',
active: json['active'] as bool? ?? true,
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'accountId': accountId,
'host': host,
'port': port,
'secure': secure,
'username': username,
'fromEmail': fromEmail,
'active': active,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
};
}

class MarketingEmailAudience {
final int id;
final String name;
final String? description;
final bool active;
final int? providerId;
final String? createdAt;
final String? updatedAt;

MarketingEmailAudience({
required this.id,
required this.name,
this.description,
this.active = true,
this.providerId,
this.createdAt,
this.updatedAt,
});

factory MarketingEmailAudience.fromJson(Map<String, dynamic> json) {
return MarketingEmailAudience(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
description: json['description'] as String?,
active: json['active'] as bool? ?? true,
providerId: json['providerId'] as int?,
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
if (description != null) 'description': description,
'active': active,
if (providerId != null) 'providerId': providerId,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
};
}

class MarketingEmailTemplate {
final int id;
final String name;
final String? description;
final String? body;
final bool active;
final int? providerId;
final String? createdAt;
final String? updatedAt;

MarketingEmailTemplate({
required this.id,
required this.name,
this.description,
this.body,
this.active = true,
this.providerId,
this.createdAt,
this.updatedAt,
});

factory MarketingEmailTemplate.fromJson(Map<String, dynamic> json) {
return MarketingEmailTemplate(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
description: json['description'] as String?,
body: json['body'] as String?,
active: json['active'] as bool? ?? true,
providerId: json['providerId'] as int?,
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
if (description != null) 'description': description,
if (body != null) 'body': body,
'active': active,
if (providerId != null) 'providerId': providerId,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
};
}

// ==========================================
// WHATSAPP MARKETING MODELS
// ==========================================

class MarketingWhatsAppCampaign {
final int id;
final String name;
final int templateId;
final int? providerId;
final String sender;
final String status;
final int sent;
final int delivered;
final int failed;
final String? createdAt;
final String? updatedAt;

MarketingWhatsAppCampaign({
required this.id,
required this.name,
required this.templateId,
this.providerId,
required this.sender,
this.status = 'DRAFT',
this.sent = 0,
this.delivered = 0,
this.failed = 0,
this.createdAt,
this.updatedAt,
});

factory MarketingWhatsAppCampaign.fromJson(Map<String, dynamic> json) {
return MarketingWhatsAppCampaign(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
templateId: json['templateId'] as int? ?? 0,
providerId: json['providerId'] as int?,
sender: json['sender'] as String? ?? '',
status: json['status'] as String? ?? 'DRAFT',
sent: json['sent'] as int? ?? 0,
delivered: json['delivered'] as int? ?? 0,
failed: json['failed'] as int? ?? 0,
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'templateId': templateId,
if (providerId != null) 'providerId': providerId,
'sender': sender,
'status': status,
'sent': sent,
'delivered': delivered,
'failed': failed,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
};
}

class MarketingWhatsAppProvider {
final int id;
final String name;
final int accountId;
final String phoneNumberId;
final String? graphUrl;
final bool active;
final String? createdAt;
final String? updatedAt;

MarketingWhatsAppProvider({
required this.id,
required this.name,
required this.accountId,
required this.phoneNumberId,
this.graphUrl,
this.active = true,
this.createdAt,
this.updatedAt,
});

factory MarketingWhatsAppProvider.fromJson(Map<String, dynamic> json) {
return MarketingWhatsAppProvider(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
accountId: json['accountId'] as int? ?? 0,
phoneNumberId: json['phoneNumberId'] as String? ?? '',
graphUrl: json['graphUrl'] as String?,
active: json['active'] as bool? ?? true,
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'accountId': accountId,
'phoneNumberId': phoneNumberId,
if (graphUrl != null) 'graphUrl': graphUrl,
'active': active,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
};
}

class MarketingWhatsAppTemplate {
final int id;
final String name;
final String category;
final String? providerName;
final String language;
final String body;
final bool approved;
final bool active;
final int? providerId;
final String? createdAt;
final String? updatedAt;

MarketingWhatsAppTemplate({
required this.id,
required this.name,
required this.category,
this.providerName,
this.language = 'en_US',
required this.body,
this.approved = true,
this.active = true,
this.providerId,
this.createdAt,
this.updatedAt,
});

factory MarketingWhatsAppTemplate.fromJson(Map<String, dynamic> json) {
return MarketingWhatsAppTemplate(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
category: json['category'] as String? ?? 'PROMOTIONS',
providerName: json['providerName'] as String?,
language: json['language'] as String? ?? 'en_US',
body: json['body'] as String? ?? '',
approved: json['approved'] as bool? ?? true,
active: json['active'] as bool? ?? true,
providerId: json['providerId'] as int?,
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'category': category,
if (providerName != null) 'providerName': providerName,
'language': language,
'body': body,
'approved': approved,
'active': active,
if (providerId != null) 'providerId': providerId,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
};
}

// ==========================================
// SMS MARKETING MODELS
// ==========================================

class MarketingSmsCampaign {
final int id;
final String name;
final int audienceId;
final int templateId;
final int? providerId;
final String? scheduledAt;
final String status;
final int sent;
final int delivered;
final int failed;
final int converted;
final String? createdAt;
final String? updatedAt;

MarketingSmsCampaign({
required this.id,
required this.name,
required this.audienceId,
required this.templateId,
this.providerId,
this.scheduledAt,
this.status = 'DRAFT',
this.sent = 0,
this.delivered = 0,
this.failed = 0,
this.converted = 0,
this.createdAt,
this.updatedAt,
});

factory MarketingSmsCampaign.fromJson(Map<String, dynamic> json) {
return MarketingSmsCampaign(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
audienceId: json['audienceId'] as int? ?? 0,
templateId: json['templateId'] as int? ?? 0,
providerId: json['providerId'] as int?,
scheduledAt: json['scheduledAt'] as String?,
status: json['status'] as String? ?? 'DRAFT',
sent: json['sent'] as int? ?? 0,
delivered: json['delivered'] as int? ?? 0,
failed: json['failed'] as int? ?? 0,
converted: json['converted'] as int? ?? 0,
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'audienceId': audienceId,
'templateId': templateId,
if (providerId != null) 'providerId': providerId,
if (scheduledAt != null) 'scheduledAt': scheduledAt,
'status': status,
'sent': sent,
'delivered': delivered,
'failed': failed,
'converted': converted,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
};
}

class MarketingSmsProvider {
final int id;
final String name;
final int accountId;
final String sender;
final bool active;
final String? createdAt;
final String? updatedAt;

MarketingSmsProvider({
required this.id,
required this.name,
required this.accountId,
required this.sender,
this.active = true,
this.createdAt,
this.updatedAt,
});

factory MarketingSmsProvider.fromJson(Map<String, dynamic> json) {
return MarketingSmsProvider(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
accountId: json['accountId'] as int? ?? 0,
sender: json['sender'] as String? ?? '',
active: json['active'] as bool? ?? true,
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'accountId': accountId,
'sender': sender,
'active': active,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
};
}

class MarketingSmsAudience {
final int id;
final String name;
final List<String> recipients;
final bool active;
final int? providerId;
final String? createdAt;
final String? updatedAt;

MarketingSmsAudience({
required this.id,
required this.name,
this.recipients = const [],
this.active = true,
this.providerId,
this.createdAt,
this.updatedAt,
});

factory MarketingSmsAudience.fromJson(Map<String, dynamic> json) {
return MarketingSmsAudience(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
recipients: (json['recipients'] as List?)?.map((e) => e.toString()).toList() ?? [],
active: json['active'] as bool? ?? true,
providerId: json['providerId'] as int?,
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'recipients': recipients,
'active': active,
if (providerId != null) 'providerId': providerId,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
};
}

class MarketingSmsTemplate {
final int id;
final String name;
final String body;
final bool active;
final int? providerId;
final String? createdAt;
final String? updatedAt;

MarketingSmsTemplate({
required this.id,
required this.name,
required this.body,
this.active = true,
this.providerId,
this.createdAt,
this.updatedAt,
});

factory MarketingSmsTemplate.fromJson(Map<String, dynamic> json) {
return MarketingSmsTemplate(
id: json['id'] as int? ?? 0,
name: json['name'] as String? ?? '',
body: json['body'] as String? ?? '',
active: json['active'] as bool? ?? true,
providerId: json['providerId'] as int?,
createdAt: json['createdAt'] as String?,
updatedAt: json['updatedAt'] as String?,
);
}

Map<String, dynamic> toJson() => {
'id': id,
'name': name,
'body': body,
'active': active,
if (providerId != null) 'providerId': providerId,
if (createdAt != null) 'createdAt': createdAt,
if (updatedAt != null) 'updatedAt': updatedAt,
};
}


