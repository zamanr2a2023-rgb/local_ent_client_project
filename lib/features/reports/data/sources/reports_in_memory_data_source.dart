import 'dart:developer' as developer;

import '../../domain/entities/report_trip_query.dart';
import '../models/report_trip_page.dart';
import '../models/report_trip_record.dart';
import 'reports_data_source.dart';

class ReportsInMemoryDataSource implements ReportsDataSource {
  ReportsInMemoryDataSource();

  @override
  Future<ReportTripPage> fetchTripRecords(ReportTripQuery query) async {
    developer.log(
      'A carregar registos de viagens para relatórios entre ${query.dateRange.start} e ${query.dateRange.end}.',
      name: 'ReportsInMemoryDataSource',
    );
    final filtered = _records.where((record) {
      final date = _recordDate(record, query.dateField);
      return !date.isBefore(query.dateRange.start) &&
          !date.isAfter(query.dateRange.end);
    }).toList();
    filtered.sort((a, b) {
      final aDate = _recordDate(a, query.dateField);
      final bDate = _recordDate(b, query.dateField);
      final dateCompare = aDate.compareTo(bDate);
      if (dateCompare != 0) {
        return dateCompare;
      }
      return a.id.compareTo(b.id);
    });

    final startIndex = _cursorStartIndex(filtered, query);
    final pageRecords = filtered
        .skip(startIndex)
        .take(query.pageSize)
        .toList();
    final hasMore = startIndex + pageRecords.length < filtered.length;
    final nextCursor = hasMore && pageRecords.isNotEmpty
        ? ReportTripCursor(
            timestamp: _recordDate(pageRecords.last, query.dateField),
            documentId: pageRecords.last.id,
          )
        : null;

    developer.log(
      'Registos devolvidos: ${pageRecords.length}. Próximo cursor: ${nextCursor?.documentId ?? 'nenhum'}.',
      name: 'ReportsInMemoryDataSource',
    );
    return ReportTripPage(records: pageRecords, nextCursor: nextCursor);
  }
}

int _cursorStartIndex(List<ReportTripRecord> records, ReportTripQuery query) {
  final cursor = query.cursor;
  if (cursor == null) {
    return 0;
  }
  for (var index = 0; index < records.length; index += 1) {
    final record = records[index];
    final date = _recordDate(record, query.dateField);
    final dateCompare = date.compareTo(cursor.timestamp);
    if (dateCompare > 0) {
      return index;
    }
    if (dateCompare == 0 && record.id.compareTo(cursor.documentId) > 0) {
      return index;
    }
  }
  return records.length;
}

DateTime _recordDate(ReportTripRecord record, ReportTripDateField dateField) {
  switch (dateField) {
    case ReportTripDateField.startedAt:
    case ReportTripDateField.completedAt:
      return record.startedAt;
  }
}

final List<ReportTripRecord> _records = [
  ReportTripRecord(
    id: 'T-1001',
    clientName: 'Empresa Silva',
    driverName: 'João Mendes',
    vehicleName: 'Carrinha 24',
    startedAt: DateTime(2024, 9, 2, 8, 15),
    duration: Duration(minutes: 42),
    distanceKm: 18.6,
    totalCost: 32.5,
    totalDebt: 0,
  ),
  ReportTripRecord(
    id: 'T-1002',
    clientName: 'Empresa Silva',
    driverName: 'João Mendes',
    vehicleName: 'Carrinha 24',
    startedAt: DateTime(2024, 9, 3, 9, 10),
    duration: Duration(minutes: 35),
    distanceKm: 15.1,
    totalCost: 28.0,
    totalDebt: 0,
  ),
  ReportTripRecord(
    id: 'T-1003',
    clientName: 'Grupo Norte',
    driverName: 'Carla Santos',
    vehicleName: 'Sedan 18',
    startedAt: DateTime(2024, 9, 3, 14, 40),
    duration: Duration(minutes: 55),
    distanceKm: 24.9,
    totalCost: 41.2,
    totalDebt: 12.5,
  ),
  ReportTripRecord(
    id: 'T-1004',
    clientName: 'Loja Horizonte',
    driverName: 'Miguel Rocha',
    vehicleName: 'Carrinha 12',
    startedAt: DateTime(2024, 9, 4, 11, 5),
    duration: Duration(minutes: 28),
    distanceKm: 12.4,
    totalCost: 22.8,
    totalDebt: 4.6,
  ),
  ReportTripRecord(
    id: 'T-1005',
    clientName: 'Loja Horizonte',
    driverName: 'Miguel Rocha',
    vehicleName: 'Carrinha 12',
    startedAt: DateTime(2024, 9, 5, 10, 0),
    duration: Duration(minutes: 47),
    distanceKm: 19.3,
    totalCost: 34.7,
    totalDebt: 0,
  ),
  ReportTripRecord(
    id: 'T-1006',
    clientName: 'Conselho Central',
    driverName: 'Rita Sousa',
    vehicleName: 'MiniBus 7',
    startedAt: DateTime(2024, 9, 5, 16, 20),
    duration: Duration(minutes: 32),
    distanceKm: 13.2,
    totalCost: 25.6,
    totalDebt: 0,
  ),
  ReportTripRecord(
    id: 'T-1007',
    clientName: 'Grupo Norte',
    driverName: 'Carla Santos',
    vehicleName: 'Sedan 18',
    startedAt: DateTime(2024, 9, 6, 9, 30),
    duration: Duration(minutes: 50),
    distanceKm: 22.1,
    totalCost: 38.4,
    totalDebt: 10.0,
  ),
  ReportTripRecord(
    id: 'T-1008',
    clientName: 'Grupo Norte',
    driverName: 'Carla Santos',
    vehicleName: 'Sedan 18',
    startedAt: DateTime(2024, 9, 6, 13, 45),
    duration: Duration(minutes: 40),
    distanceKm: 17.9,
    totalCost: 31.9,
    totalDebt: 0,
  ),
  ReportTripRecord(
    id: 'T-1009',
    clientName: 'Loja Horizonte',
    driverName: 'Miguel Rocha',
    vehicleName: 'Carrinha 12',
    startedAt: DateTime(2024, 9, 7, 8, 0),
    duration: Duration(minutes: 26),
    distanceKm: 10.4,
    totalCost: 20.2,
    totalDebt: 5.0,
  ),
  ReportTripRecord(
    id: 'T-1010',
    clientName: 'Empresa Silva',
    driverName: 'João Mendes',
    vehicleName: 'Carrinha 24',
    startedAt: DateTime(2024, 9, 7, 18, 10),
    duration: Duration(minutes: 45),
    distanceKm: 19.8,
    totalCost: 33.1,
    totalDebt: 0,
  ),
  ReportTripRecord(
    id: 'T-1011',
    clientName: 'Conselho Central',
    driverName: 'Rita Sousa',
    vehicleName: 'MiniBus 7',
    startedAt: DateTime(2024, 9, 8, 7, 50),
    duration: Duration(minutes: 37),
    distanceKm: 16.7,
    totalCost: 29.4,
    totalDebt: 0,
  ),
  ReportTripRecord(
    id: 'T-1012',
    clientName: 'Conselho Central',
    driverName: 'Rita Sousa',
    vehicleName: 'MiniBus 7',
    startedAt: DateTime(2024, 9, 8, 12, 15),
    duration: Duration(minutes: 30),
    distanceKm: 12.9,
    totalCost: 24.8,
    totalDebt: 0,
  ),
  ReportTripRecord(
    id: 'T-1013',
    clientName: 'Empresa Silva',
    driverName: 'João Mendes',
    vehicleName: 'Carrinha 24',
    startedAt: DateTime(2024, 9, 9, 9, 5),
    duration: Duration(minutes: 41),
    distanceKm: 18.3,
    totalCost: 32.0,
    totalDebt: 0,
  ),
  ReportTripRecord(
    id: 'T-1014',
    clientName: 'Grupo Norte',
    driverName: 'Carla Santos',
    vehicleName: 'Sedan 18',
    startedAt: DateTime(2024, 9, 9, 15, 25),
    duration: Duration(minutes: 48),
    distanceKm: 21.5,
    totalCost: 37.7,
    totalDebt: 8.2,
  ),
  ReportTripRecord(
    id: 'T-1015',
    clientName: 'Loja Horizonte',
    driverName: 'Miguel Rocha',
    vehicleName: 'Carrinha 12',
    startedAt: DateTime(2024, 9, 10, 8, 10),
    duration: Duration(minutes: 29),
    distanceKm: 12.1,
    totalCost: 23.4,
    totalDebt: 0,
  ),
  ReportTripRecord(
    id: 'T-1016',
    clientName: 'Empresa Silva',
    driverName: 'João Mendes',
    vehicleName: 'Carrinha 24',
    startedAt: DateTime(2024, 9, 10, 17, 0),
    duration: Duration(minutes: 46),
    distanceKm: 20.4,
    totalCost: 34.2,
    totalDebt: 0,
  ),
  ReportTripRecord(
    id: 'T-1017',
    clientName: 'Conselho Central',
    driverName: 'Rita Sousa',
    vehicleName: 'MiniBus 7',
    startedAt: DateTime(2024, 9, 11, 10, 50),
    duration: Duration(minutes: 33),
    distanceKm: 14.8,
    totalCost: 27.6,
    totalDebt: 0,
  ),
  ReportTripRecord(
    id: 'T-1018',
    clientName: 'Grupo Norte',
    driverName: 'Carla Santos',
    vehicleName: 'Sedan 18',
    startedAt: DateTime(2024, 9, 11, 16, 40),
    duration: Duration(minutes: 53),
    distanceKm: 23.8,
    totalCost: 40.1,
    totalDebt: 11.7,
  ),
  ReportTripRecord(
    id: 'T-1019',
    clientName: 'Empresa Silva',
    driverName: 'João Mendes',
    vehicleName: 'Carrinha 24',
    startedAt: DateTime(2024, 9, 12, 9, 35),
    duration: Duration(minutes: 39),
    distanceKm: 17.2,
    totalCost: 30.9,
    totalDebt: 0,
  ),
  ReportTripRecord(
    id: 'T-1020',
    clientName: 'Loja Horizonte',
    driverName: 'Miguel Rocha',
    vehicleName: 'Carrinha 12',
    startedAt: DateTime(2024, 9, 12, 14, 10),
    duration: Duration(minutes: 31),
    distanceKm: 13.5,
    totalCost: 25.2,
    totalDebt: 6.3,
  ),
  ReportTripRecord(
    id: 'T-1021',
    clientName: 'Grupo Norte',
    driverName: 'Carla Santos',
    vehicleName: 'Sedan 18',
    startedAt: DateTime(2024, 9, 13, 11, 45),
    duration: Duration(minutes: 49),
    distanceKm: 22.7,
    totalCost: 39.3,
    totalDebt: 9.4,
  ),
  ReportTripRecord(
    id: 'T-1022',
    clientName: 'Empresa Silva',
    driverName: 'João Mendes',
    vehicleName: 'Carrinha 24',
    startedAt: DateTime(2024, 9, 13, 17, 30),
    duration: Duration(minutes: 44),
    distanceKm: 19.6,
    totalCost: 33.6,
    totalDebt: 0,
  ),
  ReportTripRecord(
    id: 'T-1023',
    clientName: 'Conselho Central',
    driverName: 'Rita Sousa',
    vehicleName: 'MiniBus 7',
    startedAt: DateTime(2024, 9, 14, 8, 20),
    duration: Duration(minutes: 36),
    distanceKm: 15.9,
    totalCost: 28.8,
    totalDebt: 0,
  ),
  ReportTripRecord(
    id: 'T-1024',
    clientName: 'Grupo Norte',
    driverName: 'Carla Santos',
    vehicleName: 'Sedan 18',
    startedAt: DateTime(2024, 9, 14, 13, 55),
    duration: Duration(minutes: 52),
    distanceKm: 23.4,
    totalCost: 39.8,
    totalDebt: 10.9,
  ),
];
