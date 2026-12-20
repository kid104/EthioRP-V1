import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
class ManagedModule {
 const ManagedModule({required this.id,required this.name,required this.description,required this.core,required this.active,required this.displayOrder});
 final String id,name,description; final bool core,active; final int displayOrder;
 factory ManagedModule.fromJson(Map<String,dynamic> j)=>ManagedModule(
 id:j['id'] as String,name:j['name'] as String,description:j['description'] as String? ?? '',
 core:j['core'] as bool? ?? false,active:j['active'] as bool? ?? false,displayOrder:j['displayOrder'] as int? ?? 0);
}
class ModuleManagementService {
 final Dio _dio=ApiClient.dio;
 Future<List<ManagedModule>> getModules() async {final r=await _dio.get('/modules');return (r.data as List).map((e)=>ManagedModule.fromJson(e as Map<String,dynamic>)).toList();}
 Future<ManagedModule> setActive(String id,bool active) async {final r=await _dio.patch('/modules/$id/${active?'activate':'deactivate'}');return ManagedModule.fromJson(r.data as Map<String,dynamic>);}
}
