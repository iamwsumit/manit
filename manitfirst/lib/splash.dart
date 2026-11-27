import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:manitfirst/utils/data.dart';
import 'package:manitfirst/utils/storage.dart';
import 'package:manitfirst/utils/theme.dart';
import 'package:manitfirst/utils/utility.dart';

import 'home.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => SplashState();
}

class SplashState extends State<Splash> {
  static const String _dataUrl =
      'https://raw.githubusercontent.com/iamwsumit/manit/refs/heads/main/data.json';

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  bool _isValidCatalog(String raw) {
    if (raw.trim().isEmpty) return false;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map && decoded.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> fetchData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final client = http.Client();
    try {
      final response = await client
          .get(Uri.parse(_dataUrl))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200 && _isValidCatalog(response.body)) {
        LocalStorage.writeString('data', response.body);
        Data.setData(response.body);
        _openHome();
        return;
      }

      _fallbackToCache('Server returned status ${response.statusCode}.');
    } on TimeoutException {
      _fallbackToCache('Request timed out. Check your internet connection.');
    } on SocketException {
      _fallbackToCache('No internet connection. Please connect and retry.');
    } on FormatException {
      _fallbackToCache('Received invalid catalog data.');
    } catch (_) {
      _fallbackToCache('Unable to load study catalog right now.');
    } finally {
      client.close();
    }
  }

  void _fallbackToCache(String errorMsg) {
    final existingData = LocalStorage.getString('data');
    if (_isValidCatalog(existingData)) {
      Data.setData(existingData);
      Utils.showToast(msg: 'Offline mode: loaded cached study catalog');
      _openHome();
      return;
    }
    Utils.showToast(msg: errorMsg);
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _errorMessage = errorMsg;
    });
  }

  void _openHome() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const Home()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Theme.of(context).scaffoldBackgroundColor,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/manit.png', height: 140, width: 140),
                  const SizedBox(height: 16),
                  Text(
                    'MANIT Study Portal',
                    style: TextStyle(
                      fontFamily: 'regular',
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      color: Theme.of(context).textTheme.headlineSmall?.color,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_isLoading)
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.6,
                        color: MyTheme.primary,
                      ),
                    )
                  else if (_errorMessage != null) ...[
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 13.5,
                          ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: fetchData,
                      style: FilledButton.styleFrom(
                        backgroundColor: MyTheme.primary,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Retry'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
