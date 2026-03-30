import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/core/domain/value_objects/money.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_draft.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_meeting_point_mode.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_slot_definition.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_weekday.dart';
import 'package:local_transport/features/trip_packages/presentation/widgets/trip_package_form_sheet.dart';
import 'package:local_transport/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'submits a simplified draft with fixed Cape Verde timezone',
    (tester) async {
      TripPackageDraft? submittedDraft;

      await HttpOverrides.runZoned(() async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('pt', 'PT'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: TripPackageFormSheet(
                actorId: 'manager-1',
                package: _buildPackage(),
                isSubmitting: false,
                onSubmit: (draft) async {
                  submittedDraft = draft;
                },
              ),
            ),
          ),
        );

        expect(find.text('Experiencia'), findsNothing);
        expect(find.text('Atividades'), findsNothing);
        expect(find.text('Inclui'), findsNothing);
        expect(find.text('Nao inclui'), findsNothing);
        expect(find.text('Recomendacoes'), findsNothing);
        expect(find.text('Texto sobre reservas'), findsNothing);
        expect(find.text('Cabo Verde (Atlantic/Cape_Verde)'), findsOneWidget);
        expect(find.text('1 dia antes'), findsWidgets);
        expect(find.text('3 horas antes'), findsWidgets);
        expect(find.text('Descrição'), findsOneWidget);

        await tester.enterText(
          find.byType(TextFormField).at(2),
          'Descrição consolidada do pacote com toda a informação comercial.',
        );

        final descriptionInfoFinder = find.ancestor(
          of: find.byIcon(Icons.info_outline).first,
          matching: find.byType(GestureDetector),
        );
        await tester.ensureVisible(descriptionInfoFinder.first);
        await tester.tap(descriptionInfoFinder.first);
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Use este campo para resumir a experiência, as atividades, o que está incluído, o que não está incluído, recomendações e notas de reserva.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Fechar'));
        await tester.pumpAndSettle();

        final saveButtonFinder = find.byType(ElevatedButton);
        await tester.ensureVisible(saveButtonFinder);
        await tester.tap(saveButtonFinder);
        await tester.pumpAndSettle();

        expect(submittedDraft, isNotNull);
        expect(
          submittedDraft!.description,
          'Descrição consolidada do pacote com toda a informação comercial.',
        );
        expect(submittedDraft!.experience, submittedDraft!.description);
        expect(submittedDraft!.activities, submittedDraft!.description);
        expect(submittedDraft!.includesText, submittedDraft!.description);
        expect(submittedDraft!.excludesText, submittedDraft!.description);
        expect(
          submittedDraft!.recommendationsText,
          submittedDraft!.description,
        );
        expect(submittedDraft!.bookingAdvice, submittedDraft!.description);
        expect(submittedDraft!.timeZone, 'Atlantic/Cape_Verde');
        expect(
          submittedDraft!.minimumConfirmedSeatsDeadlineOffsetMinutes,
          1440,
        );
        expect(submittedDraft!.defaultReminderOffsetMinutes, 180);
      }, createHttpClient: (_) => _FakeHttpClient());
    },
  );

  testWidgets(
    'shows loading feedback while package save is pending',
    (tester) async {
      final submitCompleter = Completer<void>();

      await HttpOverrides.runZoned(() async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('pt', 'PT'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: TripPackageFormSheet(
                actorId: 'manager-1',
                package: _buildPackage(),
                isSubmitting: false,
                onSubmit: (_) => submitCompleter.future,
              ),
            ),
          ),
        );

        final saveButtonFinder = find.byType(ElevatedButton);
        await tester.ensureVisible(saveButtonFinder);
        await tester.tap(saveButtonFinder);
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.byType(TripPackageFormSheet), findsOneWidget);

        submitCompleter.complete();
        await tester.pumpAndSettle();
      }, createHttpClient: (_) => _FakeHttpClient());
    },
  );

  testWidgets(
    'shows delete action while editing and delegates deletion',
    (tester) async {
      var deleteWasRequested = false;

      await HttpOverrides.runZoned(() async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('pt', 'PT'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: TripPackageFormSheet(
                actorId: 'manager-1',
                package: _buildPackage(),
                isSubmitting: false,
                onSubmit: (_) async {},
                onDelete: () async {
                  deleteWasRequested = true;
                  return true;
                },
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Eliminar pacote'), findsOneWidget);

        await tester.ensureVisible(find.text('Eliminar pacote'));
        await tester.tap(find.text('Eliminar pacote'));
        await tester.pumpAndSettle();

        expect(deleteWasRequested, isTrue);
      }, createHttpClient: (_) => _FakeHttpClient());
    },
  );
}

TripPackage _buildPackage() {
  return const TripPackage(
    id: 'package-1',
    name: 'Praia do Tarrafal',
    photoUrl: 'https://example.com/package.jpg',
    destinationLabel: 'Tarrafal',
    description: 'Descrição atual.',
    experience: 'Experiência atual.',
    activities: 'Atividades atuais.',
    includesText: 'Inclui atual.',
    excludesText: 'Não inclui atual.',
    recommendationsText: 'Recomendações atuais.',
    bookingAdvice: 'Reservas atuais.',
    timeZone: 'Atlantic/Cape_Verde',
    operatingWeekdays: <TripPackageWeekday>[
      TripPackageWeekday.saturday,
      TripPackageWeekday.sunday,
    ],
    slotDefinitions: <TripPackageSlotDefinition>[
      TripPackageSlotDefinition(
        slotId: 'slot_1',
        label: 'Manhã',
        startMinutesLocal: 480,
        endMinutesLocal: 720,
      ),
    ],
    pricePerSeat: Money(amountMinor: 2500, currency: CurrencyCode.eur),
    defaultSeatsTotal: 10,
    defaultMinimumConfirmedSeats: 4,
    minimumConfirmedSeatsDeadlineOffsetMinutes: 1440,
    defaultReminderOffsetMinutes: 180,
    meetingPointMode: TripPackageMeetingPointMode.definedLater,
    isActive: true,
    snapshotVersion: 2,
  );
}

class _FakeHttpClient implements HttpClient {
  bool _autoUncompress = true;

  @override
  bool get autoUncompress => _autoUncompress;

  @override
  set autoUncompress(bool value) {
    _autoUncompress = value;
  }

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _FakeHttpClientRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClientRequest implements HttpClientRequest {
  @override
  Future<HttpClientResponse> close() async => _FakeHttpClientResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  static final List<int> _imageBytes = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAusB9sotWZkAAAAASUVORK5CYII=',
  );

  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => _imageBytes.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  bool get isRedirect => false;

  @override
  X509Certificate? get certificate => null;

  @override
  HttpConnectionInfo? get connectionInfo => null;

  @override
  List<Cookie> get cookies => const <Cookie>[];

  @override
  bool get persistentConnection => false;

  @override
  String get reasonPhrase => 'OK';

  @override
  List<RedirectInfo> get redirects => const <RedirectInfo>[];

  @override
  HttpHeaders get headers => _FakeHttpHeaders();

  @override
  Future<Socket> detachSocket() {
    throw UnimplementedError();
  }

  @override
  Future<HttpClientResponse> redirect([
    String? method,
    Uri? url,
    bool? followLoops,
  ]) {
    throw UnimplementedError();
  }

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.value(_imageBytes).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

class _FakeHttpHeaders implements HttpHeaders {
  @override
  List<String>? operator [](String name) {
    if (name.toLowerCase() == HttpHeaders.contentTypeHeader) {
      return const <String>['image/png'];
    }
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
