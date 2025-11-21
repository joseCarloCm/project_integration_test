# test_integration

A new Flutter project.

## 📋 Tabla de Contenidos

- [Testing](#testing)
  - [Tipos de Tests](#tipos-de-tests)
  - [Estructura de Testing](#estructura-de-testing)
  - [Configuración](#configuración)
  - [Ejecutar Tests](#ejecutar-tests)
  - [Tests en Web](#tests-en-web)
  - [Tests Unitarios](#tests-unitarios)
  - [Tests de Widgets](#tests-de-widgets)
  - [Tests de Integración](#tests-de-integración)
  - [Herramientas y Dependencias](#herramientas-y-dependencias)
  - [Buenas Prácticas](#buenas-prácticas)

## 🧪 Testing

Este proyecto implementa una estrategia completa de testing que incluye tests unitarios, tests de widgets y tests de integración para garantizar la calidad y estabilidad del código.

### Tipos de Tests

El proyecto contiene tres niveles de testing:

1. **Tests Unitarios**: Prueban la lógica de negocio aislada (Cubits, Repositorios, Modelos)
2. **Tests de Widgets**: Verifican el comportamiento y renderizado de widgets individuales
3. **Tests de Integración**: Validan flujos completos de la aplicación de extremo a extremo

### Estructura de Testing

```
test_integration/
├── test/                          # Tests unitarios y de widgets
│   ├── main_test.dart            # Test principal
│   ├── article/
│   │   ├── cubit/
│   │   │   └── article_cubit_test.dart    # Tests del Cubit de artículos
│   │   └── view/
│   │       └── article_form_view_test.dart # Tests de la vista de artículos
│   └── login/
│       ├── cubit/
│       │   └── login_cubit_test.dart       # Tests del Cubit de login
│       └── view/
│           └── login_view_test.dart        # Tests de la vista de login
│
├── integration_test/              # Tests de integración
│   ├── article_integration_test.dart  # Flujos completos de artículos
│   └── login_integration_test.dart    # Flujos completos de login
│
└── test_driver/
    └── integration_test.dart      # Driver para tests de integración
```

### Configuración

#### Dependencias de Testing

El proyecto utiliza las siguientes dependencias para testing (ver `pubspec.yaml`):

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
  mocktail: ^1.0.3      # Para crear mocks en tests unitarios
  bloc_test: ^9.1.7     # Para testear BLoC/Cubit
```

#### Keys para Testing

Los widgets incluyen `ValueKey` para facilitar la identificación en tests:

**Login:**
- `usernameField`: Campo de usuario
- `passwordField`: Campo de contraseña
- `loginButton`: Botón de inicio de sesión

**Artículos:**
- `barcode_field`: Campo de código de barras
- `alternate_code_field`: Campo de código alternativo
- `description_field`: Campo de descripción
- `short_name_field`: Campo de nombre corto
- `price_field`: Campo de precio
- `includes_iva_checkbox`: Checkbox de IVA incluido
- `is_open_price_checkbox`: Checkbox de precio abierto
- `create_button`: Botón de crear artículo

### Ejecutar Tests

#### Tests Unitarios y de Widgets

```powershell
# Ejecutar todos los tests unitarios y de widgets
flutter test

# Ejecutar tests específicos
flutter test test/login/cubit/login_cubit_test.dart
flutter test test/article/cubit/article_cubit_test.dart

# Ejecutar con cobertura
flutter test --coverage

# Redirigir salida a archivo
flutter test > salida.txt 2>&1
```

#### Tests de Integración

```powershell
# Ejecutar todos los tests de integración
flutter test integration_test

# Ejecutar un test de integración específico
flutter test integration_test/login_integration_test.dart
flutter test integration_test/article_integration_test.dart

# Ejecutar en un dispositivo específico
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/login_integration_test.dart
```

### Tests en Web

El proyecto soporta la ejecución de tests de integración en navegadores web usando ChromeDriver.

#### Prerequisitos para Tests Web

1. **Habilitar soporte Web en Flutter**
   ```powershell
   flutter config --enable-web
   ```

2. **Descargar ChromeDriver**
   
   El proyecto ya incluye ChromeDriver en la carpeta `chromedriver/`:
   - `win64-142.0.7444.175/chromedriver-win64/`
   - `win64-142.0.7444.59/chromedriver-win64/`

   Para descargar una versión específica:
   ```powershell
   # Verificar versión de Chrome instalada
   chrome --version
   
   # Descargar ChromeDriver correspondiente desde:
   # https://googlechromelabs.github.io/chrome-for-testing/
   ```

3. **Verificar versión de Chrome**
   ```powershell
   # En PowerShell
   (Get-Item "C:\Program Files\Google\Chrome\Application\chrome.exe").VersionInfo.ProductVersion
   ```

#### Configuración de ChromeDriver

**Opción 1: Agregar ChromeDriver al PATH**

```powershell
# Temporal (solo para la sesión actual)
$env:PATH += ";D:\development\test_integration\chromedriver\win64-142.0.7444.175\chromedriver-win64"

# Verificar instalación
chromedriver --version
```

**Opción 2: Usar ruta completa**

```powershell
# Iniciar ChromeDriver con ruta completa
D:\development\test_integration\chromedriver\win64-142.0.7444.175\chromedriver-win64\chromedriver.exe --port=4444
```

#### Ejecutar Tests de Integración en Web

**Paso 1: Iniciar ChromeDriver**

En una terminal separada:
```powershell
# Navegar al directorio del proyecto
cd D:\development\test_integration

# Iniciar ChromeDriver en puerto 4444
chromedriver --port=4444

# O con ruta completa
.\chromedriver\win64-142.0.7444.175\chromedriver-win64\chromedriver.exe --port=4444
```

Salida esperada:
```
ChromeDriver 142.0.7444.175 (...)
ChromeDriver was started successfully on port 4444.
```

**Paso 2: Ejecutar tests en navegador Chrome**

En otra terminal:
```powershell
# Ejecutar todos los tests de integración en Chrome
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/login_integration_test.dart -d chrome

# Ejecutar test específico de artículos
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/article_integration_test.dart -d chrome

# Con web-server (sin ChromeDriver)
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/login_integration_test.dart -d web-server
```

**Paso 3: Detener ChromeDriver**

Después de ejecutar los tests:
```powershell
# Presionar Ctrl+C en la terminal donde se ejecuta ChromeDriver
```

#### Opciones Avanzadas para Tests Web

**Ejecutar con configuración específica:**
```powershell
# Con puerto personalizado
chromedriver --port=9515

flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/login_integration_test.dart \
  -d chrome \
  --chrome-driver-port=9515
```

**Modo headless (sin interfaz gráfica):**
```powershell
flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/login_integration_test.dart \
  -d chrome \
  --chrome-binary="C:\Program Files\Google\Chrome\Application\chrome.exe" \
  --headless
```

**Debug mode para tests web:**
```powershell
# Ejecutar con logs verbose
flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/login_integration_test.dart \
  -d chrome \
  --verbose
```

#### Estructura Web

```
web/
├── index.html              # Punto de entrada HTML
├── manifest.json           # Manifest de la aplicación web
├── favicon.png            # Favicon
└── icons/                 # Iconos para PWA
    ├── Icon-192.png
    ├── Icon-512.png
    └── Icon-maskable-192.png
```

#### Configuración de index.html

El archivo `web/index.html` está configurado para soportar la aplicación:

```html
<!DOCTYPE html>
<html>
<head>
  <base href="$FLUTTER_BASE_HREF">
  <meta charset="UTF-8">
  <meta content="IE=Edge" http-equiv="X-UA-Compatible">
  <meta name="description" content="A new Flutter project.">
  
  <title>test_integration</title>
  <link rel="manifest" href="manifest.json">
</head>
<body>
  <script src="flutter_bootstrap.js" async></script>
</body>
</html>
```

#### Ejecutar Aplicación en Web (Desarrollo)

```powershell
# Iniciar en modo desarrollo
flutter run -d chrome

# Con hot reload habilitado
flutter run -d chrome --hot

# En un puerto específico
flutter run -d chrome --web-port=8080

# Modo release (optimizado)
flutter run -d chrome --release
```

#### Build para Producción Web

```powershell
# Build optimizado para web
flutter build web

# Build con configuración específica
flutter build web --release --web-renderer html

# Build con renderer CanvasKit (mejor rendimiento)
flutter build web --release --web-renderer canvaskit

# Los archivos compilados estarán en: build/web/
```

#### Servir Build Web Localmente

```powershell
# Usando Python (si está instalado)
cd build/web
python -m http.server 8000

# Usando dhttpd (Dart HTTP server)
dart pub global activate dhttpd
dhttpd --path build/web

# Acceder en navegador: http://localhost:8000
```

#### Troubleshooting Tests Web

**Problema: ChromeDriver no se encuentra**
```powershell
# Solución 1: Agregar al PATH
$env:PATH += ";D:\development\test_integration\chromedriver\win64-142.0.7444.175\chromedriver-win64"

# Solución 2: Usar ruta absoluta
.\chromedriver\win64-142.0.7444.175\chromedriver-win64\chromedriver.exe --port=4444
```

**Problema: Versión de ChromeDriver incompatible**
```powershell
# Verificar versión de Chrome
chrome --version

# Descargar ChromeDriver compatible desde:
# https://googlechromelabs.github.io/chrome-for-testing/
```

**Problema: Puerto 4444 ya en uso**
```powershell
# Verificar proceso usando el puerto
netstat -ano | findstr :4444

# Matar proceso (reemplazar PID)
taskkill /PID <PID> /F

# O usar puerto diferente
chromedriver --port=9515
```

**Problema: Tests timeout en web**
```dart
// Aumentar timeouts en tests de integración
await tester.pumpAndSettle(const Duration(seconds: 5));

// Agregar delays adicionales para carga web
await Future.delayed(const Duration(seconds: 1));
```

**Problema: CORS errors**
```powershell
# Ejecutar con CORS deshabilitado (solo desarrollo)
flutter run -d chrome --web-browser-flag="--disable-web-security"
```

#### Comparación de Plataformas de Testing

| Característica | Android/iOS | Web (Chrome) | Web Server |
|---------------|-------------|--------------|------------|
| Velocidad | Media | Rápida | Muy rápida |
| Setup | Emulador/Device | ChromeDriver | Ninguno |
| UI Real | ✅ Sí | ✅ Sí | ❌ No (headless) |
| CI/CD | Complejo | Medio | Simple |
| Debugging | Bueno | Excelente | Limitado |
| Plugins nativos | ✅ Completo | ⚠️ Limitado | ⚠️ Limitado |

#### Best Practices para Tests Web

1. **Compatibilidad Cross-browser**
   - Probar en Chrome, Firefox, Safari, Edge
   - Usar ChromeDriver para Chrome
   - Considerar GeckoDriver para Firefox

2. **Performance**
   - Tests web son generalmente más rápidos
   - Usar modo headless en CI/CD
   - Considerar web-server para tests unitarios

3. **Timeouts apropiados**
   - Web puede requerir timeouts mayores
   - Network latency en assets
   - Considerar carga de fonts y recursos

4. **Manejo de Assets**
   ```yaml
   # En pubspec.yaml
   flutter:
     assets:
       - assets/images/
       - assets/fonts/
   ```

5. **Variables de entorno**
   ```dart
   // Detectar plataforma en tests
   if (kIsWeb) {
     // Configuración específica web
   }
   ```

### Tests Unitarios

#### Tests de Cubit (Login)

**Ubicación:** `test/login/cubit/login_cubit_test.dart`

**Casos de prueba:**
- ✅ Verificación del estado inicial
- ✅ Login exitoso con credenciales válidas
- ✅ Login fallido con credenciales inválidas
- ✅ Manejo de errores de red
- ✅ Validación de campos vacíos
- ✅ Cambios de estado durante el proceso de login

**Ejemplo:**
```dart
blocTest<LoginCubit, LoginState>(
  'emite [cargando, éxito] cuando el login es exitoso',
  build: buildCubit,
  setUp: () {
    when(() => mockAuthRepository.login(
      username: any(named: 'username'),
      password: any(named: 'password'),
    )).thenAnswer((_) async => const Result.ok(unit));
  },
  act: (cubit) => cubit.login(
    username: 'testuser',
    password: 'testpass',
  ),
  expect: () => [
    const LoginState(status: LoginStatus.loading),
    const LoginState(status: LoginStatus.success),
  ],
);
```

#### Tests de Cubit (Article)

**Ubicación:** `test/article/cubit/article_cubit_test.dart`

**Casos de prueba:**
- ✅ Verificación del estado inicial
- ✅ Creación exitosa de artículo
- ✅ Manejo de errores al crear artículo
- ✅ Validación de campos requeridos
- ✅ Validación de formato de datos (precio, códigos)
- ✅ Limpieza de datos previos

**Tecnologías utilizadas:**
- `bloc_test`: Para testing de Cubits
- `mocktail`: Para crear mocks del repositorio
- `oxidized`: Para manejo de Result types

### Tests de Widgets

#### Tests de Login View

**Ubicación:** `test/login/view/login_view_test.dart`

**Casos de prueba:**
- ✅ Renderizado correcto del formulario
- ✅ Visualización de campos de entrada
- ✅ Indicador de carga durante autenticación
- ✅ Interacción con el botón de login
- ✅ Navegación tras login exitoso
- ✅ Mensajes de error en login fallido

#### Tests de Article Form View

**Ubicación:** `test/article/view/article_form_view_test.dart`

**Casos de prueba:**
- ✅ Renderizado del formulario de artículos
- ✅ Validación de campos
- ✅ Interacción con checkboxes
- ✅ Scroll en el formulario
- ✅ Envío de formulario
- ✅ Respuestas del backend

### Tests de Integración

Los tests de integración verifican flujos completos de usuario de extremo a extremo.

#### Login Integration Tests

**Ubicación:** `integration_test/login_integration_test.dart`

**Flujos probados:**

1. **Visualización de pantalla de login**
   - Verifica que todos los elementos se muestren correctamente
   - Campos: username, password, botón de login

2. **Login exitoso**
   ```dart
   - Ingresar usuario: 'user'
   - Ingresar contraseña: '123456'
   - Tap en botón de login
   - Verificar navegación a pantalla de artículos
   - Verificar ausencia de indicador de carga
   ```

3. **Login fallido**
   - Credenciales incorrectas
   - Verificación de mensajes de error
   - Usuario permanece en pantalla de login

#### Article Integration Tests

**Ubicación:** `integration_test/article_integration_test.dart`

**Flujos probados:**

1. **Flujo completo: Login y crear artículo**
   ```dart
   Pasos:
   1. Iniciar aplicación
   2. Realizar login (user/123456)
   3. Navegar a gestión de artículos
   4. Llenar formulario de artículo:
      - Código de barras: '1234567890'
      - Código alternativo: 'ALT001'
      - Descripción: 'Artículo de integración'
      - Nombre corto: 'IntTest'
      - Precio: 150.50
      - IVA incluido: Sí
   5. Hacer scroll y enviar formulario
   6. Verificar creación exitosa
   7. Verificar que el artículo aparece en la lista
   ```

2. **Validaciones de formulario**
   - Campos requeridos vacíos
   - Formato de precio inválido
   - Código de barras duplicado

3. **Gestión de artículos**
   - Listar artículos existentes
   - Búsqueda de artículos
   - Actualización de artículos

#### Configuración de Integration Tests

**Setup inicial:**
```dart
IntegrationTestWidgetsFlutterBinding.ensureInitialized();

setUp(() async {
  await initializeDependencies();
  final articleApi = ArticleApi();
  articleApi.clear();  // Limpiar datos previos
});
```

**Técnicas utilizadas:**
- `pumpAndSettle()`: Esperar a que todas las animaciones terminen
- `enterText()`: Simular entrada de texto
- `tap()`: Simular toques en widgets
- `dragUntilVisible()`: Hacer scroll hasta elemento visible
- `ensureVisible()`: Asegurar que widget sea visible

### Herramientas y Dependencias

#### Frameworks de Testing

| Herramienta | Propósito | Uso |
|-------------|-----------|-----|
| `flutter_test` | Testing básico de Flutter | Tests unitarios y de widgets |
| `integration_test` | Tests de integración | Flujos completos E2E |
| `bloc_test` | Testing de BLoC/Cubit | Verificar estados y transiciones |
| `mocktail` | Mocking | Crear mocks de dependencias |

#### Patrón AAA (Arrange-Act-Assert)

Los tests siguen el patrón AAA:

```dart
testWidgets('debe completar el flujo de login', (tester) async {
  // ARRANGE - Preparar
  app.main();
  await tester.pumpAndSettle();

  // ACT - Actuar
  await tester.enterText(find.byKey(const ValueKey('usernameField')), 'user');
  await tester.enterText(find.byKey(const ValueKey('passwordField')), '123456');
  await tester.tap(find.byKey(const ValueKey('loginButton')));
  await tester.pumpAndSettle();

  // ASSERT - Verificar
  expect(find.text('Gestión de Artículos'), findsOneWidget);
});
```

### Buenas Prácticas

#### 1. Organización de Tests
- Usar `group()` para agrupar tests relacionados
- Nombres descriptivos que expliquen qué se está probando
- Un test por comportamiento específico

#### 2. Mocking y Dependencias
```dart
class MockArticleRepository extends Mock implements ArticleRepository {}

setUp(() {
  mockRepository = MockArticleRepository();
  when(() => mockRepository.createArticle(...))
    .thenAnswer((_) async => const Result.ok(article));
});
```

#### 3. Keys para Testing
- Usar `ValueKey` consistentemente
- Nombres descriptivos en snake_case
- Documentar keys disponibles

#### 4. Async y Timing
```dart
await tester.pumpAndSettle();  // Esperar animaciones
await tester.pumpAndSettle(const Duration(seconds: 2));  // Con timeout
await tester.pump();  // Un frame
```

#### 5. Limpieza entre Tests
```dart
setUp(() async {
  await initializeDependencies();
  articleApi.clear();  // Limpiar estado
});

tearDown(() {
  // Limpiar recursos si es necesario
});
```

#### 6. Cobertura de Código
- Objetivo: >80% de cobertura
- Priorizar lógica de negocio crítica
- Generar reportes de cobertura regularmente

```powershell
# Generar reporte de cobertura
flutter test --coverage
```

#### 7. Tests de Integración Estables
- Usar `pumpAndSettle()` con timeouts apropiados
- `ensureVisible()` antes de interactuar con widgets
- Limpiar datos entre tests para evitar flakiness

#### 8. Debugging de Tests
```dart
// Imprimir información de debug
print(tester.widgetList(find.byType(TextButton)));
debugDumpApp();  // Mostrar árbol de widgets
```

### Resolución de Problemas

#### Tests Flaky
- Aumentar timeouts en `pumpAndSettle()`
- Verificar condiciones de carrera con APIs
- Asegurar limpieza completa entre tests

#### Widgets No Encontrados
- Verificar que el widget esté visible (scroll)
- Usar `find.byType()` si `find.byKey()` falla
- Verificar timing con `pump()` adicionales

#### Errores de Estado
- Asegurar inicialización correcta en `setUp()`
- Verificar que mocks estén configurados correctamente
- Limpiar estado global entre tests

---

## 🚀 Comandos Rápidos

```powershell
# Tests completos
flutter test                                    # Unitarios y widgets
flutter test integration_test                   # Integración

# Tests específicos
flutter test test/login/                        # Solo tests de login
flutter test test/article/                      # Solo tests de article

# Con cobertura
flutter test --coverage                         # Generar cobertura

# Verbose output
flutter test --verbose                          # Salida detallada

# Tests Web
chromedriver --port=4444                        # Iniciar ChromeDriver
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/login_integration_test.dart -d chrome
flutter run -d chrome                           # Ejecutar app en Chrome
flutter build web --release                     # Build para producción
```
