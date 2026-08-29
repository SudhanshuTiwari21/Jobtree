import type { Metadata } from "next";
import { AboutContent } from "@/components/content/AboutContent";

export const metadata: Metadata = {
  title: "About",
  description:
    "About Jobtree Technologies Private Limited — hiring platform for salons, wellness spas, and beauty clinics.",
};

export default function AboutPage() {
  return <AboutContent />;
}
