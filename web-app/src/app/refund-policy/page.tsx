import type { Metadata } from "next";
import { LegalContent } from "@/components/content/LegalContent";

export const metadata: Metadata = {
  title: "Refund Policy",
  description: "Jobtree refund and payment policy for paid features.",
};

export default function RefundPolicyPage() {
  return <LegalContent kind="refund" />;
}
