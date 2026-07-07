import 'package:flutter/material.dart';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class WebAdmitCardPage extends StatefulWidget {

  final int studentId;

  final int examId;

  const WebAdmitCardPage({

    super.key,

    required this.studentId,

    required this.examId,
  });

  @override
  State<WebAdmitCardPage> createState() =>
      _WebAdmitCardPageState();
}

class _WebAdmitCardPageState
    extends State<WebAdmitCardPage> {

  InAppWebViewController? controller;

  bool isLoading = true;

  @override
  Widget build(BuildContext context) {

final admitCardUrl =

  "http://192.168.1.46:8080/admitcard/print/"
  "${widget.studentId}/${widget.examId}";

    return Scaffold(

      backgroundColor: Colors.white,

      appBar: AppBar(

        title: const Text(
          "Admit Card",
        ),

        actions: [

          IconButton(

            icon: const Icon(
              Icons.print,
            ),

            onPressed: () async {

              await controller
                  ?.printCurrentPage();
            },
          ),
        ],
      ),

      body: Stack(

        children: [

InAppWebView(

  initialUrlRequest:
      URLRequest(
    url: WebUri(admitCardUrl),
  ),

  initialSettings:
      InAppWebViewSettings(
    javaScriptEnabled: true,
    transparentBackground: false,
    useHybridComposition: true,
    supportZoom: true,
    builtInZoomControls: true,
    displayZoomControls: false,
  ),

  onWebViewCreated:
      (webController) {

    controller = webController;
  },

  onLoadStart:
      (controller, url) {

    setState(() {
      isLoading = true;
    });
  },

  onLoadStop:
      (controller, url) async {

    print("LOADED URL: $url");

    setState(() {
      isLoading = false;
    });

    await controller.evaluateJavascript(

      source: """

        document
        .querySelectorAll('button,a')

        .forEach(el => {

          const text =
            el.innerText.toLowerCase();

          if(
            text.includes('print')
            ||
            text.includes('back')
          ){
            el.style.display = 'none';
          }

        });

        document.body.style.zoom =
          '120%';

        document.body.style.padding =
          '10px';

        document.body.style.background =
          '#f5f5f5';

      """,
    );
  },

  onReceivedError:
      (controller, request, error) {

    print(
      "WEBVIEW ERROR: ${error.description}"
    );
  },

  onConsoleMessage:
      (controller, consoleMessage) {

    print(
      "CONSOLE: ${consoleMessage.message}"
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