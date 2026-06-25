import 'dotenv/config';
import express from 'express';
import cors from 'cors';
import bcrypt from 'bcryptjs';
import mysql from 'mysql2/promise';

const app = express();
const port = process.env.PORT || 3000;

app.use(cors({ origin: 'http://localhost:5173' }));
app.use(express.json());

const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'inventario_metal_mecanica',
  waitForConnections: true,
  connectionLimit: 10
});

app.get('/api/health', async (_req, res) => {
  await pool.query('SELECT 1');
  res.json({ ok: true });
});

app.post('/api/register', async (req, res) => {
  try {
    const { cedula, nombre, apellido, telefono, direccion, email, password } = req.body;

    if (!cedula || !nombre || !apellido || !telefono || !direccion || !email || !password) {
      return res.status(400).json({ message: 'Todos los campos son obligatorios.' });
    }

    const [exists] = await pool.query(
      'SELECT ced_usu FROM usuarios WHERE ced_usu = ? OR email_usu = ?',
      [cedula, email]
    );

    if (exists.length > 0) {
      return res.status(409).json({ message: 'La cedula o el correo ya existen.' });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    await pool.query(
      `INSERT INTO usuarios
       (ced_usu, nom_usu, ape_usu, tel_usu, dir_usu, email_usu, pass_usu, id_inv_fk, id_rol_fk)
       VALUES (?, ?, ?, ?, ?, ?, ?, 1, 2)`,
      [cedula, nombre, apellido, telefono, direccion, email, hashedPassword]
    );

    res.status(201).json({ message: 'Usuario registrado correctamente.' });
  } catch (error) {
    res.status(500).json({ message: 'Error al registrar usuario.', error: error.message });
  }
});

app.post('/api/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({ message: 'Correo y contrasena son obligatorios.' });
    }

    const [rows] = await pool.query(
      `SELECT u.ced_usu, u.nom_usu, u.ape_usu, u.email_usu, r.nom_rol
       FROM usuarios u
       INNER JOIN rol r ON r.id_rol = u.id_rol_fk
       WHERE u.email_usu = ?`,
      [email]
    );

    const [passwordRows] = await pool.query(
      'SELECT pass_usu FROM usuarios WHERE email_usu = ?',
      [email]
    );

    if (rows.length === 0 || passwordRows.length === 0) {
      return res.status(401).json({ message: 'Credenciales incorrectas.' });
    }

    const validPassword = await bcrypt.compare(password, passwordRows[0].pass_usu);

    if (!validPassword) {
      return res.status(401).json({ message: 'Credenciales incorrectas.' });
    }

    res.json({ message: 'Inicio de sesion correcto.', user: rows[0] });
  } catch (error) {
    res.status(500).json({ message: 'Error al iniciar sesion.', error: error.message });
  }
});

app.get('/api/registros', async (_req, res) => {
  try {
    const [productos] = await pool.query(
      `SELECT
        p.id_pro,
        p.nom_pro,
        p.des_pro,
        p.uni_med_pro,
        p.pre_uni_pro,
        i.cant_dis,
        i.stock_min,
        i.ubi_inv,
        i.fec_act,
        pr.nom_prove,
        c.nom_cat
       FROM producto p
       INNER JOIN inventario i ON i.id_inv = p.id_inv_fk
       INNER JOIN proveedores pr ON pr.id_prove = p.id_prove_fk
       LEFT JOIN tener t ON t.id_pro_fk = p.id_pro
       LEFT JOIN categoria c ON c.id_cat = t.id_cat_fk
       ORDER BY p.id_pro DESC`
    );

    const [usuarios] = await pool.query(
      `SELECT u.ced_usu, u.nom_usu, u.ape_usu, u.tel_usu, u.dir_usu, u.email_usu, r.nom_rol
       FROM usuarios u
       INNER JOIN rol r ON r.id_rol = u.id_rol_fk
       ORDER BY u.nom_usu`
    );

    res.json({ productos, usuarios });
  } catch (error) {
    res.status(500).json({ message: 'Error al consultar registros.', error: error.message });
  }
});

app.listen(port, () => {
  console.log(`Backend listo en http://localhost:${port}`);
});
