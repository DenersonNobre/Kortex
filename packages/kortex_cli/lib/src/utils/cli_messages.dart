/// Centralized user-facing CLI messages (English).
abstract final class KortexCliMessages {
  // ---------------------------------------------------------------------------
  // General / usage
  // ---------------------------------------------------------------------------
  static const String cliDescription =
      'kortex_cli — Scaffolding for Kortex apps';
  static const String usageHeader = 'Usage:';
  static const String optionsHeader = 'Options:';
  static const String argumentsHeader = 'Arguments:';
  static const String examplesHeader = 'Examples:';

  static const String usageHelpLine =
      '  kortex help [command]                 Shows general or command-specific help';
  static const String usageVersionLine =
      '  kortex --version                      Shows the CLI version';

  static const String optionForce =
      '  --force               Overwrites existing generated files';
  static const String optionDryRun =
      '  --dry-run             Shows the files without writing to disk';
  static const String optionPlatforms =
      '  --platforms=<list>    Platforms passed to `flutter create`';
  static const String optionOrg =
      '  --org=<org>           Organization passed to `flutter create`';
  static const String optionNoFlutterCreate =
      '  --no-flutter-create   Skips `flutter create` on the `create` command';
  static const String optionNoPub =
      '  --no-pub              Skips `flutter pub get` at the end';

  static String versionLine(String version) => 'kortex_cli $version';

  static String invalidHelpCommand(String target) =>
      'Invalid command for help: $target';

  static String invalidCommand(String args) => 'Invalid command: $args';

  static String helpHint(String commandName) =>
      'Use "kortex help $commandName" to see help.';

  static String ioError(String error) => 'I/O error: $error';

  static String dryRunTarget(String path) => '[dry-run] Target: $path';
  static String dryRunFile(String relativePath) => '  + $relativePath';
  static String dryRunWouldRunFlutterCreate(String appName) =>
      '[dry-run] Would run: flutter create --no-pub $appName';
  static String dryRunEnsureKortexDependency(String fileName) =>
      '  ~ $fileName (ensure kortex_lib dependency)';

  // ---------------------------------------------------------------------------
  // Options parsing
  // ---------------------------------------------------------------------------
  static String unknownOption(String arg) => 'Unknown option: $arg';
  static String missingValueForFlag(String flag) => 'Missing value for $flag.';

  // ---------------------------------------------------------------------------
  // Path guard / file writer
  // ---------------------------------------------------------------------------
  static String invalidName(String field, String name) =>
      'Invalid $field "$name": use only letters, digits, "_" or "-" '
      '(no spaces, dots or path separators).';

  static String refuseOverwrite(String relativePath) =>
      'Refusing to overwrite existing file: $relativePath (use --force).';

  static String pathTraversalRejected(String relativePath) =>
      'Path traversal rejected: "$relativePath".';

  static String absolutePathRejected(String relativePath) =>
      'Absolute path rejected: "$relativePath".';

  static String pathEscapesWorkingDirectory(String relativePath) =>
      'Path escapes the working directory: "$relativePath".';

  static String pathTraversesSymlink(String relativePath) =>
      'Path traverses a symbolic link: "$relativePath".';

  static String couldNotResolveOutputRoot(String rootPath) =>
      'Could not resolve output root: $rootPath.';

  static String fileAlreadyExists(String relativePath) =>
      'File already exists: $relativePath (use --force to overwrite).';

  // ---------------------------------------------------------------------------
  // create command
  // ---------------------------------------------------------------------------
  static const String createUsage =
      'kortex create [app_name] [options]     Creates a Flutter project + Kortex structure';
  static const String createOptionForce =
      '  --force                  Overwrites existing generated files';
  static const String createOptionDryRun =
      '  --dry-run                Shows the files without writing to disk';
  static const String createOptionPlatforms =
      '  --platforms=<list>       Platforms passed to `flutter create`';
  static const String createOptionOrg =
      '  --org=<org>              Organization passed to `flutter create`';
  static const String createOptionNoFlutterCreate =
      '  --no-flutter-create      Skips `flutter create`';
  static const String createOptionNoPub =
      '  --no-pub                 Skips `flutter pub get` at the end';

  static const String createExampleBasic = '  kortex create my_app';
  static const String createExamplePlatforms =
      '  kortex create my_app --platforms=android,ios --org=com.example';
  static const String createExampleDryRun = '  kortex create my_app --dry-run';
  static const String createExampleNoFlutter =
      '  kortex create my_app --no-flutter-create --no-pub';

  static const String missingAppNameForCreate =
      'Missing <app_name> for "create".';
  static const String promptAppName = 'App name: ';
  static const String promptOrg = 'Organization (optional): ';
  static const String promptPlatforms =
      'Platforms (optional, comma-separated): ';

  static String directoryExistsNotEmpty(String appName) =>
      'Directory already exists and is not empty: $appName (use --force to overwrite).';

  static String flutterCreateFailed(int exitCode, String details) =>
      'flutter create failed (exit $exitCode): $details';

  static String flutterPubGetFailed(int exitCode, String details) =>
      'flutter pub get failed (exit $exitCode): $details';

  static String appCreated(String appName, String path) =>
      'App "$appName" created at $path';

  // ---------------------------------------------------------------------------
  // init command
  // ---------------------------------------------------------------------------
  static const String initUsage =
      'kortex init [app_name] [options]       Initializes Kortex structure in the current directory';
  static const String initOptionForce =
      '  --force                  Overwrites existing generated files';
  static const String initOptionDryRun =
      '  --dry-run                Shows the files without writing to disk';
  static const String initOptionNoPub =
      '  --no-pub                 Skips `flutter pub get` at the end';

  static const String initExampleBasic = '  kortex init';
  static const String initExampleNamed = '  kortex init my_app';
  static const String initExampleDryRun = '  kortex init --dry-run';
  static const String initExampleNoPub = '  kortex init my_app --no-pub';

  static String appInitialized(String path) =>
      'Kortex app initialized at $path';

  // ---------------------------------------------------------------------------
  // module command
  // ---------------------------------------------------------------------------
  static const String moduleUsage =
      'kortex module <module_name> [entity] [--force]  Creates a feature-first module (base + initial feature)';

  static const String moduleArgModuleName =
      '  module_name              Module name (snake_case)';
  static const String moduleArgEntity =
      '  entity                   Entity name (optional; default: singular of module_name)';

  static const String moduleOptionForce =
      '  --force                  Overwrites existing generated files';
  static const String moduleOptionNoWire =
      '  --no-wire                Does not automatically register the module in AppModule';

  static const String moduleExampleBasic = '  kortex module clients';
  static const String moduleExampleWithEntity =
      '  kortex module clients client';
  static const String moduleExampleForce =
      '  kortex module orders order --force';

  static const String moduleMissingArgs =
      'Usage: kortex module <module_name> [entity].';

  static String moduleCreated(String moduleName, String base) =>
      'Module "$moduleName" created at $base';

  // ---------------------------------------------------------------------------
  // feature command
  // ---------------------------------------------------------------------------
  static const String featureUsage =
      'kortex feature <module_name> <feature_name> [entity] [--force]  Creates a feature in a module';

  static const String featureArgModuleName =
      '  module_name              Existing module name';
  static const String featureArgFeatureName =
      '  feature_name             Feature name (snake_case)';
  static const String featureArgEntity =
      '  entity                   Entity name (optional; default: singular of module_name)';

  static const String featureOptionForce =
      '  --force                  Overwrites existing generated files';

  static const String featureExampleBasic =
      '  kortex feature clients save_client';
  static const String featureExampleWithEntity =
      '  kortex feature clients edit_client client';
  static const String featureExampleForce =
      '  kortex feature orders cancel_order order --force';

  static const String featureMissingArgs =
      'Usage: kortex feature <module_name> <feature_name> [entity].';

  static String featureCreated(String featureName, String base) =>
      'Feature "$featureName" created at $base';

  // ---------------------------------------------------------------------------
  // page command
  // ---------------------------------------------------------------------------
  static const String pageUsage =
      'kortex page <module_name> <page_name> [entity] [--force]  Creates a feature/view in lib/modules/<module_name>/features/<page_name>/';

  static const String pageArgModuleName =
      '  module_name              Module name';
  static const String pageArgPageName =
      '  page_name                Page/feature name (snake_case)';
  static const String pageArgEntity =
      '  entity                   Entity name (optional; default: singular of module_name)';

  static const String pageOptionForce =
      '  --force                  Overwrites existing generated files';

  static const String pageExampleBasic = '  kortex page clients client_detail';
  static const String pageExampleWithEntity =
      '  kortex page clients list_clients client';
  static const String pageExampleForce =
      '  kortex page orders order_detail order --force';

  static const String pageMissingArgs =
      'Usage: kortex page <module_name> <page_name> [entity].';

  static String pageCreated(String pageName, String base) =>
      'Page "$pageName" created at $base';

  // ---------------------------------------------------------------------------
  // Field names (validation context)
  // ---------------------------------------------------------------------------
  static const String fieldAppName = 'app name';
  static const String fieldModuleName = 'module name';
  static const String fieldEntityName = 'entity name';
  static const String fieldFeatureName = 'feature name';
  static const String fieldPageName = 'page name';
}
