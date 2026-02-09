import { z } from 'zod'

export const propertySchema = z.object({
  titulo: z.string().min(5, 'El título debe tener al menos 5 caracteres'),
  tipo: z.enum(['casa', 'departamento', 'terreno', 'local', 'oficina', 'bodega', 'otro']),
  precio: z.number().positive('El precio debe ser mayor a 0'),
  propietario: z.string().min(3, 'El nombre del propietario es requerido'),
  propietario_telefono: z.string().optional(),
  propietario_email: z.string().email('Email inválido').optional().or(z.literal('')),
  porcentaje_comision: z.number().min(0).max(100).optional(),
  exclusiva: z.boolean().default(false),
  fecha_vencimiento_exclusiva: z.string().optional(),
  estatus: z.enum(['disponible', 'negociacion', 'apartada', 'vendida', 'cancelada']).default('disponible'),
  asesor_id: z.string().uuid().optional(),
  descripcion: z.string().optional(),
  direccion: z.string().optional(),
  ciudad: z.string().optional(),
  estado: z.string().optional(),
  codigo_postal: z.string().optional(),
  superficie_terreno: z.number().positive().optional(),
  superficie_construccion: z.number().positive().optional(),
  recamaras: z.number().int().min(0).optional(),
  banos: z.number().int().min(0).optional(),
  estacionamientos: z.number().int().min(0).optional(),
  antiguedad: z.number().int().min(0).optional(),
  caracteristicas: z.array(z.string()).optional(),
})

export type PropertyFormData = z.infer<typeof propertySchema>
