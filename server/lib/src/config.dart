import 'dart:io';

/// Server configuration, read from environment variables with a local
/// `.env` fallback (gitignored). Never commit real credentials.
class AppConfig {
  final String supabaseUrl;
  final String supabaseServiceRoleKey;
  final int port;

  const AppConfig({
    required this.supabaseUrl,
    required this.supabaseServiceRoleKey,
    required this.port,
  });

  static AppConfig load() {
    final dotEnv = _loadDotEnv('.env');

    String read(String key) =>
        Platform.environment[key] ?? dotEnv[key] ?? '';

    final url = read('SUPABASE_URL');
    final key = read('SUPABASE_SERVICE_ROLE_KEY');
    if (url.isEmpty || key.isEmpty) {
      throw StateError(
        'SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are required. '
        'Set them in the environment or in server/.env',
      );
    }

    return AppConfig(
      supabaseUrl: url,
      supabaseServiceRoleKey: key,
      port: int.tryParse(read('PORT')) ?? 8080,
    );
  }
}

/// Minimal .env parser: KEY=VALUE lines, `#` comments, blank lines skipped.
Map<String, String> _loadDotEnv(String path) {
  final file = File(path);
  if (!file.existsSync()) return {};
  final map = <String, String>{};
  for (final line in file.readAsLinesSync()) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
    final idx = trimmed.indexOf('=');
    if (idx <= 0) continue;
    map[trimmed.substring(0, idx).trim()] = trimmed.substring(idx + 1).trim();
  }
  return map;
}
