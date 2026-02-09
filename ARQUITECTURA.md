# 🏗 ARQUITECTURA TÉCNICA - InmoSuite

## 📐 Principios de Diseño

### 1. Multi-Tenancy Estricto
Todos los datos están aislados por `tenant_id` a través de:
- Row Level Security (RLS) en Supabase
- Validación en middleware
- Validación en cada query

### 2. Separación de Responsabilidades
```
├── app/          → Rutas y UI (Next.js App Router)
├── components/   → Componentes reutilizables
├── modules/      → Lógica de negocio modular
├── services/     → Capa de acceso a datos
├── lib/          → Utilidades y configuración
└── types/        → Definiciones TypeScript
```

### 3. Type Safety Completo
- TypeScript estricto en toda la aplicación
- Tipos generados desde Supabase
- Validaciones con Zod en formularios

## 🔒 Seguridad Multi-Tenant

### Flujo de Seguridad

```
Usuario autenticado
        ↓
    Middleware
        ↓
Valida sesión + tenant_id + rol
        ↓
    RLS en DB
        ↓
Filtra automáticamente por tenant_id
        ↓
   Solo datos permitidos
```

### Row Level Security (RLS)

Cada tabla implementa políticas RLS:

```sql
-- Ejemplo: Política para la tabla properties
CREATE POLICY "Users can view properties from same tenant"
    ON properties FOR SELECT
    USING (
        tenant_id IN (
            SELECT tenant_id FROM users WHERE id = auth.uid()
        )
    );
```

**Beneficios:**
- ✅ Protección a nivel de base de datos
- ✅ Imposible acceder a datos de otro tenant
- ✅ Aplicación automática en todos los queries
- ✅ No depende del código de la aplicación

### Middleware de Autenticación

El middleware valida:

1. **Sesión activa**: Usuario autenticado
2. **Tenant válido**: El usuario pertenece a un tenant activo
3. **Permisos**: Validación de rutas según rol

```typescript
// middleware.ts
export async function middleware(request: NextRequest) {
  // 1. Validar sesión
  const user = await supabase.auth.getUser()
  
  // 2. Obtener tenant_id y rol
  const userData = await getUserData(user.id)
  
  // 3. Validar acceso según rol
  if (isAdminRoute && !isAdmin(userData.rol)) {
    return redirect('/dashboard')
  }
  
  // 4. Agregar tenant_id a headers
  response.headers.set('x-tenant-id', userData.tenant_id)
}
```

## 📊 Arquitectura de Datos

### Modelo de Datos

```
companies (Empresas)
    ↓
    ├── users (Usuarios)
    │
    ├── properties (Propiedades)
    │   ├── property_images
    │   └── property_status_history
    │
    ├── leads (Prospectos)
    │   └── lead_activity
    │
    ├── appointments (Citas)
    │
    ├── commissions (Comisiones)
    │
    └── crm_stages (Etapas CRM)
```

### Relaciones Clave

1. **companies ←→ users**: Uno a muchos
   - Una empresa tiene muchos usuarios
   - Un usuario pertenece a una empresa

2. **properties ←→ users**: Muchos a uno (asesor)
   - Una propiedad tiene un asesor asignado
   - Un asesor gestiona muchas propiedades

3. **leads ←→ users**: Muchos a uno (asesor)
   - Un lead tiene un asesor asignado
   - Un asesor gestiona muchos leads

4. **properties ←→ commissions**: Uno a uno
   - Una propiedad vendida genera una comisión
   - Una comisión corresponde a una propiedad

### Triggers Automáticos

#### 1. Actualización de `updated_at`

```sql
CREATE TRIGGER update_properties_updated_at 
BEFORE UPDATE ON properties
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
```

#### 2. Registro de cambios de estatus

```sql
CREATE TRIGGER property_status_change_trigger
AFTER UPDATE ON properties
FOR EACH ROW EXECUTE FUNCTION log_property_status_change();
```

Registra automáticamente en `property_status_history` cuando cambia el estatus.

#### 3. Creación automática de comisiones

```sql
CREATE TRIGGER create_commission_trigger
AFTER UPDATE ON properties
FOR EACH ROW EXECUTE FUNCTION create_commission_on_sale();
```

Cuando una propiedad se marca como "vendida":
1. Calcula el monto de comisión
2. Divide entre asesor e inmobiliaria
3. Crea registro en tabla `commissions`

#### 4. Registro de actividad de leads

```sql
CREATE TRIGGER lead_stage_change_trigger
AFTER UPDATE ON leads
FOR EACH ROW EXECUTE FUNCTION log_lead_stage_change();
```

Registra automáticamente en `lead_activity` cuando cambia la etapa.

## 🎨 Arquitectura Frontend

### Next.js App Router

```
app/
├── (auth)/           # Grupo de rutas sin layout
│   ├── login/
│   └── registro/
│
├── (dashboard)/      # Grupo de rutas con layout
│   ├── layout.tsx   # Layout con sidebar
│   ├── dashboard/
│   ├── propiedades/
│   ├── leads/
│   ├── agenda/
│   ├── comisiones/
│   └── admin/
│
└── api/             # API Routes
    └── auth/
```

### Server Components vs Client Components

**Server Components (por defecto):**
- Páginas que renderizan datos
- No requieren interactividad
- Acceso directo a Supabase
- Mejor performance (menos JS al cliente)

```typescript
// app/(dashboard)/dashboard/page.tsx
export default async function DashboardPage() {
  const supabase = await createClient() // Server
  const { data } = await supabase.from('properties').select('*')
  return <div>{/* Renderizar datos */}</div>
}
```

**Client Components:**
- Componentes con interactividad
- Formularios
- Estados locales
- Event handlers

```typescript
'use client'

export function PropertyForm() {
  const [loading, setLoading] = useState(false)
  const handleSubmit = async (data) => { /* ... */ }
  return <form onSubmit={handleSubmit}>...</form>
}
```

### Patrón de Servicios

Capa de abstracción para acceso a datos:

```typescript
// services/property.service.ts
export class PropertyService {
  static async getAll(tenantId: string, filters?) {
    const supabase = await createClient()
    let query = supabase
      .from('properties')
      .select('*')
      .eq('tenant_id', tenantId)
    
    // Aplicar filtros
    if (filters?.estatus) query = query.eq('estatus', filters.estatus)
    
    return query
  }
}
```

**Beneficios:**
- ✅ Lógica de negocio centralizada
- ✅ Reutilización de código
- ✅ Fácil testing
- ✅ Mantenimiento simplificado

## 🔄 Flujo de Datos

### Creación de Propiedad

```
Usuario llena formulario
        ↓
Validación Zod (frontend)
        ↓
Server Action
        ↓
Validación de tenant_id (middleware)
        ↓
PropertyService.create()
        ↓
Supabase insert
        ↓
RLS valida tenant_id
        ↓
Trigger actualiza updated_at
        ↓
Retorna propiedad creada
        ↓
Revalidación de caché
        ↓
UI actualizada
```

### Venta de Propiedad

```
Usuario cambia estatus a "vendida"
        ↓
PropertyService.update()
        ↓
Supabase update
        ↓
Trigger: log_property_status_change
    ↓
    Registra en property_status_history
        ↓
Trigger: create_commission_on_sale
    ↓
    Calcula comisión
    ↓
    Crea registro en commissions
        ↓
Retorna propiedad actualizada
```

## 📦 Gestión de Estado

### Server State (Supabase)
- Datos persistentes en DB
- Queries con Supabase client
- Revalidación automática con Next.js

### Client State (React)
- Estados locales con `useState`
- Formularios con React Hook Form
- Estados globales mínimos (no Redux necesario)

### URL State
- Filtros en query params
- Paginación
- Tabs activos

## 🚀 Performance

### Optimizaciones Implementadas

1. **Server Components por defecto**
   - Menos JavaScript al cliente
   - Mejor First Contentful Paint

2. **Índices en BD**
   - Consultas optimizadas
   - Queries rápidos incluso con millones de registros

3. **Caching de Next.js**
   - Fetch automático cached
   - Revalidación inteligente

4. **Imágenes optimizadas**
   - Next.js Image component
   - Lazy loading automático

## 🧪 Testing (Estructura Preparada)

### Niveles de Testing

```
tests/
├── unit/              # Tests unitarios
│   ├── services/
│   └── utils/
│
├── integration/       # Tests de integración
│   └── api/
│
└── e2e/              # Tests end-to-end
    └── flows/
```

### Herramientas Sugeridas
- **Vitest**: Tests unitarios
- **React Testing Library**: Tests de componentes
- **Playwright**: Tests E2E

## 📈 Escalabilidad

### Diseñado para Crecer

1. **Multi-tenant real**: Agregar empresas sin cambios en código
2. **Supabase**: Escala automáticamente
3. **Vercel**: Edge functions y CDN global
4. **Estructura modular**: Fácil agregar módulos

### Límites Actuales

- **Supabase Free Tier**:
  - 500 MB de DB
  - 1 GB de Storage
  - 2 GB de bandwidth

- **Vercel Free Tier**:
  - 100 GB de bandwidth
  - Unlimited builds

### Migración a Producción

Para escalar a miles de usuarios:
1. Upgrade a Supabase Pro ($25/mes)
2. Upgrade a Vercel Pro ($20/mes)
3. Configurar subdominios por tenant
4. Implementar CDN para imágenes

## 🔐 Mejores Prácticas Implementadas

1. ✅ **Principle of Least Privilege**: Cada rol tiene solo los permisos necesarios
2. ✅ **Defense in Depth**: Múltiples capas de seguridad (middleware + RLS)
3. ✅ **Input Validation**: Validación en frontend (Zod) y backend (RLS)
4. ✅ **Audit Logging**: Historial completo de cambios
5. ✅ **Type Safety**: TypeScript estricto en toda la app

## 📚 Referencias Técnicas

- [Next.js 14 Docs](https://nextjs.org/docs)
- [Supabase Docs](https://supabase.com/docs)
- [Shadcn UI](https://ui.shadcn.com)
- [Zod](https://zod.dev)
- [React Hook Form](https://react-hook-form.com)

---

**Arquitectura diseñada para ser:**
- 🚀 Escalable
- 🔒 Segura
- 🧩 Mantenible
- 🎯 Eficiente
