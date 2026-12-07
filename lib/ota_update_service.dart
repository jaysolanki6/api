import 'dart:io';
import 'dart:ui';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:open_filex/open_filex.dart';

class OTAUpdateService {
  static const String githubOwner = "JaySolanki"; // TODO: Update with your Username
  static const String githubRepo = "api";         // TODO: Update with your Repo name

  static Future<void> checkForUpdate(BuildContext context) async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      String currentVersion = packageInfo.version;

      final response = await http.get(
        Uri.parse('https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        String latestVersion = data['tag_name'].toString().replaceAll('v', '');
        
        List assets = data['assets'];
        String? downloadUrl = assets.firstWhere(
          (asset) => asset['name'].endsWith('.apk'),
          orElse: () => null,
        )?['browser_download_url'];

        if (downloadUrl != null && _isNewVersion(currentVersion, latestVersion)) {
          if (context.mounted) {
            _showUpdateDialog(context, latestVersion, downloadUrl);
          }
        }
      }
    } catch (e) {
      debugPrint("Update Check Error: $e");
    }
  }

  static bool _isNewVersion(String current, String latest) {
    List<int> currentParts = current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    List<int> latestParts = latest.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    for (int i = 0; i < latestParts.length; i++) {
      if (i >= currentParts.length || latestParts[i] > currentParts[i]) return true;
      if (latestParts[i] < currentParts[i]) return false;
    }
    return false;
  }

  static void _showUpdateDialog(BuildContext context, String newVersion, String url) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: AlertDialog(
          backgroundColor: Colors.white.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
            side: BorderSide(color: Colors.white.withOpacity(0.2)),
          ),
          title: const Text("New Update Available", 
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Text("A new version ($newVersion) of the app is available. Would you like to update now?",
            style: const TextStyle(color: Colors.white70)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Later", style: TextStyle(color: Colors.white38)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent.withOpacity(0.7),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              onPressed: () {
                Navigator.pop(context);
                _downloadAndInstall(context, url);
              },
              child: const Text("Update Now", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  static void _downloadAndInstall(BuildContext context, String url) async {
    // Request permission to install packages
    if (await Permission.requestInstallPackages.request().isDenied) return;

    ValueNotifier<double> progressNotifier = ValueNotifier(0);
    
    if (!context.mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: ValueListenableBuilder<double>(
          valueListenable: progressNotifier,
          builder: (context, progress, child) => AlertDialog(
            backgroundColor: Colors.black87,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Downloading Update...", style: TextStyle(color: Colors.white)),
                const SizedBox(height: 20),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.white12,
                  color: Colors.blueAccent,
                ),
                const SizedBox(height: 10),
                Text("${(progress * 100).toStringAsFixed(0)}%", 
                  style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      Dio dio = Dio();
      Directory? tempDir = await getExternalStorageDirectory();
      String path = "${tempDir!.path}/app_update.apk";

      await dio.download(url, path, onReceiveProgress: (count, total) {
        if (total != -1) {
          progressNotifier.value = count / total;
        }
      });

      if (context.mounted) Navigator.pop(context); 

      // Open and install the downloaded APK
      await OpenFilex.open(path);
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Download Failed: $e"))
        );
      }
    }
  }
}
