import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [
    Locale('en'),
    Locale('ro'),
  ];

  static AppLocalizations of(BuildContext context) {
    final localizations =
        Localizations.of<AppLocalizations>(context, AppLocalizations);
    assert(localizations != null, 'AppLocalizations not found in context');
    return localizations!;
  }

  static const delegate = _AppLocalizationsDelegate();

  bool get _isRo => locale.languageCode == 'ro';

  String get appTitle => 'BeeACT';
  String get welcomeBack =>
      _isRo ? 'Bine ai revenit, apicultorule' : 'Welcome back, Beekeeper';
  String get createAccount => _isRo ? 'Creeaza cont' : 'Create account';
  String get connectBackend =>
      _isRo ? 'Conecteaza-te la stupina ta.' : 'Connect to your apiary.';
  String get name => _isRo ? 'Nume' : 'Name';
  String get email => 'Email';
  String get password => _isRo ? 'Parola' : 'Password';
  String get register => _isRo ? 'Inregistrare' : 'Register';
  String get login => 'Login';
  String get alreadyHaveAccount =>
      _isRo ? 'Ai deja cont? Login' : 'Already have an account? Login';
  String get needAccount => _isRo
      ? 'Ai nevoie de cont? Inregistreaza-te'
      : 'Need an account? Register';
  String get authenticationFailed =>
      _isRo ? 'Autentificare esuata' : 'Authentication failed';
  String get language => _isRo ? 'Limba' : 'Language';
  String get preferences => _isRo ? 'Preferinte' : 'Preferences';
  String get account => _isRo ? 'Cont' : 'Account';
  String get accountOverview => _isRo ? 'Contul tau' : 'Your account';
  String get signedInAs => _isRo ? 'Autentificat ca' : 'Signed in as';
  String get region => _isRo ? 'Regiune' : 'Region';
  String get notSet => _isRo ? 'Nesetat' : 'Not set';
  String get appPreferences =>
      _isRo ? 'Preferinte aplicatie' : 'App preferences';
  String get chooseExperienceLanguage => _isRo
      ? 'Alege limba folosita in aplicatie pentru acest utilizator.'
      : 'Choose the language used in the app for this user.';
  String get signOut => _isRo ? 'Deconectare' : 'Sign out';
  String get askBeeActAi => _isRo ? 'Intreaba BeeACT AI' : 'Ask BeeACT AI';
  String get fieldAssistant => _isRo ? 'Asistent de teren' : 'Field Assistant';
  String get operationalCopilot =>
      _isRo ? 'Copilot operational' : 'Operational Copilot';
  String get operationsFocus => _isRo ? 'Focus azi' : 'Focus today';
  String get todaysPlan => _isRo ? 'Planul de azi' : 'Today\'s plan';
  String get operationsUnavailable => _isRo
      ? 'Copilotul operational nu a putut genera prioritatile acum.'
      : 'Operational Copilot could not generate priorities right now.';
  String get naturalLogging => _isRo ? 'Natural Logging' : 'Natural Logging';
  String get fieldNotesPrompt => _isRo
      ? 'Scrie observatiile din teren in limbaj liber, iar BeeACT va completa inspectia.'
      : 'Write field notes naturally and BeeACT will prefill the inspection.';
  String get parseFieldNotes =>
      _isRo ? 'Completeaza din observatii' : 'Fill from notes';
  String get fieldNotes => _isRo ? 'Observatii din teren' : 'Field notes';
  String get inspectionDraftReady => _isRo
      ? 'Schita inspectiei este pregatita. Verifica si salveaza.'
      : 'The inspection draft is ready. Review it and save.';
  String get failedParseInspectionNotes => _isRo
      ? 'BeeACT nu a putut interpreta observatiile acum.'
      : 'BeeACT could not interpret the field notes right now.';
  String get startVoiceCapture =>
      _isRo ? 'Porneste dictarea' : 'Start dictation';
  String get stopVoiceCapture => _isRo ? 'Opreste dictarea' : 'Stop dictation';
  String get listeningNow => _isRo ? 'Ascult acum...' : 'Listening now...';
  String get microphoneUnavailable => _isRo
      ? 'BeeACT nu a putut porni recunoasterea vocala acum.'
      : 'BeeACT could not start speech recognition right now.';
  String speechRecognitionLocale(String localeId) => _isRo
      ? 'Recunoastere vocala: $localeId'
      : 'Speech recognition: $localeId';
  String get askAboutHive => _isRo
      ? 'Pune o intrebare despre acest stup si primesti un raspuns contextual.'
      : 'Ask a question about this hive and get a contextual answer.';
  String get assistantQuestion => _isRo ? 'Intrebarea ta' : 'Your question';
  String get sendToAssistant =>
      _isRo ? 'Trimite la asistent' : 'Send to assistant';
  String get summary => _isRo ? 'Rezumat' : 'Summary';
  String get risk => _isRo ? 'Risc' : 'Risk';
  String get nextAction => _isRo ? 'Urmatoarea actiune' : 'Next action';
  String get rationale => _isRo ? 'Motivare' : 'Rationale';
  String get aiSource => _isRo ? 'Sursa AI' : 'AI source';
  String get riskLow => _isRo ? 'Scazut' : 'Low';
  String get riskMedium => _isRo ? 'Mediu' : 'Medium';
  String get riskHigh => _isRo ? 'Ridicat' : 'High';
  String get assistantUnavailable => _isRo
      ? 'Asistentul nu a putut raspunde acum. Incearca din nou.'
      : 'The assistant could not answer right now. Try again.';
  String get askWhyNeedsAttention => _isRo
      ? 'De ce are nevoie de atentie acest stup?'
      : 'Why does this hive need attention?';
  String get askNextFieldAction => _isRo
      ? 'Care este urmatoarea actiune in teren?'
      : 'What is the next field action?';
  String get askTreatmentQuestion => _isRo
      ? 'Are nevoie de tratament sau doar monitorizare?'
      : 'Does it need treatment or only monitoring?';
  String get auto => 'Auto';
  String get english => 'English';
  String get romanian => 'Romana';
  String get secureNetworkBadge =>
      _isRo ? 'Autentificare securizata' : 'Secure sign-in';
  String get chooseNextAction =>
      _isRo ? 'Alege urmatoarea actiune' : 'Choose your next action';
  String get startSessionFast => _isRo
      ? 'Porneste rapid sesiunea din teren.'
      : 'Start your field session quickly.';
  String get apiaryOverview => _isRo ? 'Rezumat stupina' : 'Apiary overview';
  String get stayOnDashboard =>
      _isRo ? 'Ramai in control center' : 'Stay in the control center';
  String get addHive => _isRo ? 'Adauga stup' : 'Add hive';
  String get addHiveToApiary =>
      _isRo ? 'Adauga rapid un stup nou' : 'Add a new hive quickly';
  String get createApiaryFirst =>
      _isRo ? 'Creeaza mai intai o stupina' : 'Create an apiary first';

  String helloUser(String name) => _isRo ? 'Salut, $name' : 'Hello, $name';
  String connectedApiaries(int count) =>
      _isRo ? 'Conectat la $count stupine.' : 'Connected to $count apiaries.';
  String get alerts => _isRo ? 'Alerte' : 'Alerts';
  String get treatNow => _isRo ? 'Trateaza acum' : 'Treat now';
  String get feedNow => _isRo ? 'Hraneste' : 'Feed now';
  String get swarmRisk => _isRo ? 'Risc de roire' : 'Swarm risk';
  String get queenCheck => _isRo ? 'Confirma matca' : 'Confirm queen';
  String get varroaWatch =>
      _isRo ? 'Varroa sub observatie' : 'Varroa watchlist';
  String get monitorNormally =>
      _isRo ? 'Monitorizare normala' : 'Monitor normally';
  String get map => 'Map';
  String get fieldOverview => _isRo ? 'Vedere teren' : 'Field overview';
  String get openFeed => _isRo ? 'Deschide fluxul' : 'Open feed';
  String get varroaReport => _isRo ? 'Raport Varroa' : 'Varroa Report';
  String get recordFieldMeasurement =>
      _isRo ? 'Inregistreaza o masuratoare' : 'Record a field measurement';
  String get yourApiaries => _isRo ? 'Stupinele tale' : 'Your Apiaries';
  String get controlCenter => _isRo ? 'Control pe stupina' : 'Apiary Control';
  String get scanHiveForInspection =>
      _isRo ? 'Scaneaza stup pentru inspectie' : 'Scan Hive for inspection';
  String get openInspectionFlow =>
      _isRo ? 'Deschide fluxul de inspectie' : 'Open inspection flow';
  String get qrScanner => _isRo ? 'Scanner QR' : 'QR Scanner';
  String get alignHiveQr => _isRo
      ? 'Aliniaza codul QR al stupului in interiorul cadrului.'
      : 'Align the hive QR code inside the frame.';
  String get scanningTip => _isRo
      ? 'Poti scana codul stupului, de exemplu BV-01 sau hive:12.'
      : 'You can scan a hive code such as BV-01 or hive:12.';
  String get scanAHiveCode => _isRo
      ? 'Scaneaza un cod de stup pentru a deschide direct inspectia.'
      : 'Scan a hive code to open the inspection directly.';
  String get searchingHive => _isRo ? 'Caut stupul...' : 'Looking up hive...';
  String get hiveNotFound => _isRo
      ? 'Codul scanat nu corespunde niciunui stup din contul curent.'
      : 'The scanned code does not match any hive in the current account.';
  String get invalidQrCode => _isRo
      ? 'Codul QR nu este valid pentru un stup BeeACT.'
      : 'This QR code is not valid for a BeeACT hive.';
  String scannedCodeLabel(String code) =>
      _isRo ? 'Cod scanat: $code' : 'Scanned code: $code';
  String get enterCodeManually =>
      _isRo ? 'Introdu codul manual' : 'Enter code manually';
  String get hiveCode => _isRo ? 'Cod stup' : 'Hive code';
  String get openInspection => _isRo ? 'Deschide inspectia' : 'Open inspection';
  String get qrCode => _isRo ? 'Cod QR' : 'QR Code';
  String get beeActHiveCode => _isRo
      ? 'Cod BeeACT pentru scanare rapida'
      : 'BeeACT code for quick scanning';
  String get hiveReady => _isRo ? 'Stup pregatit' : 'Hive ready';
  String get scannedHiveOverview =>
      _isRo ? 'Rezumat rapid dupa scanare' : 'Quick scan overview';
  String get needsAttention => _isRo ? 'Necesita atentie' : 'Needs Attention';
  String get todaysPriorities =>
      _isRo ? 'Prioritatile de azi' : 'Today\'s priorities';
  String get priorityBoard => _isRo ? 'Tablou de prioritati' : 'Priority board';
  String get recommendedActions =>
      _isRo ? 'Actiuni recomandate' : 'Recommended actions';
  String get apiaryHealthScore =>
      _isRo ? 'Scor sanatate stupina' : 'Apiary Health Score';
  String healthScoreLabel(int value) => _isRo ? 'Scor $value' : 'Score $value';
  String get trend7d => '7d';
  String get trend30d => '30d';
  String trendDeltaLabel(int value) {
    final signed = value > 0 ? '+$value' : '$value';
    return signed;
  }

  String get excellent => _isRo ? 'Excelent' : 'Excellent';
  String get watchlist => _isRo ? 'Sub observatie' : 'Watchlist';
  String get critical => _isRo ? 'Critic' : 'Critical';
  String get weakColonies => _isRo ? 'Colonii slabe' : 'Weak colonies';
  String get elevatedVarroa => _isRo ? 'Varroa ridicat' : 'Elevated varroa';
  String get openPriorityBoard => _isRo
      ? 'Vezi stupii si alertele critice'
      : 'See critical hives and alerts';
  String get varroaHotspots => _isRo ? 'Hotspot-uri varroa' : 'Varroa hotspots';
  String get openAllAlerts =>
      _isRo ? 'Deschide toate alertele' : 'Open all alerts';
  String get weakHivesNeedFollowUp => _isRo
      ? 'Stupi slabi care cer verificare rapida.'
      : 'Weak hives that need a quick follow-up.';
  String get noWeakHivesNow => _isRo
      ? 'Nu exista stupi slabi in acest moment.'
      : 'No weak hives right now.';
  String get noVarroaHotspots => _isRo
      ? 'Nu exista hotspot-uri varroa peste pragul de atentie.'
      : 'No varroa hotspots above the attention threshold.';
  String get noPriorityAlerts => _isRo
      ? 'Nu exista alerte prioritare in acest moment.'
      : 'No priority alerts right now.';
  String inspectWeakHivesAction(int count) => _isRo
      ? 'Inspecteaza $count stupi slabi inainte de urmatorul zbor intens.'
      : 'Inspect $count weak hives before the next strong flight window.';
  String reviewVarroaAction(String apiaryName) => _isRo
      ? 'Verifica presiunea varroa in $apiaryName si pregateste tratamentul.'
      : 'Review varroa pressure in $apiaryName and prepare treatment.';
  String clearAlertsAction(int count) => _isRo
      ? 'Revizuieste cele mai noi $count alerte si confirma interventiile.'
      : 'Review the newest $count alerts and confirm interventions.';
  String get openWeakColonies =>
      _isRo ? 'Deschide stupii slabi' : 'Open weak colonies';
  String get reviewHotspots =>
      _isRo ? 'Revizuieste hotspot-urile' : 'Review hotspots';
  String get triageAlerts => _isRo ? 'Triaza alertele' : 'Triage alerts';
  String weakHiveCountLabel(int count) =>
      _isRo ? '$count stupi slabi' : '$count weak hives';
  String alertCountLabel(int count) =>
      _isRo ? '$count alerte' : '$count alerts';
  String varroaAverageLabel(double value) => _isRo
      ? 'Media varroa ${value.toStringAsFixed(1)}%'
      : '${value.toStringAsFixed(1)}% avg varroa';
  String get startInspection =>
      _isRo ? 'Porneste inspectia' : 'Start inspection';
  String get openHive => _isRo ? 'Deschide stupul' : 'Open hive';
  String get addTreatmentCta => _isRo ? 'Adauga tratament' : 'Add treatment';
  String get latestInspection =>
      _isRo ? 'Ultima inspectie' : 'Latest inspection';
  String get latestTreatment =>
      _isRo ? 'Ultimul tratament' : 'Latest treatment';
  String get noInspectionHistory => _isRo
      ? 'Nu exista inca istoric de inspectii pentru acest stup.'
      : 'No inspection history yet for this hive.';
  String get noTreatmentHistory => _isRo
      ? 'Nu exista inca tratamente pentru acest stup.'
      : 'No treatments recorded yet for this hive.';
  String get apiaryContext => _isRo ? 'Context stupina' : 'Apiary context';
  String get attentionNeeded => _isRo ? 'Necesita atentie' : 'Needs attention';
  String get stableHive => _isRo ? 'Stabil' : 'Stable';
  String get thrivingHive => _isRo ? 'Foarte bun' : 'Thriving';
  String get totalHives => _isRo ? 'Stupi' : 'Hives';
  String get totalAlerts => _isRo ? 'Alerte' : 'Alerts';
  String get hiveStrength => _isRo ? 'Puterea familiilor' : 'Hive strength';
  String get weak => _isRo ? 'Slabi' : 'Weak';
  String get medium => _isRo ? 'Medii' : 'Medium';
  String get strong => _isRo ? 'Puternici' : 'Strong';
  String get weakHives => _isRo ? 'Stupi slabi' : 'Weak hives';
  String get mediumHives => _isRo ? 'Stupi medii' : 'Medium hives';
  String get strongHives => _isRo ? 'Stupi puternici' : 'Strong hives';
  String get tapToOpenRelevantHives => _isRo
      ? 'Atinge o bara pentru a deschide stupii din categoria respectiva.'
      : 'Tap a bar to open the hives from that category.';
  String get varroaPressure => _isRo ? 'Presiune varroa' : 'Varroa pressure';
  String get noVarroaSignalsYet => _isRo
      ? 'Nu exista inca semnale varroa pentru aceasta stupina.'
      : 'No varroa signals yet for this apiary.';
  String percentLabel(int value) => '$value%';
  String get openApiary => _isRo ? 'Deschide stupina' : 'Open apiary';
  String get noApiariesYet => _isRo
      ? 'Nu exista stupine. Creeaza una pentru a debloca stupi, rapoarte varroa si harta.'
      : 'No apiaries yet. Create one to unlock hives, varroa reporting and map views.';

  String get createApiary => _isRo ? 'Creeaza stupina' : 'Create Apiary';
  String get apiaryName => _isRo ? 'Nume stupina' : 'Apiary name';
  String get latitude => 'Latitude';
  String get longitude => 'Longitude';
  String get notes => _isRo ? 'Notite' : 'Notes';
  String get saveApiary => _isRo ? 'Salveaza stupina' : 'Save Apiary';
  String get failedCreateApiary =>
      _isRo ? 'Crearea stupinei a esuat' : 'Failed to create apiary';

  String get createHive => _isRo ? 'Creeaza stup' : 'Create Hive';
  String apiaryLabel(String name) => _isRo ? 'Stupina: $name' : 'Apiary: $name';
  String get hiveName => _isRo ? 'Nume stup' : 'Hive name';
  String get hiveType => _isRo ? 'Tip stup' : 'Hive type';
  String get queenYear => _isRo ? 'An matca' : 'Queen year';
  String get status => _isRo ? 'Status' : 'Status';
  String get saveHive => _isRo ? 'Salveaza stupul' : 'Save Hive';
  String get failedCreateHive =>
      _isRo ? 'Crearea stupului a esuat' : 'Failed to create hive';
  String get hivesInThisApiary =>
      _isRo ? 'Stupii din aceasta stupina' : 'Hives in this apiary';
  String get noHivesYet => _isRo ? 'Nu exista stupi inca.' : 'No hives yet.';

  String get inspection => _isRo ? 'Inspectie' : 'Inspection';
  String get treatment => _isRo ? 'Tratament' : 'Treatment';
  String get hiveTypeLabel => _isRo ? 'Tip stup' : 'Hive Type';
  String get queenYearLabel => _isRo ? 'An matca' : 'Queen Year';
  String get unknown => _isRo ? 'Necunoscut' : 'Unknown';
  String get statusLabel => _isRo ? 'Status' : 'Status';
  String get recentInspections =>
      _isRo ? 'Inspectii recente' : 'Recent Inspections';
  String get noInspectionsYet => _isRo
      ? 'Nu exista inspectii inca. Adauga prima verificare in teren pentru acest stup.'
      : 'No inspections yet. Add the first field check for this hive.';
  String get recentTreatments =>
      _isRo ? 'Tratamente recente' : 'Recent Treatments';
  String get noTreatmentsYet => _isRo
      ? 'Nu exista tratamente inregistrate.'
      : 'No treatments recorded yet.';
  String broodHoneyPollen(int brood, int honey, int pollen) => _isRo
      ? 'Puiet $brood • Miere $honey • Polen $pollen'
      : 'Brood $brood • Honey $honey • Pollen $pollen';

  String get addInspection => _isRo ? 'Adauga inspectie' : 'Add Inspection';
  String hiveLabel(String name) => _isRo ? 'Stup: $name' : 'Hive: $name';
  String get rapidInspectionMode =>
      _isRo ? 'Inspectie rapida de teren' : 'Rapid field inspection';
  String get inspectInSeconds => _isRo
      ? 'Inregistreaza starea stupului in cateva atingeri.'
      : 'Capture hive condition in just a few taps.';
  String get inspectionDateLabel =>
      _isRo ? 'Data inspectiei' : 'Inspection date';
  String get quickStatus => _isRo ? 'Status rapid' : 'Quick status';
  String get queenStatus => _isRo ? 'Status matca' : 'Queen status';
  String get tapBestMatch => _isRo
      ? 'Alege varianta care se potriveste cel mai bine.'
      : 'Choose the option that fits best.';
  String get queenNotSeen => _isRo ? 'Matca nevazuta' : 'Queen not seen';
  String get colonyStrength => _isRo ? 'Puterea coloniei' : 'Colony strength';
  String get tapNumbersFast => _isRo
      ? 'Atinge rapid numarul de rame observate.'
      : 'Tap the observed frame count quickly.';
  String get howDidColonyBehave =>
      _isRo ? 'Cum s-a comportat colonia?' : 'How did the colony behave?';
  String get calmTemperament => _isRo ? 'Calma' : 'Calm';
  String get activeTemperament => _isRo ? 'Activa' : 'Active';
  String get agitatedTemperament => _isRo ? 'Agitata' : 'Agitated';
  String get quickFieldFlags =>
      _isRo ? 'Marcaje rapide din teren' : 'Quick field flags';
  String get tapToBuildNotes => _isRo
      ? 'Atinge observatiile care trebuie adaugate in notite.'
      : 'Tap observations to build your notes.';
  String get lowStoresFlag => _isRo ? 'Stocuri scazute' : 'Low stores';
  String get goodBroodPatternFlag =>
      _isRo ? 'Puiet uniform' : 'Good brood pattern';
  String get queenCellsFlag => _isRo ? 'Botci observate' : 'Queen cells seen';
  String get needsFeedingFlag => _isRo ? 'Necesita hranire' : 'Needs feeding';
  String get optionalShortNotes => _isRo
      ? 'Optional, doar daca vrei context suplimentar.'
      : 'Optional, only if you want extra context.';
  String get dateYmd => _isRo ? 'Data (AAAA-LL-ZZ)' : 'Date (YYYY-MM-DD)';
  String get queenSeen => _isRo ? 'Matca vazuta' : 'Queen seen';
  String get broodFrames => _isRo ? 'Rame cu puiet' : 'Brood frames';
  String get honeyFrames => _isRo ? 'Rame cu miere' : 'Honey frames';
  String get pollenFrames => _isRo ? 'Rame cu polen' : 'Pollen frames';
  String get temperament => _isRo ? 'Temperament' : 'Temperament';
  String get saveInspection => _isRo ? 'Salveaza inspectia' : 'Save Inspection';
  String get failedCreateInspection =>
      _isRo ? 'Crearea inspectiei a esuat' : 'Failed to create inspection';

  String get addTreatment => _isRo ? 'Adauga tratament' : 'Add Treatment';
  String get rapidTreatmentLog =>
      _isRo ? 'Tratament rapid de teren' : 'Rapid field treatment';
  String get logTreatmentInSeconds => _isRo
      ? 'Inregistreaza tratamentul in cateva atingeri.'
      : 'Log the treatment in just a few taps.';
  String get treatmentDateLabel =>
      _isRo ? 'Data tratamentului' : 'Treatment date';
  String get treatmentType => _isRo ? 'Tip tratament' : 'Treatment type';
  String get chooseTreatmentPurpose => _isRo
      ? 'Alege scopul principal al interventiei.'
      : 'Choose the main purpose of this intervention.';
  String get varroaControlTreatment =>
      _isRo ? 'Control varroa' : 'Varroa control';
  String get varroaControlTreatmentHint => _isRo
      ? 'Interventie pentru reducerea presiunii de varroa.'
      : 'Intervention used to reduce varroa pressure.';
  String get feedingSupportTreatment =>
      _isRo ? 'Hranire de suport' : 'Feeding support';
  String get feedingSupportTreatmentHint => _isRo
      ? 'Sprijin pentru rezerve scazute sau lipsa culesului.'
      : 'Support for low stores or forage gaps.';
  String get queenSupportTreatment =>
      _isRo ? 'Suport pentru matca' : 'Queen support';
  String get queenSupportTreatmentHint => _isRo
      ? 'Actiune legata de matca sau reorganizarea familiei.'
      : 'Action related to queen handling or colony rework.';
  String get tapProductOrWriteCustom => _isRo
      ? 'Alege un produs uzual sau scrie unul personalizat.'
      : 'Choose a common product or enter a custom one.';
  String get doseAppliedFlag => _isRo ? 'Doza aplicata' : 'Dose applied';
  String get followUpNeededFlag =>
      _isRo ? 'Necesita follow-up' : 'Follow-up needed';
  String get goodAcceptanceFlag => _isRo ? 'Acceptare buna' : 'Good acceptance';
  String get monitorNextVisitFlag =>
      _isRo ? 'Monitorizare la urmatoarea vizita' : 'Monitor next visit';
  String get oxalicAcidProduct => 'Oxalic Acid';
  String get formicAcidProduct => 'Formic Acid';
  String get thymolProduct => 'Thymol';
  String get syrupProduct => _isRo ? 'Sirop 1:1' : '1:1 syrup';
  String get pattyProduct => _isRo ? 'Turta proteica' : 'Protein patty';
  String get proteinMixProduct => _isRo ? 'Mix proteic' : 'Protein mix';
  String get queenCageProduct => _isRo ? 'Cusca pentru matca' : 'Queen cage';
  String get queenMarkerProduct => _isRo ? 'Marker matca' : 'Queen marker';
  String get supportKitProduct =>
      _isRo ? 'Kit suport familie' : 'Colony support kit';
  String get productName => _isRo ? 'Nume produs' : 'Product name';
  String get saveTreatment => _isRo ? 'Salveaza tratamentul' : 'Save Treatment';
  String get failedCreateTreatment =>
      _isRo ? 'Crearea tratamentului a esuat' : 'Failed to create treatment';

  String get operationalFeed => _isRo ? 'Flux operational' : 'Operational feed';
  String get noAlertsYet => _isRo
      ? 'Nu exista alerte inca. Cand backend-ul genereaza evenimente, vor aparea aici.'
      : 'No alerts yet. When backend rules raise events, they will appear here.';
  String locationLabel(double latitude, double longitude) => _isRo
      ? 'Locatie: ${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}'
      : 'Location: ${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';

  String get mapOverview => _isRo ? 'Vedere harta' : 'Map Overview';
  String get fieldOverviewTitle =>
      _isRo ? 'Privire de ansamblu' : 'Field Overview';
  String mapPointSummary(int apiaries, int varroa) => _isRo
      ? '$apiaries puncte stupine • $varroa puncte varroa'
      : '$apiaries apiary points • $varroa varroa points';
  String get apiaries => _isRo ? 'Stupine' : 'Apiaries';
  String get noApiaryCoordinatesYet => _isRo
      ? 'Nu exista coordonate pentru stupine inca.'
      : 'No apiary coordinates available yet.';
  String get varroaHeatPoints => _isRo ? 'Puncte varroa' : 'Varroa Heat Points';
  String get noVarroaReportsYet => _isRo
      ? 'Nu exista rapoarte varroa pe harta.'
      : 'No varroa reports mapped yet.';
  String intensityLabel(double value) => _isRo
      ? 'intensitate ${value.toStringAsFixed(2)}%'
      : '${value.toStringAsFixed(2)}% intensity';

  String get apiary => _isRo ? 'Stupina' : 'Apiary';
  String usingApiaryCoordinates(String name) => _isRo
      ? 'Coordonatele stupinei $name sunt folosite implicit.'
      : 'Using $name coordinates by default.';
  String get method => _isRo ? 'Metoda' : 'Method';
  String get mitesCount => _isRo ? 'Numar acarieni' : 'Mites count';
  String get sampleSize => _isRo ? 'Marime esantion' : 'Sample size';
  String get saveReport => _isRo ? 'Salveaza raportul' : 'Save Report';
  String get failedCreateVarroaReport => _isRo
      ? 'Crearea raportului varroa a esuat'
      : 'Failed to create varroa report';
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ro'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
