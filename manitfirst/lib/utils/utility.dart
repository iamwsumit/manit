import 'dart:io';

import 'package:flutter/material.dart';
import 'package:manitfirst/android_pdfview.dart';
import 'package:manitfirst/comps/progress_dialog.dart';
import 'package:manitfirst/pdfview.dart';
import 'package:manitfirst/utils/storage.dart';
import 'package:share_plus/share_plus.dart';
import 'package:toastification/toastification.dart';
import 'package:url_launcher/url_launcher.dart';

class Utils {
  static bool prime = false;
  final BuildContext context;
  AlertDialog? dialog;

  static String goal = 'main';

  static const String websiteUrl = 'https://manitfirst.web.app';
  static const String downloadUrl = 'https://manitfirst.web.app/download';
  static const String uploadContentFormUrl =
      'https://forms.gle/Zzrpcy7f5z2AGcGS6';
  static const String contactEmailUrl = 'mailto:me@sumitkmr.com';

  static const String API = 'https://app.iitexpress.com/v1/';
  static const Map<String, String> HEADERS = {
    'package': 'com.sumit.iitexpress',
  };

  Utils({required this.context});

  void showLoaderDialog() {
    dialog ??= const AlertDialog(
      clipBehavior: Clip.antiAliasWithSaveLayer,
      contentPadding: EdgeInsets.symmetric(horizontal: 30, vertical: 25),
      insetPadding: EdgeInsets.symmetric(horizontal: 25, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(5)),
      ),
      content: ProgressDialog(),
    );
    showDialog(
      barrierDismissible: true,
      context: context,
      builder: (BuildContext context) => dialog!,
    );
  }

  void dismissDialog() {
    Navigator.pop(context);
  }

  static void openPdf(
    BuildContext context, {
    required String url,
    required String title,
    int fileType = 0,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Platform.isAndroid
            ? AndroidPDFView(
                filePath: url,
                title: title,
                fileType: fileType,
              )
            : PDFView(
                filePath: url,
                title: title,
                fileType: fileType,
              ),
      ),
    );
  }

  static Future<void> launch(String url) async {
    final uri = Uri.parse(url);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && !await launchUrl(uri)) {
        Utils.showToast(msg: 'Could not launch the webpage');
      }
    } catch (_) {
      Utils.showToast(msg: 'Could not launch the webpage');
    }
  }

  static bool isDarkTheme() {
    return LocalStorage.getBool('theme');
  }

  static void launchDesktop() {}

  static Color hexToColor(String code) {
    return Color(int.parse(code.substring(1, 7), radix: 16) + 0xFF000000);
  }

  static void removeFocus(BuildContext context) {
    FocusScope.of(context).requestFocus(FocusNode());
  }

  static void showError(String msg) {
    showToast(msg: msg);
  }

  static void shareApp() {
    const message =
        'Check out MANIT Study Portal for notes, PYPs, schemes & syllabus (works offline too!): $websiteUrl';
    Share.share(message);
  }

  static void showToast({required String msg, Color? backgroundColor}) {
    toastification.show(
      title: Text(
        msg,
        softWrap: true,
        textAlign: TextAlign.center,
        maxLines: 2,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.normal,
          fontFamily: 'regular',
        ),
      ),
      backgroundColor: backgroundColor ?? Colors.black,
      style: ToastificationStyle.simple,
      autoCloseDuration: const Duration(seconds: 2),
      alignment: Alignment.bottomCenter,
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.circular(25),
      animationDuration: const Duration(milliseconds: 300),
      animationBuilder: (context, animation, alignment, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }
}
