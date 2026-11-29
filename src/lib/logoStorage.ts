import { supabase } from '@/lib/supabase';

const LOGO_BUCKET = 'logos';
const LOGO_PATH = 'isababy-logo';
const IMAGE_EXTENSIONS: Record<string, string> = {
  'image/avif': 'avif',
  'image/gif': 'gif',
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/webp': 'webp',
};

export async function uploadLogo(file: File): Promise<string> {
  if (!supabase) throw new Error('Supabase não está configurado.');
  
  const extension = IMAGE_EXTENSIONS[file.type];
  if (!extension) throw new Error('Use uma imagem JPG, PNG, WebP, AVIF ou GIF.');
  if (file.size > 2 * 1024 * 1024) throw new Error('O logo deve ter no máximo 2 MB.');

  const fileName = `${LOGO_PATH}.${extension}`;
  
  const { error: uploadError } = await supabase.storage
    .from(LOGO_BUCKET)
    .upload(fileName, file, {
      contentType: file.type,
      upsert: true,
    });
  
  if (uploadError) throw new Error(`Não foi possível enviar o logo: ${uploadError.message}`);
  
  const { data } = supabase.storage.from(LOGO_BUCKET).getPublicUrl(fileName);
  return `${data.publicUrl}?v=${Date.now()}`;
}

export async function getLogoUrl(): Promise<string | null> {
  if (!supabase) return null;

  const { data, error } = await supabase.storage
    .from(LOGO_BUCKET)
    .list('', {
      search: `${LOGO_PATH}.`,
      limit: 1,
      sortBy: { column: 'updated_at', order: 'desc' },
    });

  if (error) throw new Error(`Não foi possível carregar o logo: ${error.message}`);
  const logoFile = data?.[0];
  if (!logoFile) return null;

  const { data: publicUrl } = supabase.storage.from(LOGO_BUCKET).getPublicUrl(logoFile.name);
  return `${publicUrl.publicUrl}?v=${encodeURIComponent(logoFile.updated_at)}`;
}

export async function deleteLogo(): Promise<void> {
  if (!supabase) return;
  
  try {
    const { data, error: listError } = await supabase.storage
      .from(LOGO_BUCKET)
      .list('', { limit: 10 });
    
    if (listError || !data) return;
    
    const logoFiles = data.filter((file) => file.name.startsWith(LOGO_PATH));
    if (logoFiles.length === 0) return;
    
    const fileNames = logoFiles.map((file) => file.name);
    const { error: deleteError } = await supabase.storage
      .from(LOGO_BUCKET)
      .remove(fileNames);
    
    if (deleteError) throw new Error(`Não foi possível excluir o logo: ${deleteError.message}`);
  } catch (error) {
    throw error instanceof Error ? error : new Error('Erro desconhecido ao excluir logo');
  }
}
