import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    // Inicializar timezone
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/La_Paz'));

    // Configuración de Android
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // Configuración de iOS
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Manejar cuando el usuario toca la notificación
    print('Notificación tocada: ${response.payload}');
  }

  Future<void> requestPermissions() async {
    // Solicitar permisos en iOS
    await _notifications
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );

    // Solicitar permisos en Android 13+
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // Programar notificaciones diarias 3 veces al día
  Future<void> scheduleDailyFinancialReminders() async {
    await initialize();
    await requestPermissions();

    // Cancelar notificaciones previas
    await _notifications.cancelAll();

    // Notificación 1: Mañana (9:00 AM)
    await _scheduleNotification(
      id: 1,
      title: '☀️ Buenos días - SaveSmart',
      body: '¡Revisa tu balance del día y registra tus gastos matutinos!',
      hour: 9,
      minute: 0,
    );

    // Notificación 2: Tarde (14:00 PM)
    await _scheduleNotification(
      id: 2,
      title: '🌤️ Recordatorio - SaveSmart',
      body: '¿Ya registraste tus gastos de la mañana? Mantén tu presupuesto al día.',
      hour: 14,
      minute: 0,
    );

    // Notificación 3: Noche (20:00 PM)
    await _scheduleNotification(
      id: 3,
      title: '🌙 Resumen del día - SaveSmart',
      body: '¡Cierra tu día! Revisa tus gastos y ve tu progreso financiero.',
      hour: 20,
      minute: 0,
    );

    print('✅ Notificaciones diarias programadas (9:00, 14:00, 20:00)');
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      _nextInstanceOfTime(hour, minute),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminders',
          'Recordatorios Diarios',
          channelDescription: 'Notificaciones para recordarte gestionar tus finanzas',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // Si ya pasó la hora hoy, programar para mañana
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  // Notificación con recomendación personalizada
  Future<void> showFinancialRecommendation({
    required String title,
    required String message,
  }) async {
    await initialize();

    await _notifications.show(
      999,
      title,
      message,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'recommendations',
          'Recomendaciones Financieras',
          channelDescription: 'Consejos y alertas financieras personalizadas',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  // Notificación de alerta de presupuesto
  Future<void> showBudgetAlert({
    required String category,
    required double spent,
    required double limit,
  }) async {
    await initialize();

    final percentage = (spent / limit * 100).toStringAsFixed(0);
    
    await _notifications.show(
      998,
      '⚠️ Alerta de Presupuesto',
      'Has gastado $percentage% de tu presupuesto en $category (${spent.toStringAsFixed(2)} Bs. de ${limit.toStringAsFixed(2)} Bs.)',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'budget_alerts',
          'Alertas de Presupuesto',
          channelDescription: 'Notificaciones cuando te acercas al límite de tu presupuesto',
          importance: Importance.max,
          priority: Priority.max,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  // Cancelar todas las notificaciones
  Future<void> cancelAll() async {
    await _notifications.cancelAll();
    print('🔕 Todas las notificaciones canceladas');
  }

  // Verificar si las notificaciones están programadas
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }
}
