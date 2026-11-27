import 'dart:convert';
import 'dart:io';

import 'package:auto_height_grid_view/auto_height_grid_view.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:manitfirst/comps/download_dialog.dart';
import 'package:manitfirst/comps/list.dart';
import 'package:manitfirst/comps/tabbar.dart';
import 'package:manitfirst/utils/theme.dart';
import 'package:manitfirst/utils/utility.dart';
import 'package:path_provider/path_provider.dart';

class Subject extends StatefulWidget {
  final Map<String, dynamic> data;

  const Subject({super.key, required this.data});

  @override
  State<Subject> createState() => SubjectState();
}

class SubjectState extends State<Subject> {
  final List<Tab> tabs = [];
  final Map<String, List<dynamic>> tabValues = {};
  late Map<String, dynamic> data;
  late final String dirPath;
  bool isInitialized = false;
  int initialTabIndex = 0;

  @override
  void initState() {
    super.initState();
    data = widget.data;
    initialize();
  }

  Future<void> initialize() async {
    dirPath = (await getApplicationSupportDirectory()).path;
    final rawCategories = data['data'];
    final sData = rawCategories is Map
        ? Map<String, dynamic>.from(rawCategories)
        : <String, dynamic>{};

    var index = 0;
    var foundNonEmpty = false;
    for (final entry in sData.entries) {
      final list = entry.value is List
          ? List<dynamic>.from(entry.value as List)
          : <dynamic>[];
      tabs.add(Tab(text: '${entry.key} (${list.length})'));
      tabValues[entry.key] = list;
      if (!foundNonEmpty && list.isNotEmpty) {
        initialTabIndex = index;
        foundNonEmpty = true;
      }
      index++;
    }

    if (mounted) {
      setState(() {
        isInitialized = true;
      });
    }
  }

  static bool isDownloaded(dynamic dirPath, String fileName) {
    try {
      final hashed = getFileName(fileName);
      final file = File('$dirPath/$hashed');
      return file.existsSync();
    } catch (e) {
      debugPrint('Error checking if file is downloaded: $e');
      return false;
    }
  }

  static String getFileName(String fileName) {
    final name = fileName.replaceAll(' ', '-').toLowerCase();
    final hash = md5.convert(utf8.encode(name)).toString();
    return '$hash.pdf';
  }

  Future<void> removeFile(ListCard card) async {
    try {
      final fileName = getFileName(card.link);
      final filePath = '$dirPath/$fileName';
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        Utils.showToast(msg: 'File deleted successfully');
        if (mounted) setState(() {});
      } else {
        Utils.showToast(msg: 'File not found for deletion');
      }
    } catch (e) {
      debugPrint('Error removing file: $e');
      Utils.showToast(msg: 'Failed to remove file');
    }
  }

  void dismissDialog() {
    if (mounted && Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  Future<void> download(ListCard card) async {
    try {
      final name = card.title;
      final link = card.link;
      final fileName = getFileName(link);
      final filePath = '$dirPath/$fileName';
      final dio = Dio();

      final directory = await getApplicationSupportDirectory();
      if (!directory.existsSync()) {
        directory.createSync(recursive: true);
      }

      final file = File(filePath);
      final dialogKey = GlobalKey<DownloadDialogState>();

      if (mounted) {
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (context) => DownloadDialog(
            key: dialogKey,
            title: name,
          ),
        );
      }

      await dio.download(
        link,
        file.path,
        onReceiveProgress: (count, totalSize) {
          if (totalSize > 0) {
            final progress = count / totalSize;
            final label =
                '${formatFileSize(count)} of ${formatFileSize(totalSize)}';
            dialogKey.currentState?.updateProgress(progress, label);
          }
        },
      );

      dismissDialog();
      Utils.showToast(msg: 'File downloaded successfully');
      if (mounted) setState(() {});
    } catch (e) {
      dismissDialog();
      debugPrint('Error downloading file: $e');
      Utils.showToast(msg: 'Failed to download file');
    }
  }

  String formatFileSize(int bytes) {
    const kb = 1024;
    const mb = kb * 1024;
    const gb = mb * 1024;

    if (bytes < kb) {
      return '$bytes B';
    } else if (bytes < mb) {
      return '${(bytes / kb).toStringAsFixed(1)}KB';
    } else if (bytes < gb) {
      return '${(bytes / mb).toStringAsFixed(1)}MB';
    } else {
      return '${(bytes / gb).toStringAsFixed(1)}GB';
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = (data['code'] ?? '').toString();
    final year = data['year'];
    final name = (data['name'] ?? 'Subject').toString();

    return isInitialized
        ? DefaultTabController(
            length: tabs.isEmpty ? 1 : tabs.length,
            initialIndex: tabs.isEmpty ? 0 : initialTabIndex,
            child: Scaffold(
              appBar: AppBar(
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (code.isNotEmpty || year != null)
                      Text(
                        [
                          if (code.isNotEmpty) code,
                          if (year != null) 'Year $year',
                        ].join(' • '),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
                bottom: tabs.isNotEmpty ? MyTabBar(tabs: tabs) : null,
              ),
              body: tabs.isEmpty
                  ? _buildEmptyState('No study materials uploaded yet.')
                  : TabBarView(
                      children: [
                        for (final entry in tabValues.entries)
                          buildWidget(entry.key, entry.value),
                      ],
                    ),
            ),
          )
        : Scaffold(
            appBar: AppBar(title: Text(name)),
            body: const Center(
              child: CircularProgressIndicator(color: MyTheme.primary),
            ),
          );
  }

  Widget _buildEmptyState(String message) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? MyTheme.darkBorder : MyTheme.lightBorder;
    final cardColor = isDark ? MyTheme.darkCard : MyTheme.lightCard;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.folder_open_rounded,
                size: 40,
                color: MyTheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Have notes, assignments, or PYPs for this subject?',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => Utils.launch(Utils.uploadContentFormUrl),
                style: FilledButton.styleFrom(
                  backgroundColor: MyTheme.primary,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.upload_file_rounded, size: 18),
                label: const Text('Upload Material'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildWidget(String tabName, List<dynamic> list) {
    if (list.isEmpty) {
      return _buildEmptyState('No $tabName uploaded yet.');
    }

    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width > 1000 ? 3 : width > 700 ? 2 : 1;

    return Container(
      padding: const EdgeInsets.all(15),
      child: AutoHeightGridView(
        itemCount: list.length,
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 15,
        crossAxisSpacing: 15,
        builder: (context, index) {
          final item = Map<String, dynamic>.from(list[index] as Map);
          final link = (item['link'] ?? '').toString();
          return ListCard(
            index: index,
            title: (item['title'] ?? '').toString(),
            desc: (item['desc'] ?? '').toString(),
            link: link,
            isDownloaded: isDownloaded(dirPath, link),
            download: download,
            removeFile: removeFile,
          );
        },
      ),
    );
  }
}
