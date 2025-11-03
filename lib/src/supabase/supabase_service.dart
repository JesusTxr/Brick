import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String supabaseUrl = 'https://ppjsfszaqtreundeonsx.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBwanNmc3phcXRyZXVuZGVvbnN4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjE3NDEyODQsImV4cCI6MjA3NzMxNzI4NH0.ltahsV8qVC85OVC8_H6lqyTgHrTv_4LowoR4Gz3nI8M';

  final SupabaseClient client;

  SupabaseService() : client = Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  Future<List<Map<String, dynamic>>> getTopScores() async {
    try {
      final response = await client
          .from('scores')
          .select()
          .order('score', ascending: false)
          .limit(5);
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      print('Error getting top scores: $e');
      rethrow;
    }
  }

  Future<void> addScore(String name, int score) async {
    try {
      await client.from('scores').insert({'name': name, 'score': score});
    } catch (e) {
      print('Error adding score: $e');
    }
  }

  Future<void> updateScore(int id, String name, int score) async {
    try {
      await client
          .from('scores')
          .update({'name': name, 'score': score})
          .eq('id', id);
    } catch (e) {
      print('Error updating score: $e');
    }
  }
}
