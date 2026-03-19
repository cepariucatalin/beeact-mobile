import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/config/app_config.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:beeact_mobile/core/network/api_client.dart';
import 'package:beeact_mobile/core/storage/token_storage.dart';
import 'package:beeact_mobile/core/theme/brand_theme.dart';
import 'package:beeact_mobile/features/alerts/data/alert_repository.dart';
import 'package:beeact_mobile/features/apiaries/data/apiary_repository.dart';
import 'package:beeact_mobile/features/assistant/data/assistant_repository.dart';
import 'package:beeact_mobile/features/auth/data/auth_repository.dart';
import 'package:beeact_mobile/features/hives/data/hive_repository.dart';
import 'package:beeact_mobile/features/inspections/data/inspection_repository.dart';
import 'package:beeact_mobile/features/maps/data/map_repository.dart';
import 'package:beeact_mobile/features/auth/presentation/login_screen.dart';
import 'package:beeact_mobile/features/dashboard/presentation/dashboard_screen.dart';
import 'package:beeact_mobile/features/treatments/data/treatment_repository.dart';
import 'package:beeact_mobile/features/varroa/data/varroa_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class BeeActApp extends StatefulWidget {
  const BeeActApp({super.key});

  @override
  State<BeeActApp> createState() => _BeeActAppState();
}

class _BeeActAppState extends State<BeeActApp> {
  late final TokenStorage _tokenStorage;
  late final ApiClient _apiClient;
  late final AppState _appState;

  @override
  void initState() {
    super.initState();
    _tokenStorage = const TokenStorage();
    _apiClient = ApiClient(
      baseUrl: AppConfig.baseUrl,
      tokenStorage: _tokenStorage,
    );
    _appState = AppState(
      authRepository: AuthRepository(apiClient: _apiClient, tokenStorage: _tokenStorage),
      apiaryRepository: ApiaryRepository(apiClient: _apiClient),
      hiveRepository: HiveRepository(apiClient: _apiClient),
      inspectionRepository: InspectionRepository(apiClient: _apiClient),
      treatmentRepository: TreatmentRepository(apiClient: _apiClient),
      alertRepository: AlertRepository(apiClient: _apiClient),
      varroaRepository: VarroaRepository(apiClient: _apiClient),
      mapRepository: MapRepository(apiClient: _apiClient),
      assistantRepository: AssistantRepository(apiClient: _apiClient),
    )..bootstrap();
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _appState,
      builder: (context, _) {
        return MaterialApp(
          onGenerateTitle: (context) => context.l10n.appTitle,
          debugShowCheckedModeBanner: false,
          locale: _appState.localeOverride,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: BrandTheme.theme(),
          home: _buildHome(),
        );
      },
    );
  }

  Widget _buildHome() {
    if (_appState.isBootstrapping) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_appState.currentUser == null) {
      return LoginScreen(appState: _appState);
    }

    return DashboardScreen(appState: _appState);
  }
}
