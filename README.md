# Laburo App

App móvil Flutter del portafolio de profesionales. Cliente oficial de la API Laburo.

## Stack

- **Flutter** — framework UI
- **Provider** — estado
- **GoRouter** — navegación
- **flutter_map** — mapas (OpenStreetMap)
- **Firebase Messaging** — notificaciones push
- **flutter_secure_storage** — token persistente
- **cached_network_image** — imágenes en caché
- **image_picker / video_player** — multimedia
- **geolocator / geocoding** — ubicación

## Estructura

```
lib/
├── data/
│   ├── models/        # Modelos (DTOs)
│   ├── repositories/  # Capa de datos (API)
│   └── services/      # Servicios (auth, storage, etc.)
└── ui/
    ├── core/           # Widgets compartidos, tema, rutas
    └── features/       # Pantallas por módulo
        ├── auth/           # Login, registro
        ├── home/           # Feed principal
        ├── profesionales/  # Perfil profesional, detalle
        ├── publicaciones/  # CRUD publicaciones
        ├── promociones/    # Promociones y pagos
        ├── favoritos/      # Favoritos
        ├── perfil/         # Perfil de usuario
        ├── admin/          # Panel admin
        └── verificacion/   # Solicitud de verificación
```

## Scripts

```bash
flutter run           # desarrollo
flutter build apk     # Android
flutter build ios     # iOS
flutter build web     # Web
```

## Variables de entorno

Configurar en el archivo `.env` o en la plataforma correspondiente:

```
API_URL=https://laburo-api.com/api/v1
```

## Features

- Feed de publicaciones con scroll infinito
- Búsqueda de profesionales por nombre, oficio o ciudad
- Perfil profesional con portafolio, reseñas, servicios y mapa
- Publicaciones con fotos y video
- Sistema de reseñas y favoritos
- Promociones destacadas (banner, perfil, publicación)
- Verificación de identidad con documentos
- Notificaciones push
- Panel de administración
- Mapas con geolocalización
