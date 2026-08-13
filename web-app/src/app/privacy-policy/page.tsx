import type { Metadata } from "next";
import { LegalArticle } from "@/components/LegalArticle";
import { privacySections } from "@/lib/legal";
import { site } from "@/lib/site";

export const metadata: Metadata = {
  title: "Privacy Policy",
  description: "How Jobtree collects, uses, and protects personal information.",
};

export default function PrivacyPolicyPage() {
  return (
    <LegalArticle
      eyebrow="Legal"
      title="Privacy Policy"
      subtitle={`Effective Date: ${site.privacyEffective}`}
      sections={privacySections}
    />
  );
}
