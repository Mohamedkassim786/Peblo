import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;

enum TtsState { idle, loading, playing, done, error }

class TtsService {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final FlutterTts _flutterTts = FlutterTts();
  
  // To test ElevenLabs, add your API key here
  final String _elevenLabsKey = 'YOUR_API_KEY'; 
  final String _voiceId = 'pNInz6obpgDQGcFmaJcg'; 

  TtsState state = TtsState.idle;
  Function(TtsState)? onStateChanged;

  TtsService() {
    // Listen for ElevenLabs audio stream completion
    _audioPlayer.onPlayerStateChanged.listen((playerState) {
      if (playerState == PlayerState.completed) {
        _setState(TtsState.done);
      }
    });
    
    // Listen for Native TTS completion
    _flutterTts.setCompletionHandler(() {
      _setState(TtsState.done);
    });
  }

  void _setState(TtsState newState) {
    state = newState;
    onStateChanged?.call(state);
  }

  Future<void> readStory(String text) async {
    _setState(TtsState.loading);
    try {
      final url = Uri.parse('https://api.elevenlabs.io/v1/text-to-speech/$_voiceId');
      final response = await http.post(
        url,
        headers: {
          'xi-api-key': _elevenLabsKey,
          'Content-Type': 'application/json',
          'accept': 'audio/mpeg',
        },
        body: jsonEncode({
          "text": text,
          "model_id": "eleven_monolingual_v1",
        }),
      );

      if (response.statusCode == 200) {
        // Play the raw audio byte-stream returned by ElevenLabs
        await _audioPlayer.play(BytesSource(response.bodyBytes));
        _setState(TtsState.playing);
      } else {
        // API error (e.g. invalid key, out of credits) triggers fallback
        _fallbackToNativeTts(text);
      }
    } catch (e) {
      // Network failure triggers fallback
      _fallbackToNativeTts(text);
    }
  }

  Future<void> _fallbackToNativeTts(String text) async {
    try {
      await _flutterTts.setLanguage("en-US");
      await _flutterTts.setPitch(1.2); // Child-friendly, slightly higher pitch
      await _flutterTts.speak(text);
      _setState(TtsState.playing);
    } catch (e) {
      _setState(TtsState.error);
    }
  }

  void stop() {
    _audioPlayer.stop();
    _flutterTts.stop();
    _setState(TtsState.idle);
  }
}
