import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;

  void _toggleTheme(bool isDark) {
    setState(() {
      _isDarkMode = isDark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Navbar with WebView & Settings',
      theme: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: MainScreen(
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
      "title": "Glam Store",
      "image": "https://qitaa2.odoo.com/web/image/12434-dfc24d44/1_Page_146.webp",
      "url": "https://qitaa2.odoo.com/shop",
    },
    {
      "title": "GitHub",
      "image": "https://cdn-icons-png.flaticon.com/512/25/25231.png",
      "url": "https://github.com",
    },
    {
      "title": "Google",
      "image": "https://www.google.com/images/branding/googlelogo/2x/googlelogo_color_160x56dp.png",
      "url": "https://www.google.com",
    },
    {
      "title": "Fast",
      "image":"https://fast.com/assets/favicons/favicon-96x96.png",
      "url": "https://fast.com",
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
            /*
            onTap: () async {
              final service = AirtableService();

              // show loading spinner while fetching
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) =>
                const Center(child: CircularProgressIndicator()),
              );

              // Fetch data from Airtable
              final description = await service.fetchRecords();

              // Close loading dialog
              Navigator.pop(context);

              // Show modal with InfoPage
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                builder: (context) {
                  final screenHeight = MediaQuery.of(context).size.height;
                  final screenWidth = MediaQuery.of(context).size.width;
                  return Container(
                    height: screenHeight * 0.9,
                    width: screenWidth * 0.9,
                    padding: const EdgeInsets.all(16),
                    child: InfoPage(
                      title: item['title']!,
                      url: item['url']!,
                      description: description, // <-- pulled from Airtable
                      openWeb: openWeb,
                    ),
                  );
                },
              );
            },
            */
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
                      fontSize: 24,
                      color: Colors.white,
                      shadows: [
                        Shadow(color: Colors.black, blurRadius: 8)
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
