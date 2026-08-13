export function PageShell({ children }: { children: React.ReactNode }) {
  return (
    <main className="relative overflow-hidden px-4 py-10 md:py-14">
      <div className="pointer-events-none absolute -top-32 left-1/2 h-80 w-80 -translate-x-1/2 rounded-full bg-[#7a7ac6]/20 blur-3xl" />
      <div className="pointer-events-none absolute -right-20 top-1/3 h-64 w-64 rounded-full bg-[#3D3D7B]/20 blur-3xl" />
      <div className="relative z-10 mx-auto w-full max-w-5xl">{children}</div>
    </main>
  );
}

export function SurfaceCard({
  children,
  className = "",
}: {
  children: React.ReactNode;
  className?: string;
}) {
  return (
    <section
      className={`rounded-3xl border border-slate-200 bg-white/90 p-7 shadow-xl backdrop-blur md:p-10 ${className}`}
    >
      {children}
    </section>
  );
}

export function PageEyebrow({ children }: { children: React.ReactNode }) {
  return (
    <div className="inline-flex rounded-full border border-[#3D3D7B]/20 bg-[#3D3D7B]/5 px-4 py-2 text-xs font-semibold tracking-wide text-[#3D3D7B]">
      {children}
    </div>
  );
}
