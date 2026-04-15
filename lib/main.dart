import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:weather_alert/services/notification_service.dart';
import 'package:weather_alert/services/weather_service.dart';
// TODO: Run `flutterfire configure` to generate `firebase_options.dart`
// import 'firebase_options.dart';

// Background message handler for FCM
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  NotificationService.showDangerAlert(
    id: message.messageId.hashCode,
    title: message.notification?.title ?? "WAKE UP: WEATHER DANGER",
    body: message.notification?.body ?? "Please check the weather conditions immediately.",
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase (Needs flutterfire configure)
  try {
    // await Firebase.initializeApp(
    //   options: DefaultFirebaseOptions.currentPlatform,
    // );
    
    // Set up Local Notifications
    await NotificationService.initialize();

    // Firebase Messaging Background Handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    
    // Firebase Messaging Foreground Handler
    NotificationService.setupFirebaseMessaging();
    
    // Request permission for push notifications
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  } catch (e) {
    debugPrint("Firebase not initialized yet. Please run flutterfire configure.");
  }

  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather Alert',
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(
          primary: Colors.deepPurpleAccent,
          secondary: Colors.redAccent,
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? weatherData;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  Future<void> _fetchWeather() async {
    setState(() => isLoading = true);
    final data = await WeatherService.getCurrentWeather();
    setState(() {
      weatherData = data;
      isLoading = false;
    });
  }

  void _simulateDangerAlert() {
    NotificationService.showDangerAlert(
      id: 999,
      title: 'TORNADO WARNING',
      body: 'Take cover immediately! Extreme weather detected in your area.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Alert Dash', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _fetchWeather(),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
          ),
        ),
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(
                Icons.wb_cloudy_outlined,
                size: 100,
                color: Colors.white70,
              ),
              const SizedBox(height: 24),
              if (isLoading)
                const CircularProgressIndicator(color: Colors.deepPurpleAccent)
              else if (weatherData != null)
                Column(
                  children: [
                    Text(
                      '${weatherData!['current_weather']['temperature']}°C',
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Wind: ${weatherData!['current_weather']['windspeed']} km/h',
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                )
              else
                const Text(
                  'Could not fetch weather data.\nEnsure Location gets permitted.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.redAccent, fontSize: 16),
                ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _simulateDangerAlert,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 10,
                  ),
                  icon: const Icon(Icons.warning_amber_rounded, size: 28),
                  label: const Text(
                    'SIMULATE DANGER ALERT',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
