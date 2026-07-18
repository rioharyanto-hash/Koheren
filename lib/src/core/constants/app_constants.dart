/// Application-wide constants
library;

abstract class AppConstants {
  // Database names
  static const String localDbName = 'pest_control.db';

  // Table names (Supabase)
  static const String surveysTable = 'surveys';
  static const String surveyFloorsTable = 'survey_floors';
  static const String surveyChecklistTable = 'survey_checklist';

  static const String customersTable = 'customers';
  static const String customerLocationsTable = 'customer_locations';
  static const String quotationsTable = 'quotations';
  static const String spksTable = 'spks';

  // Survey status
  static const String statusPending = 'pending';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';

  // Building types
  static const String buildingResidential = 'residential';
  static const String buildingCommercial = 'commercial';
  static const String buildingIndustrial = 'industrial';

  // Infestation levels
  static const String infestationNone = 'none';
  static const String infestationLow = 'low';
  static const String infestationMedium = 'medium';
  static const String infestationHigh = 'high';
  static const String infestationSevere = 'severe';

  // Checklist categories
  static const String categorySanitation = 'sanitation';
  static const String categoryStructural = 'structural';
  static const String categoryEnvironment = 'environment';

  // Severity levels
  static const String severityOk = 'ok';
  static const String severityWarning = 'warning';
  static const String severityCritical = 'critical';
}
