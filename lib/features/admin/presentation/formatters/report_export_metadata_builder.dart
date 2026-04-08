import '../../../../features/reports/domain/entities/report_export_document.dart';

class ReportExportMetadataBuilder {
  const ReportExportMetadataBuilder();

  List<ReportExportMetadataEntry> build({
    required String reportId,
    required String schemaVersion,
    required String workspace,
    required String mode,
    required String selectedEntity,
    required DateTime periodStart,
    required DateTime periodEnd,
    required String timezone,
    required DateTime generatedAt,
    required String generatedBy,
    required String filtersApplied,
    required int rowCount,
    required bool isDatasetComplete,
    required String disclaimer,
  }) {
    return [
      ReportExportMetadataEntry(label: 'reportId', value: reportId),
      ReportExportMetadataEntry(label: 'schemaVersion', value: schemaVersion),
      ReportExportMetadataEntry(label: 'workspace', value: workspace),
      ReportExportMetadataEntry(label: 'mode', value: mode),
      ReportExportMetadataEntry(label: 'selectedEntity', value: selectedEntity),
      ReportExportMetadataEntry(
        label: 'period',
        value:
            '${periodStart.toIso8601String()} -> ${periodEnd.toIso8601String()}',
      ),
      ReportExportMetadataEntry(label: 'timezone', value: timezone),
      ReportExportMetadataEntry(
        label: 'generatedAt',
        value: generatedAt.toIso8601String(),
      ),
      ReportExportMetadataEntry(label: 'generatedBy', value: generatedBy),
      ReportExportMetadataEntry(
        label: 'filtersApplied',
        value: filtersApplied,
      ),
      ReportExportMetadataEntry(label: 'rowCount', value: '$rowCount'),
      ReportExportMetadataEntry(
        label: 'sourceState',
        value: sourceState(isDatasetComplete),
      ),
      ReportExportMetadataEntry(
        label: 'exportScope',
        value: exportScope(isDatasetComplete),
      ),
      ReportExportMetadataEntry(label: 'disclaimer', value: disclaimer),
    ];
  }

  String exportScope(bool isDatasetComplete) {
    return isDatasetComplete
        ? 'complete_filtered_dataset'
        : 'blocked_incomplete_dataset';
  }

  String sourceState(bool isDatasetComplete) {
    return isDatasetComplete
        ? 'dataset materializado completo até ao teto operacional'
        : 'dataset incompleto; exportação bloqueada até refinar filtros';
  }
}
