import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:xml/xml.dart';

import '../../domain/entities/report_export_document.dart';

class ReportXlsxSerializer {
  Uint8List serialize(ReportExportDocument document) {
    final workbook = Excel.createExcel();
    final defaultSheet = workbook.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != 'Metadata') {
      workbook.rename(defaultSheet, 'Metadata');
    }
    final metadataSheet = workbook['Metadata'];
    final dataSheet = workbook['Data'];

    metadataSheet.appendRow(
      <CellValue>[
        TextCellValue('Campo'),
        TextCellValue('Valor'),
      ],
    );
    for (final entry in document.metadata) {
      metadataSheet.appendRow(
        <CellValue>[
          TextCellValue(entry.label),
          TextCellValue(entry.value),
        ],
      );
    }

    for (final section in document.sections) {
      final sheet = workbook[_safeSheetName(section.title)];
      sheet.appendRow(
        section.columns
            .map<CellValue>((column) => TextCellValue(column.label))
            .toList(growable: false),
      );
      for (final row in section.rows) {
        sheet.appendRow(
          section.columns
              .map<CellValue>(
                (column) => _cellValue(
                  row[column.key],
                  column.type,
                ),
              )
              .toList(growable: false),
        );
      }
    }

    dataSheet.appendRow(
      document.columns
          .map<CellValue>((column) => TextCellValue(column.label))
          .toList(growable: false),
    );
    for (final row in document.rows) {
      dataSheet.appendRow(
        document.columns
            .map<CellValue>(
              (column) => _cellValue(
                row[column.key],
                column.type,
              ),
            )
            .toList(growable: false),
      );
    }

    final encoded = workbook.encode();
    if (encoded == null || encoded.isEmpty) {
      return Uint8List(0);
    }
    return _configureWorkbook(
      Uint8List.fromList(encoded),
      document: document,
    );
  }

  CellValue _cellValue(Object? value, ReportExportCellType type) {
    if (value == null) {
      return TextCellValue('');
    }
    return switch (type) {
      ReportExportCellType.integer => IntCellValue(
        value is int ? value : int.tryParse(value.toString()) ?? 0,
      ),
      ReportExportCellType.decimal => DoubleCellValue(
        value is double ? value : double.tryParse(value.toString()) ?? 0,
      ),
      ReportExportCellType.boolean => BoolCellValue(
        value is bool ? value : value.toString().toLowerCase() == 'true',
      ),
      ReportExportCellType.text => TextCellValue(_safeString(value.toString())),
    };
  }

  String _safeString(String value) {
    if (value.isEmpty) {
      return value;
    }
    const riskyPrefixes = <String>['=', '+', '-', '@', '\t', '\r'];
    final isFormulaLike = riskyPrefixes.any(
      (prefix) => value.startsWith(prefix),
    );
    return isFormulaLike ? "'$value" : value;
  }

  Uint8List _configureWorkbook(
    Uint8List bytes, {
    required ReportExportDocument document,
  }) {
    final archive = ZipDecoder().decodeBytes(bytes, verify: true);
    _configureSheet(
      archive,
      sheetName: 'Data',
      columnCount: document.columns.length,
      rowCount: document.rows.length + 1,
    );
    for (final section in document.sections) {
      _configureSheet(
        archive,
        sheetName: _safeSheetName(section.title),
        columnCount: section.columns.length,
        rowCount: section.rows.length + 1,
      );
    }
    final updatedBytes = ZipEncoder().encode(archive);
    return Uint8List.fromList(updatedBytes ?? bytes);
  }

  void _configureSheet(
    Archive archive, {
    required String sheetName,
    required int columnCount,
    required int rowCount,
  }) {
    final sheetPath = _resolveWorksheetPath(archive, sheetName: sheetName);
    if (sheetPath == null) {
      return;
    }
    final sheetFile = archive.findFile(sheetPath);
    if (sheetFile == null) {
      return;
    }
    final worksheet = XmlDocument.parse(
      utf8.decode(_contentBytes(sheetFile.content)),
    );
    _freezeTopRow(worksheet);
    if (columnCount > 0 && rowCount > 0) {
      _upsertAutoFilter(
        worksheet,
        ref: 'A1:${_columnLabel(columnCount)}$rowCount',
      );
    }
    archive.addFile(
      ArchiveFile(
        sheetPath,
        0,
        utf8.encode(worksheet.toXmlString()),
      ),
    );
  }

  String _safeSheetName(String value) {
    final sanitized = value
        .replaceAll(RegExp(r'[\[\]\*:/\\?]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (sanitized.isEmpty) {
      return 'Sheet';
    }
    return sanitized.length <= 31 ? sanitized : sanitized.substring(0, 31);
  }

  String? _resolveWorksheetPath(Archive archive, {required String sheetName}) {
    final workbookFile = archive.findFile('xl/workbook.xml');
    final relationsFile = archive.findFile('xl/_rels/workbook.xml.rels');
    if (workbookFile == null || relationsFile == null) {
      return null;
    }
    final workbook = XmlDocument.parse(
      utf8.decode(_contentBytes(workbookFile.content)),
    );
    final relations = XmlDocument.parse(
      utf8.decode(_contentBytes(relationsFile.content)),
    );
    final sheetElement = workbook
        .findAllElements('sheet')
        .firstWhere(
          (element) => element.getAttribute('name') == sheetName,
          orElse: () => XmlElement(XmlName('missing')),
        );
    if (sheetElement.name.local == 'missing') {
      return null;
    }
    final relationshipId = _attributeValue(sheetElement, 'id');
    if (relationshipId.isEmpty) {
      return null;
    }
    final relationElement = relations
        .findAllElements('Relationship')
        .firstWhere(
          (element) => element.getAttribute('Id') == relationshipId,
          orElse: () => XmlElement(XmlName('missing')),
        );
    if (relationElement.name.local == 'missing') {
      return null;
    }
    final target = relationElement.getAttribute('Target');
    if (target == null || target.isEmpty) {
      return null;
    }
    final normalizedTarget = target.startsWith('/')
        ? target.substring(1)
        : target;
    return normalizedTarget.startsWith('xl/')
        ? normalizedTarget
        : 'xl/$normalizedTarget';
  }

  void _freezeTopRow(XmlDocument worksheet) {
    final root = worksheet.rootElement;
    final sheetViews = _firstChild(root, 'sheetViews');
    if (sheetViews == null) {
      return;
    }
    final sheetView = _firstChild(sheetViews, 'sheetView');
    if (sheetView == null) {
      return;
    }
    sheetView.children.removeWhere(
      (node) =>
          node is XmlElement &&
          (node.name.local == 'pane' || node.name.local == 'selection'),
    );
    sheetView.children.addAll([
      XmlElement(XmlName('pane'), [
        XmlAttribute(XmlName('ySplit'), '1'),
        XmlAttribute(XmlName('topLeftCell'), 'A2'),
        XmlAttribute(XmlName('activePane'), 'bottomLeft'),
        XmlAttribute(XmlName('state'), 'frozen'),
      ]),
      XmlElement(XmlName('selection'), [
        XmlAttribute(XmlName('pane'), 'bottomLeft'),
        XmlAttribute(XmlName('activeCell'), 'A2'),
        XmlAttribute(XmlName('sqref'), 'A2'),
      ]),
    ]);
  }

  void _upsertAutoFilter(XmlDocument worksheet, {required String ref}) {
    final root = worksheet.rootElement;
    final existing = _firstChild(root, 'autoFilter');
    if (existing != null) {
      existing.setAttribute('ref', ref);
      return;
    }
    final sheetData = _firstChild(root, 'sheetData');
    if (sheetData == null) {
      return;
    }
    final insertionIndex = root.children.indexOf(sheetData) + 1;
    root.children.insert(
      insertionIndex,
      XmlElement(XmlName('autoFilter'), [
        XmlAttribute(XmlName('ref'), ref),
      ]),
    );
  }

  XmlElement? _firstChild(XmlElement parent, String localName) {
    for (final child in parent.children) {
      if (child is XmlElement && child.name.local == localName) {
        return child;
      }
    }
    return null;
  }

  String _attributeValue(XmlElement element, String localName) {
    for (final attribute in element.attributes) {
      if (attribute.name.local == localName) {
        return attribute.value;
      }
    }
    return '';
  }

  List<int> _contentBytes(Object? content) {
    if (content is Uint8List) {
      return content;
    }
    if (content is List<int>) {
      return content;
    }
    return const <int>[];
  }

  String _columnLabel(int columnNumber) {
    var current = columnNumber;
    final buffer = StringBuffer();
    while (current > 0) {
      current -= 1;
      buffer.writeCharCode(65 + (current % 26));
      current ~/= 26;
    }
    return buffer.toString().split('').reversed.join();
  }
}
