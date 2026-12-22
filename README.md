# MeepleMeet API

## 1. Descripción general

MeepleMeetAPI es el servidor REST de MeepleMeet, una aplicación social para descubrir juegos de mesa, gestionar ludotecas personales y organizar quedadas. Proporciona el catálogo y su búsqueda, las operaciones de ludoteca, la gestión de quedadas y participantes y las sesiones de usuario.

Forma parte del proyecto final del Swift Mastery Program y se comunica con el cliente iOS desarrollado en SwiftUI.

## 2. Requisitos

- macOS con Swift 6.2 o posterior y Swift Package Manager.
- Docker con Docker Compose para PostgreSQL y Redis.
- Una clave privada local para la configuración de JWT en `keys/meeplemeet_ecdsa-private.pem`, que el servidor espera encontrar en la raíz del paquete.

## 3. Instrucciones de instalación

Desde la carpeta `MeepleMeetAPI`, copia el archivo de configuración de ejemplo y ajusta los valores de conexión si es necesario.

```sh
cp .env.example .env
docker compose up -d
docker compose -f redis/docker-compose.yml up -d
```

Con las variables de entorno cargadas, inicia el servidor.

```sh
set -a
source .env
set +a
swift run
```

El servidor aplica las migraciones al arrancar. Para importar los datos de ejemplo en una base vacía durante el desarrollo, utiliza este comando en lugar de `swift run`.

```sh
IMPORT_DEV_SEED=1 swift run
```

Los datos se leen de `jsons/seed_all.json`. Incluyen usuarios, juegos, entradas de ludoteca, quedadas y participantes. Para probar una sesión se puede utilizar uno de los usuarios del JSON si se conoce su contraseña; el archivo contiene los hashes.

La API responde en `http://localhost:8080`. Puedes comprobar el arranque con

```sh
curl http://localhost:8080/health
curl http://localhost:8080/api/v1/games
```

## 4. Tecnologías

- **Swift 6 y Vapor 4** proporcionan el lenguaje y el framework HTTP del servidor.
- **Fluent** es el ORM utilizado para los modelos, las consultas y las migraciones.
- **PostgreSQL** almacena los datos relacionales de usuarios, juegos, ludotecas y quedadas.
- **Redis** almacena información de sesión con caducidad.
- **JWT** representa las sesiones de usuario mediante tokens.
- **Middleware de Vapor** permite procesar peticiones antes de llegar a los controladores, incluida la comprobación de la sesión.
- **Swift Concurrency** permite gestionar operaciones asíncronas mediante `async` y `await`.
- **Docker Compose** facilita el arranque local de PostgreSQL y Redis.

## 5. Estructura

```text
MeepleMeetAPI/
├── Package.swift          # Dependencias y configuración del paquete
├── docker-compose.yml     # PostgreSQL local
├── redis/                 # Configuración de Docker Compose para Redis
├── .env.example           # Variables de entorno de ejemplo
├── jsons/                 # Datos iniciales de desarrollo
├── keys/                  # Archivos locales para JWT
├── Sources/MeepleMeetAPI/
│   ├── Controllers/       # Operaciones de la API
│   ├── DTOs/              # Representaciones de datos
│   ├── Middleware/        # Procesamiento de peticiones
│   ├── Migrations/        # Esquema e importación inicial
│   ├── Models/            # Entidades persistentes
│   ├── configure.swift    # Configuración de la aplicación
│   ├── entrypoint.swift   # Punto de entrada
│   └── routes.swift       # Registro de rutas
└── Tests/                 # Ubicación de las pruebas
```
