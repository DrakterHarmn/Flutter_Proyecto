/// Configuración del asistente. La clave NUNCA se escribe en el código:
/// se pasa al ejecutar con
///   flutter run --dart-define=GEMINI_API_KEY=AIza...
/// (o con --dart-define-from-file=gemini.env, que está en .gitignore).
const String kGeminiApiKey = String.fromEnvironment('GEMINI_API_KEY');

/// Alias que siempre apunta al modelo Flash-Lite vigente: responde en 1-2 s,
/// mientras que el Flash normal puede tardar 30 s o más. Si Google lo cambia,
/// se puede elegir otro sin tocar el código:
///   --dart-define=GEMINI_MODEL=gemini-3.8-flash
const String kGeminiModel = String.fromEnvironment(
  'GEMINI_MODEL',
  defaultValue: 'gemini-flash-lite-latest',
);

bool get geminiConfigured => kGeminiApiKey.trim().isNotEmpty;
