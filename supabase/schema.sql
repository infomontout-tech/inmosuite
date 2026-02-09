-- =============================================
-- INMO SUITE - DATABASE SCHEMA
-- Sistema Multi-tenant para Inmobiliarias
-- =============================================

-- Habilitar extensiones necesarias
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================
-- TABLA: companies (Empresas/Inmobiliarias)
-- =============================================
CREATE TABLE companies (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre VARCHAR(255) NOT NULL,
    logo_url TEXT,
    color_primario VARCHAR(7) DEFAULT '#3B82F6',
    comision_default DECIMAL(5,2) DEFAULT 3.00 CHECK (comision_default >= 0 AND comision_default <= 100),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    activo BOOLEAN DEFAULT TRUE
);

-- Índices
CREATE INDEX idx_companies_activo ON companies(activo);

-- =============================================
-- TABLA: users (Usuarios del sistema)
-- =============================================
CREATE TABLE users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    tenant_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    nombre VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    rol VARCHAR(20) NOT NULL CHECK (rol IN ('superadmin', 'admin', 'asesor')),
    activo BOOLEAN DEFAULT TRUE,
    avatar_url TEXT,
    telefono VARCHAR(20),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices
CREATE INDEX idx_users_tenant ON users(tenant_id);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_rol ON users(rol);
CREATE INDEX idx_users_activo ON users(activo);

-- =============================================
-- TABLA: properties (Propiedades)
-- =============================================
CREATE TABLE properties (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    titulo VARCHAR(255) NOT NULL,
    tipo VARCHAR(50) NOT NULL CHECK (tipo IN ('casa', 'departamento', 'terreno', 'local', 'oficina', 'bodega', 'otro')),
    precio DECIMAL(15,2) NOT NULL CHECK (precio >= 0),
    propietario VARCHAR(255) NOT NULL,
    propietario_telefono VARCHAR(20),
    propietario_email VARCHAR(255),
    porcentaje_comision DECIMAL(5,2) CHECK (porcentaje_comision >= 0 AND porcentaje_comision <= 100),
    exclusiva BOOLEAN DEFAULT FALSE,
    fecha_vencimiento_exclusiva DATE,
    estatus VARCHAR(20) NOT NULL DEFAULT 'disponible' CHECK (estatus IN ('disponible', 'negociacion', 'apartada', 'vendida', 'cancelada')),
    asesor_id UUID REFERENCES users(id) ON DELETE SET NULL,
    descripcion TEXT,
    direccion TEXT,
    ciudad VARCHAR(100),
    estado VARCHAR(100),
    codigo_postal VARCHAR(10),
    superficie_terreno DECIMAL(10,2),
    superficie_construccion DECIMAL(10,2),
    recamaras INTEGER,
    banos INTEGER,
    estacionamientos INTEGER,
    antiguedad INTEGER,
    caracteristicas TEXT[], -- Array de características
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices
CREATE INDEX idx_properties_tenant ON properties(tenant_id);
CREATE INDEX idx_properties_estatus ON properties(estatus);
CREATE INDEX idx_properties_tipo ON properties(tipo);
CREATE INDEX idx_properties_asesor ON properties(asesor_id);
CREATE INDEX idx_properties_exclusiva ON properties(exclusiva);
CREATE INDEX idx_properties_precio ON properties(precio);
CREATE INDEX idx_properties_created ON properties(created_at DESC);

-- =============================================
-- TABLA: property_images (Imágenes de propiedades)
-- =============================================
CREATE TABLE property_images (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    property_id UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    url TEXT NOT NULL,
    orden INTEGER DEFAULT 0,
    es_portada BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices
CREATE INDEX idx_property_images_property ON property_images(property_id);
CREATE INDEX idx_property_images_orden ON property_images(property_id, orden);

-- =============================================
-- TABLA: property_status_history (Historial de cambios de estatus)
-- =============================================
CREATE TABLE property_status_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    property_id UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    estatus_anterior VARCHAR(20),
    estatus_nuevo VARCHAR(20) NOT NULL,
    changed_by UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    notas TEXT,
    changed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices
CREATE INDEX idx_property_status_history_property ON property_status_history(property_id);
CREATE INDEX idx_property_status_history_date ON property_status_history(changed_at DESC);

-- =============================================
-- TABLA: leads (Prospectos/Clientes potenciales)
-- =============================================
CREATE TABLE leads (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    nombre VARCHAR(255) NOT NULL,
    telefono VARCHAR(20),
    email VARCHAR(255),
    origen VARCHAR(50) CHECK (origen IN ('web', 'facebook', 'referido', 'llamada', 'walk-in', 'otro')),
    etapa VARCHAR(50) NOT NULL DEFAULT 'nuevo' CHECK (etapa IN ('nuevo', 'contactado', 'calificado', 'presentacion', 'negociacion', 'cerrado', 'perdido')),
    asesor_id UUID REFERENCES users(id) ON DELETE SET NULL,
    propiedad_id UUID REFERENCES properties(id) ON DELETE SET NULL,
    presupuesto_min DECIMAL(15,2),
    presupuesto_max DECIMAL(15,2),
    prioridad VARCHAR(20) DEFAULT 'media' CHECK (prioridad IN ('baja', 'media', 'alta')),
    notas TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices
CREATE INDEX idx_leads_tenant ON leads(tenant_id);
CREATE INDEX idx_leads_etapa ON leads(etapa);
CREATE INDEX idx_leads_asesor ON leads(asesor_id);
CREATE INDEX idx_leads_prioridad ON leads(prioridad);
CREATE INDEX idx_leads_created ON leads(created_at DESC);

-- =============================================
-- TABLA: lead_activity (Actividades de leads)
-- =============================================
CREATE TABLE lead_activity (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    lead_id UUID NOT NULL REFERENCES leads(id) ON DELETE CASCADE,
    tipo VARCHAR(50) NOT NULL CHECK (tipo IN ('nota', 'llamada', 'email', 'whatsapp', 'visita', 'cambio_etapa', 'otro')),
    descripcion TEXT NOT NULL,
    created_by UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices
CREATE INDEX idx_lead_activity_lead ON lead_activity(lead_id);
CREATE INDEX idx_lead_activity_created ON lead_activity(created_at DESC);
CREATE INDEX idx_lead_activity_tipo ON lead_activity(tipo);

-- =============================================
-- TABLA: appointments (Citas/Agenda)
-- =============================================
CREATE TABLE appointments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    lead_id UUID REFERENCES leads(id) ON DELETE SET NULL,
    property_id UUID REFERENCES properties(id) ON DELETE SET NULL,
    asesor_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    titulo VARCHAR(255) NOT NULL,
    descripcion TEXT,
    fecha_inicio TIMESTAMP WITH TIME ZONE NOT NULL,
    fecha_fin TIMESTAMP WITH TIME ZONE NOT NULL,
    estado VARCHAR(20) NOT NULL DEFAULT 'programada' CHECK (estado IN ('programada', 'confirmada', 'realizada', 'cancelada')),
    resultado TEXT,
    ubicacion VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    CONSTRAINT valid_date_range CHECK (fecha_fin > fecha_inicio)
);

-- Índices
CREATE INDEX idx_appointments_tenant ON appointments(tenant_id);
CREATE INDEX idx_appointments_asesor ON appointments(asesor_id);
CREATE INDEX idx_appointments_lead ON appointments(lead_id);
CREATE INDEX idx_appointments_property ON appointments(property_id);
CREATE INDEX idx_appointments_fecha ON appointments(fecha_inicio);
CREATE INDEX idx_appointments_estado ON appointments(estado);

-- =============================================
-- TABLA: commissions (Comisiones)
-- =============================================
CREATE TABLE commissions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    property_id UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    asesor_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    monto_venta DECIMAL(15,2) NOT NULL CHECK (monto_venta >= 0),
    porcentaje_comision DECIMAL(5,2) NOT NULL CHECK (porcentaje_comision >= 0 AND porcentaje_comision <= 100),
    monto_total DECIMAL(15,2) NOT NULL CHECK (monto_total >= 0),
    porcentaje_asesor DECIMAL(5,2) DEFAULT 50.00 CHECK (porcentaje_asesor >= 0 AND porcentaje_asesor <= 100),
    monto_asesor DECIMAL(15,2) NOT NULL CHECK (monto_asesor >= 0),
    monto_inmobiliaria DECIMAL(15,2) NOT NULL CHECK (monto_inmobiliaria >= 0),
    estatus_pago VARCHAR(20) NOT NULL DEFAULT 'pendiente' CHECK (estatus_pago IN ('pendiente', 'pagada', 'parcial')),
    fecha_pago DATE,
    notas TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices
CREATE INDEX idx_commissions_tenant ON commissions(tenant_id);
CREATE INDEX idx_commissions_asesor ON commissions(asesor_id);
CREATE INDEX idx_commissions_property ON commissions(property_id);
CREATE INDEX idx_commissions_estatus ON commissions(estatus_pago);
CREATE INDEX idx_commissions_created ON commissions(created_at DESC);

-- =============================================
-- TABLA: crm_stages (Etapas configurables del CRM)
-- =============================================
CREATE TABLE crm_stages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    nombre VARCHAR(100) NOT NULL,
    orden INTEGER NOT NULL,
    color VARCHAR(7) DEFAULT '#3B82F6',
    es_final BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices
CREATE INDEX idx_crm_stages_tenant ON crm_stages(tenant_id);
CREATE INDEX idx_crm_stages_orden ON crm_stages(tenant_id, orden);

-- =============================================
-- ROW LEVEL SECURITY (RLS)
-- =============================================

-- Habilitar RLS en todas las tablas
ALTER TABLE companies ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE properties ENABLE ROW LEVEL SECURITY;
ALTER TABLE property_images ENABLE ROW LEVEL SECURITY;
ALTER TABLE property_status_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE leads ENABLE ROW LEVEL SECURITY;
ALTER TABLE lead_activity ENABLE ROW LEVEL SECURITY;
ALTER TABLE appointments ENABLE ROW LEVEL SECURITY;
ALTER TABLE commissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE crm_stages ENABLE ROW LEVEL SECURITY;

-- =============================================
-- POLÍTICAS RLS - COMPANIES
-- =============================================
CREATE POLICY "Users can view their own company"
    ON companies FOR SELECT
    USING (
        id IN (
            SELECT tenant_id FROM users WHERE id = auth.uid()
        )
    );

CREATE POLICY "Admins can update their company"
    ON companies FOR UPDATE
    USING (
        id IN (
            SELECT tenant_id FROM users 
            WHERE id = auth.uid() AND rol IN ('admin', 'superadmin')
        )
    );

-- =============================================
-- POLÍTICAS RLS - USERS
-- =============================================
CREATE POLICY "Users can view users from same tenant"
    ON users FOR SELECT
    USING (
        tenant_id IN (
            SELECT tenant_id FROM users WHERE id = auth.uid()
        )
    );

CREATE POLICY "Admins can insert users in their tenant"
    ON users FOR INSERT
    WITH CHECK (
        tenant_id IN (
            SELECT tenant_id FROM users 
            WHERE id = auth.uid() AND rol IN ('admin', 'superadmin')
        )
    );

CREATE POLICY "Admins can update users in their tenant"
    ON users FOR UPDATE
    USING (
        tenant_id IN (
            SELECT tenant_id FROM users 
            WHERE id = auth.uid() AND rol IN ('admin', 'superadmin')
        )
    );

-- =============================================
-- POLÍTICAS RLS - PROPERTIES
-- =============================================
CREATE POLICY "Users can view properties from same tenant"
    ON properties FOR SELECT
    USING (
        tenant_id IN (
            SELECT tenant_id FROM users WHERE id = auth.uid()
        )
    );

CREATE POLICY "Users can insert properties in their tenant"
    ON properties FOR INSERT
    WITH CHECK (
        tenant_id IN (
            SELECT tenant_id FROM users WHERE id = auth.uid()
        )
    );

CREATE POLICY "Users can update properties in their tenant"
    ON properties FOR UPDATE
    USING (
        tenant_id IN (
            SELECT tenant_id FROM users WHERE id = auth.uid()
        )
    );

CREATE POLICY "Admins can delete properties in their tenant"
    ON properties FOR DELETE
    USING (
        tenant_id IN (
            SELECT tenant_id FROM users 
            WHERE id = auth.uid() AND rol IN ('admin', 'superadmin')
        )
    );

-- =============================================
-- POLÍTICAS RLS - PROPERTY_IMAGES
-- =============================================
CREATE POLICY "Users can view images from their tenant properties"
    ON property_images FOR SELECT
    USING (
        property_id IN (
            SELECT id FROM properties WHERE tenant_id IN (
                SELECT tenant_id FROM users WHERE id = auth.uid()
            )
        )
    );

CREATE POLICY "Users can insert images for their tenant properties"
    ON property_images FOR INSERT
    WITH CHECK (
        property_id IN (
            SELECT id FROM properties WHERE tenant_id IN (
                SELECT tenant_id FROM users WHERE id = auth.uid()
            )
        )
    );

CREATE POLICY "Users can delete images from their tenant properties"
    ON property_images FOR DELETE
    USING (
        property_id IN (
            SELECT id FROM properties WHERE tenant_id IN (
                SELECT tenant_id FROM users WHERE id = auth.uid()
            )
        )
    );

-- =============================================
-- POLÍTICAS RLS - PROPERTY_STATUS_HISTORY
-- =============================================
CREATE POLICY "Users can view history from their tenant"
    ON property_status_history FOR SELECT
    USING (
        property_id IN (
            SELECT id FROM properties WHERE tenant_id IN (
                SELECT tenant_id FROM users WHERE id = auth.uid()
            )
        )
    );

CREATE POLICY "Users can insert history in their tenant"
    ON property_status_history FOR INSERT
    WITH CHECK (
        property_id IN (
            SELECT id FROM properties WHERE tenant_id IN (
                SELECT tenant_id FROM users WHERE id = auth.uid()
            )
        )
    );

-- =============================================
-- POLÍTICAS RLS - LEADS
-- =============================================
CREATE POLICY "Users can view leads from same tenant"
    ON leads FOR SELECT
    USING (
        tenant_id IN (
            SELECT tenant_id FROM users WHERE id = auth.uid()
        )
    );

CREATE POLICY "Users can insert leads in their tenant"
    ON leads FOR INSERT
    WITH CHECK (
        tenant_id IN (
            SELECT tenant_id FROM users WHERE id = auth.uid()
        )
    );

CREATE POLICY "Users can update leads in their tenant"
    ON leads FOR UPDATE
    USING (
        tenant_id IN (
            SELECT tenant_id FROM users WHERE id = auth.uid()
        )
    );

CREATE POLICY "Admins can delete leads in their tenant"
    ON leads FOR DELETE
    USING (
        tenant_id IN (
            SELECT tenant_id FROM users 
            WHERE id = auth.uid() AND rol IN ('admin', 'superadmin')
        )
    );

-- =============================================
-- POLÍTICAS RLS - LEAD_ACTIVITY
-- =============================================
CREATE POLICY "Users can view activity from their tenant leads"
    ON lead_activity FOR SELECT
    USING (
        lead_id IN (
            SELECT id FROM leads WHERE tenant_id IN (
                SELECT tenant_id FROM users WHERE id = auth.uid()
            )
        )
    );

CREATE POLICY "Users can insert activity for their tenant leads"
    ON lead_activity FOR INSERT
    WITH CHECK (
        lead_id IN (
            SELECT id FROM leads WHERE tenant_id IN (
                SELECT tenant_id FROM users WHERE id = auth.uid()
            )
        )
    );

-- =============================================
-- POLÍTICAS RLS - APPOINTMENTS
-- =============================================
CREATE POLICY "Users can view appointments from same tenant"
    ON appointments FOR SELECT
    USING (
        tenant_id IN (
            SELECT tenant_id FROM users WHERE id = auth.uid()
        )
    );

CREATE POLICY "Users can insert appointments in their tenant"
    ON appointments FOR INSERT
    WITH CHECK (
        tenant_id IN (
            SELECT tenant_id FROM users WHERE id = auth.uid()
        )
    );

CREATE POLICY "Users can update appointments in their tenant"
    ON appointments FOR UPDATE
    USING (
        tenant_id IN (
            SELECT tenant_id FROM users WHERE id = auth.uid()
        )
    );

CREATE POLICY "Users can delete their appointments"
    ON appointments FOR DELETE
    USING (
        asesor_id = auth.uid() OR tenant_id IN (
            SELECT tenant_id FROM users 
            WHERE id = auth.uid() AND rol IN ('admin', 'superadmin')
        )
    );

-- =============================================
-- POLÍTICAS RLS - COMMISSIONS
-- =============================================
CREATE POLICY "Users can view commissions from same tenant"
    ON commissions FOR SELECT
    USING (
        tenant_id IN (
            SELECT tenant_id FROM users WHERE id = auth.uid()
        )
    );

CREATE POLICY "System can insert commissions"
    ON commissions FOR INSERT
    WITH CHECK (
        tenant_id IN (
            SELECT tenant_id FROM users WHERE id = auth.uid()
        )
    );

CREATE POLICY "Admins can update commissions in their tenant"
    ON commissions FOR UPDATE
    USING (
        tenant_id IN (
            SELECT tenant_id FROM users 
            WHERE id = auth.uid() AND rol IN ('admin', 'superadmin')
        )
    );

-- =============================================
-- POLÍTICAS RLS - CRM_STAGES
-- =============================================
CREATE POLICY "Users can view stages from same tenant"
    ON crm_stages FOR SELECT
    USING (
        tenant_id IN (
            SELECT tenant_id FROM users WHERE id = auth.uid()
        )
    );

CREATE POLICY "Admins can manage stages in their tenant"
    ON crm_stages FOR ALL
    USING (
        tenant_id IN (
            SELECT tenant_id FROM users 
            WHERE id = auth.uid() AND rol IN ('admin', 'superadmin')
        )
    );

-- =============================================
-- FUNCTIONS & TRIGGERS
-- =============================================

-- Función para actualizar updated_at automáticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers para updated_at
CREATE TRIGGER update_companies_updated_at BEFORE UPDATE ON companies
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_properties_updated_at BEFORE UPDATE ON properties
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_leads_updated_at BEFORE UPDATE ON leads
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_appointments_updated_at BEFORE UPDATE ON appointments
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_commissions_updated_at BEFORE UPDATE ON commissions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Función para registrar cambios de estatus
CREATE OR REPLACE FUNCTION log_property_status_change()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.estatus IS DISTINCT FROM NEW.estatus THEN
        INSERT INTO property_status_history (
            property_id,
            estatus_anterior,
            estatus_nuevo,
            changed_by
        ) VALUES (
            NEW.id,
            OLD.estatus,
            NEW.estatus,
            auth.uid()
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER property_status_change_trigger
    AFTER UPDATE ON properties
    FOR EACH ROW
    EXECUTE FUNCTION log_property_status_change();

-- Función para crear comisión automáticamente cuando se vende una propiedad
CREATE OR REPLACE FUNCTION create_commission_on_sale()
RETURNS TRIGGER AS $$
DECLARE
    v_porcentaje DECIMAL(5,2);
    v_monto_total DECIMAL(15,2);
    v_monto_asesor DECIMAL(15,2);
    v_monto_inmobiliaria DECIMAL(15,2);
BEGIN
    IF NEW.estatus = 'vendida' AND (OLD.estatus IS NULL OR OLD.estatus != 'vendida') THEN
        -- Obtener porcentaje de comisión
        v_porcentaje := COALESCE(NEW.porcentaje_comision, (
            SELECT comision_default FROM companies WHERE id = NEW.tenant_id
        ));
        
        -- Calcular montos
        v_monto_total := NEW.precio * (v_porcentaje / 100);
        v_monto_asesor := v_monto_total * 0.5; -- 50% para el asesor por defecto
        v_monto_inmobiliaria := v_monto_total - v_monto_asesor;
        
        -- Insertar comisión
        INSERT INTO commissions (
            tenant_id,
            property_id,
            asesor_id,
            monto_venta,
            porcentaje_comision,
            monto_total,
            porcentaje_asesor,
            monto_asesor,
            monto_inmobiliaria,
            estatus_pago
        ) VALUES (
            NEW.tenant_id,
            NEW.id,
            NEW.asesor_id,
            NEW.precio,
            v_porcentaje,
            v_monto_total,
            50.00,
            v_monto_asesor,
            v_monto_inmobiliaria,
            'pendiente'
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER create_commission_trigger
    AFTER UPDATE ON properties
    FOR EACH ROW
    EXECUTE FUNCTION create_commission_on_sale();

-- Función para registrar actividad de lead automáticamente al cambiar etapa
CREATE OR REPLACE FUNCTION log_lead_stage_change()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.etapa IS DISTINCT FROM NEW.etapa THEN
        INSERT INTO lead_activity (
            lead_id,
            tipo,
            descripcion,
            created_by
        ) VALUES (
            NEW.id,
            'cambio_etapa',
            'Cambió de etapa: ' || OLD.etapa || ' → ' || NEW.etapa,
            auth.uid()
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER lead_stage_change_trigger
    AFTER UPDATE ON leads
    FOR EACH ROW
    EXECUTE FUNCTION log_lead_stage_change();

-- =============================================
-- DATOS INICIALES (SEED)
-- =============================================

-- Insertar etapas CRM por defecto (se crearán para cada empresa al registrarse)
-- Esto se hará mediante código de aplicación

-- =============================================
-- STORAGE BUCKETS
-- =============================================

-- Crear bucket para logos de empresas
INSERT INTO storage.buckets (id, name, public) 
VALUES ('company-logos', 'company-logos', true)
ON CONFLICT (id) DO NOTHING;

-- Crear bucket para imágenes de propiedades
INSERT INTO storage.buckets (id, name, public) 
VALUES ('property-images', 'property-images', true)
ON CONFLICT (id) DO NOTHING;

-- Crear bucket para avatares de usuarios
INSERT INTO storage.buckets (id, name, public) 
VALUES ('avatars', 'avatars', true)
ON CONFLICT (id) DO NOTHING;

-- Políticas de storage para company-logos
CREATE POLICY "Company logos are publicly accessible"
    ON storage.objects FOR SELECT
    USING (bucket_id = 'company-logos');

CREATE POLICY "Users can upload their company logo"
    ON storage.objects FOR INSERT
    WITH CHECK (
        bucket_id = 'company-logos' AND
        auth.uid() IN (
            SELECT id FROM users WHERE rol IN ('admin', 'superadmin')
        )
    );

-- Políticas de storage para property-images
CREATE POLICY "Property images are publicly accessible"
    ON storage.objects FOR SELECT
    USING (bucket_id = 'property-images');

CREATE POLICY "Users can upload property images"
    ON storage.objects FOR INSERT
    WITH CHECK (
        bucket_id = 'property-images' AND
        auth.uid() IS NOT NULL
    );

CREATE POLICY "Users can delete their property images"
    ON storage.objects FOR DELETE
    USING (
        bucket_id = 'property-images' AND
        auth.uid() IS NOT NULL
    );

-- Políticas de storage para avatars
CREATE POLICY "Avatars are publicly accessible"
    ON storage.objects FOR SELECT
    USING (bucket_id = 'avatars');

CREATE POLICY "Users can upload their own avatar"
    ON storage.objects FOR INSERT
    WITH CHECK (
        bucket_id = 'avatars' AND
        auth.uid() IS NOT NULL
    );

CREATE POLICY "Users can update their own avatar"
    ON storage.objects FOR UPDATE
    USING (
        bucket_id = 'avatars' AND
        auth.uid() IS NOT NULL
    );

-- =============================================
-- VISTAS ÚTILES
-- =============================================

-- Vista de propiedades con información de asesor
CREATE OR REPLACE VIEW properties_with_details AS
SELECT 
    p.*,
    u.nombre as asesor_nombre,
    u.email as asesor_email,
    (SELECT COUNT(*) FROM property_images WHERE property_id = p.id) as total_imagenes,
    (SELECT url FROM property_images WHERE property_id = p.id AND es_portada = true LIMIT 1) as imagen_portada
FROM properties p
LEFT JOIN users u ON p.asesor_id = u.id;

-- Vista de comisiones con detalles
CREATE OR REPLACE VIEW commissions_with_details AS
SELECT 
    c.*,
    p.titulo as propiedad_titulo,
    p.direccion as propiedad_direccion,
    u.nombre as asesor_nombre,
    comp.nombre as empresa_nombre
FROM commissions c
JOIN properties p ON c.property_id = p.id
JOIN users u ON c.asesor_id = u.id
JOIN companies comp ON c.tenant_id = comp.id;

-- Vista de leads con información completa
CREATE OR REPLACE VIEW leads_with_details AS
SELECT 
    l.*,
    u.nombre as asesor_nombre,
    p.titulo as propiedad_titulo,
    (SELECT COUNT(*) FROM lead_activity WHERE lead_id = l.id) as total_actividades
FROM leads l
LEFT JOIN users u ON l.asesor_id = u.id
LEFT JOIN properties p ON l.propiedad_id = p.id;

-- =============================================
-- FIN DEL SCHEMA
-- =============================================
