import 'dart:async';

import 'package:beeact_mobile/features/apiaries/data/apiary_repository.dart';
import 'package:beeact_mobile/features/apiaries/data/models/apiary.dart';
import 'package:beeact_mobile/features/alerts/data/alert_repository.dart';
import 'package:beeact_mobile/features/alerts/data/models/alert_item.dart';
import 'package:beeact_mobile/features/assistant/data/assistant_repository.dart';
import 'package:beeact_mobile/features/assistant/data/models/assistant_reply.dart';
import 'package:beeact_mobile/features/assistant/data/models/inspection_draft.dart';
import 'package:beeact_mobile/features/assistant/data/models/operations_copilot_reply.dart';
import 'package:beeact_mobile/features/auth/data/auth_repository.dart';
import 'package:beeact_mobile/features/auth/data/models/user_profile.dart';
import 'package:beeact_mobile/features/dashboard/data/models/apiary_dashboard_summary.dart';
import 'package:beeact_mobile/features/hives/data/hive_repository.dart';
import 'package:beeact_mobile/features/hives/data/models/hive.dart';
import 'package:beeact_mobile/features/inspections/data/inspection_repository.dart';
import 'package:beeact_mobile/features/inspections/data/models/inspection.dart';
import 'package:beeact_mobile/features/maps/data/map_repository.dart';
import 'package:beeact_mobile/features/maps/data/models/apiary_map_point.dart';
import 'package:beeact_mobile/features/treatments/data/models/treatment.dart';
import 'package:beeact_mobile/features/treatments/data/treatment_repository.dart';
import 'package:beeact_mobile/features/varroa/data/models/varroa_map_point.dart';
import 'package:beeact_mobile/features/varroa/data/varroa_repository.dart';
import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  AppState({
    required AuthRepository authRepository,
    required ApiaryRepository apiaryRepository,
    required HiveRepository hiveRepository,
    required InspectionRepository inspectionRepository,
    required TreatmentRepository treatmentRepository,
    required AlertRepository alertRepository,
    required VarroaRepository varroaRepository,
    required MapRepository mapRepository,
    required AssistantRepository assistantRepository,
  })  : _authRepository = authRepository,
        _apiaryRepository = apiaryRepository,
        _hiveRepository = hiveRepository,
        _inspectionRepository = inspectionRepository,
        _treatmentRepository = treatmentRepository,
        _alertRepository = alertRepository,
        _varroaRepository = varroaRepository,
        _mapRepository = mapRepository,
        _assistantRepository = assistantRepository;

  final AuthRepository _authRepository;
  final ApiaryRepository _apiaryRepository;
  final HiveRepository _hiveRepository;
  final InspectionRepository _inspectionRepository;
  final TreatmentRepository _treatmentRepository;
  final AlertRepository _alertRepository;
  final VarroaRepository _varroaRepository;
  final MapRepository _mapRepository;
  final AssistantRepository _assistantRepository;

  bool isBootstrapping = true;
  bool isBusy = false;
  bool shouldShowPostLoginActions = false;
  String? errorMessage;
  Locale? localeOverride;
  UserProfile? currentUser;
  List<Apiary> apiaries = const [];
  List<Hive> hives = const [];
  List<Inspection> inspections = const [];
  List<Treatment> treatments = const [];
  List<AlertItem> alerts = const [];
  List<ApiaryMapPoint> apiaryMapPoints = const [];
  List<VarroaMapPoint> varroaMapPoints = const [];

  Future<void> bootstrap() async {
    try {
      currentUser = await _authRepository.restoreSession();
      if (currentUser != null) {
        await loadApiaries();
      }
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isBootstrapping = false;
      notifyListeners();
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    await _runBusy(() async {
      final authResponse =
          await _authRepository.login(email: email, password: password);
      currentUser = authResponse.user;
      await loadApiaries();
      shouldShowPostLoginActions = true;
    });
  }

  Future<void> register({
    required String email,
    required String password,
    required String name,
    String? country,
  }) async {
    await _runBusy(() async {
      final authResponse = await _authRepository.register(
        email: email,
        password: password,
        name: name,
        country: country,
      );
      currentUser = authResponse.user;
      apiaries = const [];
      hives = const [];
      shouldShowPostLoginActions = true;
    });
  }

  Future<void> loadApiaries() async {
    if (currentUser == null) return;
    apiaries = await _apiaryRepository.getApiaries();
    notifyListeners();
  }

  Future<void> createApiary({
    required String name,
    required double latitude,
    required double longitude,
    String? notes,
  }) async {
    await _runBusy(() async {
      await _apiaryRepository.createApiary(
        name: name,
        latitude: latitude,
        longitude: longitude,
        notes: notes,
      );
      await loadApiaries();
    });
  }

  Future<void> loadHives({int? apiaryId}) async {
    if (currentUser == null) return;
    hives = await _hiveRepository.getHives(apiaryId: apiaryId);
    notifyListeners();
  }

  Future<List<Hive>> fetchAllHives() async {
    if (currentUser == null) return const [];
    return _hiveRepository.getHives();
  }

  Future<void> loadInspections({required int hiveId}) async {
    if (currentUser == null) return;
    inspections = await _inspectionRepository.getInspections(hiveId: hiveId);
    notifyListeners();
  }

  Future<List<Inspection>> fetchInspectionsForHive(
      {required int hiveId}) async {
    if (currentUser == null) return const [];
    return _inspectionRepository.getInspections(hiveId: hiveId);
  }

  Future<void> createInspection({
    required int hiveId,
    required DateTime date,
    required bool queenSeen,
    required int broodFrames,
    required int honeyFrames,
    required int pollenFrames,
    String? temperament,
    String? notes,
  }) async {
    await _runBusy(() async {
      await _inspectionRepository.createInspection(
        hiveId: hiveId,
        date: date,
        queenSeen: queenSeen,
        broodFrames: broodFrames,
        honeyFrames: honeyFrames,
        pollenFrames: pollenFrames,
        temperament: temperament,
        notes: notes,
      );
      await loadInspections(hiveId: hiveId);
    });
  }

  Future<void> loadTreatments({required int hiveId}) async {
    if (currentUser == null) return;
    treatments = await _treatmentRepository.getTreatments(hiveId: hiveId);
    notifyListeners();
  }

  Future<List<Treatment>> fetchTreatmentsForHive({required int hiveId}) async {
    if (currentUser == null) return const [];
    return _treatmentRepository.getTreatments(hiveId: hiveId);
  }

  Future<AssistantReply> askHiveAssistant({
    required int hiveId,
    required String question,
    required String locale,
  }) {
    return _runBusyWithResult(
      () => _assistantRepository.askHiveAssistant(
        hiveId: hiveId,
        question: question,
        locale: locale,
      ),
    );
  }

  Future<OperationsCopilotReply> getOperationsCopilot({
    required String locale,
  }) {
    return _runBusyWithResult(
      () => _assistantRepository.getOperationsCopilot(
        locale: locale,
      ),
    );
  }

  Future<InspectionDraft> draftInspectionFromNotes({
    required int hiveId,
    required String notes,
    required String locale,
  }) {
    return _runBusyWithResult(
      () => _assistantRepository.draftInspectionFromNotes(
        hiveId: hiveId,
        notes: notes,
        locale: locale,
      ),
    );
  }

  Future<void> createTreatment({
    required int hiveId,
    required String treatmentType,
    required String productName,
    required DateTime date,
    String? notes,
  }) async {
    await _runBusy(() async {
      await _treatmentRepository.createTreatment(
        hiveId: hiveId,
        treatmentType: treatmentType,
        productName: productName,
        date: date,
        notes: notes,
      );
      await loadTreatments(hiveId: hiveId);
    });
  }

  Future<void> loadAlerts() async {
    if (currentUser == null) return;
    alerts = await _alertRepository.getAlerts();
    notifyListeners();
  }

  Future<void> loadMapData() async {
    if (currentUser == null) return;
    apiaryMapPoints = await _mapRepository.getApiaryMap();
    varroaMapPoints = await _mapRepository.getVarroaMap();
    notifyListeners();
  }

  Future<void> createVarroaReport({
    required int apiaryId,
    required String method,
    required int mitesCount,
    required int sampleSize,
    required DateTime date,
    required double latitude,
    required double longitude,
  }) async {
    await _runBusy(() async {
      await _varroaRepository.createReport(
        apiaryId: apiaryId,
        method: method,
        mitesCount: mitesCount,
        sampleSize: sampleSize,
        date: date,
        latitude: latitude,
        longitude: longitude,
      );
      await loadMapData();
    });
  }

  Future<void> createHive({
    required int apiaryId,
    required String name,
    required String hiveType,
    required String status,
    int? queenYear,
  }) async {
    await _runBusy(() async {
      await _hiveRepository.createHive(
        apiaryId: apiaryId,
        name: name,
        hiveType: hiveType,
        status: status,
        queenYear: queenYear,
      );
      await loadHives(apiaryId: apiaryId);
    });
  }

  Future<List<ApiaryDashboardSummary>> buildDashboardSummaries() async {
    if (currentUser == null || apiaries.isEmpty) return const [];

    final allHives = await _hiveRepository.getHives();
    final allAlerts = await _alertRepository.getAlerts();
    final allVarroaPoints = await _mapRepository.getVarroaMap();
    final inspectionsByHiveEntries = await Future.wait(
      allHives.map((hive) async {
        final hiveInspections =
            await _inspectionRepository.getInspections(hiveId: hive.id);
        return MapEntry(hive.id, hiveInspections);
      }),
    );
    final inspectionsByHive =
        Map<int, List<Inspection>>.fromEntries(inspectionsByHiveEntries);

    final alertCounts = <int, int>{for (final apiary in apiaries) apiary.id: 0};
    for (final alert in allAlerts) {
      final closestApiaryId = _findClosestApiaryId(
        latitude: alert.latitude,
        longitude: alert.longitude,
      );
      if (closestApiaryId != null) {
        alertCounts.update(closestApiaryId, (count) => count + 1,
            ifAbsent: () => 1);
      }
    }

    final varroaByApiary = <int, List<double>>{
      for (final apiary in apiaries) apiary.id: <double>[],
    };
    for (final point in allVarroaPoints) {
      final closestApiaryId = _findClosestApiaryId(
        latitude: point.latitude,
        longitude: point.longitude,
      );
      if (closestApiaryId != null) {
        varroaByApiary
            .putIfAbsent(closestApiaryId, () => <double>[])
            .add(point.varroaIntensity);
      }
    }

    return apiaries.map((apiary) {
      final apiaryHives =
          allHives.where((hive) => hive.apiaryId == apiary.id).toList();
      var weakCount = 0;
      var mediumCount = 0;
      var strongCount = 0;
      final weakHives = <Hive>[];
      final mediumHives = <Hive>[];
      final strongHives = <Hive>[];

      for (final hive in apiaryHives) {
        final inspections = inspectionsByHive[hive.id] ?? const <Inspection>[];
        final band =
            _classifyHiveStrength(hive: hive, inspections: inspections);
        switch (band) {
          case HiveStrengthBand.weak:
            weakCount += 1;
            weakHives.add(hive);
            break;
          case HiveStrengthBand.medium:
            mediumCount += 1;
            mediumHives.add(hive);
            break;
          case HiveStrengthBand.strong:
            strongCount += 1;
            strongHives.add(hive);
            break;
        }
      }

      final varroaValues = varroaByApiary[apiary.id] ?? const <double>[];
      final varroaAverage = varroaValues.isEmpty
          ? 0.0
          : varroaValues.reduce((sum, value) => sum + value) /
              varroaValues.length;
      final assessedHiveCount = weakCount + mediumCount + strongCount;
      final weakShare =
          assessedHiveCount == 0 ? 0.0 : weakCount / assessedHiveCount;
      final mediumShare =
          assessedHiveCount == 0 ? 0.0 : mediumCount / assessedHiveCount;
      final healthScore = _calculateApiaryHealthScore(
        weakShare: weakShare,
        mediumShare: mediumShare,
        alertCount: alertCounts[apiary.id] ?? 0,
        varroaAverage: varroaAverage,
      );
      final score7d = _historicalHealthScore(
        apiaryHives: apiaryHives,
        inspectionsByHive: inspectionsByHive,
        asOf: DateTime.now().subtract(const Duration(days: 7)),
        alertCount: alertCounts[apiary.id] ?? 0,
        varroaAverage: varroaAverage,
      );
      final score30d = _historicalHealthScore(
        apiaryHives: apiaryHives,
        inspectionsByHive: inspectionsByHive,
        asOf: DateTime.now().subtract(const Duration(days: 30)),
        alertCount: alertCounts[apiary.id] ?? 0,
        varroaAverage: varroaAverage,
      );

      return ApiaryDashboardSummary(
        apiary: apiary,
        hiveCount: apiaryHives.length,
        alertCount: alertCounts[apiary.id] ?? 0,
        weakCount: weakCount,
        mediumCount: mediumCount,
        strongCount: strongCount,
        varroaAverage: varroaAverage,
        healthScore: healthScore,
        healthScore7dDelta: healthScore - score7d,
        healthScore30dDelta: healthScore - score30d,
        weakHives: weakHives,
        mediumHives: mediumHives,
        strongHives: strongHives,
      );
    }).toList();
  }

  Future<void> logout() async {
    await _authRepository.logout();
    currentUser = null;
    apiaries = const [];
    hives = const [];
    inspections = const [];
    treatments = const [];
    alerts = const [];
    apiaryMapPoints = const [];
    varroaMapPoints = const [];
    shouldShowPostLoginActions = false;
    errorMessage = null;
    notifyListeners();
  }

  void consumePostLoginActionsPrompt() {
    shouldShowPostLoginActions = false;
    notifyListeners();
  }

  void setLocale(Locale? locale) {
    localeOverride = locale;
    notifyListeners();
  }

  int? _findClosestApiaryId({
    required double? latitude,
    required double? longitude,
  }) {
    if (apiaries.isEmpty) return null;
    if (latitude == null || longitude == null) {
      return apiaries.length == 1 ? apiaries.first.id : null;
    }

    Apiary? nearest;
    double? nearestDistance;
    for (final apiary in apiaries) {
      final distance = _distanceScore(
        latitude,
        longitude,
        apiary.latitude,
        apiary.longitude,
      );
      if (nearestDistance == null || distance < nearestDistance) {
        nearest = apiary;
        nearestDistance = distance;
      }
    }
    return nearest?.id;
  }

  HiveStrengthBand _classifyHiveStrength({
    required Hive hive,
    required List<Inspection> inspections,
  }) {
    if (inspections.isNotEmpty) {
      final latestInspection = inspections.reduce(
        (current, next) => next.date.isAfter(current.date) ? next : current,
      );
      final vitalityScore = (latestInspection.broodFrames * 2) +
          latestInspection.honeyFrames +
          latestInspection.pollenFrames +
          (latestInspection.queenSeen ? 2 : 0);
      if (vitalityScore >= 12) return HiveStrengthBand.strong;
      if (vitalityScore >= 7) return HiveStrengthBand.medium;
      return HiveStrengthBand.weak;
    }

    final normalizedStatus = hive.status.toLowerCase();
    if (normalizedStatus.contains('strong') ||
        normalizedStatus.contains('healthy') ||
        normalizedStatus.contains('productive')) {
      return HiveStrengthBand.strong;
    }
    if (normalizedStatus.contains('weak') ||
        normalizedStatus.contains('alert') ||
        normalizedStatus.contains('critical')) {
      return HiveStrengthBand.weak;
    }
    return HiveStrengthBand.medium;
  }

  double _distanceScore(
    double latitudeA,
    double longitudeA,
    double latitudeB,
    double longitudeB,
  ) {
    final latitudeDelta = latitudeA - latitudeB;
    final longitudeDelta = longitudeA - longitudeB;
    return (latitudeDelta * latitudeDelta) + (longitudeDelta * longitudeDelta);
  }

  int _calculateApiaryHealthScore({
    required double weakShare,
    required double mediumShare,
    required int alertCount,
    required double varroaAverage,
  }) {
    final weakPenalty = weakShare * 45;
    final mediumPenalty = mediumShare * 12;
    final alertPenalty = alertCount * 4.5;
    final varroaPenalty = varroaAverage * 1.8;
    final rawScore =
        100 - weakPenalty - mediumPenalty - alertPenalty - varroaPenalty;
    return rawScore.clamp(0, 100).round();
  }

  int _historicalHealthScore({
    required List<Hive> apiaryHives,
    required Map<int, List<Inspection>> inspectionsByHive,
    required DateTime asOf,
    required int alertCount,
    required double varroaAverage,
  }) {
    var weakCount = 0;
    var mediumCount = 0;
    var strongCount = 0;

    for (final hive in apiaryHives) {
      final eligibleInspections =
          (inspectionsByHive[hive.id] ?? const <Inspection>[])
              .where((inspection) => !inspection.date.isAfter(asOf))
              .toList();
      final band = _classifyHiveStrength(
        hive: hive,
        inspections: eligibleInspections,
      );
      switch (band) {
        case HiveStrengthBand.weak:
          weakCount += 1;
          break;
        case HiveStrengthBand.medium:
          mediumCount += 1;
          break;
        case HiveStrengthBand.strong:
          strongCount += 1;
          break;
      }
    }

    final assessedHiveCount = weakCount + mediumCount + strongCount;
    final weakShare =
        assessedHiveCount == 0 ? 0.0 : weakCount / assessedHiveCount;
    final mediumShare =
        assessedHiveCount == 0 ? 0.0 : mediumCount / assessedHiveCount;
    return _calculateApiaryHealthScore(
      weakShare: weakShare,
      mediumShare: mediumShare,
      alertCount: alertCount,
      varroaAverage: varroaAverage,
    );
  }

  Future<void> _runBusy(Future<void> Function() action) async {
    isBusy = true;
    errorMessage = null;
    notifyListeners();

    try {
      await action();
    } catch (error) {
      errorMessage = error.toString();
      rethrow;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<T> _runBusyWithResult<T>(Future<T> Function() action) async {
    isBusy = true;
    errorMessage = null;
    notifyListeners();

    try {
      return await action();
    } catch (error) {
      errorMessage = error.toString();
      rethrow;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }
}
