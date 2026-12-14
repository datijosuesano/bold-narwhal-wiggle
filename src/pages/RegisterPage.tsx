import React from 'react';
import { Link } from 'react-router-dom';
import { Building2, LockKeyhole, LogIn } from 'lucide-react';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '@/components/ui/card';
import { Button } from '@/components/ui/button';

const RegisterPage: React.FC = () => (
  <div className="min-h-screen flex items-center justify-center bg-slate-50 p-4">
    <Card className="w-full max-w-md rounded-2xl shadow-2xl border-none overflow-hidden">
      <div className="h-2 bg-blue-600 w-full" />
      <CardHeader className="text-center space-y-3 pt-8">
        <div className="mx-auto bg-blue-50 w-16 h-16 rounded-2xl flex items-center justify-center"><Building2 className="h-8 w-8 text-blue-600" /></div>
        <CardTitle className="text-2xl font-black uppercase">Accès administré</CardTitle>
        <CardDescription>Les comptes BioPulse sont créés et autorisés exclusivement par un administrateur.</CardDescription>
      </CardHeader>
      <CardContent className="space-y-5 pb-8 text-center">
        <div className="rounded-xl bg-slate-50 border p-4 text-sm text-slate-600"><LockKeyhole className="mx-auto mb-2 h-5 w-5 text-blue-600" />Pour obtenir un accès, contactez l’administrateur de votre établissement.</div>
        <Button asChild className="w-full h-12 bg-blue-600 hover:bg-blue-700 rounded-xl font-bold"><Link to="/login"><LogIn className="mr-2 h-4 w-4" />Se connecter</Link></Button>
      </CardContent>
    </Card>
  </div>
);
export default RegisterPage;
