# EcoHome Store - App Flutter

Aplicación móvil multiplataforma (Android/iOS/Web/Desktop) que consume el mismo backend que la versión React.

## Stack

- **Framework:** Flutter 3.44 / Dart 3.12
- **HTTP:** package:http
- **Tiempo real:** socket_io_client
- **Almacenamiento local:** shared_preferences

## Funcionalidades

- Login con JWT (persistido en SharedPreferences)
- Catálogo de productos con información del creador (trazabilidad)
- Creación de productos (solo admin)
- Chat en tiempo real con Socket.IO usando el mismo JWT
- Contador dinámico "Nombre (N)" en el AppBar
- Navegación inferior: Catálogo | Chat

## Instalación

```bash
# Clonar
git clone https://github.com/Sefhv/project-eco-home-app.git
cd project-eco-home-app

# Instalar dependencias
flutter pub get
```

## Configuración

Editar `lib/config/api_config.dart` según el entorno:

```dart
// Para emulador Android
static const String baseUrl = 'http://10.0.2.2:3000';
static const String chatUrl = 'http://10.0.2.2:3001';

// Para Windows/Web/Desktop
static const String baseUrl = 'http://localhost:3000';
static const String chatUrl = 'http://localhost:3001';

// Para producción (Render)
static const String baseUrl = 'https://tu-backend.onrender.com';
static const String chatUrl = 'https://tu-backend.onrender.com';
```

## Ejecución

```bash
# Windows
flutter run -d windows

# Chrome (web)
flutter run -d chrome

# Emulador Android
flutter run

# Listar dispositivos disponibles
flutter devices
```

## Estructura

```
project-eco-home-app/
└── lib/
    ├── main.dart                 # Entry point + AuthWrapper
    ├── config/
    │   └── api_config.dart       # URLs del backend
    ├── services/
    │   ├── auth_service.dart     # Login + JWT + stats
    │   ├── product_service.dart  # GET/POST productos
    │   └── chat_service.dart     # Socket.IO client
    └── screens/
        ├── login_screen.dart     # Pantalla de login
        ├── home_screen.dart      # Navegación + contador
        ├── products_screen.dart  # Catálogo + crear
        └── chat_screen.dart      # Chat tiempo real
```

## Requisitos

- Flutter SDK 3.x instalado
- Backend corriendo (local o remoto)
- Para Android: Developer Mode habilitado o emulador configurado
- Credenciales: `admin@ecohome.com` / `admin123`

## Nota sobre Android Emulator

En el emulador Android, `localhost` apunta al propio dispositivo virtual. Para conectar al host (tu PC), usa `10.0.2.2` en lugar de `localhost`.
