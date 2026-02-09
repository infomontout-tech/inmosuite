import { createClient } from '@/lib/supabase/server'
import type { Database } from '@/types/database.types'

type Lead = Database['public']['Tables']['leads']['Row']
type LeadInsert = Database['public']['Tables']['leads']['Insert']
type LeadUpdate = Database['public']['Tables']['leads']['Update']
type LeadActivityInsert = Database['public']['Tables']['lead_activity']['Insert']

export class LeadService {
  static async getAll(tenantId: string, filters?: {
    etapa?: string
    asesor_id?: string
    prioridad?: string
  }) {
    const supabase = await createClient()
    
    let query = supabase
      .from('leads')
      .select(`
        *,
        asesor:users(id, nombre, email),
        propiedad:properties(id, titulo, precio)
      `)
      .eq('tenant_id', tenantId)
      .order('created_at', { ascending: false })

    if (filters?.etapa) {
      query = query.eq('etapa', filters.etapa)
    }
    if (filters?.asesor_id) {
      query = query.eq('asesor_id', filters.asesor_id)
    }
    if (filters?.prioridad) {
      query = query.eq('prioridad', filters.prioridad)
    }

    const { data, error } = await query

    if (error) throw error
    return data
  }

  static async getById(id: string, tenantId: string) {
    const supabase = await createClient()
    
    const { data, error } = await supabase
      .from('leads')
      .select(`
        *,
        asesor:users(id, nombre, email),
        propiedad:properties(id, titulo, precio),
        lead_activity(
          id,
          tipo,
          descripcion,
          created_at,
          created_by,
          user:users(nombre)
        )
      `)
      .eq('id', id)
      .eq('tenant_id', tenantId)
      .single()

    if (error) throw error
    return data
  }

  static async create(data: LeadInsert) {
    const supabase = await createClient()
    
    const { data: lead, error } = await supabase
      .from('leads')
      .insert(data)
      .select()
      .single()

    if (error) throw error
    return lead
  }

  static async update(id: string, data: LeadUpdate) {
    const supabase = await createClient()
    
    const { data: lead, error } = await supabase
      .from('leads')
      .update(data)
      .eq('id', id)
      .select()
      .single()

    if (error) throw error
    return lead
  }

  static async delete(id: string) {
    const supabase = await createClient()
    
    const { error } = await supabase
      .from('leads')
      .delete()
      .eq('id', id)

    if (error) throw error
  }

  static async addActivity(data: LeadActivityInsert) {
    const supabase = await createClient()
    
    const { data: activity, error } = await supabase
      .from('lead_activity')
      .insert(data)
      .select()
      .single()

    if (error) throw error
    return activity
  }

  static async getActivities(leadId: string) {
    const supabase = await createClient()
    
    const { data, error } = await supabase
      .from('lead_activity')
      .select(`
        *,
        user:users(nombre)
      `)
      .eq('lead_id', leadId)
      .order('created_at', { ascending: false })

    if (error) throw error
    return data
  }

  static async getByStage(tenantId: string) {
    const supabase = await createClient()
    
    const { data, error } = await supabase
      .from('leads')
      .select(`
        *,
        asesor:users(id, nombre)
      `)
      .eq('tenant_id', tenantId)
      .order('created_at', { ascending: false })

    if (error) throw error

    // Agrupar por etapa
    const groupedByStage = data?.reduce((acc: any, lead) => {
      if (!acc[lead.etapa]) {
        acc[lead.etapa] = []
      }
      acc[lead.etapa].push(lead)
      return acc
    }, {})

    return groupedByStage
  }
}
