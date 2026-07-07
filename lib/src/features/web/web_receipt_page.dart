import 'package:flutter/material.dart';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class ReceiptPdfPage extends StatefulWidget {

  final int paymentId;

  const ReceiptPdfPage({

    super.key,

    required this.paymentId,
  });

  @override
  State<ReceiptPdfPage> createState() =>
      _ReceiptPdfPageState();
}

class _ReceiptPdfPageState
    extends State<ReceiptPdfPage> {

  InAppWebViewController? webViewController;

  late final String receiptUrl;

  bool isLoading = true;

  @override
  void initState() {

    super.initState();

    receiptUrl =
        "http://192.168.1.46:8080/"
        "fee/receipt/${widget.paymentId}";
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text(
          "Fee Receipt",
        ),

        actions: [

          IconButton(

            icon: const Icon(
              Icons.print,
            ),

            onPressed: () async {

              await webViewController?.evaluateJavascript(
                source: "window.print();",
              );
            },
          ),
        ],
      ),

      body: Stack(

        children: [

          InAppWebView(

            initialUrlRequest: URLRequest(
              url: WebUri(receiptUrl),
            ),

            initialSettings:
                InAppWebViewSettings(

              javaScriptEnabled: true,

              supportZoom: true,

              useHybridComposition: true,
            ),

            onWebViewCreated:
                (controller) {

              webViewController =
                  controller;
            },

            onLoadStart:
                (controller, url) {

              setState(() {

                isLoading = true;
              });
            },

            onLoadStop:
                (controller, url) async {

              // REMOVE PRINT + BACK BUTTONS
              await controller.evaluateJavascript(
                source: """
                  document.querySelectorAll('.no-print')
                    .forEach(el => el.remove());
                """,
              );

              setState(() {

                isLoading = false;
              });
            },

            onReceivedError:
                (controller,
                    request,
                    error) {

              setState(() {

                isLoading = false;
              });

              debugPrint(
                "Error: ${error.description}",
              );
            },
          ),

          if (isLoading)

            const Center(

              child:
                  CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}