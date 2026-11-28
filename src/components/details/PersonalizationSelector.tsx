import { useState } from 'react';
import { FormField } from '@/components/ui/FormField';
import { CustomizationSelector } from './CustomizationSelector';

interface PersonalizationSelectorProps {
  productName: string;
  onNameChange: (name: string) => void;
  onFinishChange: (finish: string) => void;
  personalizeName: string;
  personalizationFinish: string;
}

export function PersonalizationSelector({
  productName,
  onNameChange,
  onFinishChange,
  personalizeName,
  personalizationFinish,
}: PersonalizationSelectorProps) {
  const [error, setError] = useState<string | null>(null);

  const handleNameChange = (name: string) => {
    const trimmed = name.trim();
    
    if (trimmed && trimmed.length > 30) {
      setError('O nome não pode exceder 30 caracteres');
      return;
    }
    if (trimmed && trimmed.match(/<[^>]*>/)) {
      setError('O nome não pode conter HTML ou scripts');
      return;
    }
    
    setError(null);
    onNameChange(trimmed);
  };

  const handleFinishChange = (finish: string) => {
    // Can only select finish if name is provided
    if (!personalizeName.trim()) {
      setError('Informe o nome antes de selecionar o acabamento');
      return;
    }
    setError(null);
    onFinishChange(finish);
  };

  return (
    <div className="rounded-2xl bg-surface border border-border p-5 shadow-soft space-y-5">
      <div>
        <h3 className="font-display text-lg font-semibold text-primary mb-3">
          Personalize seu {productName}
        </h3>
        <p className="text-sm text-muted">
          Adicione um nome especial ao seu laço e escolha o acabamento.
        </p>
      </div>

      {error && (
        <div
          role="alert"
          className="rounded-xl border border-primary/40 bg-primary/10 p-3 text-sm text-primary"
        >
          {error}
        </div>
      )}

      <FormField
        label="Digite o nome para personalizar"
        name="personalization_name"
        type="text"
        placeholder="Ex: Maria, João, Amor..."
        value={personalizeName}
        onChange={(e) => handleNameChange(e.target.value)}
        maxLength={30}
      />

      {personalizeName.trim() && (
        <CustomizationSelector
          title="Acabamento"
          icon={() => <span className="text-xs">✨</span>}
          options={[
            { id: 'Rosé', label: 'Rosé' },
            { id: 'Dourado', label: 'Dourado' },
          ]}
          selected={personalizationFinish}
          onChange={handleFinishChange}
        />
      )}

      {personalizeName.trim() && personalizationFinish && (
        <div className="rounded-xl bg-background/40 border border-border p-3">
          <p className="text-sm text-ink">
            <strong>Sua personalização:</strong><br />
            Laço com nome "{personalizeName}" em acabamento {personalizationFinish}
          </p>
        </div>
      )}
    </div>
  );
}
