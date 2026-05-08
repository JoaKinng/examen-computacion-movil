# Examen Computación Móvil - Gestión Comercial

Aplicación móvil desarrollada en Flutter para el examen de Computación Móvil.
El proyecto permite gestionar proveedores, categorías y productos mediante consumo de API REST.

## Descripción general

La aplicación cuenta con autenticación de usuario mediante Firebase Authentication y una pantalla principal desde donde se puede acceder a los módulos solicitados:

- Proveedores
- Categorías
- Productos

Cada módulo permite realizar operaciones CRUD:

- Listar registros
- Ver detalle
- Agregar nuevos registros
- Editar registros existentes
- Eliminar registros

## Tecnologías utilizadas

- Flutter
- Dart
- Firebase Authentication
- API REST
- Paquete HTTP
- Visual Studio Code
- Emulador Android

## Funcionalidades implementadas

### Login

La aplicación permite iniciar sesión mediante Firebase Authentication usando correo electrónico y contraseña.

### Pantalla de inicio

Luego del login, se muestra una pantalla principal con acceso a los módulos disponibles.

### Módulo de Categorías

Permite:

- Listar categorías
- Ver detalle de una categoría
- Agregar categoría
- Editar categoría
- Eliminar categoría

### Módulo de Proveedores

Permite:

- Listar proveedores
- Ver detalle de un proveedor
- Agregar proveedor
- Editar proveedor
- Eliminar proveedor

### Módulo de Productos

Permite:

- Listar productos
- Ver detalle de un producto
- Agregar producto
- Editar producto
- Eliminar producto

## API utilizada

La aplicación consume los servicios REST entregados para el examen.

### Categorías

GET: /ejemplos/category_list_rest/
POST: /ejemplos/category_add_rest/
POST: /ejemplos/category_edit_rest/
POST: /ejemplos/category_del_rest/

### Proveedores

GET: /ejemplos/provider_list_rest/
POST: /ejemplos/provider_add_rest/
POST: /ejemplos/provider_edit_rest/
POST: /ejemplos/provider_del_rest/

### Productos

GET: /ejemplos/product_list_rest/
POST: /ejemplos/product_add_rest/
POST: /ejemplos/product_edit_rest/
POST: /ejemplos/product_del_rest/

## Estructura del proyecto

lib/
main.dart
firebase_options.dart

lib/models/
category.dart
provider_model.dart
product.dart

lib/screens/
login_screen.dart
home_screen.dart
categories_screen.dart
category_form_screen.dart
providers_screen.dart
provider_form_screen.dart
products_screen.dart
product_form_screen.dart

lib/services/
api_service.dart

## Ejecución del proyecto

Para instalar las dependencias del proyecto:

flutter pub get

Para ejecutar la aplicación en un emulador Android:

flutter run

## Revisión de código

Antes de la entrega se verificó el proyecto con:

flutter analyze

El proyecto se encuentra sin errores de análisis.

## Autor

Joaquín Durán
Ingeniería en Informática
Universidad Mayor