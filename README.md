# App Móvil Regional con APIs externas y administración de datos

## Descripción del Proyecto
Esta es una aplicación móvil desarrollada en **Flutter**, diseñada para ser una plataforma regional que consume APIs externas y maneja la administración de datos. Utiliza **Supabase** como backend principal y cuenta con una arquitectura modular para facilitar su escalabilidad.

## Características Principales
* **Desarrollo en Flutter:** Interfaz de usuario fluida, reactiva y multiplataforma (Android, iOS).
* **Administración de Datos:** Integración robusta con **Supabase** (`supabase_flutter`) para el manejo de base de datos y autenticación de usuarios.
* **Consumo de APIs Externas:** Comunicación eficiente con servicios de terceros mediante el paquete `http`.
* **Geolocalización:** Uso del paquete `geolocator` para obtener y manejar la ubicación del usuario, fundamental para el contexto regional de la aplicación.
* **Internacionalización:** Soporte base para múltiples idiomas mediante el paquete `intl`.

## Estructura del Repositorio
El repositorio está dividido de la siguiente manera:
* `CODIGO/`: Contiene todo el código fuente de la aplicación móvil (`mi_app_modular`).
* `ENTREGABLES/`: Directorio destinado a almacenar la documentación, manuales, reportes y ejecutables finales del proyecto.

## Requisitos Previos
* [Flutter SDK](https://flutter.dev/docs/get-started/install) (versión >=3.12.2)
* Dart SDK
* Proyecto configurado en [Supabase](https://supabase.com/) con sus respectivas credenciales.

## Instrucciones de Instalación y Uso
1. Clona este repositorio en tu máquina local:
   ```bash
   git clone https://github.com/AkuseruH/App-m-vil-regional-con-APIs-externas-y-administraci-n-de-datos.git
   ```
2. Navega al directorio del código fuente:
   ```bash
   cd "App-m-vil-regional-con-APIs-externas-y-administraci-n-de-datos/CODIGO"
   ```
3. Instala las dependencias del proyecto:
   ```bash
   flutter pub get
   ```
4. Configura las variables de entorno de Supabase en el proyecto (asegúrate de tener las claves de tu proyecto en Supabase).
5. Ejecuta la aplicación en tu emulador o dispositivo físico:
   ```bash
   flutter run
   ```
