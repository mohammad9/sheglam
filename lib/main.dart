import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sheglam/discoutpage.dart';
import 'package:sheglam/launchpage.dart';
import 'package:sheglam/profilepage.dart';
import 'package:sheglam/firebase_messaging_service.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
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

  void _toggleTheme(bool isDark) {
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
      debugShowCheckedModeBanner: false,
      title: 'Navbar with WebView & Settings',
      theme: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: _showLaunch
          ? LaunchPage(onContinue: _enterApp)
          : MainScreen(
              isDarkMode: _isDarkMode,
              onThemeToggle: _toggleTheme,
            ),
      routes: {
        '/home': (context) => MainScreen(
              isDarkMode: _isDarkMode,
              onThemeToggle: _toggleTheme,
            ),
      },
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
  final FirebaseMessagingService _firebaseMessagingService = FirebaseMessagingService();
  late PageController _pageController;
  int? _previousPageIndex; // تتبع الصفحة السابقة قبل فتح WebPage
  final GlobalKey<_WebPageState> _webPageKey = GlobalKey<_WebPageState>();

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
    // Initialize Firebase Messaging after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _firebaseMessagingService.initialize(context);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _previousPageIndex = null; // Reset عند التنقل عبر bottom bar
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _openWeb(String url) {
    setState(() {
      print("openweb called");
      _webUrl = url;
      _previousPageIndex = _selectedIndex; // حفظ الصفحة الحالية قبل فتح WebPage
    });
  }

  Future<void> _closeWeb() async {
    if (_previousPageIndex != null) {
      // التحقق من أن WebView يمكنه العودة للخلف
      if (_webPageKey.currentState != null) {
        final canGoBack = await _webPageKey.currentState!._controller.canGoBack();
        if (canGoBack) {
          // العودة داخل WebView (مثل من صفحة وصف المنتج إلى صفحة المنتجات)
          await _webPageKey.currentState!._controller.goBack();
          return;
        }
      }

      // إذا لم يكن هناك صفحة سابقة في WebView، العودة إلى Home
      setState(() {
        _selectedIndex = _previousPageIndex!;
        _previousPageIndex = null;
      });
      _pageController.animateToPage(
        _selectedIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mainPages = [
      HomePage(openWeb: _openWeb),
      ProfilePage(),
      // SettingsPage(
      //   isDarkMode: widget.isDarkMode,
      //   onThemeToggle: widget.onThemeToggle,
      // ),
      ItemsScreen(openWeb: _openWeb),
    ];

    return Scaffold(
      body: Stack(
        children: [
          // الصفحات الرئيسية مع swipe
          PageView(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            children: mainPages,
          ),
          // WebPage كـ overlay عندما يكون مفتوح
          if (_previousPageIndex != null)
            Positioned.fill(
              child: PopScope(
                canPop: false,
                onPopInvokedWithResult: (bool didPop, dynamic result) async {
                  if (!didPop) {
                    // عند الضغط على زر Back، نستدعي _closeWeb بدلاً من الخروج من التطبيق
                    await _closeWeb();
                  }
                },
                child: Stack(
                  children: [
                    WebPage(
                      key: _webPageKey,
                      url: _webUrl,
                      onBack: () async => await _closeWeb(),
                    ),

                    // 👈 Edge swipe detector (30px فقط)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: 24, // حافة صغيرة جدًا
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onHorizontalDragEnd: (details) {
                          if (details.primaryVelocity != null && details.primaryVelocity! > 400) {
                            _closeWeb();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          // BottomNavigationBarItem(icon: Icon(Icons.person), label: "حسابي"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
          BottomNavigationBarItem(icon: Icon(Icons.percent), label: "Discounts")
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
      "url": "https://www.qitaa.space/shop?search=&order=&attribute_value=&attribute_value=27-547",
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
  final VoidCallback? onBack;
  const WebPage({
    required this.url,
    this.onBack,
    super.key,
  });

  @override
  State<WebPage> createState() => _WebPageState();
}

class _WebPageState extends State<WebPage> {
  late final WebViewController _controller;
  bool _isLoading = true;

  // Expose controller for external access
  WebViewController get controller => _controller;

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

  Future<void> _handleBack() async {
    // التحقق من أن WebView يمكنه العودة للخلف
    if (await _controller.canGoBack()) {
      // العودة داخل WebView (مثل من صفحة وصف المنتج إلى صفحة المنتجات)
      await _controller.goBack();
    } else {
      // إذا لم يكن هناك صفحة سابقة في WebView، العودة إلى Home
      if (widget.onBack != null) {
        widget.onBack!();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _handleBack,
              )
            : null,
        title: const Text('Store'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller.reload(),
          ),
        ],
      ),
      body: _isLoading ? const Center(child: CircularProgressIndicator()) : WebViewWidget(controller: _controller),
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
          title: Text("Settings", style: TextStyle(fontSize: 22) //, fontWeight: FontWeight.bold),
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

// Widget لمنع swipe left داخل WebView
class _SwipeRightBlocker extends StatefulWidget {
  final Widget child;

  const _SwipeRightBlocker({required this.child});

  @override
  State<_SwipeRightBlocker> createState() => _SwipeRightBlockerState();
}

class _SwipeRightBlockerState extends State<_SwipeRightBlocker> {
  double? _startX;
  int? _pointerId;
  bool _blockingSwipeLeft = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) {
        _startX = event.position.dx;
        _pointerId = event.pointer;
        _blockingSwipeLeft = false;
      },
      onPointerMove: (event) {
        if (_pointerId == event.pointer && _startX != null) {
          final double deltaX = event.position.dx - _startX!;
          // إذا كان swipe left (من اليمين لليسار)، منعه
          if (deltaX < -5) {
            setState(() {
              _blockingSwipeLeft = true;
            });
          }
        }
      },
      onPointerUp: (event) {
        if (_pointerId == event.pointer) {
          _pointerId = null;
          if (_blockingSwipeLeft) {
            setState(() {
              _blockingSwipeLeft = false;
            });
          }
          _startX = null;
        }
      },
      onPointerCancel: (event) {
        if (_pointerId == event.pointer) {
          _pointerId = null;
          if (_blockingSwipeLeft) {
            setState(() {
              _blockingSwipeLeft = false;
            });
          }
          _startX = null;
        }
      },
      child: AbsorbPointer(
        absorbing: _blockingSwipeLeft,
        child: widget.child,
      ),
    );
  }
}

// Widget للتعامل مع swipe gestures للعودة من WebPage
class _SwipeBackDetector extends StatefulWidget {
  final Widget child;
  final VoidCallback onSwipeBack;

  const _SwipeBackDetector({
    required this.child,
    required this.onSwipeBack,
  });

  @override
  State<_SwipeBackDetector> createState() => _SwipeBackDetectorState();
}

class _SwipeBackDetectorState extends State<_SwipeBackDetector> {
  double? _startX;
  double? _currentX;
  bool _isSwipeLeft = false; // لتتبع إذا كان swipe left
  static const double _edgeThreshold = 30.0; // المسافة من الحافة اليسرى
  static const double _swipeThreshold = 80.0; // الحد الأدنى لمسافة swipe

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // استخدام opaque لمنع gestures من الوصول لـ WebView
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (details) {
        _startX = details.globalPosition.dx;
        _currentX = _startX;
        _isSwipeLeft = false;
      },
      onHorizontalDragUpdate: (details) {
        if (_startX != null) {
          _currentX = details.globalPosition.dx;
          final double deltaX = _currentX! - _startX!;

          // إذا كان swipe left (من اليمين لليسار)، منعه تماماً
          if (deltaX < 0) {
            _isSwipeLeft = true;
            // لا نسمح للحركة بالاستمرار
            return;
          }
        }
      },
      onHorizontalDragEnd: (details) {
        // فقط معالجة swipe right (من اليسار لليمين)
        if (_startX != null && _currentX != null && !_isSwipeLeft) {
          final double deltaX = _currentX! - _startX!;
          final double velocity = details.primaryVelocity ?? 0;

          // فقط swipe RIGHT (من اليسار لليمين) مسموح
          // deltaX > 0 يعني swipe من اليسار لليمين
          // primaryVelocity > 0 يعني swipe من اليسار لليمين

          // التحقق من swipe من الحافة اليسرى
          final bool isFromLeftEdge = _startX! <= _edgeThreshold;

          // التحقق من swipe right (من اليسار لليمين)
          final bool isSwipeRight = deltaX > 0 && velocity >= 0;

          if (isFromLeftEdge) {
            // swipe من الحافة اليسرى - يجب أن يكون swipe right
            if (deltaX > _swipeThreshold || velocity > 400) {
              widget.onSwipeBack();
            }
          } else if (isSwipeRight && (deltaX > _swipeThreshold || velocity > 600)) {
            // swipe right سريع من أي مكان في الشاشة
            widget.onSwipeBack();
          }
        }
        _startX = null;
        _currentX = null;
        _isSwipeLeft = false;
      },
      // منع جميع gestures الأخرى من الوصول لـ WebView عند swipe left
      onTap: () {},
      onLongPress: () {},
      child: widget.child,
    );
  }
}
