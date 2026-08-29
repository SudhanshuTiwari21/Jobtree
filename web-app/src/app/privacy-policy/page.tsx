import type { Metadata } from "next";
import { LegalContent } from "@/components/content/LegalContent";

export const metadata: Metadata = {
  title: "Privacy Policy",
  description: "How Jobtree collects, uses, and protects personal information.",
};

export default function PrivacyPolicyPage() {
  return <LegalContent kind="privacy" />;
}
