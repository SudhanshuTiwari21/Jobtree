"use client";

import { useLanguage } from "./LanguageProvider";

export function LanguageSwitch() {
  const { lang, setLang } = useLanguage();

  return (
    <div
      className="inline-flex items-center rounded-full border border-[#E8ECF4] bg-[#F7F8FC] p-0.5"
      role="group"
      aria-label="Language"
    >
      <button
        type="button"
        onClick={() => setLang("hi")}
        aria-pressed={lang === "hi"}
        title="हिंदी"
        className={`flex h-8 min-w-8 items-center justify-center rounded-full px-2 text-sm font-bold transition ${
          lang === "hi" ? "bg-brand text-white shadow-sm" : "text-slate-600 hover:text-brand"
        }`}
      >
        अ
      </button>
      <button
        type="button"
        onClick={() => setLang("en")}
        aria-pressed={lang === "en"}
        title="English"
        className={`flex h-8 min-w-8 items-center justify-center rounded-full px-2 text-sm font-bold transition ${
          lang === "en" ? "bg-brand text-white shadow-sm" : "text-slate-600 hover:text-brand"
        }`}
      >
        A
      </button>
    </div>
  );
}
