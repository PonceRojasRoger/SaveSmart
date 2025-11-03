# 💰 SaveSmart - Tu Asistente Financiero Inteligente

SaveSmart es una aplicación móvil completa de gestión financiera personal desarrollada en Flutter. Controla tus ingresos, gastos, y obtén predicciones financieras impulsadas por IA para tomar mejores decisiones con tu dinero.

## ✨ Características Principales

### 📊 Gestión Financiera Completa
- 💵 **Control de Ingresos y Gastos** - Registra todas tus transacciones fácilmente
- 📈 **Dashboard Interactivo** - Visualiza tu balance, ingresos y gastos totales
- 📅 **Totales Mensuales** - Analiza tus finanzas mes a mes con filtros por año
- 📊 **Gráficos y Estadísticas** - Visualiza tus patrones de gasto con gráficos interactivos

### 🤖 Inteligencia Artificial Financiera
- 🔮 **Predicciones Financieras** - IA que predice tus gastos futuros basándose en tu historial
- 💡 **Recomendaciones Personalizadas** - Consejos inteligentes para mejorar tus finanzas
- ⚠️ **Alertas de Presupuesto** - Notificaciones cuando te acercas a tus límites
- � **Notificaciones Diarias** - 3 recordatorios al día (9:00 AM, 2:00 PM, 8:00 PM)

### 🏦 Información Bancaria de Bolivia
- 🏛️ **Bancos Bolivianos** - Información completa sobre tasas de interés y requisitos
- � **Depósitos a Plazo Fijo** - Consulta las mejores opciones de inversión
- 📱 **Requiere Internet** - Información actualizada en tiempo real

### 🔐 Seguridad y Autenticación
- 📧 **Login con Email** - Autenticación segura con Firebase
- 🔵 **Login con Facebook** - Acceso rápido con redes sociales
- � **Gestión de Perfil** - Actualiza tu información personal
- � **Cambio de Contraseña** - Seguridad mejorada para tu cuenta

## 📋 Requisitos Previos

Para ejecutar esta aplicación, necesitas tener instalado:

1. **Flutter SDK** (versión 3.9.0 o superior)
2. **Dart SDK** (incluido con Flutter)
3. **Android Studio** o **VS Code** con extensiones de Flutter
4. **Android SDK** (API 21 / Android 5.0 o superior)
5. **Dispositivo Android** o **Emulador** configurado
6. **Conexión a Internet** (para Firebase y funciones de IA)

## Instalación de Flutter

### Windows
1. Descarga Flutter desde: https://docs.flutter.dev/get-started/install/windows
2. Extrae el archivo en `C:\src\flutter`
3. Agrega `C:\src\flutter\bin` a tu PATH del sistema
4. Ejecuta `flutter doctor` para verificar la instalación

### macOS
1. Descarga Flutter desde: https://docs.flutter.dev/get-started/install/macos
2. Extrae el archivo en tu directorio home
3. Agrega Flutter a tu PATH
4. Ejecuta `flutter doctor` para verificar la instalación

## 🚀 Instalación y Ejecución

### 1️⃣ Configuración Inicial

```powershell
# Clona o descarga el proyecto
cd C:\Users\Rojas\Documents\app

# Instala las dependencias
flutter pub get

# Limpia la compilación anterior (si es necesario)
flutter clean
```

### 2️⃣ Ejecutar en Modo Debug

```powershell
# Conecta tu dispositivo Android o inicia un emulador
flutter devices

# Ejecuta la aplicación
flutter run
```

### 3️⃣ Generar APK para Compartir

```powershell
# Genera el APK de instalación
flutter build apk --release

# El APK estará en:
# build\app\outputs\flutter-apk\app-release.apk
```

### 4️⃣ Compartir con Amigos

1. **Ubicación del APK**: `build\app\outputs\flutter-apk\app-release.apk`
2. **Enviar por WhatsApp/Telegram** o copiar al celular
3. **Instalar**: Habilitar "Fuentes desconocidas" y abrir el APK
4. **¡Listo!** La app se instalará como "SaveSmart"

## 📁 Estructura del Proyecto

```
lib/
├── main.dart                          # Punto de entrada, configuración de Firebase y notificaciones
├── config/
│   └── firebase_config.dart          # Configuración de Firebase para Android/iOS
├── constants/
│   ├── app_colors.dart               # Paleta de colores de SaveSmart
│   └── text_styles.dart              # Estilos de texto consistentes
├── models/
│   ├── transaction_model.dart        # Modelo de transacciones (ingresos/gastos)
│   ├── user_model.dart               # Modelo de usuario
│   ├── financial_prediction_model.dart # Modelo de predicciones de IA
│   ├── monthly_totals_model.dart     # Modelo de totales mensuales
│   └── bolivian_bank_model.dart      # Modelo de información bancaria
├── screens/
│   ├── splash_screen.dart            # Pantalla de inicio con logo animado
│   ├── login_screen.dart             # Autenticación con email y Facebook
│   ├── register_screen.dart          # Registro de nuevos usuarios
│   ├── dashboard_screen.dart         # Dashboard principal con balance
│   ├── transactions_screen.dart      # Lista de todas las transacciones
│   ├── add_transaction_screen.dart   # Formulario para agregar transacciones
│   ├── monthly_totals_screen.dart    # Análisis mensual con filtros por año
│   ├── charts_screen.dart            # Gráficos y estadísticas visuales
│   ├── financial_ai_screen.dart      # Predicciones y info bancaria con IA
│   └── profile_screen.dart           # Perfil de usuario y configuración
├── services/
│   ├── auth_service.dart             # Autenticación con Firebase y Facebook
│   ├── transaction_service.dart      # CRUD de transacciones en Firestore
│   ├── monthly_totals_service.dart   # Cálculos de totales mensuales
│   ├── financial_ai_service.dart     # Predicciones financieras con IA
│   ├── bolivian_bank_service.dart    # Información de bancos bolivianos
│   ├── alert_recommendation_service.dart # Recomendaciones personalizadas
│   └── notification_service.dart     # Notificaciones push locales
└── widgets/
    ├── custom_button.dart            # Botón personalizado reutilizable
    └── custom_text_field.dart        # Campo de texto estilizado
```

## ✅ Funcionalidades Implementadas

### Autenticación y Usuarios
- ✅ Login con email y contraseña (Firebase Auth)
- ✅ Login con Facebook OAuth
- ✅ Registro de nuevos usuarios
- ✅ Recuperación de contraseña por email
- ✅ Gestión de perfil de usuario
- ✅ Cambio de contraseña
- ✅ Splash screen animado con logo

### Gestión de Transacciones
- ✅ Agregar ingresos y gastos con categorías
- ✅ Lista completa de transacciones con filtros
- ✅ Edición y eliminación de transacciones
- ✅ Cálculo automático de balance
- ✅ Persistencia en tiempo real con Firestore

### Análisis y Estadísticas
- ✅ Dashboard con resumen financiero visual
- ✅ Totales mensuales con filtros por año
- ✅ Gráficos de barras y circulares (fl_chart)
- ✅ Mayor y menor gasto del mes
- ✅ Comparación de ingresos vs gastos

### Inteligencia Artificial
- ✅ Predicciones financieras basadas en historial
- ✅ Recomendaciones personalizadas de ahorro
- ✅ Alertas de presupuesto inteligentes
- ✅ Análisis de patrones de gasto
- ✅ Verificación de conexión a internet

### Información Bancaria
- ✅ Lista de bancos bolivianos con tasas de interés
- ✅ Información de depósitos a plazo fijo
- ✅ Requisitos y contacto de cada banco
- ✅ Actualización en tiempo real (requiere internet)

### Notificaciones
- ✅ 3 notificaciones diarias automáticas (9:00, 14:00, 20:00)
- ✅ Recordatorios para registrar gastos
- ✅ Alertas de presupuesto personalizadas
- ✅ Gestión de notificaciones desde el perfil
- ✅ Botón de prueba de notificaciones

## 🎨 Características de Diseño

- 🌙 **Tema Oscuro Profesional** - Colores cuidadosamente seleccionados
- 🎭 **Animaciones Fluidas** - Transiciones suaves en toda la app
- 📱 **Diseño Responsive** - Adaptado a diferentes tamaños de pantalla
- 🦙 **Logo Personalizado** - Mascota de llama "Finanzas Bolivia"
- 🎨 **Material Design 3** - Siguiendo las últimas guías de Google
- 💫 **Splash Screen Animado** - Entrada profesional a la app

## 🔧 Tecnologías y Dependencias

### Core
- **Flutter 3.9.0+** - Framework multiplataforma
- **Dart 3.0+** - Lenguaje de programación
- **Material Design 3** - Sistema de diseño moderno

### Firebase
- **firebase_core 3.15.2** - Inicialización de Firebase
- **firebase_auth 5.7.0** - Autenticación de usuarios
- **cloud_firestore 5.6.12** - Base de datos NoSQL en tiempo real

### UI y Gráficos
- **fl_chart 0.69.2** - Gráficos interactivos profesionales
- **intl 0.19.0** - Internacionalización y formateo de fechas

### Autenticación Social
- **flutter_facebook_auth 7.1.2** - Login con Facebook

### Notificaciones
- **flutter_local_notifications 18.0.1** - Notificaciones push locales
- **timezone 0.9.4** - Manejo de zonas horarias (Bolivia)

### Utilidades
- **provider 6.1.2** - Gestión de estado
- **connectivity_plus 6.1.5** - Verificación de conexión a internet

## 🔧 Configuración Requerida

### 1. Firebase (Obligatorio)
La app usa Firebase para autenticación y base de datos. Ya está configurado en el proyecto:
- ✅ `firebase_config.dart` con credenciales
- ✅ Android configurado
- ⚠️ **Nota**: Si cambias el package name, descarga nuevo `google-services.json` de Firebase Console

### 2. Facebook Login (Opcional)
Para habilitar login con Facebook:
1. Ve a https://developers.facebook.com/
2. Crea una app o usa una existente
3. Obtén tu **App ID** y **Client Token**
4. Reemplaza los valores en `android/app/src/main/res/values/strings.xml`:
   ```xml
   <string name="facebook_app_id">TU_FACEBOOK_APP_ID</string>
   <string name="facebook_client_token">TU_FACEBOOK_CLIENT_TOKEN</string>
   ```

### 3. Logo de la App (Opcional)
- Coloca tu logo en `assets/images/logo.png`
- La app tiene un fallback si no existe el logo
- Tamaño recomendado: 512x512 px con fondo transparente

## 🐛 Solución de Problemas

### ❌ App se cierra al iniciar
**Problema**: `ClassNotFoundException: MainActivity`

**Solución**:
```powershell
flutter clean
flutter pub get
flutter run
```

El `MainActivity.kt` ahora está en la ruta correcta: `com.savesmart.app`

### ❌ Error de desugaring (core library)
**Problema**: `Dependency requires core library desugaring`

**Solución**: Ya está configurado en `build.gradle.kts`:
- `minSdk = 21` (Android 5.0+)
- `coreLibraryDesugaringEnabled = true`
- Dependencia `desugar_jdk_libs` agregada

### ❌ Notificaciones no funcionan
**Solución**:
1. Verifica permisos en Android 13+ (se solicitan automáticamente)
2. Prueba desde el perfil con el botón "Probar"
3. Revisa que la zona horaria esté en `America/La_Paz`

### ❌ Firebase no conecta
**Solución**:
1. Verifica conexión a internet
2. Revisa que `firebase_config.dart` tenga las credenciales correctas
3. Si cambiaste el package, descarga nuevo `google-services.json`

### ❌ Error de dependencias
```powershell
flutter clean
flutter pub get
flutter pub upgrade
```

### ❌ "No supported devices connected"
```powershell
# Ver dispositivos disponibles
flutter devices

# O inicia un emulador desde Android Studio
```

## 📱 Información de la Aplicación

- **Nombre**: SaveSmart
- **Package**: com.savesmart.app
- **Versión**: 1.0.0
- **Min SDK**: 21 (Android 5.0 Lollipop)
- **Target SDK**: 34 (Android 14)
- **Idioma**: Español (es_ES) / English (en_US)
- **Zona Horaria**: America/La_Paz (Bolivia)

## 🎯 Funciones por Pantalla

| Pantalla | Funcionalidades |
|----------|----------------|
| **Splash** | Logo animado, verificación de autenticación, navegación automática |
| **Login** | Email/contraseña, Facebook OAuth, recuperar contraseña, ir a registro |
| **Register** | Crear cuenta con email, nombre completo, contraseña fuerte |
| **Dashboard** | Balance total, ingresos, gastos, acciones rápidas, logo en AppBar |
| **Transacciones** | Lista completa, filtros, búsqueda, editar/eliminar |
| **Agregar** | Categorías, monto, descripción, fecha, tipo (ingreso/gasto) |
| **Mensuales** | Totales por mes, filtro por año, mayor/menor gasto |
| **Gráficos** | Gráfico circular, barras mensuales, estadísticas |
| **IA Financiera** | Predicciones, bancos bolivianos, requiere internet |
| **Perfil** | Editar info, cambiar contraseña, notificaciones, cerrar sesión |

## 🚀 Roadmap Futuro

### Características Planeadas
- [ ] Exportar datos a PDF/Excel
- [ ] Categorías personalizadas por usuario
- [ ] Presupuestos mensuales por categoría
- [ ] Modo claro/oscuro toggle
- [ ] Backup automático en la nube
- [ ] Soporte para múltiples monedas
- [ ] Widgets de Android (Home Screen)
- [ ] Reconocimiento de recibos con cámara (OCR)
- [ ] Sincronización entre dispositivos
- [ ] Modo offline completo

## 👨‍💻 Desarrollo y Contribución

### Comandos Útiles
```powershell
# Analizar código
flutter analyze

# Formatear código
dart format lib/

# Ejecutar tests
flutter test

# Ver tamaño del APK
flutter build apk --analyze-size

# Generar iconos (si usas flutter_launcher_icons)
dart run flutter_launcher_icons
```

### Estructura de Commits
- `feat:` Nueva funcionalidad
- `fix:` Corrección de bugs
- `docs:` Actualización de documentación
- `style:` Cambios de formato/estilo
- `refactor:` Refactorización de código

## 📄 Licencia

Este proyecto es de código abierto y está disponible para uso educativo y personal.

## 🙏 Créditos

- **Framework**: Flutter by Google
- **Backend**: Firebase by Google
- **Gráficos**: FL Chart
- **Diseño**: Material Design 3
- **Logo**: Mascota llama "Finanzas Bolivia"

---

## 📞 Soporte

Si tienes problemas o preguntas:
1. Revisa la sección de **Solución de Problemas** arriba
2. Verifica los archivos de documentación adicionales:
   - `GUIA_INSTALACION.md`
   - `INSTRUCCIONES_FINALES.md`
   - `SISTEMA_IA_FINANCIERA.md`

---

**¡Toma el control de tus finanzas con SaveSmart!** 💰✨

Desarrollado con ❤️ usando Flutter
