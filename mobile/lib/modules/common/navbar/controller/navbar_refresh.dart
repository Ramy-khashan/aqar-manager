class NavbarRefresh {
  NavbarRefresh._();
  static void Function({bool resetToHome})? _handler;

  static void bind(void Function({bool resetToHome}) handler) {
    _handler = handler;
  }

  static void reload({bool resetToHome = true}) {
    _handler?.call(resetToHome: resetToHome);
  }
}
