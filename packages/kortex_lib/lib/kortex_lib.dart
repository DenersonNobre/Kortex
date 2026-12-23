/// Umbrella barrel re-exporting all twelve Kortex runtime packages: `kortex`,
/// `kortex_br`, `kortex_core`, `kortex_firebase`, `kortex_forms`,
/// `kortex_l10n`, `kortex_persist`, `kortex_rest`, `kortex_router`,
/// `kortex_sqlite`, `kortex_supabase`, and `kortex_widgets`. Prefer importing
/// the specific package directly to avoid pulling unused platform dependencies.
library;

export 'package:kortex/kortex.dart';
export 'package:kortex_br/kortex_br.dart';
export 'package:kortex_core/kortex_core.dart';
export 'package:kortex_firebase/kortex_firebase.dart';
export 'package:kortex_forms/kortex_forms.dart';
export 'package:kortex_l10n/kortex_l10n.dart';
export 'package:kortex_persist/kortex_persist.dart';
export 'package:kortex_rest/kortex_rest.dart';
export 'package:kortex_router/kortex_router.dart';
export 'package:kortex_sqlite/kortex_sqlite.dart';
export 'package:kortex_supabase/kortex_supabase.dart';
export 'package:kortex_widgets/kortex_widgets.dart';
