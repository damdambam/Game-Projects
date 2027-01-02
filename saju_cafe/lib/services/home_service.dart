import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../game/state.dart';
import '../models/character_model.dart';
import '../models/home_model.dart';

class HomeService {
  /// 기기에 저장된 게임이 있는지 보고 홈 화면 내용을 만든다.
  Future<HomeModel> fetchInitialData() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(CafeState.saveKey);
      if (raw == null) return const HomeModel();
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final day = j['day'];
      final owner = CharacterModel.fromJson(j['owner']);
      final best = j['best'];
      final total = j['total'];
      final coins = j['coins'];
      final stars = j['stars'];
      return HomeModel(
        savedDay: day is int ? day : null,
        owner: owner,
        bestDayEarned: best is int && best > 0 ? best : 0,
        totalServed: total is int && total > 0 ? total : 0,
        totalStars: stars is int && stars > 0 ? stars : 0,
        savedCoins: day is int && coins is int ? coins : null,
      );
    } catch (_) {
      // 저장본을 못 읽어도 홈 화면은 떠야 한다.
      return const HomeModel();
    }
  }
}
