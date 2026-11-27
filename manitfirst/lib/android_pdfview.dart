import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:manitfirst/subject.dart';
import 'package:manitfirst/utils/theme.dart';
import 'package:manitfirst/utils/utility.dart';
import 'package:path_provider/path_provider.dart';

class AndroidPDFView extends StatefulWidget {
  final String filePath;
  final String title;
  final int fileType; // 0 for URL, 1 for asset, 2 for downloaded files

  const AndroidPDFView({
    super.key,
    required this.filePath,
    required this.title,
    required this.fileType,
  });

  @override
  State<AndroidPDFView> createState() => AndroidPDFViewState();
}

class AndroidPDFViewState extends State<AndroidPDFView> {
  File? file;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    configure();
  }

  Future<void> configure() async {
    try {
      final dirPath = (await getApplicationSupportDirectory()).path;
      if (widget.fileType == 1) {
        if (SubjectState.isDownloaded(dirPath, widget.title)) {
          if (!mounted) return;
          setState(() {
            file = File('$dirPath/${SubjectState.getFileName(widget.title)}');
          });
        } else {
          final loaded =
              await fromAsset(widget.filePath, SubjectState.getFileName(widget.title));
          if (!mounted) return;
          setState(() {
            file = loaded;
          });
        }
      } else if (widget.fileType == 0) {
        if (SubjectState.isDownloaded(dirPath, widget.filePath)) {
          if (!mounted) return;
          setState(() {
            file =
                File('$dirPath/${SubjectState.getFileName(widget.filePath)}');
          });
        } else {
          final loaded = await createFileOfPdfUrl(
            widget.filePath,
            SubjectState.getFileName(widget.filePath),
          );
          if (!mounted) return;
          setState(() {
            file = loaded;
          });
        }
      } else {
        if (!mounted) return;
        setState(() {
          file = File(widget.filePath);
        });
      }
    } catch (e) {
      debugPrint('Failed to load PDF: $e');
      if (!mounted) return;
      Utils.showToast(msg: 'Unable to open PDF');
      setState(() {
        errorMessage = 'Could not load this PDF. Please try again.';
      });
    }
  }

  Future<File> createFileOfPdfUrl(String url, String fileName) async {
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set(HttpHeaders.userAgentHeader, 'Mozilla/5.0');
      final response =
          await request.close().timeout(const Duration(seconds: 25));
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      final bytes = await consolidateHttpClientResponseBytes(response);
      if (bytes.isEmpty) {
        throw const FormatException('Empty PDF response');
      }
      final dir = await getApplicationSupportDirectory();
      final outFile = File('${dir.path}/$fileName');
      await outFile.writeAsBytes(bytes, flush: true);
      return outFile;
    } finally {
      client.close(force: true);
    }
  }

  Future<File> fromAsset(String asset, String filename) async {
    final dir = await getApplicationSupportDirectory();
    final outFile = File('${dir.path}/$filename');
    final data = await rootBundle.load(asset);
    final bytes = data.buffer.asUint8List();
    await outFile.writeAsBytes(bytes, flush: true);
    return outFile;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      resizeToAvoidBottomInset: false,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.picture_as_pdf_outlined,
                      size: 42,
                      color: MyTheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          errorMessage = null;
                          file = null;
                        });
                        configure();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: MyTheme.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : file == null
              ? const Center(
                  child: CircularProgressIndicator(color: MyTheme.primary),
                )
              : PDFView(
                  pageSnap: false,
                  pageFling: false,
                  nightMode: Utils.isDarkTheme(),
                  autoSpacing: false,
                  showScrollIndicators: true,
                  filePath: file!.path,
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  fitPolicy: FitPolicy.WIDTH,
                  preventLinkNavigation: true,
                ),
    );
  }
}
