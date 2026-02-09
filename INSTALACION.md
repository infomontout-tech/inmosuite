# 📦 GUÍA DE INSTALACIÓN Y CONFIGURACIÓN - InmoSuite

## 🚀 Inicio Rápido

### 1. Instalación de Dependencias

```bash
npm install
```

### 2. Configuración de Supabase

#### 2.1 Crear Proyecto en Supabase

1. Ve a [supabase.com](https://supabase.com)
2. Click en "New Project"
3. Completa los datos:
   - Nombre del proyecto
   - Password de base de datos (guárdalo bien)
   - Región (selecciona la más cercana)
4. Click en "Create new project"
5. Espera a que el proyecto se inicialice (2-3 minutos)

#### 2.2 Obtener Credenciales

1. En tu proyecto de Supabase, ve a **Settings** (⚙️) → **API**
2. Copia los siguientes valores:
   - **Project URL** (NEXT_PUBLIC_SUPABASE_URL)
   - **anon public** key (NEXT_PUBLIC_SUPABASE_ANON_KEY)

#### 2.3 Configurar Variables de Entorno

```bash
# Copia el archivo de ejemplo
cp .env.example .env

# Edita .env con tus credenciales
NEXT_PUBLIC_SUPABASE_URL=https://tu-proyecto.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=tu_anon_key_aqui
NEXT_PUBLIC_APP_URL=http://localhost:3000
NEXT_PUBLIC_APP_NAME=InmoSuite
```

### 3. Configuración de Base de Datos

#### 3.1 Ejecutar Schema SQL

1. En Supabase, ve a **SQL Editor**
2. Haz click en **New Query**
3. Abre el archivo `supabase/schema.sql`
4. Copia TODO el contenido
5. Pégalo en el editor SQL
6. Haz click en **Run** (▶️)
7. Espera a que termine (verás "Success" cuando termine)

**✅ Esto creará:**
- Todas las tablas (companies, users, properties, leads, etc.)
- Índices para optimización
- Políticas de Row Level Security (RLS)
- Triggers automáticos
- Functions de PostgreSQL
- Buckets de Storage
- Vistas útiles

#### 3.2 Verificar que todo se creó correctamente

Ejecuta este query en el SQL Editor:

```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public'
ORDER BY table_name;
```

**Deberías ver estas tablas:**
- appointments
- commissions
- companies
- crm_stages
- lead_activity
- leads
- properties
- property_images
- property_status_history
- users

### 4. Crear Empresa y Usuario Inicial

#### 4.1 Registrar usuario en Authentication

1. En Supabase, ve a **Authentication** → **Users**
2. Click en **Add User** → **Create new user**
3. Ingresa:
   - Email: tu@email.com
   - Password: (mínimo 6 caracteres)
   - Auto Confirm User: **✅ Activado**
4. Click en **Create user**
5. Copia el **User UID** (lo necesitarás en el siguiente paso)

#### 4.2 Crear empresa y vincular usuario

Ve al **SQL Editor** y ejecuta (reemplaza los valores):

```sql
-- 1. Crear empresa
INSERT INTO companies (nombre, logo_url, color_primario, comision_default)
VALUES ('Mi Inmobiliaria', NULL, '#3B82F6', 3.00)
RETURNING id;
-- Copia el ID que se genera

-- 2. Vincular usuario (reemplaza TU_USER_UID y TU_COMPANY_ID)
INSERT INTO users (
  id, 
  tenant_id, 
  nombre, 
  email, 
  rol, 
  activo
)
VALUES (
  'TU_USER_UID',           -- El UID que copiaste en 4.1
  'TU_COMPANY_ID',         -- El ID de la empresa del paso 1
  'Tu Nombre',
  'tu@email.com',
  'admin',                 -- Rol: admin, asesor o superadmin
  true
);
```

**Ejemplo real:**

```sql
-- 1. Crear empresa
INSERT INTO companies (nombre, logo_url, color_primario, comision_default)
VALUES ('Inmobiliaria Premium', NULL, '#3B82F6', 3.00)
RETURNING id;
-- Supongamos que retorna: a1b2c3d4-e5f6-7890-abcd-ef1234567890

-- 2. Vincular usuario
INSERT INTO users (id, tenant_id, nombre, email, rol, activo)
VALUES (
  'f47ac10b-58cc-4372-a567-0e02b2c3d479',  -- Tu user UID
  'a1b2c3d4-e5f6-7890-abcd-ef1234567890',  -- Company ID del paso 1
  'Juan Pérez',
  'juan@inmobiliaria.com',
  'admin',
  true
);
```

### 5. Crear Etapas del CRM (Opcional)

Para tener las etapas por defecto en el Kanban:

```sql
-- Reemplaza TU_COMPANY_ID con el ID de tu empresa
INSERT INTO crm_stages (tenant_id, nombre, orden, color, es_final) VALUES
('TU_COMPANY_ID', 'Nuevo', 1, '#6B7280', false),
('TU_COMPANY_ID', 'Contactado', 2, '#3B82F6', false),
('TU_COMPANY_ID', 'Calificado', 3, '#8B5CF6', false),
('TU_COMPANY_ID', 'Presentación', 4, '#F59E0B', false),
('TU_COMPANY_ID', 'Negociación', 5, '#EC4899', false),
('TU_COMPANY_ID', 'Cerrado', 6, '#10B981', true),
('TU_COMPANY_ID', 'Perdido', 7, '#EF4444', true);
```

### 6. Configurar Storage (Archivos/Imágenes)

Los buckets ya fueron creados por el schema, pero verifica las políticas:

1. En Supabase, ve a **Storage**
2. Deberías ver tres buckets:
   - `company-logos`
   - `property-images`
   - `avatars`

**¿No ves los buckets?** Ejecuta en SQL Editor:

```sql
INSERT INTO storage.buckets (id, name, public) 
VALUES 
  ('company-logos', 'company-logos', true),
  ('property-images', 'property-images', true),
  ('avatars', 'avatars', true)
ON CONFLICT (id) DO NOTHING;
```

### 7. Iniciar el Proyecto

```bash
npm run dev
```

Abre tu navegador en: **http://localhost:3000**

### 8. Iniciar Sesión

1. Ve a `http://localhost:3000/login`
2. Ingresa las credenciales que creaste en el paso 4.1
3. Si todo está bien, serás redirigido al Dashboard

---

## ❗ Solución de Problemas Comunes

### Error: "No se puede conectar a Supabase"

**Causa**: Variables de entorno incorrectas

**Solución**:
1. Verifica que `.env` existe en la raíz del proyecto
2. Verifica que las URLs no tengan espacios o saltos de línea
3. Reinicia el servidor de desarrollo (`Ctrl+C` y luego `npm run dev`)

### Error: "Invalid login credentials"

**Causa**: Usuario no vinculado correctamente o email/password incorrectos

**Solución**:
1. Verifica en Supabase → Authentication que el usuario existe
2. Verifica en SQL Editor que existe el registro en la tabla `users`:
```sql
SELECT * FROM users WHERE email = 'tu@email.com';
```
3. Si no existe, ejecuta de nuevo el paso 4.2

### Error: "RLS policy violation"

**Causa**: El usuario no tiene un registro en la tabla `users` o el `tenant_id` es incorrecto

**Solución**:
1. Verifica que ejecutaste correctamente el paso 4.2
2. Verifica que el `tenant_id` en la tabla `users` coincida con el `id` de una empresa real en `companies`

### Error: "Permission denied for table X"

**Causa**: Las políticas RLS no se aplicaron correctamente

**Solución**:
1. Ve al SQL Editor
2. Ejecuta de nuevo las secciones de RLS del archivo `schema.sql`

### El dashboard se ve sin estilos

**Causa**: Tailwind no se compiló correctamente

**Solución**:
```bash
# Limpia caché y reinstala
rm -rf .next node_modules
npm install
npm run dev
```

---

## 🎯 Siguientes Pasos

Una vez que tengas el sistema funcionando:

1. **Crea propiedades de prueba**
   - Ve a Propiedades → Nueva Propiedad
   - Llena el formulario
   - Sube algunas imágenes

2. **Crea leads de prueba**
   - Ve a Leads → Nuevo Lead
   - Prueba moverlos en el Kanban

3. **Explora el dashboard**
   - Las métricas se actualizarán automáticamente

4. **Personaliza tu empresa**
   - Ve a Configuración
   - Cambia logo, colores, comisión default

---

## 📞 ¿Necesitas ayuda?

Si encuentras algún problema no cubierto aquí, revisa:

1. Los logs del servidor de desarrollo (terminal donde corre `npm run dev`)
2. La consola del navegador (F12 → Console)
3. Los logs de Supabase (en tu dashboard de Supabase → Logs)

---

**✅ ¡Listo! Tu sistema InmoSuite debería estar funcionando correctamente.**
