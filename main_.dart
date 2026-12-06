import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

// assets/ folder ko phone ke andar local http server se serve karte hain,
// taaki Firebase (jo http/https maangta hai) sahi chale.
Future<HttpServer> startServer() async {
  HttpServer server;
  try {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8765);
  } catch (_) {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  }
  server.listen((HttpRequest req) async {
    var path = req.uri.path;
    if (path == '/' || path.isEmpty) path = '/bexos.html';
    try {
      final data = await rootBundle.load('assets$path');
      req.response.headers.contentType = _type(path);
      req.response.headers.set('Cache-Control', 'no-cache');
      req.response.add(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    } catch (_) {
      req.response.statusCode = HttpStatus.notFound;
    }
    await req.response.close();
  });
  return server;
}

ContentType _type(String p) {
  if (p.endsWith('.html')) return ContentType.html;
  if (p.endsWith('.js')) return ContentType('application', 'javascript', charset: 'utf-8');
  if (p.endsWith('.css')) return ContentType('text', 'css', charset: 'utf-8');
  if (p.endsWith('.jpg') || p.endsWith('.jpeg')) return ContentType('image', 'jpeg');
  if (p.endsWith('.png')) return ContentType('image', 'png');
  return ContentType.binary;
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0xFFFAF9F6),
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const BexosApp());
}

class BexosApp extends StatelessWidget {
  const BexosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Bexos',
      debugShowCheckedModeBanner: false,
      home: WebScreen(),
    );
  }
}

class WebScreen extends StatefulWidget {
  const WebScreen({super.key});

  @override
  State<WebScreen> createState() => _WebScreenState();
}

class _WebScreenState extends State<WebScreen> {
  WebViewController? controller;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final server = await startServer();
    final c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFFAF9F6))
      ..loadRequest(Uri.parse('http://127.0.0.1:${server.port}/bexos.html'));
    if (mounted) setState(() => controller = c);
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (c != null && await c.canGoBack()) {
          await c.goBack();
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF9F6),
        body: SafeArea(
          child: c == null
              ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF5A1F)))
              : WebViewWidget(controller: c),
        ),
      ),
    );
  }
}
