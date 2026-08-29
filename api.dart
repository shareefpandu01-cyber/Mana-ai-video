import 'dart:convert';
import 'package:http/http.dart' as http;

class Api {
  static const base='http://10.0.2.2:8000';
  static String? token;

  static Future<Map<String,dynamic>> post(String path, Map<String,dynamic> body,{bool auth=false}) async{
    final h={'Content-Type':'application/json'};
    if(auth && token!=null) h['Authorization']=token!;
    final r=await http.post(Uri.parse('$base$path'),headers:h,body:jsonEncode(body));
    if(r.statusCode>=300) throw Exception(r.body);
    return jsonDecode(r.body);
  }
  static Future<Map<String,dynamic>> get(String path,{bool auth=false}) async{
    final h=<String,String>{};
    if(auth && token!=null) h['Authorization']=token!;
    final r=await http.get(Uri.parse('$base$path'),headers:h);
    if(r.statusCode>=300) throw Exception(r.body);
    return jsonDecode(r.body);
  }
}
