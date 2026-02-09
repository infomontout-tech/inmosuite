export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type UserRole = 'superadmin' | 'admin' | 'asesor'

export type PropertyType = 'casa' | 'departamento' | 'terreno' | 'local' | 'oficina' | 'bodega' | 'otro'

export type PropertyStatus = 'disponible' | 'negociacion' | 'apartada' | 'vendida' | 'cancelada'

export type LeadStage = 'nuevo' | 'contactado' | 'calificado' | 'presentacion' | 'negociacion' | 'cerrado' | 'perdido'

export type LeadOrigin = 'web' | 'facebook' | 'referido' | 'llamada' | 'walk-in' | 'otro'

export type LeadPriority = 'baja' | 'media' | 'alta'

export type ActivityType = 'nota' | 'llamada' | 'email' | 'whatsapp' | 'visita' | 'cambio_etapa' | 'otro'

export type AppointmentStatus = 'programada' | 'confirmada' | 'realizada' | 'cancelada'

export type CommissionStatus = 'pendiente' | 'pagada' | 'parcial'

export interface Database {
  public: {
    Tables: {
      companies: {
        Row: {
          id: string
          nombre: string
          logo_url: string | null
          color_primario: string
          comision_default: number
          created_at: string
          updated_at: string
          activo: boolean
        }
        Insert: {
          id?: string
          nombre: string
          logo_url?: string | null
          color_primario?: string
          comision_default?: number
          created_at?: string
          updated_at?: string
          activo?: boolean
        }
        Update: {
          id?: string
          nombre?: string
          logo_url?: string | null
          color_primario?: string
          comision_default?: number
          created_at?: string
          updated_at?: string
          activo?: boolean
        }
      }
      users: {
        Row: {
          id: string
          tenant_id: string
          nombre: string
          email: string
          rol: UserRole
          activo: boolean
          avatar_url: string | null
          telefono: string | null
          created_at: string
          updated_at: string
        }
        Insert: {
          id: string
          tenant_id: string
          nombre: string
          email: string
          rol: UserRole
          activo?: boolean
          avatar_url?: string | null
          telefono?: string | null
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          tenant_id?: string
          nombre?: string
          email?: string
          rol?: UserRole
          activo?: boolean
          avatar_url?: string | null
          telefono?: string | null
          created_at?: string
          updated_at?: string
        }
      }
      properties: {
        Row: {
          id: string
          tenant_id: string
          titulo: string
          tipo: PropertyType
          precio: number
          propietario: string
          propietario_telefono: string | null
          propietario_email: string | null
          porcentaje_comision: number | null
          exclusiva: boolean
          fecha_vencimiento_exclusiva: string | null
          estatus: PropertyStatus
          asesor_id: string | null
          descripcion: string | null
          direccion: string | null
          ciudad: string | null
          estado: string | null
          codigo_postal: string | null
          superficie_terreno: number | null
          superficie_construccion: number | null
          recamaras: number | null
          banos: number | null
          estacionamientos: number | null
          antiguedad: number | null
          caracteristicas: string[] | null
          created_at: string
          updated_at: string
        }
        Insert: {
          id?: string
          tenant_id: string
          titulo: string
          tipo: PropertyType
          precio: number
          propietario: string
          propietario_telefono?: string | null
          propietario_email?: string | null
          porcentaje_comision?: number | null
          exclusiva?: boolean
          fecha_vencimiento_exclusiva?: string | null
          estatus?: PropertyStatus
          asesor_id?: string | null
          descripcion?: string | null
          direccion?: string | null
          ciudad?: string | null
          estado?: string | null
          codigo_postal?: string | null
          superficie_terreno?: number | null
          superficie_construccion?: number | null
          recamaras?: number | null
          banos?: number | null
          estacionamientos?: number | null
          antiguedad?: number | null
          caracteristicas?: string[] | null
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          tenant_id?: string
          titulo?: string
          tipo?: PropertyType
          precio?: number
          propietario?: string
          propietario_telefono?: string | null
          propietario_email?: string | null
          porcentaje_comision?: number | null
          exclusiva?: boolean
          fecha_vencimiento_exclusiva?: string | null
          estatus?: PropertyStatus
          asesor_id?: string | null
          descripcion?: string | null
          direccion?: string | null
          ciudad?: string | null
          estado?: string | null
          codigo_postal?: string | null
          superficie_terreno?: number | null
          superficie_construccion?: number | null
          recamaras?: number | null
          banos?: number | null
          estacionamientos?: number | null
          antiguedad?: number | null
          caracteristicas?: string[] | null
          created_at?: string
          updated_at?: string
        }
      }
      property_images: {
        Row: {
          id: string
          property_id: string
          url: string
          orden: number
          es_portada: boolean
          created_at: string
        }
        Insert: {
          id?: string
          property_id: string
          url: string
          orden?: number
          es_portada?: boolean
          created_at?: string
        }
        Update: {
          id?: string
          property_id?: string
          url?: string
          orden?: number
          es_portada?: boolean
          created_at?: string
        }
      }
      property_status_history: {
        Row: {
          id: string
          property_id: string
          estatus_anterior: PropertyStatus | null
          estatus_nuevo: PropertyStatus
          changed_by: string
          notas: string | null
          changed_at: string
        }
        Insert: {
          id?: string
          property_id: string
          estatus_anterior?: PropertyStatus | null
          estatus_nuevo: PropertyStatus
          changed_by: string
          notas?: string | null
          changed_at?: string
        }
        Update: {
          id?: string
          property_id?: string
          estatus_anterior?: PropertyStatus | null
          estatus_nuevo?: PropertyStatus
          changed_by?: string
          notas?: string | null
          changed_at?: string
        }
      }
      leads: {
        Row: {
          id: string
          tenant_id: string
          nombre: string
          telefono: string | null
          email: string | null
          origen: LeadOrigin | null
          etapa: LeadStage
          asesor_id: string | null
          propiedad_id: string | null
          presupuesto_min: number | null
          presupuesto_max: number | null
          prioridad: LeadPriority
          notas: string | null
          created_at: string
          updated_at: string
        }
        Insert: {
          id?: string
          tenant_id: string
          nombre: string
          telefono?: string | null
          email?: string | null
          origen?: LeadOrigin | null
          etapa?: LeadStage
          asesor_id?: string | null
          propiedad_id?: string | null
          presupuesto_min?: number | null
          presupuesto_max?: number | null
          prioridad?: LeadPriority
          notas?: string | null
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          tenant_id?: string
          nombre?: string
          telefono?: string | null
          email?: string | null
          origen?: LeadOrigin | null
          etapa?: LeadStage
          asesor_id?: string | null
          propiedad_id?: string | null
          presupuesto_min?: number | null
          presupuesto_max?: number | null
          prioridad?: LeadPriority
          notas?: string | null
          created_at?: string
          updated_at?: string
        }
      }
      lead_activity: {
        Row: {
          id: string
          lead_id: string
          tipo: ActivityType
          descripcion: string
          created_by: string
          created_at: string
        }
        Insert: {
          id?: string
          lead_id: string
          tipo: ActivityType
          descripcion: string
          created_by: string
          created_at?: string
        }
        Update: {
          id?: string
          lead_id?: string
          tipo?: ActivityType
          descripcion?: string
          created_by?: string
          created_at?: string
        }
      }
      appointments: {
        Row: {
          id: string
          tenant_id: string
          lead_id: string | null
          property_id: string | null
          asesor_id: string
          titulo: string
          descripcion: string | null
          fecha_inicio: string
          fecha_fin: string
          estado: AppointmentStatus
          resultado: string | null
          ubicacion: string | null
          created_at: string
          updated_at: string
        }
        Insert: {
          id?: string
          tenant_id: string
          lead_id?: string | null
          property_id?: string | null
          asesor_id: string
          titulo: string
          descripcion?: string | null
          fecha_inicio: string
          fecha_fin: string
          estado?: AppointmentStatus
          resultado?: string | null
          ubicacion?: string | null
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          tenant_id?: string
          lead_id?: string | null
          property_id?: string | null
          asesor_id?: string
          titulo?: string
          descripcion?: string | null
          fecha_inicio?: string
          fecha_fin?: string
          estado?: AppointmentStatus
          resultado?: string | null
          ubicacion?: string | null
          created_at?: string
          updated_at?: string
        }
      }
      commissions: {
        Row: {
          id: string
          tenant_id: string
          property_id: string
          asesor_id: string
          monto_venta: number
          porcentaje_comision: number
          monto_total: number
          porcentaje_asesor: number
          monto_asesor: number
          monto_inmobiliaria: number
          estatus_pago: CommissionStatus
          fecha_pago: string | null
          notas: string | null
          created_at: string
          updated_at: string
        }
        Insert: {
          id?: string
          tenant_id: string
          property_id: string
          asesor_id: string
          monto_venta: number
          porcentaje_comision: number
          monto_total: number
          porcentaje_asesor?: number
          monto_asesor: number
          monto_inmobiliaria: number
          estatus_pago?: CommissionStatus
          fecha_pago?: string | null
          notas?: string | null
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          tenant_id?: string
          property_id?: string
          asesor_id?: string
          monto_venta?: number
          porcentaje_comision?: number
          monto_total?: number
          porcentaje_asesor?: number
          monto_asesor?: number
          monto_inmobiliaria?: number
          estatus_pago?: CommissionStatus
          fecha_pago?: string | null
          notas?: string | null
          created_at?: string
          updated_at?: string
        }
      }
      crm_stages: {
        Row: {
          id: string
          tenant_id: string
          nombre: string
          orden: number
          color: string
          es_final: boolean
          created_at: string
        }
        Insert: {
          id?: string
          tenant_id: string
          nombre: string
          orden: number
          color?: string
          es_final?: boolean
          created_at?: string
        }
        Update: {
          id?: string
          tenant_id?: string
          nombre?: string
          orden?: number
          color?: string
          es_final?: boolean
          created_at?: string
        }
      }
    }
    Views: {
      properties_with_details: {
        Row: {
          id: string
          tenant_id: string
          titulo: string
          tipo: PropertyType
          precio: number
          estatus: PropertyStatus
          asesor_nombre: string | null
          asesor_email: string | null
          total_imagenes: number
          imagen_portada: string | null
        }
      }
      commissions_with_details: {
        Row: {
          id: string
          tenant_id: string
          property_id: string
          asesor_id: string
          propiedad_titulo: string
          propiedad_direccion: string | null
          asesor_nombre: string
          empresa_nombre: string
          monto_total: number
          monto_asesor: number
          monto_inmobiliaria: number
          estatus_pago: CommissionStatus
          fecha_pago: string | null
          created_at: string
        }
      }
      leads_with_details: {
        Row: {
          id: string
          tenant_id: string
          nombre: string
          telefono: string | null
          email: string | null
          etapa: LeadStage
          asesor_nombre: string | null
          propiedad_titulo: string | null
          total_actividades: number
          created_at: string
        }
      }
    }
    Functions: {
      [_ in never]: never
    }
    Enums: {
      [_ in never]: never
    }
  }
}
