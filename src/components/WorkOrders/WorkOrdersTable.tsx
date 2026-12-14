"use client";

import React, { useEffect, useState } from "react";
import {
  Table, TableBody, TableCell, TableHead, TableHeader, TableRow,
} from "@/components/ui/table";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Loader2, Edit2, Trash2, AlertCircle, Calendar, ClipboardList } from 'lucide-react';
import { cn } from '@/lib/utils';
import { format } from 'date-fns';

// Import du service et du type (tu peux ajouter WorkOrder au schema.ts ou ici)
import { workOrderService } from "./workOrderService";

interface WorkOrder {
  id: string;
  title: string;
  description: string;
  asset_id: string;
  priority: string;
  status: string;
  due_date: string;
  created_at: string;
  maintenance_type: string;
  assets?: { name: string; serial_number?: string | null; location?: string | null } | null;
}

interface WorkOrdersTableProps {
  refreshTrigger: number;
  onEdit: (ot: WorkOrder) => void;
  onDelete: (ot: WorkOrder) => void;
}

const WorkOrdersTable: React.FC<WorkOrdersTableProps> = ({ refreshTrigger, onEdit, onDelete }) => {
  const [workOrders, setWorkOrders] = useState<WorkOrder[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const loadData = async () => {
    setIsLoading(true);
    setError(null);
    try {
      const data = await workOrderService.getWorkOrders();
      setWorkOrders(data || []);
    } catch (err: any) {
      setError(err.message || "Erreur lors du chargement.");
    } finally {
      setIsLoading(false);
    }
  };

  useEffect(() => { loadData(); }, [refreshTrigger]);

  // ... (Garde tes fonctions getStatusBadge et getPriorityBadge ici car elles font partie du rendu UI)

  if (error) {
    return (
      <div className="p-8 text-center">
        <AlertCircle className="mx-auto h-8 w-8 text-red-500 mb-2" />
        <p className="text-sm text-red-600">{error}</p>
        <Button onClick={loadData} variant="link">Réessayer</Button>
      </div>
    );
  }

  return (
    <div className="overflow-x-auto rounded-xl border shadow-sm bg-card">
      <Table>
        <TableHeader className="bg-slate-50">
          <TableRow>
            <TableHead>OT</TableHead><TableHead>Équipement</TableHead><TableHead>Type</TableHead>
            <TableHead>Échéance</TableHead><TableHead>Priorité</TableHead><TableHead>Statut</TableHead><TableHead className="text-right">Actions</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {isLoading ? (
            <TableRow><TableCell colSpan={7} className="py-12 text-center"><Loader2 className="mx-auto h-6 w-6 animate-spin text-blue-600" /></TableCell></TableRow>
          ) : workOrders.length === 0 ? (
            <TableRow><TableCell colSpan={7} className="py-12 text-center text-muted-foreground"><ClipboardList className="mx-auto mb-2 h-8 w-8 opacity-40" />Aucun ordre de travail.</TableCell></TableRow>
          ) : workOrders.map((ot) => (
            <TableRow key={ot.id} className="hover:bg-slate-50">
              <TableCell><p className="font-semibold">{ot.title}</p><p className="max-w-56 truncate text-xs text-muted-foreground">{ot.description}</p></TableCell>
              <TableCell className="text-sm"><p>{ot.assets?.name || 'Équipement introuvable'}</p><p className="text-xs text-muted-foreground">{ot.assets?.location || ''}</p></TableCell>
              <TableCell><Badge variant="outline">{ot.maintenance_type}</Badge></TableCell>
              <TableCell className="text-sm"><span className="flex items-center gap-1"><Calendar className="h-3.5 w-3.5" />{ot.due_date ? format(new Date(ot.due_date), 'dd/MM/yyyy') : '—'}</span></TableCell>
              <TableCell><Badge className={cn('text-white', ot.priority === 'Critique' ? 'bg-red-600' : ot.priority === 'Élevée' ? 'bg-orange-500' : 'bg-blue-600')}>{ot.priority}</Badge></TableCell>
              <TableCell><Badge variant={ot.status === 'Terminé' ? 'default' : 'secondary'} className={ot.status === 'Terminé' ? 'bg-green-600 text-white' : ''}>{ot.status}</Badge></TableCell>
              <TableCell><div className="flex justify-end gap-1"><Button variant="ghost" size="icon" onClick={() => onEdit(ot)} aria-label="Modifier"><Edit2 className="h-4 w-4" /></Button><Button variant="ghost" size="icon" className="text-red-600" onClick={() => onDelete(ot)} aria-label="Supprimer"><Trash2 className="h-4 w-4" /></Button></div></TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>
    </div>
  );
};

export default WorkOrdersTable;
