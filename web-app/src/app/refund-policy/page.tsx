import type { Metadata } from "next";
import { LegalArticle } from "@/components/LegalArticle";
import { PageShell } from "@/components/PageShell";
import { refundSections } from "@/lib/legal";

export const metadata: Metadata = {
  title: "Refund Policy",
  description: "Jobtree refund and payment policy for paid features.",
};

export default function RefundPolicyPage() {
  return (
    <PageShell>
      <LegalArticle
        eyebrow="Legal"
        title="Refund Policy"
        subtitle="How payments and refunds work on Jobtree"
        sections={refundSections}
      />
    </PageShell>
  );
}
