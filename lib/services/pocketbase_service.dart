import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';
import '../models/usuario.dart';

class PocketBaseService {
  static final PocketBaseService _instance = PocketBaseService._internal();
  factory PocketBaseService() => _instance;
  PocketBaseService._internal();

  String? _token;
  Usuario? _currentUser;

  String? get token => _token;
  Usuario? get currentUser => _currentUser;
  bool get isAuthenticated => _token != null && _currentUser != null;

  // Headers para las peticiones
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // Inicializar el servicio (cargar token guardado)
  Future<void> initialize() async {
    await _loadTokenFromStorage();
  }

  // Guardar token en almacenamiento local
  Future<void> _saveTokenToStorage(String token, Usuario user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    await prefs.setString('user_data', jsonEncode(user.toJson()));
    _token = token;
    _currentUser = user;
  }

  // Cargar token desde almacenamiento local
  Future<void> _loadTokenFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    final userData = prefs.getString('user_data');
    if (userData != null) {
      _currentUser = Usuario.fromJson(jsonDecode(userData));
    }
  }

  // Limpiar datos de autenticación
  Future<void> _clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
    _token = null;
    _currentUser = null;
  }

  // Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.apiUrl}${ApiConstants.authEndpoint}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'identity': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final user = Usuario.fromJson(data['record']);
        await _saveTokenToStorage(data['token'], user);
        return {'success': true, 'user': user};
      } else {
        return {
          'success': false,
          'error': data['message'] ?? 'Error al iniciar sesión'
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Error de conexión: $e'};
    }
  }

  // Registro
  Future<Map<String, dynamic>> register(String email, String password, String name) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.apiUrl}${ApiConstants.registerEndpoint}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'passwordConfirm': password,
          'name': name,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Después del registro, hacer login automáticamente
        return await login(email, password);
      } else {
        return {
          'success': false,
          'error': data['message'] ?? 'Error al registrarse'
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Error de conexión: $e'};
    }
  }

  // Logout
  Future<void> logout() async {
    await _clearAuthData();
  }

  // Petición GET genérica
  Future<http.Response> get(String endpoint) async {
    return await http.get(
      Uri.parse('${ApiConstants.apiUrl}$endpoint'),
      headers: _headers,
    );
  }

  // Petición POST genérica
  Future<http.Response> post(String endpoint, Map<String, dynamic> data) async {
    return await http.post(
      Uri.parse('${ApiConstants.apiUrl}$endpoint'),
      headers: _headers,
      body: jsonEncode(data),
    );
  }

  // NUEVO: Petición PATCH genérica
  Future<http.Response> patch(String endpoint, Map<String, dynamic> data) async {
    return await http.patch(
      Uri.parse('${ApiConstants.apiUrl}$endpoint'),
      headers: _headers,
      body: jsonEncode(data),
    );
  }

  // NUEVO: Petición PUT genérica
  Future<http.Response> put(String endpoint, Map<String, dynamic> data) async {
    return await http.put(
      Uri.parse('${ApiConstants.apiUrl}$endpoint'),
      headers: _headers,
      body: jsonEncode(data),
    );
  }

  // NUEVO: Petición DELETE genérica
  Future<http.Response> delete(String endpoint) async {
    return await http.delete(
      Uri.parse('${ApiConstants.apiUrl}$endpoint'),
      headers: _headers,
    );
  }
}