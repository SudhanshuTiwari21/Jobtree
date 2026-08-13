type Props = {
  variant?: "light" | "dark";
  className?: string;
};

export function DownloadButton({ variant = "dark", className = "" }: Props) {
  const isLight = variant === "light";

  return (
    <span className={`inline-flex flex-col items-start gap-2 ${className}`}>
      <button
        type="button"
        disabled
        aria-disabled="true"
        title="Google Play download coming soon"
        className={`relative inline-flex cursor-not-allowed items-center gap-3 rounded-2xl px-4 py-2.5 opacity-95 ring-1 ${
          isLight
            ? "bg-white text-ink ring-white/20"
            : "bg-ink text-white ring-ink/10"
        }`}
      >
        <PlayStoreIcon />
        <span className="text-left leading-none">
          <span className={`block text-[10px] font-medium tracking-wide ${isLight ? "text-slate-500" : "text-white/70"}`}>
            GET IT ON
          </span>
          <span className="mt-1 block text-[17px] font-semibold tracking-tight">Google Play</span>
        </span>
        <span className="absolute -right-2 -top-2 rounded-full bg-gold px-2 py-0.5 text-[10px] font-bold uppercase tracking-wide text-ink shadow-sm">
          Coming soon
        </span>
      </button>
    </span>
  );
}

function PlayStoreIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-8 w-8 shrink-0" aria-hidden>
      <path fill="#EA4335" d="M3.2 2.3 13.4 12 3.2 21.7c-.4-.2-.7-.6-.7-1.1V3.4c0-.5.3-.9.7-1.1z" />
      <path fill="#FBBC04" d="m16.3 9.2-2.9 2.8 2.9 2.8 4.1-2.3c.8-.5.8-1.6 0-2.1l-4.1-1.2z" />
      <path fill="#4285F4" d="M3.2 21.7 13.4 12l2.9 2.8-13.1 6.9z" />
      <path fill="#34A853" d="M16.3 9.2 3.2 2.3l13.1 6.9z" />
    </svg>
  );
}
