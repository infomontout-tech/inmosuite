import { z } from 'zod'

export const leadSchema = z.object({
  nombre: z.string().min(3, 'El nombre debe tener al menos 3 caracteres'),
  telefono: z.string().optional(),
  email: z.string().email('Email inválido').optional().or(z.literal('')),
  origen: z.enum(['web', 'facebook', 'referido', 'llamada', 'walk-in', 'otro']).optional(),
  etapa: z.enum(['nuevo', 'contactado', 'calificado', 'presentacion', 'negociacion', 'cerrado', 'perdido']).default('nuevo'),
  asesor_id: z.string().uuid().optional(),
  propiedad_id: z.string().uuid().optional(),
  presupuesto_min: z.number().positive().optional(),
  presupuesto_max: z.number().positive().optional(),
  prioridad: z.enum(['baja', 'media', 'alta']).default('media'),
  notas: z.string().optional(),
})

export type LeadFormData = z.infer<typeof leadSchema>

export const leadActivitySchema = z.object({
  lead_id: z.string().uuid(),
  tipo: z.enum(['nota', 'llamada', 'email', 'whatsapp', 'visita', 'cambio_etapa', 'otro']),
  descripcion: z.string().min(1, 'La descripción es requerida'),
})

export type LeadActivityFormData = z.infer<typeof leadActivitySchema>
