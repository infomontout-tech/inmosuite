import { createClient } from '@/lib/supabase/server'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Button } from '@/components/ui/button'
import { Plus } from 'lucide-react'
import Link from 'next/link'

export default async function PropiedadesPage() {
  const supabase = await createClient()
  
  const { data: { user } } = await supabase.auth.getUser()
  if (!user) return null

  const { data: userData } = await supabase
    .from('users')
    .select('tenant_id')
    .eq('id', user.id)
    .single()

  if (!userData) return null

  const { data: properties } = await supabase
    .from('properties')
    .select(`
      *,
      property_images(url, es_portada)
    `)
    .eq('tenant_id', userData.tenant_id)
    .order('created_at', { ascending: false })

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold">Propiedades</h1>
          <p className="text-muted-foreground">
            Gestiona tu catálogo de propiedades
          </p>
        </div>
        <Link href="/propiedades/nueva">
          <Button>
            <Plus className="mr-2 h-4 w-4" />
            Nueva Propiedad
          </Button>
        </Link>
      </div>

      <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
        {properties?.map((property) => {
          const portada = property.property_images?.find(img => img.es_portada)?.url
          
          return (
            <Link key={property.id} href={`/propiedades/${property.id}`}>
              <Card className="overflow-hidden hover:shadow-lg transition-shadow cursor-pointer">
                <div className="aspect-video bg-gray-200 relative">
                  {portada ? (
                    <img
                      src={portada}
                      alt={property.titulo}
                      className="object-cover w-full h-full"
                    />
                  ) : (
                    <div className="flex items-center justify-center h-full text-gray-400">
                      Sin imagen
                    </div>
                  )}
                  <div className="absolute top-2 right-2">
                    <span className={`px-2 py-1 text-xs font-semibold rounded ${
                      property.estatus === 'disponible' ? 'bg-green-100 text-green-800' :
                      property.estatus === 'vendida' ? 'bg-gray-100 text-gray-800' :
                      property.estatus === 'apartada' ? 'bg-yellow-100 text-yellow-800' :
                      'bg-blue-100 text-blue-800'
                    }`}>
                      {property.estatus}
                    </span>
                  </div>
                </div>
                <CardHeader>
                  <CardTitle className="text-lg">{property.titulo}</CardTitle>
                  <p className="text-sm text-muted-foreground capitalize">
                    {property.tipo}
                  </p>
                </CardHeader>
                <CardContent>
                  <p className="text-2xl font-bold text-primary">
                    ${property.precio.toLocaleString('es-MX')}
                  </p>
                  {property.direccion && (
                    <p className="text-sm text-muted-foreground mt-2 truncate">
                      {property.direccion}
                    </p>
                  )}
                </CardContent>
              </Card>
            </Link>
          )
        })}
      </div>

      {properties?.length === 0 && (
        <Card>
          <CardContent className="flex flex-col items-center justify-center py-12">
            <p className="text-muted-foreground mb-4">
              No tienes propiedades registradas
            </p>
            <Link href="/propiedades/nueva">
              <Button>
                <Plus className="mr-2 h-4 w-4" />
                Crear Primera Propiedad
              </Button>
            </Link>
          </CardContent>
        </Card>
      )}
    </div>
  )
}
