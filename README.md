# Couteau 🔪

Un nuevo proyecto en Flutter diseñado para ser una herramienta versátil y eficiente.

## 🚀 Características principales

- **Interfaz de usuario fluida:** Construido con Flutter para un rendimiento nativo en múltiples plataformas.
- **Reproducción de audio:** Integración con `audioplayers` para el manejo de sonidos.
- **Manejo de imágenes en caché:** Carga de imágenes optimizada mediante `cached_network_image`.
- **Navegación externa:** Enlaces y redirecciones utilizando `url_launcher`.
- **Internacionalización:** Soporte para formateo de fechas y números gracias a `intl`.
- **Iconos personalizados:** Configuraciones de iconos de la aplicación gestionadas con `flutter_launcher_icons`.

## 📦 Tecnologías y Dependencias

Este proyecto utiliza las siguientes librerías de Dart/Flutter:

- [Flutter SDK](https://flutter.dev/)
- `http` - Para peticiones de red.
- `url_launcher` - Para abrir enlaces externos.
- `audioplayers` - Para la reproducción de efectos de sonido o música.
- `cached_network_image` - Para mostrar imágenes desde internet y guardarlas en la memoria caché.
- `intl` - Para internacionalización y localización.

## 🛠️ Requisitos previos

Asegúrate de tener instalado en tu máquina lo siguiente:
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (versión ^3.11.0 o superior)
- Un editor de código como [VS Code](https://code.visualstudio.com/) o [Android Studio](https://developer.android.com/studio).

## 🏃‍♂️ Cómo ejecutar el proyecto

1. **Clonar el repositorio:**
   ```bash
   git clone https://github.com/eudyyuniorramires/couteau.git
   ```

2. **Navegar al directorio del proyecto:**
   ```bash
   cd couteau
   ```

3. **Instalar las dependencias:**
   ```bash
   flutter pub get
   ```

4. **Ejecutar la aplicación:**
   ```bash
   flutter run
   ```

## 🎨 Generación de iconos

Para actualizar o generar los iconos de la aplicación en Android, iOS y Windows basados en `assets/icon.png`, ejecuta:

```bash
flutter pub run flutter_launcher_icons
```

---
*Generado con ❤️ usando Flutter.*
