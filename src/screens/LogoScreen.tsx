import { useState, useRef, useEffect } from 'react';
import { Upload, X, RotateCcw } from 'lucide-react';
import { AppButton } from '@/components/ui/AppButton';
import { uploadLogo, getLogoUrl } from '@/lib/logoStorage';
import defaultLogo from '@/assets/logo-isababy.jpeg';

interface LogoScreenProps {
  onSave?: () => void;
  onCancel: () => void;
}

export function LogoScreen({ onSave, onCancel }: LogoScreenProps) {
  const fileInputRef = useRef<HTMLInputElement>(null);
  const [logoFile, setLogoFile] = useState<File | null>(null);
  const [logoPreview, setLogoPreview] = useState<string>(defaultLogo);
  const [currentLogo, setCurrentLogo] = useState<string>(defaultLogo);
  const [busy, setBusy] = useState(false);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [message, setMessage] = useState<string | null>(null);

  useEffect(() => {
    const loadCurrentLogo = async () => {
      setLoading(true);
      try {
        const url = await getLogoUrl();
        if (url) {
          setCurrentLogo(url);
          setLogoPreview(url);
        }
      } catch (err) {
        console.error('Erro ao carregar logo:', err);
      } finally {
        setLoading(false);
      }
    };
    
    loadCurrentLogo();
  }, []);

  const handleFileChange = (event: React.ChangeEvent<HTMLInputElement>) => {
    const file = event.target.files?.[0];
    if (!file) return;

    setError(null);
    setMessage(null);

    if (!['image/jpeg', 'image/png', 'image/webp', 'image/avif', 'image/gif'].includes(file.type)) {
      setError('Use uma imagem JPG, PNG, WebP, AVIF ou GIF.');
      return;
    }

    if (file.size > 2 * 1024 * 1024) {
      setError('O logo deve ter no máximo 2 MB.');
      return;
    }

    setLogoFile(file);
    const reader = new FileReader();
    reader.onload = (e) => {
      if (e.target?.result) {
        setLogoPreview(e.target.result as string);
      }
    };
    reader.readAsDataURL(file);
  };

  const handleUpload = async () => {
    if (!logoFile) {
      setError('Selecione um arquivo de imagem.');
      return;
    }

    setBusy(true);
    setError(null);
    setMessage(null);

    try {
      const url = await uploadLogo(logoFile);
      setCurrentLogo(url);
      setLogoFile(null);
      setMessage('Logo atualizado com sucesso!');
      setLogoPreview(url);
      
      if (fileInputRef.current) {
        fileInputRef.current.value = '';
      }

      if (onSave) {
        setTimeout(() => onSave(), 1500);
      }
    } catch (uploadError) {
      setError(uploadError instanceof Error ? uploadError.message : 'Erro ao fazer upload do logo.');
    } finally {
      setBusy(false);
    }
  };

  const handleReset = () => {
    setLogoFile(null);
    setLogoPreview(currentLogo);
    if (fileInputRef.current) {
      fileInputRef.current.value = '';
    }
    setError(null);
    setMessage(null);
  };

  return (
    <main className="min-h-screen flex items-center justify-center px-4 py-10">
      <section className="w-full max-w-md rounded-3xl bg-surface border border-border p-6 sm:p-8 shadow-lifted">
        <div className="flex flex-col items-center text-center mb-7">
          <div className="w-20 h-20 rounded-2xl bg-primary/10 border border-primary/30 flex items-center justify-center mb-4 overflow-hidden">
            {loading ? (
              <div className="text-xs text-muted">Carregando...</div>
            ) : (
              <img 
                src={logoPreview} 
                alt="Preview do logo" 
                className="w-full h-full object-cover"
              />
            )}
          </div>
          <h1 className="font-display text-2xl font-semibold text-primary">Gerenciar Logo</h1>
          <p className="text-sm text-muted mt-2">Atualize o ícone da sua marca</p>
        </div>

        <div className="space-y-5">
          <div>
            <label htmlFor="logo-file" className="block text-sm font-medium text-ink mb-2">
              Novo Logo
            </label>
            <input
              ref={fileInputRef}
              id="logo-file"
              type="file"
              accept="image/jpeg,image/png,image/webp,image/avif,image/gif"
              onChange={handleFileChange}
              disabled={busy}
              className="sr-only"
            />
            <button
              type="button"
              onClick={() => fileInputRef.current?.click()}
              disabled={busy}
              className="w-full flex items-center justify-center gap-2 min-h-[120px] px-4 rounded-xl border-2 border-dashed border-border/50 bg-surface-hover hover:border-primary/50 hover:bg-primary/5 transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
            >
              <Upload className="w-6 h-6 text-primary" aria-hidden="true" />
              <div className="text-left">
                <p className="font-medium text-sm text-ink">
                  {logoFile ? logoFile.name : 'Clique para selecionar'}
                </p>
                <p className="text-xs text-muted mt-1">JPG, PNG, WebP, AVIF ou GIF (máx. 2 MB)</p>
              </div>
            </button>
          </div>

          {error && (
            <p className="text-sm text-primary rounded-xl border border-primary/40 bg-primary/10 p-3" role="alert">
              {error}
            </p>
          )}
          {message && (
            <p className="text-sm text-ink rounded-xl border border-secondary/40 bg-secondary/10 p-3" role="status">
              {message}
            </p>
          )}

          <div className="flex gap-2">
            {logoFile && (
              <button
                type="button"
                onClick={handleReset}
                disabled={busy}
                className="flex-1 inline-flex items-center justify-center gap-1.5 min-h-[44px] px-4 rounded-xl border border-border bg-surface hover:bg-surface-hover text-sm font-semibold text-ink transition-colors disabled:opacity-50"
              >
                <RotateCcw className="w-4 h-4" aria-hidden="true" />
                Cancelar
              </button>
            )}
            {logoFile && (
              <AppButton
                type="button"
                onClick={handleUpload}
                disabled={busy || !logoFile}
                block={!logoFile}
              >
                {busy ? 'Salvando...' : 'Salvar Logo'}
              </AppButton>
            )}
          </div>

          {!logoFile && (
            <div className="flex gap-2">
              <AppButton
                type="button"
                onClick={onCancel}
                className="flex-1 bg-surface hover:bg-surface-hover text-ink border border-border"
              >
                <X className="w-4 h-4" aria-hidden="true" />
                Fechar
              </AppButton>
            </div>
          )}
        </div>

        <div className="mt-6 pt-6 border-t border-border/40">
          <p className="text-xs text-muted text-center">
            Logo atual será substituído. Use uma imagem quadrada para melhor resultado.
          </p>
        </div>
      </section>
    </main>
  );
}
