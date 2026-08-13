import Image from "next/image";
import Link from "next/link";

export function BrandMark({
  compact = false,
  tone = "dark",
}: {
  compact?: boolean;
  tone?: "dark" | "light";
}) {
  const light = tone === "light";
  return (
    <Link href="/" className="flex items-center gap-2.5" aria-label="Jobtree home">
      <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-brand shadow-sm ring-1 ring-white/10">
        <Image src="/logo_icon.svg" alt="" width={24} height={26} priority />
      </span>
      {!compact && (
        <span className={`text-[1.15rem] font-bold tracking-tight ${light ? "text-white" : "text-ink"}`}>
          Jobtree
        </span>
      )}
    </Link>
  );
}
