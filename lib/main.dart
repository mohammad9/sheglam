import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sheglam/launchpage.dart';
import 'package:sheglam/profilepage.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'firebase_options.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

// Top-level function to handle background messages
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (kDebugMode) {
    print('Handling background message: ${message.messageId}');
    print('Title: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
  }
}

Future<void> _initializeLocalNotifications() async {
  const AndroidInitializationSettings initializationSettingsAndroid =
  AndroidInitializationSettings('@drawable/ic_stat_icon_transparentbg');

  const DarwinInitializationSettings initializationSettingsIOS =
  DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      if (kDebugMode) {
        print('Notification tapped: ${response.payload}');
      }
    },
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  final messaging = FirebaseMessaging.instance;

  final settings = await messaging.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );

  if (kDebugMode) {
    print('Permission granted: ${settings.authorizationStatus}');
  }

  try {
    String? token = await messaging.getToken();

    if (kDebugMode) {
      print('Registration Token=$token');
    }
  } catch (e) {
    print('Error getting FCM token: $e');
  }

  // Initialize local notifications
  await _initializeLocalNotifications();

  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _showLaunch = true;
  bool _isDarkMode = false;
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _setupFirebaseMessaging();
  }

  void _setupFirebaseMessaging() {
    // Handle foreground notification
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('Received foreground message: ${message.messageId}');
      }

      if (message.notification != null) {
        _showLocalNotification(
          message.notification!.title ?? 'Notification',
          message.notification!.body ?? '',
          message.data,
        );
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((
      RemoteMessage message,
    ) {
      if (kDebugMode) {
        print('Notification tapped: ${message.messageId}');
      }
      _handleNotificationTap(message);
    });

    FirebaseMessaging.instance.getInitialMessage().then((
      RemoteMessage? message,
    ) {
      if (message != null) {
        if (kDebugMode) {
          print('App opened from terminated state: ${message.messageId}');
        }
        _handleNotificationTap(message);
      }
    });
  }

  Future<void> _showLocalNotification(
      String title,
      String body,
      Map<String, dynamic> data,
      ) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'default_channel',
      'Default Notifications',
      channelDescription: 'Default notification channel',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      data.hashCode,
      title,
      body,
      notificationDetails,
      payload: data.toString(),
    );
  }

  void _handleNotificationTap(
    RemoteMessage message,
  ) {
    if (_showLaunch) {
      setState(() {
        _showLaunch = false;
      });
    }
  }

  void _toggleTheme(
    bool isDark,
  ) {
    setState(() {
      _isDarkMode = isDark;
    });
  }

  void _enterApp() {
    setState(() {
      _showLaunch = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Navbar with WebView & Settings',
      theme: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: _showLaunch
          ? LaunchPage(onContinue: _enterApp)
          : MainScreen(
              isDarkMode: _isDarkMode,
              onThemeToggle: _toggleTheme,
            ),
    );
  }
}

class MainScreen extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool) onThemeToggle;

  const MainScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  String _webUrl = 'https://qitaa2.odoo.com/shop';

  void _onItemTapped(int index) => setState(() => _selectedIndex = index);

  //void _onItemTapped(int index){
  // if (index == 0) setState(() => _selectedIndex = 0);
  //if (index == 1) setState(() => _selectedIndex = 2);
  //}
  void _openWeb(String url) {
    setState(() {
      _webUrl = url;
      _selectedIndex = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(openWeb: _openWeb),
      ProfilePage(),
      SettingsPage(
        isDarkMode: widget.isDarkMode,
        onThemeToggle: widget.onThemeToggle,
      ),
      WebPage(url: _webUrl),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        //currentIndex: _selectedIndex == 2 ? 1: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "حسابي"),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings), label: 'Settings'),
          //BottomNavigationBarItem(icon: Icon(Icons.shop), label: 'Store'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final Function(String) openWeb;

  HomePage({required this.openWeb, super.key});

  final List<Map<String, String>> items = [
    {
      "title": "المكياج\n والعناية بالبشرة",
      "image": "assets/category_images/makeup.png",
      "url": "https://www.qitaa.space/shop",
    },
    {
      "title": "ملابس نسائية",
      "image": "assets/category_images/qitaa.png",
      "url": "https://store.qitaa.space/shop",
    },
    {
      "title": "ملابس الاطفال",
      "image": "assets/category_images/kids.png",
      "url": "https://kids.qitaa.space/shop",
    },
    {
      "title": "المنتجات الكورية",
      "image": "assets/category_images/korea.jpg",
      "url":
          "https://www.qitaa.space/shop?search=&order=&attribute_value=&attribute_value=27-547",
    },
    {
      "title": "المنزلية",
      "image": "assets/category_images/home2.png",
      "url": "https://home.qitaa.space/shop",
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Image.asset(
          'assets/logo2.png',
          height: 55,
        ),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return InkWell(
            onTap: () => openWeb(item['url']!),
            child: Container(
              height: 120,
              margin: const EdgeInsets.symmetric(vertical: 8),
              //padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blueAccent,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      item['image']!,
                      height: double.infinity,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Container(
                    color: Colors.black.withAlpha(72),
                  ),
                  Center(
                      child: Text(
                    item['title']!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 26,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        shadows: [Shadow(color: Colors.black, blurRadius: 15)]),
                  ))
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class WebPage extends StatefulWidget {
  final String url;

  const WebPage({required this.url, super.key});

  @override
  State<WebPage> createState() => _WebPageState();
}

class _WebPageState extends State<WebPage> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.url))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            setState(() => _isLoading = false);
          },
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Store'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller.reload(),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SizedBox.expand(
              child: WebViewWidget(controller: _controller),
            ),
      /*
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
      */
    );
  }
}

class SettingsPage extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool) onThemeToggle;

  const SettingsPage({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late bool _darkMode;

  @override
  void initState() {
    super.initState();
    _darkMode = widget.isDarkMode;
  }

  void _toggleSwtich(bool value) {
    setState(() {
      _darkMode = value;
    });
    widget.onThemeToggle(value);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const ListTile(
          title: Text("Settings",
              style: TextStyle(fontSize: 22) //, fontWeight: FontWeight.bold),
              ),
        ),
        const Divider(),
        SwitchListTile(
          title: Text("Dark Mode"),
          value: _darkMode,
          onChanged: _toggleSwtich,
          secondary: Icon(Icons.dark_mode),
        )
      ],
    );
  }
}
