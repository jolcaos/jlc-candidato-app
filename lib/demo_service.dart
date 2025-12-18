class DemoService {
  static final List<Map<String, dynamic>> voluntarios = [];
  static final List<Map<String, dynamic>> mensajes = [];

  static Future<void> addVol(Map<String, dynamic> v) async {
    voluntarios.add({...v, 'fecha': DateTime.now().toIso8601String()});
  }

  static Future<void> addMsg(Map<String, dynamic> m) async {
    mensajes.insert(0, {...m, 'fecha': DateTime.now().toIso8601String()});
  }

  static List<Map<String, dynamic>> getMsgs() => mensajes;
}