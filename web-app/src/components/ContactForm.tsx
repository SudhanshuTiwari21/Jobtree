"use client";

import { FormEvent, useEffect, useState } from "react";
import { useLanguage } from "./LanguageProvider";
import { contactCopy } from "@/lib/i18n/contact";
import { site } from "@/lib/site";

export function ContactForm() {
  const { lang } = useLanguage();
  const form = contactCopy[lang].form;

  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [topic, setTopic] = useState(form.topics[0]);
  const [message, setMessage] = useState("");

  useEffect(() => {
    setTopic(contactCopy[lang].form.topics[0]);
  }, [lang]);

  function onSubmit(e: FormEvent) {
    e.preventDefault();
    const subject = encodeURIComponent(`${form.subjectPrefix} ${topic} - ${name || form.visitor}`);
    const body = encodeURIComponent(
      `${form.name}: ${name}\n${form.email}: ${email}\n${form.topic}: ${topic}\n\n${message}`,
    );
    window.location.href = `mailto:${site.email}?subject=${subject}&body=${body}`;
  }

  return (
    <form onSubmit={onSubmit} className="space-y-4">
      <div className="grid gap-4 sm:grid-cols-2">
        <label className="block text-sm font-medium text-slate-700">
          {form.name}
          <input
            required
            value={name}
            onChange={(e) => setName(e.target.value)}
            className="mt-1 w-full rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-slate-900 outline-none ring-[#3D3D7B] focus:ring-2"
          />
        </label>
        <label className="block text-sm font-medium text-slate-700">
          {form.email}
          <input
            required
            type="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            className="mt-1 w-full rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-slate-900 outline-none ring-[#3D3D7B] focus:ring-2"
          />
        </label>
      </div>
      <label className="block text-sm font-medium text-slate-700">
        {form.topic}
        <select
          value={topic}
          onChange={(e) => setTopic(e.target.value)}
          className="mt-1 w-full rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-slate-900 outline-none ring-[#3D3D7B] focus:ring-2"
        >
          {form.topics.map((t) => (
            <option key={t}>{t}</option>
          ))}
        </select>
      </label>
      <label className="block text-sm font-medium text-slate-700">
        {form.message}
        <textarea
          required
          rows={5}
          value={message}
          onChange={(e) => setMessage(e.target.value)}
          className="mt-1 w-full rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-slate-900 outline-none ring-[#3D3D7B] focus:ring-2"
        />
      </label>
      <button
        type="submit"
        className="btn-shine relative overflow-hidden rounded-2xl bg-brand px-5 py-3 text-sm font-semibold text-white transition hover:-translate-y-0.5 hover:bg-brand-deep hover:shadow-lift"
      >
        {form.submit}
      </button>
      <p className="text-xs text-slate-500">
        {form.footnote} {site.email}.
      </p>
    </form>
  );
}
