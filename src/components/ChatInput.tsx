import React, { useState } from 'react';
import { Input } from "@/components/ui/input";
import { Button } from "@/components/ui/button";
import { Send, Loader2, Paperclip, X } from 'lucide-react';

interface ChatInputProps {
  onSend: (content: string, attachment?: File) => Promise<void>;
  placeholder?: string;
}

const ChatInput: React.FC<ChatInputProps> = ({ onSend, placeholder = "Votre message..." }) => {
  const [content, setContent] = useState("");
  const [isSending, setIsSending] = useState(false);
  const [attachment, setAttachment] = useState<File | null>(null);

  const handleSend = async (e: React.FormEvent) => {
    e.preventDefault();
    if ((!content.trim() && !attachment) || isSending) return;

    setIsSending(true);
    try {
      await onSend(content.trim(), attachment || undefined);
      setContent("");
      setAttachment(null);
    } finally {
      setIsSending(false);
    }
  };

  return (
    <form onSubmit={handleSend} className="relative flex gap-2 p-4 bg-white border-t items-center">
      <input id="chat-attachment" type="file" className="hidden" onChange={(e) => setAttachment(e.target.files?.[0] || null)} />
      <Button type="button" size="icon" variant="outline" className="rounded-xl shrink-0" onClick={() => document.getElementById('chat-attachment')?.click()} disabled={isSending} aria-label="Joindre un fichier"><Paperclip className="h-4 w-4" /></Button>
      <Input
        value={content}
        onChange={(e) => setContent(e.target.value)}
        placeholder={placeholder}
        className="rounded-xl border-slate-200 focus-visible:ring-blue-600"
        disabled={isSending}
      />
      <Button 
        type="submit" 
        size="icon" 
        className="rounded-xl bg-blue-600 hover:bg-blue-700 shrink-0 shadow-lg"
        disabled={(!content.trim() && !attachment) || isSending}
      >
        {isSending ? <Loader2 className="h-5 w-5 animate-spin" /> : <Send className="h-5 w-5" />}
      </Button>
      {attachment && <div className="absolute bottom-16 left-4 flex items-center gap-2 rounded-lg border bg-white px-2 py-1 text-xs shadow"><span className="max-w-40 truncate">{attachment.name}</span><button type="button" onClick={() => setAttachment(null)} aria-label="Retirer la pièce jointe"><X className="h-3 w-3" /></button></div>}
    </form>
  );
};

export default ChatInput;
