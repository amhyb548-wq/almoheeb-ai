
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const AlMohaidAIApp());
}

class AlMohaidAIApp extends StatelessWidget {
  const AlMohaidAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'المهيب للذكاء الاصطناعي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.grey,
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.amber,
          centerTitle: true,
          elevation: 0,
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: Colors.black,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.amber),
          bodyMedium: TextStyle(color: Colors.amber),
          titleLarge: TextStyle(color: Colors.amber),
          titleMedium: TextStyle(color: Colors.amber),
          titleSmall: TextStyle(color: Colors.amber),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[900],
          hintStyle: const TextStyle(color: Colors.amber),
          labelStyle: const TextStyle(color: Colors.amber),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide.none,
          ),
        ),
        buttonTheme: const ButtonThemeData(
          buttonColor: Colors.amber,
          textTheme: ButtonTextTheme.primary,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber,
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/logo.png', // Placeholder for a logo, user would add this
              width: 150,
              height: 150,
            ),
            const SizedBox(height: 20),
            const Text(
              'المهيب للذكاء الاصطناعي',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.amber,
              ),
            ),
            const SizedBox(height: 10),
            const CircularProgressIndicator(color: Colors.amber),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _apiKey = ''; // User can set this in settings
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, String>> _messages = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    if (_messageController.text.isEmpty) return;

    final String message = _messageController.text;
    setState(() {
      _messages.add({'sender': 'user', 'text': message});
      _messageController.clear();
    });

    _scrollToBottom();

    if (_apiKey.isEmpty) {
      setState(() {
        _messages.add({'sender': 'ai', 'text': 'الرجاء إدخال مفتاح API الخاص بك في الإعدادات.'});
      });
      _scrollToBottom();
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'contents': [
            {
              'parts': [
                {'text': message}
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final String aiResponse = data['candidates'][0]['content']['parts'][0]['text'];
        setState(() {
          _messages.add({'sender': 'ai', 'text': aiResponse});
        });
      } else {
        setState(() {
          _messages.add({'sender': 'ai', 'text': 'حدث خطأ: ${response.statusCode} - ${response.body}'});
        });
      }
    } catch (e) {
      setState(() {
        _messages.add({'sender': 'ai', 'text': 'حدث خطأ في الاتصال: $e'});
      });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المهيب للذكاء الاصطناعي'),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Colors.black,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/logo.png', // Placeholder for a logo
                    width: 60,
                    height: 60,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'المهيب للذكاء الاصطناعي',
                    style: TextStyle(
                      color: Colors.amber,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.chat, color: Colors.amber),
              title: const Text('المحادثة', style: TextStyle(color: Colors.amber)),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.star, color: Colors.amber),
              title: const Text('الميزات المتقدمة', style: TextStyle(color: Colors.amber)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProFeaturesScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings, color: Colors.amber),
              title: const Text('الإعدادات', style: TextStyle(color: Colors.amber)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SettingsScreen(onApiKeySaved: (key) {
                    setState(() {
                      _apiKey = key;
                    });
                  })),
                );
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(8.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isUser = message['sender'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5.0),
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.amber : Colors.grey[800],
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                    child: Text(
                      message['text']!,
                      style: TextStyle(color: isUser ? Colors.black : Colors.amber),
                      textAlign: isUser ? TextAlign.right : TextAlign.left,
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: const TextStyle(color: Colors.amber),
                    decoration: InputDecoration(
                      hintText: 'اكتب رسالتك هنا...', 
                      hintStyle: TextStyle(color: Colors.amber.withOpacity(0.7)),
                      suffixIcon: const Icon(Icons.mic, color: Colors.amber), // Placeholder for voice input
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                FloatingActionButton(
                  onPressed: _sendMessage,
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProFeaturesScreen extends StatelessWidget {
  const ProFeaturesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الميزات المتقدمة'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: const <Widget>[
            FeatureCard(
              title: 'البحث المتقدم',
              description: 'استخدم قدرات البحث الفائقة للعثور على المعلومات بدقة وسرعة.',
              icon: Icons.search,
            ),
            FeatureCard(
              title: 'بناء المواقع',
              description: 'أنشئ مواقع ويب احترافية بسهولة باستخدام الذكاء الاصطناعي.',
              icon: Icons.web,
            ),
            FeatureCard(
              title: 'تحليل البيانات العميقة',
              description: 'احصل على رؤى قيمة من بياناتك باستخدام أدوات تحليل متقدمة.',
              icon: Icons.analytics,
            ),
            FeatureCard(
              title: 'توليد النصوص الإبداعية',
              description: 'اكتب قصصًا، مقالات، ومحتوى إبداعي فريد بمساعدة الذكاء الاصطناعي.',
              icon: Icons.lightbulb,
            ),
            FeatureCard(
              title: 'الترجمة الذكية',
              description: 'ترجمة فورية ودقيقة للنصوص بين لغات متعددة.',
              icon: Icons.translate,
            ),
          ],
        ),
      ),
    );
  }
}

class FeatureCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const FeatureCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey[900],
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: Colors.amber, size: 40),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: ElevatedButton(
                      onPressed: () {
                        // Implement feature specific action here
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('تم تفعيل ميزة $title مجانًا!')), 
                        );
                      },
                      child: const Text('تفعيل مجاني'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  final Function(String) onApiKeySaved;

  const SettingsScreen({super.key, required this.onApiKeySaved});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _apiKeyController = TextEditingController();

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'مفتاح API الخاص بـ Google AI Studio',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.amber),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _apiKeyController,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'أدخل مفتاح API الخاص بك هنا',
                hintStyle: TextStyle(color: Colors.amber.withOpacity(0.7)),
              ),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  widget.onApiKeySaved(_apiKeyController.text);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم حفظ مفتاح API بنجاح!')), 
                  );
                  Navigator.pop(context);
                },
                child: const Text('حفظ مفتاح API'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

