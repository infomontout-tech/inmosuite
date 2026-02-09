# 🏢 InmoSuite

Sistema de gestión comercial multi-tenant para inmobiliarias que venden propiedades de terceros.

## 📋 Tabla de Contenidos

- [Características](#características)
- [Stack Tecnológico](#stack-tecnológico)
- [Arquitectura](#arquitectura)
- [Instalación](#instalación)
- [Configuración de Base de Datos](#configuración-de-base-de-datos)
- [Estructura del Proyecto](#estructura-del-proyecto)
- [Módulos Principales](#módulos-principales)
- [Seguridad](#seguridad)
- [Scripts Disponibles](#scripts-disponibles)

## ✨ Características

### Multi-tenant (Multiempresa)
- ✅ Aislamiento total de datos por empresa
- ✅ Configuración personalizada por empresa (logo, colores, comisiones)
- ✅ Preparado para subdominios
- ✅ Row Level Security (RLS) en todas las tablas

### Módulo de Propiedades
- ✅ CRUD completo de propiedades
- ✅ Galería de imágenes con reordenamiento
- ✅ Filtros avanzados (tipo, precio, estatus, asesor)
- ✅ Control de exclusivas con alertas de vencimiento
- ✅ Historial completo de cambios de estatus
- ✅ Cambio masivo de estatus
- ✅ Logs de auditoría automáticos

### CRM Avanzado
- ✅ Vista Kanban con drag & drop
- ✅ Etapas configurables por empresa
- ✅ Gestión completa de leads
- ✅ Sistema de actividades (notas, llamadas, emails)
- ✅ Filtros por asesor y prioridad
- ✅ Vista de tabla con TanStack Table

### Agenda
- ✅ Calendario mensual y semanal
- ✅ Creación de citas desde leads
- ✅ Filtros por asesor
- ✅ Estados: programada, confirmada, realizada, cancelada
- ✅ Registro de resultados

### Sistema de Comisiones
- ✅ Cálculo automático al cerrar venta
- ✅ Configuración de porcentaje por empresa
- ✅ Override de comisión por propiedad
- ✅ División editable entre asesor e inmobiliaria
- ✅ Reportes mensuales
- ✅ Exportación a CSV
- ✅ Control de pagos (pendientes/pagadas)

### Dashboard Ejecutivo
- ✅ Métricas clave en tiempo real
- ✅ Gráficas de ventas mensuales
- ✅ Análisis de conversión por asesor
- ✅ Tiempo promedio de cierre
- ✅ Propiedades activas y leads en proceso

### Sistema de Roles
- ✅ **SuperAdmin**: Control global del sistema
- ✅ **Admin**: Gestión completa de su inmobiliaria
- ✅ **Asesor**: Gestión de propiedades, leads y citas

## 🚀 Stack Tecnológico

### Frontend
- **Next.js 14** (App Router)
- **TypeScript** - Tipado estático
- **Tailwind CSS** - Estilos utility-first
- **Shadcn UI** - Componentes accesibles
- **React Hook Form** - Manejo de formularios
- **Zod** - Validaciones
- **TanStack Table** - Tablas avanzadas
- **@dnd-kit** - Drag and drop
- **Recharts** - Gráficas

### Backend
- **Supabase**
  - PostgreSQL (Base de datos)
  - Authentication (Autenticación)
  - Storage (Almacenamiento de archivos)
  - Row Level Security (Seguridad a nivel de fila)

## 🏗 Arquitectura

### Estructura Multi-tenant
```
┌─────────────────────────────────────┐
│         Supabase Auth               │
│  (Gestión de usuarios y sesiones)  │
└─────────────────────────────────────┘
              │
              ▼
┌─────────────────────────────────────┐
│          Middleware                 │
│  - Validación de sesión             │
│  - Validación de tenant_id          │
│  - Validación de permisos           │
└─────────────────────────────────────┘
              │
              ▼
┌─────────────────────────────────────┐
│       Row Level Security            │
│  - Filtrado automático por tenant   │
│  - Políticas por tabla              │
│  - Validación en cada query         │
└─────────────────────────────────────┘
```

### Patrón de Capas
```
app/                    # Routing y páginas
├── (auth)/            # Rutas de autenticación
├── (dashboard)/       # Rutas protegidas
└── api/               # API Routes

components/            # Componentes reutilizables
├── ui/               # Componentes base (Shadcn)
└── features/         # Componentes por funcionalidad

modules/              # Lógica de negocio
├── properties/
├── leads/
├── appointments/
└── commissions/

lib/                  # Utilidades y configuración
├── supabase/        # Cliente de Supabase
├── validations/     # Esquemas Zod
└── utils.ts         # Funciones auxiliares

services/            # Servicios de datos
├── properties.service.ts
├── leads.service.ts
└── ...

hooks/               # Custom hooks
├── useProperties.ts
├── useLeads.ts
└── ...

types/               # Tipos TypeScript
└── database.types.ts
```

## 📦 Instalación

### Prerrequisitos
- Node.js 18+ 
- npm o yarn
- Cuenta de Supabase

### Pasos de instalación

1. **Clonar el repositorio**
```bash
git clone <repository-url>
cd inmo-suite
```

2. **Instalar dependencias**
```bash
npm install
# o
yarn install
```

3. **Configurar variables de entorno**
```bash
cp .env.example .env
```

Editar `.env` y agregar las credenciales de Supabase:
```env
NEXT_PUBLIC_SUPABASE_URL=tu_supabase_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=tu_supabase_anon_key
NEXT_PUBLIC_APP_URL=http://localhost:3000
NEXT_PUBLIC_APP_NAME=InmoSuite
```

4. **Ejecutar en desarrollo**
```bash
npm run dev
```

La aplicación estará disponible en `http://localhost:3000`

## 🗄 Configuración de Base de Datos

### 1. Crear proyecto en Supabase
1. Ir a [supabase.com](https://supabase.com)
2. Crear nuevo proyecto
3. Esperar a que el proyecto se inicialice

### 2. Ejecutar el schema SQL
1. En el panel de Supabase, ir a **SQL Editor**
2. Abrir el archivo `supabase/schema.sql`
3. Copiar todo el contenido
4. Pegarlo en el editor SQL
5. Ejecutar (Run)

Esto creará:
- ✅ Todas las tablas con sus índices
- ✅ Políticas de Row Level Security (RLS)
- ✅ Triggers automáticos
- ✅ Functions de PostgreSQL
- ✅ Buckets de Storage
- ✅ Vistas útiles

### 3. Verificar la instalación
```sql
-- Verificar que las tablas se crearon correctamente
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public';

-- Debería mostrar:
-- companies, users, properties, property_images,
-- property_status_history, leads, lead_activity,
-- appointments, commissions, crm_stages
```

### 4. Crear usuario inicial (opcional)
```sql
-- Esto se hace típicamente desde la UI de autenticación
-- pero aquí está el proceso manual si es necesario
```

## 📁 Estructura del Proyecto

```
inmo-suite/
├── app/
│   ├── (auth)/
│   │   ├── login/
│   │   └── registro/
│   ├── (dashboard)/
│   │   ├── dashboard/
│   │   ├── propiedades/
│   │   ├── leads/
│   │   ├── agenda/
│   │   ├── comisiones/
│   │   └── admin/
│   ├── api/
│   │   └── auth/
│   ├── layout.tsx
│   └── globals.css
├── components/
│   ├── ui/             # Componentes Shadcn
│   │   ├── button.tsx
│   │   ├── input.tsx
│   │   ├── dialog.tsx
│   │   ├── table.tsx
│   │   └── ...
│   ├── layout/         # Componentes de layout
│   │   ├── sidebar.tsx
│   │   ├── header.tsx
│   │   └── ...
│   └── features/       # Componentes específicos
│       ├── property-card.tsx
│       ├── lead-kanban.tsx
│       └── ...
├── lib/
│   ├── supabase/
│   │   ├── client.ts
│   │   └── server.ts
│   ├── validations/
│   │   ├── property.schema.ts
│   │   ├── lead.schema.ts
│   │   └── ...
│   └── utils.ts
├── modules/
│   ├── properties/
│   │   ├── components/
│   │   ├── hooks/
│   │   └── services/
│   ├── leads/
│   ├── appointments/
│   └── commissions/
├── services/
│   ├── properties.service.ts
│   ├── leads.service.ts
│   ├── appointments.service.ts
│   └── commissions.service.ts
├── hooks/
│   ├── use-user.ts
│   ├── use-tenant.ts
│   └── ...
├── types/
│   └── database.types.ts
├── supabase/
│   └── schema.sql
├── middleware.ts
├── next.config.js
├── tailwind.config.ts
├── tsconfig.json
└── package.json
```

## 🔧 Módulos Principales

### 1. Módulo de Propiedades
**Ubicación**: `modules/properties/`

Funcionalidades:
- Listado con filtros avanzados
- Formulario de creación/edición
- Galería de imágenes
- Historial de cambios
- Alertas de exclusivas próximas a vencer

### 2. Módulo CRM (Leads)
**Ubicación**: `modules/leads/`

Funcionalidades:
- Vista Kanban drag & drop
- Vista de tabla
- Timeline de actividades
- Asignación de asesores
- Registro de interacciones

### 3. Módulo de Agenda
**Ubicación**: `modules/appointments/`

Funcionalidades:
- Calendario completo
- Creación de citas
- Notificaciones
- Filtros por asesor
- Vinculación con leads

### 4. Módulo de Comisiones
**Ubicación**: `modules/commissions/`

Funcionalidades:
- Cálculo automático
- Reportes mensuales
- Control de pagos
- Exportación a Excel/CSV
- Dashboard de comisiones

## 🔐 Seguridad

### Row Level Security (RLS)
Todas las tablas implementan RLS para garantizar:
- ✅ Aislamiento total entre empresas
- ✅ Usuarios solo ven datos de su tenant
- ✅ Validación automática en cada query
- ✅ Protección contra acceso cruzado

### Middleware
El middleware valida:
- ✅ Sesión activa de usuario
- ✅ Tenant_id válido
- ✅ Permisos por rol
- ✅ Rutas protegidas

### Validaciones
- ✅ Backend: Políticas RLS + Constraints SQL
- ✅ Frontend: React Hook Form + Zod
- ✅ Type safety: TypeScript estricto

## 📜 Scripts Disponibles

```bash
# Desarrollo
npm run dev              # Inicia servidor de desarrollo

# Producción
npm run build           # Construye para producción
npm run start          # Inicia servidor de producción

# Calidad de código
npm run lint           # Ejecuta ESLint
npm run type-check     # Verifica tipos TypeScript

# Base de datos
npm run supabase:types # Genera tipos desde Supabase
```

## 🎨 Personalización

### Colores de empresa
Cada empresa puede configurar:
- Color primario (usado en toda la UI)
- Logo (mostrado en sidebar y header)
- Nombre de empresa

### Etapas del CRM
Las etapas del funnel de ventas son configurables por empresa.

### Comisiones
- Porcentaje default por empresa
- Override por propiedad individual
- División % entre asesor e inmobiliaria

## 🚀 Despliegue

### Vercel (Recomendado)
1. Conectar repositorio a Vercel
2. Configurar variables de entorno
3. Deploy automático

### Variables de entorno en producción
```env
NEXT_PUBLIC_SUPABASE_URL=tu_supabase_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=tu_supabase_anon_key
NEXT_PUBLIC_APP_URL=https://tu-dominio.com
NEXT_PUBLIC_APP_NAME=InmoSuite
```

## 🐛 Troubleshooting

### Error: "No se puede conectar a Supabase"
- Verificar que las credenciales en `.env` sean correctas
- Verificar que el proyecto de Supabase esté activo

### Error: "RLS policy violation"
- Verificar que el usuario tenga un registro en la tabla `users`
- Verificar que el `tenant_id` sea correcto

### Error: "Cannot find module"
- Ejecutar `npm install` nuevamente
- Verificar que todas las dependencias estén instaladas

## 📝 Licencia

Este proyecto es privado y propietario.

## 👥 Soporte

Para soporte o consultas sobre el proyecto, contactar al equipo de desarrollo.

---

**InmoSuite** - Sistema profesional de gestión inmobiliaria multi-tenant
