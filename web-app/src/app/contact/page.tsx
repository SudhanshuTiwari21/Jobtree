import type { Metadata } from "next";
import { ContactContent } from "@/components/content/ContactContent";

export const metadata: Metadata = {
  title: "Contact",
  description: "Contact Jobtree support by email, phone, or WhatsApp.",
};

export default function ContactPage() {
  return <ContactContent />;
}
