export function PhoneMock() {
  return (
    <div className="relative mx-auto w-[280px] sm:w-[300px]">
      <div className="absolute -inset-8 rounded-[3rem] bg-gold/20 blur-3xl" />
      <div className="relative overflow-hidden rounded-[2.4rem] border-[8px] border-[#0F1220] bg-[#F7F8FC] shadow-phone">
        <div className="absolute left-1/2 top-2 z-10 h-5 w-24 -translate-x-1/2 rounded-full bg-[#0F1220]" />
        <div className="bg-brand px-5 pb-5 pt-8 text-white">
          <p className="text-[10px] font-semibold uppercase tracking-[0.18em] text-white/60">Jobtree</p>
          <p className="mt-1 text-lg font-semibold">Find salon work</p>
          <div className="mt-3 rounded-xl bg-white/15 px-3 py-2 text-xs text-white/80">Search roles, city, shift</div>
        </div>
        <div className="space-y-3 px-3 py-4">
          <JobRow role="Hair Stylist" city="Bengaluru · Full time" pay="₹18–25k" />
          <JobRow role="Beauty Therapist" city="Pune · Morning shift" pay="₹15–22k" />
          <JobRow role="Salon Manager" city="Delhi · Experienced" pay="₹30–40k" />
        </div>
        <div className="flex justify-around border-t border-slate-200 bg-white px-2 py-3 text-[10px] font-semibold text-slate-400">
          <span className="text-brand">Jobs</span>
          <span>Apply</span>
          <span>Chat</span>
          <span>Profile</span>
        </div>
      </div>
    </div>
  );
}

function JobRow({ role, city, pay }: { role: string; city: string; pay: string }) {
  return (
    <div className="rounded-2xl border border-[#E8ECF4] bg-white p-3 shadow-sm">
      <div className="flex items-start justify-between gap-2">
        <div>
          <p className="text-sm font-semibold text-ink">{role}</p>
          <p className="mt-0.5 text-[11px] text-slate-500">{city}</p>
        </div>
        <span className="rounded-full bg-gold-soft px-2 py-0.5 text-[10px] font-bold text-[#8A5A00]">{pay}</span>
      </div>
    </div>
  );
}
