import 'package:awesome_notifications/awesome_notifications.dart';

class NotificationService {
  static const String channelKey = 'release_channel';

 
  static const String smallIcon = 'resource://drawable/ic_stat_truck';


  static Future<void> initialize() async {
    await AwesomeNotifications().initialize(
      smallIcon, // define o small icon padrão do app
      [
        NotificationChannel(
          channelKey: channelKey,
          channelName: 'Liberações de Caminhões',
          channelDescription: 'Notificações quando seu caminhão for liberado',
          importance: NotificationImportance.High,
          channelShowBadge: true,
          enableLights: true,
          enableVibration: true,
        ),
      ],
      debug: true,
    );

    AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onActionReceived,
      // onNotificationCreatedMethod: _onNotificationCreated, // se quiser usar
      // onDismissActionReceivedMethod: _onDismissReceived,   // se quiser usar
    );
  }

  /// Callback ao tocar/agir na notificação
  @pragma('vm:entry-point')
  static Future<void> _onActionReceived(ReceivedAction action) async {
    // Ex.: navegar para uma tela
    // MyApp.navigatorKey.currentState?.pushNamed('/detalhes', arguments: action);
  }

  /// (Opcional) outros listeners
  // @pragma('vm:entry-point')
  // static Future<void> _onNotificationCreated(ReceivedNotification n) async {}
  // @pragma('vm:entry-point')
  // static Future<void> _onDismissReceived(ReceivedAction a) async {}

  /// Solicita permissão (Android 13+ / iOS)
  static Future<bool> requestPermission() async {
    var allowed = await AwesomeNotifications().isNotificationAllowed();
    if (!allowed) {
      allowed = await AwesomeNotifications()
          .requestPermissionToSendNotifications();
    }
    return allowed;
  }

  /// Notificação imediata
  static Future<void> showReleaseNow({
    required int id,
    required String motorista,
  }) async {
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: id,
          channelKey: channelKey,
          title: '🚚 Caminhão liberado',
          body: 'Olá $motorista, seu caminhão foi liberado para descarregar!',
          icon: smallIcon, // reforça o small icon na notificação
          notificationLayout: NotificationLayout.Default,
          autoDismissible: true,
        ),
      );
    } catch (e) {
      // ignore: avoid_print
      print('Erro ao disparar notificação imediata: $e');
    }
  }

  /// Notificação agendada para a data/hora de liberação
  static Future<void> scheduleRelease({
    required int id,
    required String motorista,
    required DateTime liberacaoDate,
  }) async {
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: id,
          channelKey: channelKey,
          title: '🚚 Caminhão liberado',
          body: 'Olá $motorista, seu caminhão foi liberado para descarregar!',
          icon: smallIcon,
          autoDismissible: true,
        ),
        schedule: NotificationCalendar.fromDate(
          date: liberacaoDate,
          allowWhileIdle: true,
          preciseAlarm: true,
        ),
      );
    } catch (e) {
      // ignore: avoid_print
      print('Erro ao agendar notificação: $e');
    }
  }

  /// Utilitários (opcionais)
  static Future<void> cancelById(int id) =>
      AwesomeNotifications().cancel(id);

  static Future<void> cancelAll() =>
      AwesomeNotifications().cancelAll();
}
