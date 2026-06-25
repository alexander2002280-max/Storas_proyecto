<script setup>
import { ref } from 'vue';

const API_URL = 'http://localhost:3000/api';

const mode = ref('login');
const user = ref(null);
const message = ref('');
const loading = ref(false);
const registros = ref({ productos: [], usuarios: [] });

const loginForm = ref({
  email: '',
  password: ''
});

const registerForm = ref({
  cedula: '',
  nombre: '',
  apellido: '',
  telefono: '',
  direccion: '',
  email: '',
  password: ''
});

async function request(path, options = {}) {
  const response = await fetch(`${API_URL}${path}`, {
    headers: { 'Content-Type': 'application/json' },
    ...options
  });

  const data = await response.json();

  if (!response.ok) {
    throw new Error(data.message || 'Error en la solicitud.');
  }

  return data;
}

async function loadRegistros() {
  registros.value = await request('/registros');
}

async function login() {
  loading.value = true;
  message.value = '';

  try {
    const data = await request('/login', {
      method: 'POST',
      body: JSON.stringify(loginForm.value)
    });

    user.value = data.user;
    await loadRegistros();
  } catch (error) {
    message.value = error.message;
  } finally {
    loading.value = false;
  }
}

async function register() {
  loading.value = true;
  message.value = '';

  try {
    const data = await request('/register', {
      method: 'POST',
      body: JSON.stringify(registerForm.value)
    });

    message.value = data.message;
    mode.value = 'login';
    loginForm.value.email = registerForm.value.email;
    loginForm.value.password = '';
  } catch (error) {
    message.value = error.message;
  } finally {
    loading.value = false;
  }
}

function logout() {
  user.value = null;
  registros.value = { productos: [], usuarios: [] };
  loginForm.value.password = '';
}
</script>

<template>
  <main class="page">
    <section class="hero">
      <div>
        <p class="eyebrow">Sistema de inventario</p>
        <h1>Bienvenidos</h1>
        <p class="subtitle">Empresa metalmecanica</p>
      </div>
      <button v-if="user" class="secondary" @click="logout">Cerrar sesion</button>
    </section>

    <section v-if="!user" class="auth">
      <div class="tabs">
        <button :class="{ active: mode === 'login' }" @click="mode = 'login'">Iniciar sesion</button>
        <button :class="{ active: mode === 'register' }" @click="mode = 'register'">Registrarse</button>
      </div>

      <form v-if="mode === 'login'" class="form" @submit.prevent="login">
        <label>
          Correo
          <input v-model="loginForm.email" type="email" required />
        </label>
        <label>
          Contrasena
          <input v-model="loginForm.password" type="password" required />
        </label>
        <button :disabled="loading">{{ loading ? 'Ingresando...' : 'Entrar' }}</button>
      </form>

      <form v-else class="form grid" @submit.prevent="register">
        <label>
          Cedula
          <input v-model="registerForm.cedula" type="number" required />
        </label>
        <label>
          Nombre
          <input v-model="registerForm.nombre" required maxlength="30" />
        </label>
        <label>
          Apellido
          <input v-model="registerForm.apellido" required maxlength="30" />
        </label>
        <label>
          Telefono
          <input v-model="registerForm.telefono" required maxlength="15" />
        </label>
        <label>
          Direccion
          <input v-model="registerForm.direccion" required maxlength="50" />
        </label>
        <label>
          Correo
          <input v-model="registerForm.email" type="email" required maxlength="80" />
        </label>
        <label class="full">
          Contrasena
          <input v-model="registerForm.password" type="password" required minlength="6" />
        </label>
        <button class="full" :disabled="loading">{{ loading ? 'Guardando...' : 'Crear cuenta' }}</button>
      </form>

      <p v-if="message" class="message">{{ message }}</p>
    </section>

    <section v-else class="dashboard">
      <div class="panel-title">
        <div>
          <p class="eyebrow">Usuario activo</p>
          <h2>{{ user.nom_usu }} {{ user.ape_usu }}</h2>
        </div>
        <span>{{ user.nom_rol }}</span>
      </div>

      <div class="table-wrap">
        <h3>Productos registrados</h3>
        <table>
          <thead>
            <tr>
              <th>Producto</th>
              <th>Categoria</th>
              <th>Cantidad</th>
              <th>Stock min.</th>
              <th>Ubicacion</th>
              <th>Proveedor</th>
              <th>Precio</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="item in registros.productos" :key="item.id_pro">
              <td>{{ item.nom_pro }}</td>
              <td>{{ item.nom_cat || 'Sin categoria' }}</td>
              <td>{{ item.cant_dis }}</td>
              <td>{{ item.stock_min }}</td>
              <td>{{ item.ubi_inv }}</td>
              <td>{{ item.nom_prove }}</td>
              <td>${{ Number(item.pre_uni_pro).toLocaleString('es-CO') }}</td>
            </tr>
          </tbody>
        </table>
      </div>

      <div class="table-wrap">
        <h3>Usuarios registrados</h3>
        <table>
          <thead>
            <tr>
              <th>Cedula</th>
              <th>Nombre</th>
              <th>Telefono</th>
              <th>Correo</th>
              <th>Rol</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="item in registros.usuarios" :key="item.ced_usu">
              <td>{{ item.ced_usu }}</td>
              <td>{{ item.nom_usu }} {{ item.ape_usu }}</td>
              <td>{{ item.tel_usu }}</td>
              <td>{{ item.email_usu }}</td>
              <td>{{ item.nom_rol }}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </section>
  </main>
</template>
