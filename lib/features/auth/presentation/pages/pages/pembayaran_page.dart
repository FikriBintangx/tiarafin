import 'package:flutter/material.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
// import 'package:webview_flutter/webview_flutter.dart'; // Import webview

class PembayaranPage extends StatefulWidget {
  const PembayaranPage({super.key});

  @override
  State<PembayaranPage> createState() => _PembayaranPageState();
}

class _PembayaranPageState extends State<PembayaranPage> {
  // final controller = WebViewController()
  //   ..setJavaScriptMode(JavaScriptMode.unrestricted)
  //   ..loadRequest(Uri.parse('https://midtrans.com/')); // Ganti dengan Snap URL Anda

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: kPageGradient),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Pembayaran')),
        body: SafeArea(
          // Ganti dengan WebViewWidget
          // child: WebViewWidget(controller: controller),
          child: Center(
            child: Text(
              'WebView (Midtrans Snap) akan tampil di sini',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ),
    );
  }
}
