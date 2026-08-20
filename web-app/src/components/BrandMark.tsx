import Image from "next/image";
import Link from "next/link";

export function BrandMark({
  compact = false,
  tone = "dark",
}: {
  compact?: boolean;
  tone?: "dark" | "light";
}) {
  const isLight = tone === "light";

  return (
    <Link href="/" className="flex items-center gap-2.5" aria-label="Jobtree home">
      <span
        className={`inline-flex items-center rounded-xl bg-white px-2.5 py-2 shadow-sm ${
          isLight ? "ring-1 ring-white/20" : "ring-1 ring-slate-200"
        }`}
      >
        <Image
          src="/logo_primary.svg"
          alt="Jobtree"
          width={compact ? 112 : 132}
          height={compact ? 24 : 28}
          priority
        />
      </span>
    </Link>
  );
}
