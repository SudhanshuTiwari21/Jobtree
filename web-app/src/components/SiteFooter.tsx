import Link from "next/link";
import { BrandMark } from "./BrandMark";
import { DownloadButton } from "./DownloadButton";
import { legalNav, nav, site } from "@/lib/site";

export function SiteFooter() {
  return (
    <footer className="bg-brand-deep text-white">
      <div className="mx-auto grid w-full max-w-site gap-10 px-5 py-14 sm:grid-cols-2 lg:grid-cols-12">
        <div className="lg:col-span-5">
          <BrandMark tone="light" />
          <p className="mt-4 max-w-sm text-sm leading-7 text-white/65">{site.tagline}</p>
          <div className="mt-6">
            <DownloadButton variant="light" />
          </div>
        </div>

        <div className="lg:col-span-2">
          <p className="text-[11px] font-semibold uppercase tracking-[0.16em] text-white/45">Company</p>
          <ul className="mt-4 space-y-2.5">
            {nav.map((item) => (
              <li key={item.href}>
                <Link href={item.href} className="text-sm text-white/70 transition hover:text-white">
                  {item.label}
                </Link>
              </li>
            ))}
          </ul>
        </div>

        <div className="lg:col-span-2">
          <p className="text-[11px] font-semibold uppercase tracking-[0.16em] text-white/45">Legal</p>
          <ul className="mt-4 space-y-2.5">
            {legalNav.map((item) => (
              <li key={item.href}>
                <Link href={item.href} className="text-sm text-white/70 transition hover:text-white">
                  {item.label}
                </Link>
              </li>
            ))}
          </ul>
        </div>

        <div className="lg:col-span-3">
          <p className="text-[11px] font-semibold uppercase tracking-[0.16em] text-white/45">Contact</p>
          <ul className="mt-4 space-y-2.5 text-sm text-white/70">
            <li>
              <a href={`mailto:${site.email}`} className="hover:text-white">
                {site.email}
              </a>
            </li>
            <li>
              <a href={`tel:${site.phoneTel}`} className="hover:text-white">
                {site.phoneDisplay}
              </a>
            </li>
            <li>
              <a href={`https://wa.me/${site.whatsappDigits}`} target="_blank" rel="noreferrer" className="hover:text-white">
                WhatsApp
              </a>
            </li>
          </ul>
        </div>
      </div>

      <div className="border-t border-white/10">
        <div className="mx-auto flex w-full max-w-site flex-col gap-2 px-5 py-5 text-xs text-white/40 sm:flex-row sm:items-center sm:justify-between">
          <p>© {new Date().getFullYear()} {site.legalName}</p>
          <p>Salon hiring, built for India.</p>
        </div>
      </div>
    </footer>
  );
}
