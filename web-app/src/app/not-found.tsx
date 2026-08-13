import Link from "next/link";
import { PageEyebrow, PageShell, SurfaceCard } from "@/components/PageShell";

export default function NotFound() {
  return (
    <PageShell>
      <SurfaceCard>
        <PageEyebrow>404</PageEyebrow>
        <h1 className="mt-5 text-3xl font-bold text-slate-900">Page not found</h1>
        <p className="mt-3 text-slate-600">That link does not exist on the Jobtree website.</p>
        <Link
          href="/"
          className="mt-6 inline-flex rounded-xl bg-[#3D3D7B] px-5 py-3 text-sm font-semibold text-white hover:bg-[#333366]"
        >
          Back to home
        </Link>
      </SurfaceCard>
    </PageShell>
  );
}
