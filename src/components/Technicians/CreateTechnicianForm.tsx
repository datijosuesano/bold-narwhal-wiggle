"use client";
import React, { useState } from "react";
import { Loader2, UserPlus } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { supabase } from "@/integrations/supabase/client";
import { showError, showSuccess } from "@/utils/toast";

interface CreateTechnicianFormProps { onSuccess: () => void; }

const CreateTechnicianForm: React.FC<CreateTechnicianFormProps> = ({ onSuccess }) => {
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [form, setForm] = useState({ first_name: '', last_name: '', email: '', password: '', role: 'technicien_biomedical', specialite: '' });
  const update = (key: keyof typeof form, value: string) => setForm((current) => ({ ...current, [key]: value }));
  const submit = async (event: React.FormEvent) => {
    event.preventDefault();
    const isStrongPassword = form.password.length >= 12
      && /[a-z]/.test(form.password)
      && /[A-Z]/.test(form.password)
      && /\d/.test(form.password)
      && /[^A-Za-z0-9]/.test(form.password);
    if (!form.first_name || !form.last_name || !form.email || !isStrongPassword) {
      showError('Renseignez tous les champs ; le mot de passe doit avoir au moins 12 caractères, avec majuscule, minuscule, chiffre et symbole.');
      return;
    }
    setIsSubmitting(true);
    try {
      const { data, error } = await supabase.functions.invoke('create-user', { body: form });
      if (error) throw error;
      if (data?.error) throw new Error(data.error);
      showSuccess('Compte créé et rôle attribué.'); onSuccess();
    } catch (error: any) {
      let message = error.message || 'Impossible de créer le compte.';
      try {
        const response = error.context as Response | undefined;
        const details = response ? await response.clone().json() : null;
        if (details?.error) message = details.error;
      } catch { /* The function did not return JSON; retain the safe fallback. */ }
      showError(message);
    }
    finally { setIsSubmitting(false); }
  };
  return <form onSubmit={submit} className="space-y-4">
    <div className="grid grid-cols-2 gap-4"><div><Label>Prénom</Label><Input value={form.first_name} onChange={(e) => update('first_name', e.target.value)} /></div><div><Label>Nom</Label><Input value={form.last_name} onChange={(e) => update('last_name', e.target.value)} /></div></div>
    <div><Label>Email professionnel</Label><Input type="email" value={form.email} onChange={(e) => update('email', e.target.value)} /></div>
    <div><Label>Mot de passe initial</Label><Input type="password" minLength={12} value={form.password} onChange={(e) => update('password', e.target.value)} /><p className="mt-1 text-xs text-muted-foreground">12 caractères minimum, avec majuscule, minuscule, chiffre et symbole.</p></div>
    <div><Label>Rôle</Label><Select value={form.role} onValueChange={(value) => update('role', value)}><SelectTrigger><SelectValue /></SelectTrigger><SelectContent><SelectItem value="technicien_biomedical">Technicien biomédical</SelectItem><SelectItem value="gestionnaire_stock">Gestionnaire de stock</SelectItem><SelectItem value="secretaire">Secrétaire</SelectItem><SelectItem value="demo">Compte démo lecture seule</SelectItem><SelectItem value="admin">Administrateur</SelectItem></SelectContent></Select></div>
    <div><Label>Spécialité ou métier</Label><Input value={form.specialite} onChange={(e) => update('specialite', e.target.value)} placeholder="Ex. Laboratoire" /></div>
    <Button type="submit" className="w-full bg-blue-600 hover:bg-blue-700 rounded-xl h-12 font-bold" disabled={isSubmitting}>{isSubmitting ? <Loader2 className="mr-2 h-4 w-4 animate-spin" /> : <UserPlus className="mr-2 h-4 w-4" />}Créer le compte</Button>
  </form>;
};
export default CreateTechnicianForm;
