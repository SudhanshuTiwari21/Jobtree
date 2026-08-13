import type { Metadata } from "next";
import { LegalArticle } from "@/components/LegalArticle";
import { refundSections } from "@/lib/legal";

export const metadata: Metadata = {
  title: "Refund Policy",
  description: "Jobtree refund and payment policy for paid features.",
};

export default function RefundPolicyPage() {
  return (
    <LegalArticle
      eyebrow="Legal"
      title="Refund Policy"
      subtitle="How payments and refunds work on Jobtree"
      sections={refundSections}
    />
  );
}
