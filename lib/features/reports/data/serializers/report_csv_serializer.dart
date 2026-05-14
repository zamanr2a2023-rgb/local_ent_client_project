import 'dart:convert';
import 'dart:typed_data';

import '../../domain/entities/report_export_document.dart';

class ReportCsvSerializer {
  Uint8List serialize(ReportExportDocument document) {
    final buffer = StringBuffer();
    for (final entry in document.metadata) {
      buffer.writeln(
        '${_escape(entry.label)};${_escape(entry.value)}',
      );
    }
    buffer.writeln();
    for (final section in document.sections) {
      buffer.writeln(_escape(section.title));
      buffer.writeln(
        section.columns.map((column) => _escape(column.label)).join(';'),
      );
      for (final row in section.rows) {
        buffer.writeln(
          section.columns
              .map((column) => _escape(_stringValue(row[column.key])))
              .join(';'),
        );
      }
      buffer.writeln();
    }
    buffer.writeln(_escape('Dados'));
    buffer.writeln(
      document.columns.map((column) => _escape(column.label)).join(';'),
    );
    for (final row in document.rows) {
      buffer.writeln(
        document.columns
            .map((column) => _escape(_stringValue(row[column.key])))
            .join(';'),
      );
    }
    return Uint8List.fromList(utf8.encode('\uFEFF$buffer'));
  }

  String _stringValue(Object? value) {
    if (value == null) {
      return '';
    }
    if (value is bool) {
      return value ? 'true' : 'false';
    }
    return value.toString();
  }

  String _escape(String value) {
    var sanitized = value;
    if (sanitized.isNotEmpty && _isFormulaLike(sanitized)) {
      sanitized = "'$sanitized";
    }
    final escaped = sanitized.replaceAll('"', '""');
    return '"$escaped"';
  }

  bool _isFormulaLike(String value) {
    const riskyPrefixes = <String>['=', '+', '-', '@', '\t', '\r'];
    return riskyPrefixes.any((prefix) => value.startsWith(prefix));
  }
}
