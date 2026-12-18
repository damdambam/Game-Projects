import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../game/state.dart';
import '../models/character_model.dart';

/// 캐릭터를 게임 저장본(CafeState.saveKey) 안의 'owner' 칸에 읽고 쓴다.
class CharacterService {
  static const ownerKey = 'owner';

  Future<CharacterModel?> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(CafeState.saveKey);
      if (raw == null) return null;
      return CharacterModel.fromJson((jsonDecode(raw) as Map<String, dynamic>)[ownerKey]);
    } catch (_) {
      return null;
    }
  }

  /// 저장본의 다른 내용(돈, 날짜 등)은 그대로 두고 캐릭터만 바꿔 쓴다.
  Future<bool> save(CharacterModel c) async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(CafeState.saveKey);
      Map<String, dynamic> j = {};
      if (raw != null) {
        try {
          j = jsonDecode(raw) as Map<String, dynamic>;
        } catch (_) {
          j = {};
        }
      }
      j[ownerKey] = c.toJson();
      await p.setString(CafeState.saveKey, jsonEncode(j));
      return true;
    } catch (_) {
      return false;
    }
  }
}
