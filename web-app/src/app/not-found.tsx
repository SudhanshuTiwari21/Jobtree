import Link from "next/link";
import { Inner, PageEyebrow, PageShell, SurfaceCard } from "@/components/PageShell";

export default function NotFound() {
  return (
    <PageShell>
      <Inner className="py-20">
        <SurfaceCard>
          <PageEyebrow>404</PageEyebrow>
          <h1 className="mt-5 text-3xl font-bold text-ink">Page not found</h1>
          <p className="mt-3 text-slate-600">That link does not exist on the Jobtree website.</p>
          <Link
            href="/"
            className="mt-6 inline-flex rounded-2xl bg-brand px-5 py-3 text-sm font-semibold text-white hover:bg-brand-deep"
          >
            Back to home
          </Link>
        </SurfaceCard>
      </Inner>
    </PageShell>
  );
}
