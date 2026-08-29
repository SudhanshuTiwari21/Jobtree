/** @deprecated Use @/lib/i18n/legal instead */
export type { LegalSection } from "@/lib/i18n/legal";
export { termsCopy, privacyCopy, refundCopy } from "@/lib/i18n/legal";

import type { Lang } from "@/lib/i18n/language";
import { privacyCopy, refundCopy, termsCopy } from "@/lib/i18n/legal";

export const termsSections = termsCopy.en.sections;
export const privacySections = privacyCopy.en.sections;
export const refundSections = refundCopy.en.sections;

export function getTermsSections(lang: Lang) {
  return termsCopy[lang].sections;
}

export function getPrivacySections(lang: Lang) {
  return privacyCopy[lang].sections;
}

export function getRefundSections(lang: Lang) {
  return refundCopy[lang].sections;
}
