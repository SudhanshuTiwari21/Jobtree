import Image from "next/image";
import Link from "next/link";

export function BrandMark({ compact = false }: { compact?: boolean }) {
  return (
    <Link href="/" className="flex items-center gap-2.5" aria-label="Jobtree home">
      <span className="flex h-11 w-11 shrink-0 items-center justify-center rounded-2xl bg-[#3D3D7B] shadow-sm">
        <Image src="/logo_icon.svg" alt="" width={26} height={28} priority />
      </span>
      {!compact && (
        <span className="text-lg font-bold tracking-tight text-slate-900">Jobtree</span>
      )}
    </Link>
  );
}
