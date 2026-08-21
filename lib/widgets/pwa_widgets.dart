/**
 * PWA UI Widgets
 * ==============
 *
 * Widgets for:
 * - Install prompt
 * - Offline indicator
 * - Cache status
 * - Update notification
 */

import 'package:flutter/material.dart';
import '../services/pwa_service.dart';

class OfflineIndicator extends StatefulWidget {
  final Color offlineColor;
  final Color onlineColor;

  const OfflineIndicator({
    Key? key,
    this.offlineColor = Colors.orange,
    this.onlineColor = Colors.green,
  }) : super(key: key);

  @override
  State<OfflineIndicator> createState() => _OfflineIndicatorState();
}

class _OfflineIndicatorState extends State<OfflineIndicator> {
  late final PWAService _pwaService;

  @override
  void initState() {
    super.initState();
    _pwaService = PWAService();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: _pwaService.onlineStatusStream,
      initialData: _pwaService.isOnline,
      builder: (context, snapshot) {
        final isOnline = snapshot.data ?? true;
        final status = isOnline ? 'Online' : 'Offline';
        final color = isOnline ? widget.onlineColor : widget.offlineColor;
        final icon = isOnline ? Icons.cloud_done : Icons.cloud_off;

        return Tooltip(
          message: isOnline
              ? 'Connected - All features available'
              : 'No internet connection - Offline mode active',
          child: Chip(
            avatar: Icon(icon, size: 16, color: color),
            label: Text(status, style: TextStyle(fontSize: 12, color: color)),
            backgroundColor: color.withOpacity(0.1),
            side: BorderSide(color: color, width: 1),
          ),
        );
      },
    );
  }
}

class InstallPromptButton extends StatefulWidget {
  final Color? buttonColor;
  final VoidCallback? onInstalled;

  const InstallPromptButton({
    Key? key,
    this.buttonColor,
    this.onInstalled,
  }) : super(key: key);

  @override
  State<InstallPromptButton> createState() => _InstallPromptButtonState();
}

class _InstallPromptButtonState extends State<InstallPromptButton> {
  late final PWAService _pwaService;
  bool _showInstallButton = false;

  @override
  void initState() {
    super.initState();
    _pwaService = PWAService();
    _listenForInstallPrompt();
  }

  void _listenForInstallPrompt() {
    _pwaService.installPromptStream.listen((canInstall) {
      setState(() {
        _showInstallButton = canInstall;
      });
    });

    // Check initial state
    setState(() {
      _showInstallButton = _pwaService.canInstall;
    });
  }

  void _handleInstall() {
    _pwaService.promptInstall().then((success) {
      if (success) {
        widget.onInstalled?.call();
        // Hide button after successful install
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _showInstallButton = false;
            });
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_showInstallButton) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ElevatedButton.icon(
        onPressed: _handleInstall,
        icon: const Icon(Icons.download_for_offline),
        label: const Text('Install App'),
        style: ElevatedButton.styleFrom(
          backgroundColor: widget.buttonColor ?? Colors.blue,
        ),
      ),
    );
  }
}

class OfflineModeBanner extends StatefulWidget {
  final Color backgroundColor;
  final Color textColor;

  const OfflineModeBanner({
    Key? key,
    this.backgroundColor = Colors.orange,
    this.textColor = Colors.white,
  }) : super(key: key);

  @override
  State<OfflineModeBanner> createState() => _OfflineModeBannerState();
}

class _OfflineModeBannerState extends State<OfflineModeBanner> {
  late final PWAService _pwaService;
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    _pwaService = PWAService();
    _isOnline = _pwaService.isOnline;

    _pwaService.onlineStatusStream.listen((isOnline) {
      setState(() {
        _isOnline = isOnline;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isOnline) {
      return const SizedBox.shrink();
    }

    return Container(
      color: widget.backgroundColor,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        children: [
          Icon(Icons.wifi_off, color: widget.textColor, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '⚠️ You are offline. Some features may be limited.',
              style: TextStyle(
                color: widget.textColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CacheStatusCard extends StatefulWidget {
  const CacheStatusCard({Key? key}) : super(key: key);

  @override
  State<CacheStatusCard> createState() => _CacheStatusCardState();
}

class _CacheStatusCardState extends State<CacheStatusCard> {
  late final PWAService _pwaService;
  String _cacheSize = 'Computing...';
  bool _isClearing = false;

  @override
  void initState() {
    super.initState();
    _pwaService = PWAService();
    _loadCacheSize();
  }

  void _loadCacheSize() async {
    final size = await _pwaService.getCacheSize();
    setState(() {
      _cacheSize = size;
    });
  }

  void _clearCache() async {
    setState(() {
      _isClearing = true;
    });

    await _pwaService.clearCache();

    setState(() {
      _isClearing = false;
      _cacheSize = '0 MB';
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Cache cleared')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Offline Cache',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Cache size: $_cacheSize'),
                if (_isClearing)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  ElevatedButton(
                    onPressed: _clearCache,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: const Text('Clear', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Offline cache stores app data locally so you can use it without internet.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class UpdateAvailableDialog extends StatefulWidget {
  const UpdateAvailableDialog({Key? key}) : super(key: key);

  @override
  State<UpdateAvailableDialog> createState() => _UpdateAvailableDialogState();
}

class _UpdateAvailableDialogState extends State<UpdateAvailableDialog> {
  late final PWAService _pwaService;

  @override
  void initState() {
    super.initState();
    _pwaService = PWAService();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Update Available'),
      content: const Text(
        'A new version of MessMate is available. Refresh to update.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Later'),
        ),
        ElevatedButton(
          onPressed: () {
            // Reload page
            // ignore: avoid_web_libraries_in_flutter
            // html.window.location.reload();
          },
          child: const Text('Update Now'),
        ),
      ],
    );
  }
}

class PWAStatusPanel extends StatefulWidget {
  const PWAStatusPanel({Key? key}) : super(key: key);

  @override
  State<PWAStatusPanel> createState() => _PWAStatusPanelState();
}

class _PWAStatusPanelState extends State<PWAStatusPanel> {
  late final PWAService _pwaService;

  @override
  void initState() {
    super.initState();
    _pwaService = PWAService();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MessMate Web App',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Version: ${_pwaService.getAppVersion()}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  OfflineIndicator(),
                  const SizedBox(height: 4),
                  if (_pwaService.isStandalone())
                    const Chip(
                      label: Text(
                        'Standalone',
                        style: TextStyle(fontSize: 10),
                      ),
                      backgroundColor: Colors.blue,
                    ),
                ],
              ),
            ],
          ),
        ),
        const Divider(),
        const CacheStatusCard(),
      ],
    );
  }
}
