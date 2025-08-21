# Tienda Flutter con PocketBase 🛒

## 📱 Características Principales

### 🔐 Autenticación
- Registro de usuarios con validación
- Inicio de sesión seguro
- Gestión de sesiones con JWT tokens
- Persistencia de autenticación

### 📦 Gestión de Productos
- Listado completo de productos
- Búsqueda en tiempo real
- Crear, editar y eliminar productos
- Control de stock automático
- Validación de disponibilidad

### 🛒 Carrito de Compras
- Agregar/quitar productos
- Modificar cantidades
- Validación de stock disponible
- Persistencia local del carrito
- Cálculo automático de totales

### 📋 Sistema de Pedidos
- Creación de pedidos con validación de stock
- Descuento automático del inventario
- Estados de pedido: Pendiente → Procesando → Completado/Cancelado
- Historial completo de pedidos
- Restauración de stock al cancelar

### 🎨 Interfaz de Usuario
- Diseño responsive con Material Design 3
- Feedback visual en tiempo real
- Manejo robusto de errores
- Indicadores de carga y estado

## 🛠️ Tecnologías Utilizadas

### Frontend
- **Flutter** - Framework de desarrollo multiplataforma
- **Provider** - Gestión de estado
- **SharedPreferences** - Almacenamiento local
- **HTTP** - Cliente para API REST

### Backend
- **PocketBase** - Backend as a Service
- **SQLite** - Base de datos embebida
- **JWT** - Autenticación y autorización

## 📋 Requisitos Previos

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (>=3.0.0)
- [Dart SDK](https://dart.dev/get-dart) (>=3.0.0)
- Editor de código (VS Code, Android Studio, etc.)

## 🚀 Instalación y Configuración

### 1. Clonar el Repositorio

```bash
git clone <url-del-repositorio>
cd tienda-flutter-pocketbase
```

### 2. Configurar Flutter

```bash
# Instalar dependencias
flutter pub get

# Verificar configuración
flutter doctor
```

### 3. Configurar y Ejecutar PocketBase

PocketBase ya está incluido en el proyecto en la carpeta `pocketbase/`.

#### Para Windows:

1. **Abrir Terminal en la Carpeta del Proyecto**
   ```cmd
   cd pocketbase
   ```

2. **Ejecutar PocketBase solo Windows**
   ```cmd
   ./pocketbase serve
   ```

   ```

#### Verificar que PocketBase está Funcionando

Después de ejecutar el comando, deberías ver algo como:
```
Server started at http://127.0.0.1:8090
├─ REST API: http://127.0.0.1:8090/api/
└─ Admin UI: http://127.0.0.1:8090/_/
```

### 4. Configurar Administrador y Restaurar Backup

#### Primera Configuración (Solo la Primera Vez)

1. **Acceder al Panel de Administración**
    - Abrir navegador en: http://127.0.0.1:8090/_/
    - Crear cuenta de administrador cuando se solicite

#### Restaurar Backup con Datos de Ejemplo

1. **Acceder al Panel de Administración**
    - Navegar a: http://127.0.0.1:8090/_/
    - Iniciar sesión con tus credenciales de administrador

2. **Ir a la Sección de Backups**
    - En el menú lateral izquierdo, hacer clic en **Settings**
    - Seleccionar **Backups**

3. **Restaurar el Backup**
    - En la sección "Backup and restore your PocketBase data"
    - Buscar el archivo `21-08-2025.zip` (238.65 KB)
    - Hacer clic en el archivo de backup para restaurarlo
    - Confirmar la restauración cuando aparezca el diálogo

4. **Verificar Restauración**
    - Ir a **Collections** en el menú lateral
    - Verificar que existen las colecciones: `users`, `productos`, `pedidos`
    - Cada colección debería tener datos de ejemplo

### 5. Configurar la Dirección IP en Flutter

**IMPORTANTE:** Debes cambiar la IP en el código Flutter para que la app pueda conectarse a PocketBase.


#### Ubicación del Archivo de Configuración:
El archivo que debes modificar es: `lib/utils/constants.dart`

#### Tu ip te sale al iniciar pocketbase :
```
Server started at http://127.0.0.1:8090
├─ REST API: http://127.0.0.1:8090/api/
```

#### Modificar el Archivo constants.dart:

```dart
// lib/utils/constants.dart
class ApiConstants {
  // CAMBIAR ESTA LÍNEA POR TU IP QUE DA POCKETABASE
  static const String baseUrl = 'http://TU_IP_LOCAL:8090';
  
  // Ejemplo con IP específica:
  // static const String baseUrl = 'http://192.168.1.100:8090';
  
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
```


## 🗄️ Estructura de la Base de Datos

### Colección: `users`
```json
{
  "id": "string",
  "email": "string",
  "name": "string",
  "avatar": "string?",
  "created": "datetime",
  "updated": "datetime"
}
```

### Colección: `productos`
```json
{
  "id": "string",
  "nombre": "string",
  "descripcion": "string",
  "precio": "number",
  "stock": "number",
  "created": "datetime",
  "updated": "datetime"
}
```

### Colección: `pedidos`
```json
{
  "id": "string",
  "productos": "json",
  "total": "number",
  "estado": "string",
  "fecha": "datetime",
  "usuario_id": "relation(users)",
  "created": "datetime",
  "updated": "datetime"
}
```

## 🏃‍♂️ Ejecutar la Aplicación

### Proceso Completo de Inicio:

#### 1. Iniciar PocketBase

**Terminal 1 - Ejecutar PocketBase:**
```bash
# Navegar a la carpeta pocketbase
cd pocketbase

# Windows
./pocketbase serve
```

#### 2. Verificar PocketBase
- Abrir http://localhost:8090/_/ para verificar que funciona
- Verificar que las colecciones están creadas y con datos

#### 3. Configurar IP en Flutter
- Modificar `lib/utils/constants.dart` con tu IP local
- Guardar el archivo

#### 4. Ejecutar Flutter

**Terminal 2 - Ejecutar Flutter:**
```bash
# En la raíz del proyecto
flutter run
```

### 5. Probar la Aplicación
- La app se abrirá en tu dispositivo/emulador
- Crear una cuenta nueva
- Explorar productos, agregar al carrito y realizar pedidos

## 📁 Estructura del Proyecto

```
proyecto/
├── android/             # Archivos Android
├── ios/                 # Archivos iOS
├── lib/                 # Código Flutter
│   ├── models/          # Modelos de datos
│   ├── pages/           # Páginas de la aplicación
│   ├── providers/       # Gestión de estado
│   ├── services/        # Servicios API
│   ├── utils/           # Utilidades y constantes
│   │   └── constants.dart  # ⚠️ ARCHIVO A MODIFICAR PARA IP
│   └── widgets/         # Componentes reutilizables
├── pocketbase/          # 📁 PocketBase incluido
│   ├── pocketbase       # Ejecutable Linux/macOS
│   ├── pocketbase.exe   # Ejecutable Windows
│   └── pb_data/         # Datos y backups
└── web/                 # Archivos Web
```
