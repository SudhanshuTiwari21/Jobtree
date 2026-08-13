import type { Metadata } from "next";
import { LegalArticle } from "@/components/LegalArticle";
import { PageShell } from "@/components/PageShell";
import { termsSections } from "@/lib/legal";
import { site } from "@/lib/site";

export const metadata: Metadata = {
  title: "Terms of Service",
  description: "Jobtree Terms and Conditions for the mobile app and website.",
};

export default function TermsPage() {
  return (
    <PageShell>
      <LegalArticle
        eyebrow="Legal"
        title="Terms and Conditions"
        subtitle={`Owned and operated by ${site.legalName}`}
        sections={termsSections}
      />
    </PageShell>
  );
}
