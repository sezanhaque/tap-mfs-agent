/// Device-security feature configuration.
///
/// Single edit point for whether the security gate runs in debug/profile builds.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
library;

/// When true, all device-security checks are skipped in non-release
/// (debug/profile) builds so developers aren't gated by debug-build, debugger
/// and ADB findings. Release builds always enforce.
///
/// Flutter analog of the Customer App's `SecurityUtils.evaluate()` guard
/// `if (BuildConfig.DEBUG) return emptyList()`. Flip to `false` to exercise the
/// gate in a debug build.
const bool kBypassSecurityInDebugBuilds = false;
