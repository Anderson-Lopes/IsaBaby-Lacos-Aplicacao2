interface ToggleProps {
  id?: string;
  label: string;
  checked: boolean;
  onChange: (checked: boolean) => void;
  disabled?: boolean;
  description?: string;
}

export function Toggle({ id, label, checked, onChange, disabled = false, description }: ToggleProps) {
  return (
    <div className="flex items-start gap-3">
      <button
        id={id}
        role="switch"
        type="button"
        aria-checked={checked}
        disabled={disabled}
        onClick={() => onChange(!checked)}
        className={`relative inline-flex h-6 w-11 shrink-0 rounded-full border-2 transition-colors ${
          checked
            ? 'border-primary bg-primary/20'
            : 'border-border bg-surface'
        } ${disabled ? 'opacity-40 cursor-not-allowed' : 'cursor-pointer hover:border-primary/50'}`}
      >
        <span
          aria-hidden="true"
          className={`pointer-events-none inline-block h-5 w-5 transform rounded-full bg-primary shadow-sm transition-transform ${
            checked ? 'translate-x-5' : 'translate-x-0'
          }`}
        />
      </button>
      <div className="flex flex-col gap-0.5">
        <label htmlFor={id} className={`text-sm font-medium ${disabled ? 'text-muted' : 'text-ink'}`}>
          {label}
        </label>
        {description && <p className="text-xs text-muted">{description}</p>}
      </div>
    </div>
  );
}
