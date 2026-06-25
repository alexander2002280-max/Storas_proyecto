# Sistema de inventario metalmecanica

Proyecto basico con:

- Backend: Node.js + Express
- Frontend: Vue.js
- Base de datos: MySQL

## 1. Crear la base de datos

Abrir MySQL y ejecutar:

```sql
SOURCE database/inventario_metal_mecanica.sql;
```

Tambien se puede importar el archivo desde phpMyAdmin.

## 2. Configurar backend

Entrar a la carpeta:

```bash
cd backend
npm install
copy .env.example .env
npm run dev
```

Editar `.env` si el usuario o clave de MySQL son diferentes.

## 3. Ejecutar frontend

En otra terminal:

```bash
cd frontend
npm install
npm run dev
```

Abrir:

```text
http://localhost:5173
```

## Nota

El SQL original no tenia campos para correo, contrasena ni rol del usuario. Se agregaron `email_usu`, `pass_usu` e `id_rol_fk` para que el registro e inicio de sesion funcionen.
