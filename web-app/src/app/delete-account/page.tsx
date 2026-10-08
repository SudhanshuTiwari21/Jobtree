import type { Metadata } from "next";
import { DeleteAccountContent } from "@/components/content/DeleteAccountContent";

export const metadata: Metadata = {
  title: "Delete account",
  description:
    "Request deletion of your Jobtree account and associated personal data.",
  alternates: {
    canonical: "/delete-account",
  },
};

export default function DeleteAccountPage() {
  return <DeleteAccountContent />;
}
