import '../../l10n/app_strings.dart';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Configure with --dart-define=WEB_PORTAL_URL=https://portal.example.com
/// and optionally --dart-define=WEB_PORTAL_ALLOWED_HOSTS=portal.example.com,login.example.com
const _portalAddress = String.fromEnvironment('WEB_PORTAL_URL');
const _allowedHosts = String.fromEnvironment('WEB_PORTAL_ALLOWED_HOSTS');

class PortalWebViewScreen extends StatefulWidget {
  const PortalWebViewScreen({super.key});

  @override
  State<PortalWebViewScreen> createState() => _PortalWebViewScreenState();
}

class _PortalWebViewScreenState extends State<PortalWebViewScreen> {
  late final Uri? _initialUri;
  late final Set<String> _hosts;
  WebViewController? _controller;
  int _progress = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    final parsed = Uri.tryParse(_portalAddress.trim());
    _initialUri =
        parsed != null &&
            parsed.scheme == 'https' &&
            parsed.host.isNotEmpty &&
            parsed.port == 443 &&
            parsed.userInfo.isEmpty
        ? parsed
        : null;
    final configured = _allowedHosts
        .split(',')
        .map((host) => host.trim().toLowerCase())
        .where((host) => host.isNotEmpty)
        .toSet();
    final initialUri = _initialUri;
    _hosts = {
      ...configured,
      if (initialUri != null) initialUri.host.toLowerCase(),
    };
    if (initialUri == null || kIsWeb) {
      return;
    }

    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) setState(() => _progress = progress);
          },
          onPageStarted: (_) {
            if (mounted) {
              setState(() {
                _error = null;
                _progress = 0;
              });
            }
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _progress = 100);
          },
          onHttpError: (error) {
            if (error.request?.uri.host == initialUri.host && mounted) {
              setState(
                () => _error =
                    'El portal respondi\u00f3 con un error HTTP ${error.response?.statusCode ?? ''}.',
              );
            }
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) {
              setState(
                () => _error = 'No se pudo cargar el portal. Revisa tu conexi\u00f3n e int\u00e9ntalo de nuevo.',
              );
            }
          },
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            final allowed =
                uri != null &&
                uri.scheme == 'https' &&
                uri.port == 443 &&
                _hosts.contains(uri.host.toLowerCase());
            if (!allowed && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    tr(
                      context,
                      'Por seguridad, este enlace no est\u00e1 permitido dentro del portal.',
                    ),
                  ),
                ),
              );
            }
            return allowed
                ? NavigationDecision.navigate
                : NavigationDecision.prevent;
          },
        ),
      );
    _controller = controller;
    controller.loadRequest(initialUri);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final initialUri = _initialUri;
    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'Portal web')),
        actions: [
          IconButton(
            tooltip: tr(context, 'Recargar'),
            onPressed: controller == null
                ? null
                : () {
                    setState(() => _error = null);
                    controller.reload();
                  },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: initialUri == null
          ? const _PortalConfigurationMessage()
          : kIsWeb
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.open_in_browser, size: 48),
                    const SizedBox(height: 16),
                    Text(tr(context, 'Abre el portal en una pestaña nueva.')),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () async {
                        final opened = await launchUrl(
                          initialUri,
                          mode: LaunchMode.externalApplication,
                          webOnlyWindowName: '_blank',
                        );
                        if (!opened && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                tr(context, 'No se pudo abrir el portal.'),
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: Text(tr(context, 'Abrir portal')),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                if (_progress < 100 && _error == null)
                  LinearProgressIndicator(
                    value: _progress == 0 ? null : _progress / 100,
                    minHeight: 2,
                  ),
                Expanded(
                  child: Stack(
                    children: [
                      WebViewWidget(controller: controller!),
                      if (_error != null)
                        Positioned.fill(
                          child: ColoredBox(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(28),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.wifi_off, size: 42),
                                    const SizedBox(height: 12),
                                    Text(
                                      tr(context, _error!),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 12),
                                    FilledButton.icon(
                                      onPressed: () {
                                        setState(() => _error = null);
                                        controller.reload();
                                      },
                                      icon: const Icon(Icons.refresh),
                                      label: Text(tr(context, 'Reintentar')),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _PortalConfigurationMessage extends StatelessWidget {
  const _PortalConfigurationMessage();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.language, size: 48),
          SizedBox(height: 14),
          Text(
            tr(context, 'Falta configurar el portal'),
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            tr(
              context,
              'Define WEB_PORTAL_URL con la direcci\u00f3n HTTPS de tu sitio. Los inicios de sesi\u00f3n y pagos deben usar dominios autorizados antes de habilitarse.',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
