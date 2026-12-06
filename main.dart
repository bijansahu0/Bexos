import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BexosApp());
}

class BexosApp extends StatelessWidget {
  const BexosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bexos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFFF5A1F),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

/// Serves files from the bundled `assets/` folder on localhost.
/// A fixed port keeps the web origin stable, so Firebase login and the
/// cart (localStorage / IndexedDB) survive app restarts.
class LocalServer {
  HttpServer? _server;

  static const Map<String, String> _types = {
    'html': 'text/html; charset=utf-8',
    'css': 'text/css; charset=utf-8',
    'js': 'application/javascript; charset=utf-8',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'svg': 'image/svg+xml',
    'json': 'application/json',
  };

  Future<int> start() async {
    try {
      _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8765);
    } on SocketException {
      _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    }
    _server!.listen(_handle);
    return _server!.port;
  }

  Future<void> _handle(HttpRequest req) async {
    var path = req.uri.path.replaceFirst(RegExp(r'^/+'), '');
    if (path.isEmpty) path = 'bexos.html';
    try {
      final data = await rootBundle.load('assets/$path');
      final dot = path.lastIndexOf('.');
      final ext = dot < 0 ? '' : path.substring(dot + 1).toLowerCase();
      req.response.headers
        ..set('Content-Type', _types[ext] ?? 'application/octet-stream')
        ..set('Cache-Control', 'no-cache');
      req.response
          .add(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    } catch (_) {
      req.response.statusCode = HttpStatus.notFound;
    }
    await req.response.close();
  }

  Future<void> stop() async {
    await _server?.close(force: true);
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final LocalServer _server = LocalServer();
  WebViewController? _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final port = await _server.start();
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(const Color(0xFFFAF9F6))
        ..loadRequest(Uri.parse('http://localhost:$port/bexos.html'));
      if (!mounted) return;
      setState(() => _controller = controller);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  @override
  void dispose() {
    _server.stop();
    super.dispose();
  }

  Future<void> _onBack() async {
    final c = _controller;
    if (c != null && await c.canGoBack()) {
      await c.goBack();
    } else {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    Widget body;
    if (_error != null) {
      body = Center(child: Text('Could not start Bexos: $_error'));
    } else if (c == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = WebViewWidget(controller: c);
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF9F6),
        body: SafeArea(child: body),
      ),
    );
  }
}
