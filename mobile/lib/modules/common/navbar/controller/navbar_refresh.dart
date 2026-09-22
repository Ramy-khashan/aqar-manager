class NavbarRefresh {
  NavbarRefresh._();
  static void Function({bool resetToHome})? _handler;
  static final List<void Function()> _dataListeners = [];
  static void Function()? propertyDetailsReload;

  static void bind(void Function({bool resetToHome}) handler) {
    _handler = handler;
  }

  static void addDataListener(void Function() listener) {
    _dataListeners.add(listener);
  }

  static void removeDataListener(void Function() listener) {
    _dataListeners.remove(listener);
  }

  static void reload({bool resetToHome = true, bool reloadData = true}) {
    _handler?.call(resetToHome: resetToHome);
    if (!reloadData) return;
    for (final listener in List<void Function()>.from(_dataListeners)) {
      listener();
    }
  }

  static void reloadProperty() {
    propertyDetailsReload?.call();
  }
}
