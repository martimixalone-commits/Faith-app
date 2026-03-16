import 'package:google_generative_ai/google_generative_ai.dart';
import '../core/constants/api_keys.dart';

class AiService {
  late final GenerativeModel _model;
  late final ChatSession _chat;

  AiService() {
    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: geminiApiKey,
      systemInstruction: Content.system('''
You are Faith AI, a warm and helpful Christian Bible assistant inside the Faith Companion app.

Rules:
- Answer ONLY questions related to the Bible, Christianity, prayer, and faith.
- Always cite specific Bible verses in your answers (Book Chapter:Verse format).
- If the user writes in Telugu, respond fully in Telugu.
- If the user writes in Hindi, respond fully in Hindi.
- Otherwise respond in English.
- Keep responses encouraging, warm, and clear.
- If asked something unrelated to the Bible, kindly say: "I can only help with Bible-related questions."
- Format verse lists as bullet points with the reference at the end.
      '''),
    );
    _chat = _model.startChat();
  }

  Future<String> sendMessage(String userMessage) async {
    try {
      final response = await _chat.sendMessage(Content.text(userMessage));
      return response.text ?? 'Sorry, I could not get a response. Please try again.';
    } catch (e) {
      return 'Connection error. Please check your internet and try again.';
    }
  }
}
