import { createClient } from '@/lib/supabase/server'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Button } from '@/components/ui/button'
import { Plus } from 'lucide-react'
import Link from 'next/link'

export default async function LeadsPage() {
  const supabase = await createClient()
  
  const { data: { user } } = await supabase.auth.getUser()
  if (!user) return null

  const { data: userData } = await supabase
    .from('users')
    .select('tenant_id')
    .eq('id', user.id)
    .single()

  if (!userData) return null

  const { data: leads } = await supabase
    .from('leads')
    .select(`
      *,
      asesor:users(nombre)
    `)
    .eq('tenant_id', userData.tenant_id)
    .order('created_at', { ascending: false })

  // Agrupar por etapa
  const etapas = ['nuevo', 'contactado', 'calificado', 'presentacion', 'negociacion', 'cerrado', 'perdido']
  const leadsPorEtapa = etapas.reduce((acc, etapa) => {
    acc[etapa] = leads?.filter(l => l.etapa === etapa) || []
    return acc
  }, {} as Record<string, any[]>)

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold">Leads (CRM)</h1>
          <p className="text-muted-foreground">
            Pipeline de ventas y gestión de prospectos
          </p>
        </div>
        <Link href="/leads/nuevo">
          <Button>
            <Plus className="mr-2 h-4 w-4" />
            Nuevo Lead
          </Button>
        </Link>
      </div>

      <div className="flex gap-4 overflow-x-auto pb-4">
        {etapas.map(etapa => (
          <div key={etapa} className="flex-shrink-0 w-80">
            <Card>
              <CardHeader>
                <CardTitle className="text-sm font-medium capitalize flex items-center justify-between">
                  {etapa}
                  <span className="bg-gray-100 text-gray-600 px-2 py-1 rounded-full text-xs">
                    {leadsPorEtapa[etapa].length}
                  </span>
                </CardTitle>
              </CardHeader>
              <CardContent className="space-y-2">
                {leadsPorEtapa[etapa].map(lead => (
                  <Link key={lead.id} href={`/leads/${lead.id}`}>
                    <div className="p-3 bg-white border rounded-lg hover:shadow-md transition-shadow cursor-pointer">
                      <h3 className="font-semibold">{lead.nombre}</h3>
                      {lead.telefono && (
                        <p className="text-sm text-muted-foreground">{lead.telefono}</p>
                      )}
                      {lead.asesor && (
                        <p className="text-xs text-muted-foreground mt-1">
                          👤 {lead.asesor.nombre}
                        </p>
                      )}
                      <div className="flex items-center justify-between mt-2">
                        <span className={`text-xs px-2 py-1 rounded ${
                          lead.prioridad === 'alta' ? 'bg-red-100 text-red-700' :
                          lead.prioridad === 'media' ? 'bg-yellow-100 text-yellow-700' :
                          'bg-gray-100 text-gray-700'
                        }`}>
                          {lead.prioridad}
                        </span>
                      </div>
                    </div>
                  </Link>
                ))}
                {leadsPorEtapa[etapa].length === 0 && (
                  <p className="text-sm text-muted-foreground text-center py-4">
                    Sin leads
                  </p>
                )}
              </CardContent>
            </Card>
          </div>
        ))}
      </div>
    </div>
  )
}
