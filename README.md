# Sistema de Gestión de Inventario para Laboratorios Universitarios

**Autor:** Daniel Quintero Hurtado
**Institución:** Universidad de Caldas
**Curso:** Programación para Dispositivos Móviles

## Descripción del Proyecto
Aplicación móvil cliente/servidor desarrollada para la gestión operativa y logística de insumos en laboratorios académicos. El sistema permite el control de existencias, clasificación de material y registro de movimientos, cumpliendo con una arquitectura multiplataforma nativa y un backend aislado en contenedores.

## Arquitectura y Stack Tecnológico
*   **Frontend (Aplicación Móvil):** Flutter (Dart). Código base único compilado para Android e iOS.
*   **Backend (API REST):** FastAPI (Python) con validación de esquemas Pydantic.
*   **Base de Datos:** PostgreSQL 15. Base de datos relacional con 5 tablas de dominio estricto.
*   **Despliegue de Infraestructura:** Docker y Docker Compose.

## Estructura de la Base de Datos (Modelo Relacional)
El sistema implementa 5 tablas funcionales enfocadas al dominio logístico (excluyendo tablas de sesión/autenticación):
1.  `categorias`: Clasificación del insumo (Ej. Reactivos, Vidriería).
2.  `ubicaciones`: Localización física dentro del laboratorio.
3.  `productos`: Entidad principal de inventario (Relacionada con categorías y ubicaciones).
4.  `pedidos`: Registro transaccional de salida/solicitud de material.
5.  `eventos`: Registro de mantenimiento o hitos asociados a los equipos.

---

## Instrucciones de Despliegue y Ejecución

### 1. Ejecución del Backend (Servidor Local)
La infraestructura del servidor está contenerizada para evitar conflictos de dependencias. 
1. Asegúrese de tener Docker y Docker Compose instalados y en ejecución.
2. Abra una terminal en la carpeta `backend_api/`.
3. Ejecute el siguiente comando para levantar la base de datos y la API:
```bash
   docker-compose up --build -d

1. El servidor quedará expuesto en el puerto 8050.

2. Método de Conexión Utilizado
El proyecto utiliza una configuración de enrutamiento dinámico en el archivo lib/api_config.dart para resolver el acceso al backend local dependiendo del entorno de ejecución:

Emulador Android: Redirige las peticiones a http://10.0.2.2:8050/api.

Simulador iOS: Redirige las peticiones a http://127.0.0.1:8050/api.

3. Ejecución de la Aplicación Móvil (Frontend)
Abra una terminal en la carpeta app_movil/.

Descargue las dependencias de Flutter:

Bash
   flutter pub get
Inicie el emulador de Android o el simulador de iOS.

Ejecute la aplicación:

Bash
   flutter run
Documentación de Endpoints (API REST)
La API opera bajo la URL base: http://localhost:8050/api

Autenticación
POST /register: Registra un nuevo usuario en el sistema. Recibe JSON con username y password (encriptación bcrypt).

POST /login: Valida las credenciales y autoriza el acceso a la sesión.

Gestión Principal (CRUD de Productos)
GET /items: Retorna un arreglo JSON con todos los productos registrados en el inventario.

POST /items: Crea un nuevo insumo. Recibe JSON con nombre, stock, categoria_id y ubicacion_id.

PUT /items/{id}: Actualiza los datos de un producto existente.

DELETE /items/{id}: Elimina un registro de la base de datos de manera definitiva.

Flujo de Pantallas Obligatorias
La interfaz móvil cumple con las 5 pantallas mínimas del dominio:

Lista de Inventario: Visualización general de existencias (GET).

Detalle de Insumo: Información detallada de un producto específico, habilitando mutación y eliminación.

Creación de Insumo: Formulario de ingreso de nuevo material (POST).

Edición de Insumo: Formulario pre-cargado para actualización de datos (PUT).

Kardex/Historial: Vista de métricas y movimientos operativos de inventario para control logístico.