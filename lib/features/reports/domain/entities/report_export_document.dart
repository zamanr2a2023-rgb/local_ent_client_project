enum ReportExportCellType {
  text,
  integer,
  decimal,
  boolean,
}

class ReportExportMetadataEntry {
  const ReportExportMetadataEntry({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

class ReportExportColumn {
  const ReportExportColumn({
    required this.key,
    required this.label,
    required this.type,
  });

  final String key;
  final String label;
  final ReportExportCellType type;
}

class ReportExportSection {
  const ReportExportSection({
    required this.title,
    required this.columns,
    required this.rows,
  });

  final String title;
  final List<ReportExportColumn> columns;
  final List<Map<String, Object?>> rows;
}

class ReportExportDocument {
  const ReportExportDocument({
    required this.title,
    required this.baseFileName,
    required this.metadata,
    required this.columns,
    required this.rows,
    this.sections = const <ReportExportSection>[],
  });

  final String title;
  final String baseFileName;
  final List<ReportExportMetadataEntry> metadata;
  final List<ReportExportSection> sections;
  final List<ReportExportColumn> columns;
  final List<Map<String, Object?>> rows;
}
