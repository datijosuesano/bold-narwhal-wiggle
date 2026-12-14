"use client";
import React, { useState } from "react";
import { useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { Loader2, Save } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Form, FormControl, FormField, FormItem, FormLabel, FormMessage } from "@/components/ui/form";
import { showSuccess, showError } from "@/utils/toast";
import { Technician } from "./TechniciansTable";
import { TechnicianSchema, TechnicianFormValues } from "./schema";
import { technicianService } from "./technicianService";

interface EditTechnicianFormProps { technician: Technician; onSuccess: () => void; }
const EditTechnicianForm: React.FC<EditTechnicianFormProps> = ({ technician, onSuccess }) => {
  const [isSubmitting, setIsSubmitting] = useState(false);
  const name = technician.name.split(' ');
  const form = useForm<TechnicianFormValues>({ resolver: zodResolver(TechnicianSchema), defaultValues: { first_name: name[0] || '', last_name: name.slice(1).join(' '), email: technician.email === 'N/A' ? '' : technician.email, phone: technician.phone === 'N/A' ? '' : technician.phone, specialty: technician.specialty === 'Non défini' ? '' : technician.specialty, role: (['admin', 'technicien_biomedical', 'gestionnaire_stock', 'secretaire', 'demo'].includes(technician.role_name) ? technician.role_name : 'technicien_biomedical') as TechnicianFormValues['role'], is_active: true } });
  const submit = async (data: TechnicianFormValues) => { setIsSubmitting(true); try { await technicianService.updateTechnician(technician.id, data); showSuccess('Profil et autorisations mis à jour.'); onSuccess(); } catch (error: any) { showError(error.message || 'Mise à jour impossible.'); } finally { setIsSubmitting(false); } };
  return <Form {...form}><form onSubmit={form.handleSubmit(submit)} className="space-y-4">
    <div className="grid grid-cols-2 gap-4"><FormField control={form.control} name="first_name" render={({ field }) => <FormItem><FormLabel>Prénom</FormLabel><FormControl><Input {...field} /></FormControl><FormMessage /></FormItem>} /><FormField control={form.control} name="last_name" render={({ field }) => <FormItem><FormLabel>Nom</FormLabel><FormControl><Input {...field} /></FormControl><FormMessage /></FormItem>} /></div>
    <FormField control={form.control} name="email" render={({ field }) => <FormItem><FormLabel>Email</FormLabel><FormControl><Input type="email" {...field} /></FormControl><FormMessage /></FormItem>} />
    <FormField control={form.control} name="phone" render={({ field }) => <FormItem><FormLabel>Téléphone</FormLabel><FormControl><Input {...field} /></FormControl><FormMessage /></FormItem>} />
    <FormField control={form.control} name="specialty" render={({ field }) => <FormItem><FormLabel>Spécialité</FormLabel><FormControl><Input {...field} /></FormControl><FormMessage /></FormItem>} />
    <FormField control={form.control} name="role" render={({ field }) => <FormItem><FormLabel>Rôle et autorisations</FormLabel><Select value={field.value} onValueChange={field.onChange}><FormControl><SelectTrigger><SelectValue /></SelectTrigger></FormControl><SelectContent><SelectItem value="technicien_biomedical">Technicien biomédical</SelectItem><SelectItem value="gestionnaire_stock">Gestionnaire de stock</SelectItem><SelectItem value="secretaire">Secrétaire</SelectItem><SelectItem value="demo">Compte démo lecture seule</SelectItem><SelectItem value="admin">Administrateur</SelectItem></SelectContent></Select><FormMessage /></FormItem>} />
    <Button type="submit" className="w-full bg-blue-600 hover:bg-blue-700 rounded-xl h-12 font-bold" disabled={isSubmitting}>{isSubmitting ? <Loader2 className="mr-2 h-4 w-4 animate-spin" /> : <Save className="mr-2 h-4 w-4" />}Mettre à jour le profil</Button>
  </form></Form>;
};
export default EditTechnicianForm;
