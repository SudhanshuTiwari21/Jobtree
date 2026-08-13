import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Shared Indian city list for job seeker + job owner flows.
/// Uses [countriesnow.space](https://countriesnow.space) (public) with a static fallback.
class IndiaCityService {
  IndiaCityService._();
  static final IndiaCityService instance = IndiaCityService._();

  List<String>? _cache;

  /// Offline / API-failure fallback — expanded Indian cities for salon hiring.
  static const List<String> kFallbackCities = [
    'Agra', 'Ahmedabad', 'Ajmer', 'Akola', 'Aligarh', 'Allahabad', 'Ambala', 'Amravati', 'Amritsar',
    'Anand', 'Asansol', 'Aurangabad', 'Bangalore', 'Bareilly', 'Belgaum', 'Bhavnagar', 'Bhilai',
    'Bhopal', 'Bhubaneswar', 'Bikaner', 'Chandigarh', 'Chennai', 'Coimbatore', 'Cuttack', 'Dehradun',
    'Delhi', 'Dhanbad', 'Durgapur', 'Erode', 'Faridabad', 'Gandhinagar', 'Ghaziabad', 'Goa', 'Gorakhpur',
    'Guntur', 'Gurgaon', 'Guwahati', 'Gwalior', 'Haridwar', 'Howrah', 'Hubli', 'Hyderabad', 'Indore',
    'Jabalpur', 'Jaipur', 'Jalandhar', 'Jammu', 'Jamnagar', 'Jamshedpur', 'Jhansi', 'Jodhpur', 'Kanpur',
    'Karnal', 'Kochi', 'Kolhapur', 'Kolkata', 'Kota', 'Kozhikode', 'Lucknow', 'Ludhiana', 'Madurai',
    'Mangalore', 'Meerut', 'Mohali', 'Moradabad', 'Mumbai', 'Mysore', 'Mysuru', 'Nagpur', 'Nashik',
    'Navi Mumbai', 'Noida', 'Panipat', 'Patna', 'Pondicherry', 'Prayagraj', 'Pune', 'Raipur', 'Rajkot',
    'Ranchi', 'Rohtak', 'Salem', 'Shimla', 'Siliguri', 'Solapur', 'Srinagar', 'Surat', 'Thane',
    'Thiruvananthapuram', 'Tiruchirappalli', 'Tirunelveli', 'Tirupati', 'Trichy', 'Udaipur', 'Ujjain',
    'Vadodara', 'Varanasi', 'Vijayawada', 'Visakhapatnam', 'Warangal',
  ];

  /// Clears in-memory cache (e.g. after logout — optional).
  void clearCache() => _cache = null;

  /// Always returns English city names for storage / API filters.
  /// Use [displayLabel] for Hindi UI text.
  Future<List<String>> loadCities({bool forceRefresh = false, bool hindi = false}) async {
    if (!forceRefresh && _cache != null) return List<String>.from(_cache!);

    List<String> result = List<String>.from(kFallbackCities);

    try {
      final response = await http
          .post(
            Uri.parse('https://countriesnow.space/api/v0.1/countries/cities'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'country': 'india'}),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        if (data['error'] == false && data['data'] != null) {
          final raw = List<String>.from(data['data'] as List);
          result = _dedupeAndSort([...result, ...raw]);
        }
      }
    } catch (e, st) {
      debugPrint('IndiaCityService: API failed, using fallback: $e\n$st');
    }

    _cache = _dedupeAndSort(result);
    return List<String>.from(_cache!);
  }

  /// Hindi display label when available; otherwise English.
  static String displayLabel(String city, {bool hindi = true}) {
    if (!hindi) return city;
    final key = city.trim().toLowerCase();
    return _hindiNames[key] ?? city;
  }

  /// Covers [kFallbackCities] + common aliases so Hindi UI stays consistent.
  static const Map<String, String> _hindiNames = {
    'agra': 'आगरा',
    'ahmedabad': 'अहमदाबाद',
    'ajmer': 'अजमेर',
    'akola': 'अकोला',
    'aligarh': 'अलीगढ़',
    'allahabad': 'इलाहाबाद',
    'ambala': 'अंबाला',
    'amravati': 'अमरावती',
    'amritsar': 'अमृतसर',
    'anand': 'आनंद',
    'asansol': 'आसनसोल',
    'aurangabad': 'औरंगाबाद',
    'bangalore': 'बेंगलुरु',
    'bengaluru': 'बेंगलुरु',
    'bareilly': 'बरेली',
    'belgaum': 'बेलगावी',
    'belagavi': 'बेलगावी',
    'bhavnagar': 'भावनगर',
    'bhilai': 'भिलाई',
    'bhopal': 'भोपाल',
    'bhubaneswar': 'भुवनेश्वर',
    'bhubaneshwar': 'भुवनेश्वर',
    'bikaner': 'बीकानेर',
    'chandigarh': 'चंडीगढ़',
    'chennai': 'चेन्नई',
    'madras': 'चेन्नई',
    'coimbatore': 'कोयंबटूर',
    'cuttack': 'कटक',
    'dehradun': 'देहरादून',
    'dehra dun': 'देहरादून',
    'delhi': 'दिल्ली',
    'new delhi': 'नई दिल्ली',
    'dhanbad': 'धनबाद',
    'durgapur': 'दुर्गापुर',
    'erode': 'ईरोड',
    'faridabad': 'फरीदाबाद',
    'gandhinagar': 'गांधीनगर',
    'ghaziabad': 'गाज़ियाबाद',
    'goa': 'गोवा',
    'panaji': 'पणजी',
    'gorakhpur': 'गोरखपुर',
    'guntur': 'गुंटूर',
    'gurgaon': 'गुरुग्राम',
    'gurugram': 'गुरुग्राम',
    'guwahati': 'गुवाहाटी',
    'gwalior': 'ग्वालियर',
    'haridwar': 'हरिद्वार',
    'howrah': 'हावड़ा',
    'hubli': 'हुबली',
    'hubballi': 'हुबली',
    'hyderabad': 'हैदराबाद',
    'indore': 'इंदौर',
    'jabalpur': 'जबलपुर',
    'jaipur': 'जयपुर',
    'jalandhar': 'जालंधर',
    'jammu': 'जम्मू',
    'jamnagar': 'जामनगर',
    'jamshedpur': 'जमशेदपुर',
    'jhansi': 'झांसी',
    'jodhpur': 'जोधपुर',
    'kanpur': 'कानपुर',
    'karnal': 'करनाल',
    'kochi': 'कोच्चि',
    'cochin': 'कोच्चि',
    'kolhapur': 'कोल्हापुर',
    'kolkata': 'कोलकाता',
    'calcutta': 'कोलकाता',
    'kota': 'कोटा',
    'kozhikode': 'कोझिकोड',
    'calicut': 'कोझिकोड',
    'lucknow': 'लखनऊ',
    'ludhiana': 'लुधियाना',
    'madurai': 'मदुरै',
    'mangalore': 'मेंगलुरु',
    'mangaluru': 'मेंगलुरु',
    'meerut': 'मेरठ',
    'mohali': 'मोहाली',
    'sas nagar': 'मोहाली',
    'moradabad': 'मुरादाबाद',
    'mumbai': 'मुंबई',
    'bombay': 'मुंबई',
    'mysore': 'मैसूर',
    'mysuru': 'मैसूर',
    'nagpur': 'नागपुर',
    'nashik': 'नासिक',
    'nasik': 'नासिक',
    'navi mumbai': 'नवी मुंबई',
    'noida': 'नोएडा',
    'greater noida': 'ग्रेटर नोएडा',
    'panipat': 'पानीपत',
    'patna': 'पटना',
    'pondicherry': 'पुडुचेरी',
    'puducherry': 'पुडुचेरी',
    'prayagraj': 'प्रयागराज',
    'pune': 'पुणे',
    'raipur': 'रायपुर',
    'rajkot': 'राजकोट',
    'ranchi': 'रांची',
    'rohtak': 'रोहतक',
    'salem': 'सेलम',
    'shimla': 'शिमला',
    'siliguri': 'सिलीगुड़ी',
    'solapur': 'सोलापुर',
    'srinagar': 'श्रीनगर',
    'surat': 'सूरत',
    'thane': 'ठाणे',
    'thiruvananthapuram': 'तिरुवनंतपुरम',
    'trivandrum': 'तिरुवनंतपुरम',
    'tiruchirappalli': 'तिरुचिरापल्ली',
    'trichy': 'तिरुचिरापल्ली',
    'tirunelveli': 'तिरुनेलवेली',
    'tirupati': 'तिरुपति',
    'udaipur': 'उदयपुर',
    'ujjain': 'उज्जैन',
    'vadodara': 'वडोदरा',
    'baroda': 'वडोदरा',
    'varanasi': 'वाराणसी',
    'banaras': 'वाराणसी',
    'benares': 'वाराणसी',
    'vijayawada': 'विजयवाड़ा',
    'visakhapatnam': 'विशाखापट्टनम',
    'vizag': 'विशाखापट्टनम',
    'warangal': 'वारंगल',
    'other': 'अन्य',
    'अन्य': 'अन्य',
  };

  List<String> _dedupeAndSort(List<String> cities) {
    final seen = <String>{};
    final out = <String>[];
    for (final c in cities) {
      final t = c.trim();
      if (t.length <= 2) continue;
      final key = t.toLowerCase();
      if (seen.add(key)) out.add(t);
    }
    out.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return out;
  }
}
