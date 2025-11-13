import 'package:flutter/material.dart';
import 'package:sheglam/launchpage.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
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

  void _enterApp(){
    setState(() {
      _showLaunch = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Navbar with WebView & Settings',
      theme: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: _showLaunch
      ? LaunchPage(onContinue: _enterApp)
      :MainScreen(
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

  void _openWeb(String url){
    setState(() {
      _webUrl = url;
      _selectedIndex=1;
    });
  }

  @override
  Widget build(BuildContext context){
    final pages = [
      HomePage(openWeb: _openWeb),
      WebPage(url: _webUrl),
      SettingsPage(
        isDarkMode: widget.isDarkMode,
        onThemeToggle: widget.onThemeToggle,
      ),
    ];


    return Scaffold(
      //appBar: AppBar(
       // title: const Text('Sheglam'),
        //centerTitle: true,
      //),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Store'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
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
      "image": "https://i.ibb.co/jZw5nCD6/makeup-2.jpg",
      "url": "https://www.qitaa.space/shop",
    },
    {
      "title": "ملابس نسائية",
      "image": "https://i.ibb.co/ns14Bm2j/qitaa.jpg",
      "url": "https://store.qitaa.space",
    },
    {
      "title": "ملابس الاطفال",
      "image": "https://i.ibb.co/Jwc8hWhk/kids.jpg",
      "url" : "https://kids.qitaa.space",
    },
    {
      "title": "المنتجات الكورية",
      "image": "https://i.ibb.co/1JPxq6c2/makeup.jpg",
      "url" : "https://www.qitaa.space/shop?search=&order=&attribute_value=&attribute_value=27-547",
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return InkWell(
            onTap:()=> openWeb(item['url']!),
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
                    child: Image.network(
                      item['image']!,
                      height: double.infinity,
                      width: double.infinity,
                      fit:BoxFit.cover,
                    ),
                  ),
                Container(
                  color :Colors.black.withAlpha(72),
                ),
                Center(
                  child : Text(
                    item['title']!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(color: Colors.black, blurRadius: 15)
                      ]
                    ) ,
                  )
                )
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
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatefulWidget{
  final bool isDarkMode;
  final Function(bool) onThemeToggle;

  const SettingsPage({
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
    void _toggleSwtich(bool value){
      setState(() {
        _darkMode = value;
      });
      widget.onThemeToggle(value);
    }


  @override
  Widget build(BuildContext context){
    return ListView(
      children: [
        const ListTile(
          title: Text(
            "Settings",
            style: TextStyle(fontSize: 22)//, fontWeight: FontWeight.bold),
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
