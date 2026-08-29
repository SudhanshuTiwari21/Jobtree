import type { Metadata } from "next";
import { ServicesContent } from "@/components/content/ServicesContent";

export const metadata: Metadata = {
  title: "Services",
  description:
    "Jobtree services for job owners and job seekers across salons, wellness spas, and beauty clinics.",
};

export default function ServicesPage() {
  return <ServicesContent />;
}
