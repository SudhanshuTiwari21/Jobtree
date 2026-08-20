import Image from "next/image";
import Link from "next/link";

/**
 * Same lockup as the Flutter app (JobtreeSplashLogo):
 * purple split-tree icon with TM + Jobtree wordmark.
 */
export function BrandMark({
  compact = false,
  tone = "dark",
}: {
  compact?: boolean;
  /** `light` = logo on dark surfaces (white badge). `dark` = logo on white header. */
  tone?: "dark" | "light";
}) {
  const iconW = compact ? 28 : 34;
  const iconH = Math.round((iconW * 73) / 82);
  const textW = compact ? 96 : 118;
  const textH = Math.round((textW * 35) / 162);
  const onDark = tone === "light";

  const mark = (
    <>
      <Image src="/logo_tm_icon.svg" alt="" width={iconW} height={iconH} priority />
      <Image src="/logo_tm_text.svg" alt="Jobtree" width={textW} height={textH} priority />
    </>
  );

  return (
    <Link href="/" className="inline-flex items-center" aria-label="Jobtree home">
      {onDark ? (
        <span className="inline-flex items-center gap-2.5 rounded-2xl bg-white px-2.5 py-2 shadow-sm ring-1 ring-white/20">
          {mark}
        </span>
      ) : (
        <span className="inline-flex items-center gap-2.5">{mark}</span>
      )}
    </Link>
  );
}
