import type { Metadata } from "next";
import { LegalContent } from "@/components/content/LegalContent";

export const metadata: Metadata = {
  title: "Terms of Service",
  description: "Jobtree Terms and Conditions for the mobile app and website.",
};

export default function TermsPage() {
  return <LegalContent kind="terms" />;
}
