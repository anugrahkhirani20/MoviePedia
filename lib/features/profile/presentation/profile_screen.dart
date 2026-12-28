import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/components/moviepedia_logo.dart';
import '../../../shared/components/section_header.dart';
import '../../../shared/components/tmdb_attribution_badge.dart';
import '../../watchlist/presentation/watchlist_provider.dart';

final appVersionProvider = FutureProvider<String>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return '${info.version}+${info.buildNumber}';
  } catch (_) {
    return '1.0.0+1';
  }
});

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({
    super.key,
    this.autoOpenTokenDialog = false,
  });

  final bool autoOpenTokenDialog;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _didAutoOpen = false;

  @override
  void initState() {
    super.initState();
    _maybeAutoOpenDialog();
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.autoOpenTokenDialog && !oldWidget.autoOpenTokenDialog) {
      _didAutoOpen = false;
      _maybeAutoOpenDialog();
    }
  }

  void _maybeAutoOpenDialog() {
    if (!widget.autoOpenTokenDialog || _didAutoOpen) return;
    _didAutoOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showTokenDialog();
    });
  }

  Future<void> _showTokenDialog() async {
    final hasCustom =
        await ref.read(tokenStorageProvider).hasStoredCustomToken();
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (_) => _TmdbTokenDialog(hasCustomToken: hasCustom),
    );
  }

  Future<void> _openExternalUrl(String url, {String? fallbackText}) async {
    try {
      final uri = Uri.parse(url);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        _showLinkError(fallbackText ?? url);
      }
    } catch (_) {
      if (mounted) _showLinkError(fallbackText ?? url);
    }
  }

  Future<void> _launchEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: AppConstants.developerContact,
      queryParameters: {'subject': 'MoviePedia Feedback'},
    );
    try {
      final launched = await launchUrl(uri);
      if (!launched && mounted) {
        await Clipboard.setData(
          const ClipboardData(text: AppConstants.developerContact),
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'No email app found. Copied ${AppConstants.developerContact} to clipboard.',
              ),
            ),
          );
      }
    } catch (_) {
      await Clipboard.setData(
        const ClipboardData(text: AppConstants.developerContact),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Copied ${AppConstants.developerContact} to clipboard.',
            ),
          ),
        );
    }
  }

  void _showLinkError(String target) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text('Could not open $target on this device.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final watchlistCount = ref.watch(watchlistProvider).length;
    final versionAsync = ref.watch(appVersionProvider);
    final hasTokenAsync = ref.watch(hasApiTokenProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final isTokenConfigured = hasTokenAsync.value ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & About')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Brand header card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: isDark
                    ? [AppColors.darkCard, AppColors.darkCardElevated]
                    : [Colors.white, const Color(0xFFF1F1F8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Column(
              children: [
                const MoviePediaLogo(size: 58, wordmarkSize: 28),
                const SizedBox(height: 10),
                Text(
                  AppConstants.appTagline,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    Chip(
                      avatar: const Icon(
                        Icons.bookmark_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      label: Text('$watchlistCount in Watchlist'),
                    ),
                    Chip(
                      avatar: const Icon(
                        Icons.verified_outlined,
                        size: 16,
                        color: AppColors.secondary,
                      ),
                      label: Text('v${versionAsync.value ?? '1.0.0+1'}'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const SectionHeader(title: 'Appearance', padding: EdgeInsets.zero),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Theme Mode', style: textTheme.titleMedium),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded, size: 18),
                          label: Text('Dark'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded, size: 18),
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon:
                              Icon(Icons.settings_brightness_rounded, size: 18),
                          label: Text('System'),
                        ),
                      ],
                      selected: {themeMode},
                      onSelectionChanged: (selection) {
                        ref
                            .read(themeModeProvider.notifier)
                            .setThemeMode(selection.first);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          const SectionHeader(
            title: 'TMDB Configuration',
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.vpn_key_outlined,
                color:
                    isTokenConfigured ? AppColors.success : AppColors.secondary,
              ),
              title: const Text('TMDB API Bearer Token'),
              subtitle: Text(
                isTokenConfigured
                    ? 'Token is configured (hidden for security)'
                    : 'Not configured — tap to add securely',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _showTokenDialog,
            ),
          ),

          const SizedBox(height: 24),
          const SectionHeader(
            title: 'About Application',
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    'MoviePedia is a modern movie discovery app built with Flutter, Riverpod, GoRouter, Dio, and The Movie Database (TMDB) REST API v3. Browse trending films, search movies and actors, inspect cast & crew, watch trailers, and save your personal watchlist offline.',
                    style: TextStyle(height: 1.5),
                  ),
                ),
                const Divider(height: 16),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('Application Version'),
                  trailing: Text(versionAsync.value ?? '1.0.0+1'),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.code_rounded),
                  title: Text('Developer'),
                  subtitle: Text(AppConstants.developerName),
                  trailing: Text(AppConstants.developerSubtitle),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Contact'),
                  subtitle: const Text(AppConstants.developerContact),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: _launchEmail,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const SectionHeader(
            title: 'TMDB Attribution',
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 10),
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _openExternalUrl(
              AppConstants.tmdbUrl,
              fallbackText: 'TMDB website',
            ),
            child: const TmdbAttributionBadge(),
          ),
        ],
      ),
    );
  }
}

/// Dedicated StatefulWidget dialog so TextEditingController is disposed safely
/// only after the dialog close animation completes.
class _TmdbTokenDialog extends ConsumerStatefulWidget {
  const _TmdbTokenDialog({required this.hasCustomToken});

  final bool hasCustomToken;

  @override
  ConsumerState<_TmdbTokenDialog> createState() => _TmdbTokenDialogState();
}

class _TmdbTokenDialogState extends ConsumerState<_TmdbTokenDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _obscure = true;
  bool _isSaving = false;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveToken() async {
    final raw = _controller.text.trim();
    if (raw.isEmpty) {
      setState(() => _errorText = 'Please paste your TMDB Read Access Token.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final tokenStorage = ref.read(tokenStorageProvider);
    final validationError = await tokenStorage.validateToken(raw);
    if (!mounted) return;

    if (validationError != null) {
      setState(() {
        _isSaving = false;
        _errorText = validationError;
      });
      return;
    }

    try {
      await tokenStorage.saveCustomToken(raw);
      ref.read(tokenRevisionProvider.notifier).bump();
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('TMDB token verified & saved securely!'),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorText = 'Failed to save token securely on this device.';
      });
    }
  }

  Future<void> _removeToken() async {
    setState(() {
      _isSaving = true;
      _errorText = null;
    });
    await ref.read(tokenStorageProvider).clearCustomToken();
    ref.read(tokenRevisionProvider.notifier).bump();
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(content: Text('Saved token removed.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      title: const Text('TMDB Bearer Token'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Paste your TMDB "API Read Access Token" (v4 Bearer Token) from themoviedb.org → Settings → API. Stored securely via FlutterSecureStorage and never logged.',
              style: textTheme.bodySmall?.copyWith(height: 1.45),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              obscureText: _obscure,
              enableSuggestions: false,
              autocorrect: false,
              enabled: !_isSaving,
              onChanged: (_) {
                if (_errorText != null) setState(() => _errorText = null);
              },
              onSubmitted: (_) => _isSaving ? null : _saveToken(),
              decoration: InputDecoration(
                hintText: 'eyJhbGciOiJIUzI1NiJ9...',
                prefixIcon: const Icon(Icons.vpn_key_outlined),
                errorText: _errorText,
                errorMaxLines: 4,
                suffixIcon: IconButton(
                  tooltip: _obscure ? 'Show token' : 'Hide token',
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            if (widget.hasCustomToken) ...[
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: _isSaving ? null : _removeToken,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                  size: 18,
                ),
                label: const Text(
                  'Remove Saved Token',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _saveToken,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Verify & Save'),
        ),
      ],
    );
  }
}
