import { createClient } from '@/lib/supabase/server'
import type { Database } from '@/types/database.types'

type Property = Database['public']['Tables']['properties']['Row']
type PropertyInsert = Database['public']['Tables']['properties']['Insert']
type PropertyUpdate = Database['public']['Tables']['properties']['Update']

export class PropertyService {
  static async getAll(tenantId: string, filters?: {
    estatus?: string
    tipo?: string
    asesor_id?: string
  }) {
    const supabase = await createClient()
    
    let query = supabase
      .from('properties')
      .select(`
        *,
        asesor:users(id, nombre, email),
        property_images(id, url, orden, es_portada)
      `)
      .eq('tenant_id', tenantId)
      .order('created_at', { ascending: false })

    if (filters?.estatus) {
      query = query.eq('estatus', filters.estatus)
    }
    if (filters?.tipo) {
      query = query.eq('tipo', filters.tipo)
    }
    if (filters?.asesor_id) {
      query = query.eq('asesor_id', filters.asesor_id)
    }

    const { data, error } = await query

    if (error) throw error
    return data
  }

  static async getById(id: string, tenantId: string) {
    const supabase = await createClient()
    
    const { data, error } = await supabase
      .from('properties')
      .select(`
        *,
        asesor:users(id, nombre, email),
        property_images(id, url, orden, es_portada),
        property_status_history(
          id,
          estatus_anterior,
          estatus_nuevo,
          changed_at,
          changed_by,
          notas,
          user:users(nombre)
        )
      `)
      .eq('id', id)
      .eq('tenant_id', tenantId)
      .single()

    if (error) throw error
    return data
  }

  static async create(data: PropertyInsert) {
    const supabase = await createClient()
    
    const { data: property, error } = await supabase
      .from('properties')
      .insert(data)
      .select()
      .single()

    if (error) throw error
    return property
  }

  static async update(id: string, data: PropertyUpdate) {
    const supabase = await createClient()
    
    const { data: property, error } = await supabase
      .from('properties')
      .update(data)
      .eq('id', id)
      .select()
      .single()

    if (error) throw error
    return property
  }

  static async delete(id: string) {
    const supabase = await createClient()
    
    const { error } = await supabase
      .from('properties')
      .delete()
      .eq('id', id)

    if (error) throw error
  }

  static async getExpiringExclusives(tenantId: string, daysThreshold: number = 15) {
    const supabase = await createClient()
    
    const futureDate = new Date()
    futureDate.setDate(futureDate.getDate() + daysThreshold)

    const { data, error } = await supabase
      .from('properties')
      .select('*')
      .eq('tenant_id', tenantId)
      .eq('exclusiva', true)
      .not('fecha_vencimiento_exclusiva', 'is', null)
      .lte('fecha_vencimiento_exclusiva', futureDate.toISOString())

    if (error) throw error
    return data
  }

  static async bulkUpdateStatus(ids: string[], newStatus: string) {
    const supabase = await createClient()
    
    const { data, error } = await supabase
      .from('properties')
      .update({ estatus: newStatus })
      .in('id', ids)
      .select()

    if (error) throw error
    return data
  }
}
