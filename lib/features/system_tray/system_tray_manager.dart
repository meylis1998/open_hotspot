import 'package:system_tray/system_tray.dart';
import 'package:window_manager/window_manager.dart';

class SystemTrayManager {
  final SystemTray _systemTray = SystemTray();
  final Menu _menu = Menu();

  bool _isRunning = false;

  Future<void> initialize() async {
    await _systemTray.initSystemTray(
      title: 'OpenHotspot',
      iconPath: 'assets/icons/app_icon.ico',
    );

    await _buildMenu();

    _systemTray.registerSystemTrayEventHandler((eventName) {
      if (eventName == kSystemTrayEventClick ||
          eventName == kSystemTrayEventRightClick) {
        _systemTray.popUpContextMenu();
      }
    });
  }

  Future<void> _buildMenu() async {
    final menuItems = <MenuItemBase>[
      MenuItemLabel(
        label: _isRunning ? 'Stop Hotspot' : 'Start Hotspot',
        onClicked: (_) {
          // Handled by the UI layer via callbacks
        },
      ),
      MenuSeparator(),
      MenuItemLabel(
        label: 'Show Window',
        onClicked: (_) async {
          await windowManager.show();
          await windowManager.focus();
        },
      ),
      MenuSeparator(),
      MenuItemLabel(
        label: 'Exit',
        onClicked: (_) async {
          await windowManager.destroy();
        },
      ),
    ];

    await _menu.buildFrom(menuItems);
    await _systemTray.setContextMenu(_menu);
  }

  void updateForRunningState() {
    _isRunning = true;
    _buildMenu();
    _systemTray.setToolTip('OpenHotspot - Running');
  }

  void updateForStoppedState() {
    _isRunning = false;
    _buildMenu();
    _systemTray.setToolTip('OpenHotspot - Stopped');
  }

  void dispose() {
    _systemTray.destroy();
  }
}
