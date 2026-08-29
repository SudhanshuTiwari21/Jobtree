"use client";

import { LegalArticle } from "@/components/LegalArticle";
import { useLanguage } from "@/components/LanguageProvider";
import { commonLabels } from "@/lib/i18n/common";
import { privacyCopy, refundCopy, termsCopy } from "@/lib/i18n/legal";
import { hiFont } from "@/lib/i18n/utils";

type LegalKind = "terms" | "privacy" | "refund";

const copyMap = {
  terms: termsCopy,
  privacy: privacyCopy,
  refund: refundCopy,
};

export function LegalContent({ kind }: { kind: LegalKind }) {
  const { lang } = useLanguage();
  const page = copyMap[kind][lang];
  const common = commonLabels[lang];

  return (
    <div className={hiFont(lang)}>
      <LegalArticle
        eyebrow={common.legalEyebrow}
        title={page.title}
        subtitle={page.subtitle}
        sections={page.sections}
      />
    </div>
  );
}
