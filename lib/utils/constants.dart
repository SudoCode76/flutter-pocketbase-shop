import 'package:flutter/material.dart';

class ApiConstants {
  static const String baseUrl = 'http://100.65.237.63:8090';
  static const String apiUrl = '$baseUrl/api';

  // Collections
  static const String usersCollection = 'users';
  static const String productosCollection = 'productos';
  static const String pedidosCollection = 'pedidos';

  // Endpoints
  static const String authEndpoint = '/collections/$usersCollection/auth-with-password';
  static const String registerEndpoint = '/collections/$usersCollection/records';
  static const String productosEndpoint = '/collections/$productosCollection/records';
  static const String pedidosEndpoint = '/collections/$pedidosCollection/records';
}

class AppStrings {
  static const String appName = 'Tienda Flutter';
  static const String email = 'Email';
  static const String password = 'Contraseña';
  static const String name = 'Nombre';
  static const String login = 'Iniciar Sesión';
  static const String register = 'Registrarse';
  static const String forgotPassword = '¿Olvidaste tu contraseña?';
  static const String noAccount = '¿No tienes cuenta?';
  static const String hasAccount = '¿Ya tienes cuenta?';
  static const String createAccount = 'Crear cuenta';
  static const String loginHere = 'Inicia sesión aquí';

  // Productos
  static const String productos = 'Productos';
  static const String buscarProductos = 'Buscar productos...';
  static const String noProductosEncontrados = 'No se encontraron productos';
  static const String errorCargarProductos = 'Error al cargar productos';
  static const String stock = 'Stock';
  static const String precio = 'Precio';
  static const String agregarCarrito = 'Agregar al Carrito';
  static const String sinStock = 'Sin Stock';
  static const String verDetalle = 'Ver Detalle';

  // Carrito
  static const String carrito = 'Carrito';
  static const String carritoVacio = 'Tu carrito está vacío';
  static const String agregarProductos = 'Agrega algunos productos para comenzar';
  static const String eliminarProducto = 'Eliminar Producto';
  static const String limpiarCarrito = 'Limpiar Carrito';
  static const String realizarPedido = 'Realizar Pedido';
  static const String agregadoAlCarrito = 'agregado al carrito';
  static const String eliminadoDelCarrito = 'eliminado del carrito';
}

class AppColors {
  static const primaryColor = Colors.blue;
  static const secondaryColor = Colors.blueAccent;
  static const backgroundColor = Color(0xFFF5F5F5);
  static const cardColor = Colors.white;
  static const textColor = Colors.black87;
  static const subtitleColor = Colors.grey;
  static const successColor = Colors.green;
  static const errorColor = Colors.red;
  static const warningColor = Colors.orange;
}