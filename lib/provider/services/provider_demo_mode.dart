/// Global Master Configuration for Provider UI Demo Mode.
///
/// In Demo Mode (default: [isEnabled] = true):
/// - Every Provider UI screen can be opened, viewed, and tested without live backend APIs.
/// - Forms, dropdowns, filters, and action buttons remain interactive and locally stateful.
/// - Realistic, consistent demo data is presented across all modules.
/// - No fake tokens, fake network calls, or invalid backend mutations are performed.
///
/// To switch off Demo Mode once backend APIs are integrated:
/// - Set [ProviderDemoMode.isEnabled] to false, OR call [ProviderDemoMode.disable()].
/// - All screens will immediately revert to live backend API requests.
class ProviderDemoMode {
  /// Master toggle for Provider UI Demo Mode.
  static bool isEnabled = true;

  /// Enables Provider Demo Mode.
  static void enable() {
    isEnabled = true;
  }

  /// Disables Provider Demo Mode.
  static void disable() {
    isEnabled = false;
  }
}

