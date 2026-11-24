import 'dart:convert';

import 'package:agentapp/controller/about_controller.dart';
import 'package:agentapp/controller/add_money_otp_controller.dart';
import 'package:agentapp/controller/auth_controller.dart';
import 'package:agentapp/controller/customer_onboarding_controller.dart';
import 'package:agentapp/controller/home_controller.dart';
import 'package:agentapp/controller/localization_controller.dart';
import 'package:agentapp/controller/notification_controller.dart';
import 'package:agentapp/controller/order_controller.dart';
import 'package:agentapp/controller/pin_change_controller.dart';
import 'package:agentapp/controller/registration_controller.dart';
import 'package:agentapp/controller/sign_in_controller.dart';
import 'package:agentapp/controller/splash_controller.dart';
import 'package:agentapp/controller/tap_limit_controller.dart';
import 'package:agentapp/controller/theme_controller.dart';
import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/controller/user_status_controller.dart';
import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/model/response/language_model.dart';
import 'package:agentapp/data/repository/auth_repo.dart';
import 'package:agentapp/data/repository/customer_onboarding_repo.dart';
import 'package:agentapp/data/repository/home_repo.dart';
import 'package:agentapp/data/repository/language_repo.dart';
import 'package:agentapp/data/repository/menu_repo.dart';
import 'package:agentapp/data/repository/notification_repo.dart';
import 'package:agentapp/data/repository/order_repo.dart';
import 'package:agentapp/data/repository/registration_repo.dart';
import 'package:agentapp/data/repository/sign_in_repo.dart';
import 'package:agentapp/data/repository/splash_repo.dart';
import 'package:agentapp/data/repository/trns_repo.dart';
import 'package:agentapp/data/repository/user_status_repo.dart';
import 'package:agentapp/data/repository/add_money_repo.dart';
import 'package:agentapp/controller/add_money_controller.dart';
import 'package:agentapp/data/security/security_data_source.dart';
import 'package:agentapp/data/security/security_repository_impl.dart';
import 'package:agentapp/domain/security/evaluate_device_security.dart';
import 'package:agentapp/presentation/security/security_gate_service.dart';
import 'package:agentapp/presentation/security/sensitive_screen_service.dart';
import 'package:agentapp/data/connectivity/reachability_repository_impl.dart';
import 'package:agentapp/domain/connectivity/check_reachability.dart';
import 'package:agentapp/presentation/connectivity/connectivity_gate_service.dart';
import 'package:agentapp/presentation/app_update/app_update_gate_service.dart';
import 'package:agentapp/data/api/services/app_config_api_service.dart';
import 'package:agentapp/data/api/services/customer_onboarding_api_service.dart';
import 'package:agentapp/src/core/receipt/data/sources/receipt_details_api_service.dart';
import 'package:agentapp/data/api/services/sign_in_api_service.dart';
import 'package:agentapp/data/api/services/trns_api_service.dart';
import 'package:agentapp/src/core/receipt/bloc/receipt_download_bloc.dart';
import 'package:agentapp/src/core/receipt/data/receipt_repository_impl.dart';
import 'package:agentapp/src/core/receipt/domain/receipt_repository.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/src/features/statement/data/repositories/statement_repository_impl.dart';
import 'package:agentapp/src/features/statement/domain/repositories/statement_repository.dart';
import 'package:agentapp/src/shared/helpers/agent_kit_logger.dart';
import 'package:agentapp/src/shared/helpers/agent_printer_prefs.dart';
import 'package:agentapp/src/shared/helpers/agent_receipt_defaults.dart';
import 'package:agentapp/receipt_kit/platform/pigeon_printer_transport.dart';
import 'package:agentapp/receipt_kit/printer/printer.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Map<String, Map<String, String>>> init() async {
  // Core
  final sharedPreferences = await SharedPreferences.getInstance();
  Get.lazyPut(() => sharedPreferences);
  Get.lazyPut(
    () => ApiClient(
      appBaseUrl: AppConstants.BASE_URL,
      sharedPreferences: Get.find(),
    ),
  );

  // Retrofit services — they share the ApiClient's Dio, so they inherit the same
  // interceptor chain (auth headers, payload encryption, session handling,
  // pinning). Params for these GETs travel as a typed EncryptedQueryPayload in
  // @Extras(); see data/api/services/.
  Get.lazyPut(
    () => SignInApiService(
      Get.find<ApiClient>().dioClient,
      baseUrl: AppConstants.BASE_URL,
    ),
    fenix: true,
  );
  Get.lazyPut(
    () => CustomerOnboardingApiService(
      Get.find<ApiClient>().dioClient,
      baseUrl: AppConstants.BASE_URL,
    ),
    fenix: true,
  );
  Get.lazyPut(
    () => TrnsApiService(
      Get.find<ApiClient>().dioClient,
      baseUrl: AppConstants.BASE_URL,
    ),
    fenix: true,
  );
  Get.lazyPut(
    () => ReceiptDetailsApiService(
      Get.find<ApiClient>().dioClient,
      baseUrl: AppConstants.BASE_URL,
    ),
    fenix: true,
  );
  Get.lazyPut(
    () => AppConfigApiService(
      Get.find<ApiClient>().dioClient,
      baseUrl: AppConstants.BASE_URL,
    ),
    fenix: true,
  );

  // Repository
  Get.lazyPut(
    () => SplashRepo(
      sharedPreferences: Get.find(),
      apiClient: Get.find(),
      appConfigApiService: Get.find(),
    ),
  );
  Get.lazyPut(
    () => UserStatusRepo(sharedPreferences: Get.find(), apiClient: Get.find()),
  );
  Get.lazyPut(
    () => SignInRepo(
      sharedPreferences: Get.find(),
      apiClient: Get.find(),
      signInApiService: Get.find(),
    ),
  );
  Get.lazyPut(
    () =>
        RegistrationRepo(sharedPreferences: Get.find(), apiClient: Get.find()),
  );
  Get.lazyPut(
    () => HomeRepo(sharedPreferences: Get.find(), apiClient: Get.find()),
  );

  Get.lazyPut(() => LanguageRepo());
  Get.lazyPut(
    () => AuthRepo(apiClient: Get.find(), sharedPreferences: Get.find()),
  );
  Get.lazyPut(
    () =>
        NotificationRepo(apiClient: Get.find(), sharedPreferences: Get.find()),
  );
  Get.lazyPut(
    () => OrderRepo(apiClient: Get.find(), sharedPreferences: Get.find()),
  );
  Get.lazyPut(
    () => TrnsRepo(
      sharedPreferences: Get.find(),
      apiClient: Get.find(),
      trnsApiService: Get.find(),
    ),
  );
  Get.lazyPut<StatementRepository>(
    () => StatementRepositoryImpl(
      Get.find<ApiClient>(),
      isListed: ReceiptService.isServiceValueImplemented,
    ),
    fenix: true,
  );

  Get.lazyPut(
    () => MenuRepo(sharedPreferences: Get.find(), apiClient: Get.find()),
  );
  // Global: the receipt dialog opens from
  // the statement and utility bill screens without a route.
  Get.lazyPut<ReceiptRepository>(
    () => ReceiptRepositoryImpl(Get.find<ReceiptDetailsApiService>()),
    fenix: true,
  );
  Get.lazyPut(
    () => CustomerOnboardingRepo(
      sharedPreferences: Get.find(),
      apiClient: Get.find(),
      customerOnboardingApiService: Get.find(),
    ),
  );

  // Controller
  Get.lazyPut(() => ThemeController(sharedPreferences: Get.find()));
  Get.lazyPut(() => SplashController(splashRepo: Get.find()));
  Get.lazyPut(() => UserStatusController(userStatusRepo: Get.find()));
  Get.lazyPut(
    () =>
        SignInController(signInRepo: Get.find(), sharedPreferences: Get.find()),
  );
  Get.lazyPut(() => RegistrationController(regRepo: Get.find()));
  Get.lazyPut(() => HomeController(homeRepo: Get.find()));

  Get.lazyPut(() => LocalizationController(sharedPreferences: Get.find()));
  Get.lazyPut(() => AuthController(authRepo: Get.find()));
  Get.lazyPut(() => NotificationController(notificationRepo: Get.find()));
  Get.lazyPut(() => OrderController(orderRepo: Get.find()));
  Get.lazyPut(
    () => TrnsController(sharedPreferences: Get.find(), trnsRepo: Get.find()),
  );

  Get.lazyPut(
    () => AddMoneyRepo(apiClient: Get.find(), sharedPreferences: Get.find()),
  );
  Get.lazyPut(
    () => AddMoneyController(
      addMoneyRepo: Get.find(),
      sharedPreferences: Get.find(),
    ),
  );

  Get.lazyPut(() => AddMoneyOtpController());

  Get.lazyPut(
    () => PinChangeController(
      sharedPreferences: Get.find(),
      menuRepo: Get.find(),
    ),
  );
  Get.lazyPut(() => AboutController(sharedPreferences: Get.find()));
  Get.lazyPut(() => TapLimitController(sharedPreferences: Get.find()));
  // One print job owner for the app: a job outlives the dialog and sheet
  // that started it. Rasterised with the app font so Bangla prints.
  Get.put<PrintJobService>(
    PrintJobService(
      PrintJobBloc(
        transport: PigeonPrinterTransport(logger: const AgentKitLogger()),
        logger: const AgentKitLogger(),
        prefs: AgentPrinterPrefs(Get.find<SharedPreferences>()),
        testPageStrings: agentPrintTestPageStrings,
        render: rendererOver(
          (job, profile) async => (await PrintRasterizer(
            profile: profile,
            fontFamily: 'Roboto',
          ).render(job.document)).bands,
        ),
      ),
    ),
    permanent: true,
  );
  // Permanent: the listener above the Navigator and every caller share it.
  Get.put<ReceiptDownloadBloc>(
    ReceiptDownloadBloc(Get.find<ReceiptRepository>()),
    permanent: true,
  );
  Get.lazyPut(
    () => CustomerOnboardingController(
      repository: Get.find(),
      sharedPreferences: Get.find(),
    ),
  );

  // Fund transfer is scoped to its entry route via FundTransferBinding.

  // Get.lazyPut(() =>
  //     TokenHistoryRepo(sharedPreferences: Get.find(), apiClient: Get.find()));
  // Get.lazyPut(() => TokenHistoryController(
  //     tokenHistoryRepo: Get.find(), sharedPreferences: Get.find()));

  // Security gate (PART A) — permanent process-lifetime service.
  final securityDataSource = SecurityDataSource();
  Get.put<SecurityGateService>(
    SecurityGateService(
      evaluate: EvaluateDeviceSecurity(
        SecurityRepositoryImpl(securityDataSource),
      ),
      dataSource: securityDataSource,
    ),
    permanent: true,
  );

  // Force update / maintenance gate — permanent process-lifetime service;
  // raised from splash by SplashController.checkAppUpdateGate().
  Get.put<AppUpdateGateService>(AppUpdateGateService(), permanent: true);

  // Sensitive-screen guard (FLAG_SECURE + overlay defense) — driven off GetX
  // routing; permanent process-lifetime service.
  Get.put<SensitiveScreenService>(SensitiveScreenService(), permanent: true);

  // No-internet gate (PART B) — permanent process-lifetime service.
  final reachabilityRepo = ReachabilityRepositoryImpl();
  Get.put<ConnectivityGateService>(
    ConnectivityGateService(
      checkReachability: CheckReachability(reachabilityRepo),
      repository: reachabilityRepo,
    ),
    permanent: true,
  );

  // Retrieving localized data
  Map<String, Map<String, String>> languages = {};

  for (LanguageModel languageModel in AppConstants.languages) {
    String jsonStringValues = await rootBundle.loadString(
      'assets/language/${languageModel.languageCode}.json',
    );
    Map<String, dynamic> mappedJson = jsonDecode(jsonStringValues);
    Map<String, String> json = {};
    mappedJson.forEach((key, value) {
      json[key] = value.toString();
    });
    languages['${languageModel.languageCode}_${languageModel.countryCode}'] =
        json;
  }
  return languages;
}
