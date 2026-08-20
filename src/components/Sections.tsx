import type { ReactNode } from "react";
import { useReveal, useCountUp } from "../hooks/useReveal";

/* ---------------------------------------------------------------- */
function Reveal({
  children,
  delay = 0,
  className = "",
}: {
  children: ReactNode;
  delay?: number;
  className?: string;
}) {
  const { ref, on } = useReveal<HTMLDivElement>();
  return (
    <div ref={ref} className={`rv ${on ? "on" : ""} ${className}`} style={{ transitionDelay: `${delay}ms` }}>
      {children}
    </div>
  );
}

function SectionHead({
  index,
  kicker,
  title,
  intro,
}: {
  index: string;
  kicker: string;
  title: string;
  intro?: string;
}) {
  const { ref, on } = useReveal<HTMLDivElement>();
  return (
    <div ref={ref} className={`rv ${on ? "on" : ""}`}>
      <p className="flex items-center gap-3 font-mono text-[11px] tracking-[0.24em] text-pine">
        <span className="inline-block h-[2px] w-8 bg-pine" />
        {index} — {kicker}
      </p>
      <h2 className="mt-3 font-display text-4xl font-bold tracking-tight text-ink md:text-5xl">
        <span className={`mask-line ${on ? "on" : ""}`}>
          <span>{title}</span>
        </span>
      </h2>
      {intro && <p className="mt-4 max-w-[62ch] text-[15px] leading-relaxed text-ink2">{intro}</p>}
    </div>
  );
}

/* ---------------------------------------------------------------- */
function Stat({ v, prefix = "", suffix = "", label, sub }: { v: number; prefix?: string; suffix?: string; label: string; sub: string }) {
  const { ref, val } = useCountUp(v);
  return (
    <div className="group border-l-2 border-ink/15 pl-5 transition-colors duration-300 hover:border-pine">
      <p className="font-display text-5xl font-bold tracking-tight text-ink transition-colors group-hover:text-pine md:text-6xl">
        {prefix}
        <span ref={ref}>{val.toLocaleString("sv-SE")}</span>
        <span className="text-2xl font-medium text-ink/50 md:text-3xl">{suffix}</span>
      </p>
      <p className="mt-2 text-sm font-semibold text-ink">{label}</p>
      <p className="font-mono text-[11px] text-ink/55">{sub}</p>
    </div>
  );
}

function DataStrip() {
  return (
    <section id="data" className="mx-auto max-w-7xl px-4 py-20 md:px-8 md:py-28">
      <div className="grid gap-10 md:grid-cols-4 md:gap-8">
        <Stat v={24500} suffix=" m²" label="BR-area (BTA)" sub="BOSTÄDER · KULTUR · KONTOR · SALUHALL" />
        <Stat v={8} label="Våningsplan + 2 källarplan" sub="PUBLIK BAS + BOSTADSTORN" />
        <Stat v={38} prefix="−" suffix=" %" label="CO₂e mot BBR-krav" sub="LIVSCYKELBERÄKNING ENL. EN 15978" />
        <Stat v={4200} suffix=" m²" label="Gröna tak & publik yta" sub="REGNVATTENBUFFERT 180 M³" />
      </div>
    </section>
  );
}

/* ---------------------------------------------------------------- */
const SERVICES = [
  {
    n: "01",
    t: "Planering & samhällsutveckling",
    d: "Detaljplaner, förstudier och offentliga rumsplanering för kommuner (GAD), regionala myndigheter och privata exploatörer — från första skiss till vinnande anbud.",
    tags: ["FEED", "DETALJPLAN", "GIS", "SAMRÅD"],
  },
  {
    n: "02",
    t: "Projektering & BIM-samordning",
    d: "Revisionskontrollerad Revit-modellering LOD 100–400, jordbävningssäkert konstruerande enligt NEC-SE-DS och energi- och miljöcertifiering BREEAM/EDGE.",
    tags: ["REVIT", "LOD 400", "NEC-SE-DS", "CLASH-DETECTION"],
  },
  {
    n: "03",
    t: "Upphandling & entreprenadledning",
    d: "Anbudsstöd enligt ecuadoriansk offentlig upphandling (SERCOP) och FIDIC-villkor, byggledning, QA/QC-program och arbetsmiljösamordning.",
    tags: ["SERCOP", "FIDIC", "QA/QC", "BAS-U"],
  },
  {
    n: "04",
    t: "Drift & förvaltning",
    d: "Överlämning av digital tvilling, underhållsprogram, energimätning med IoT-givare och kapacitetsuppbyggnad hos lokala driftpartner.",
    tags: ["DIGITAL TVILLING", "FM", "ENERGI"],
  },
];

function Services() {
  return (
    <section id="uppdrag" className="border-t hairline">
      <div className="mx-auto grid max-w-7xl gap-12 px-4 py-20 md:grid-cols-[minmax(0,5fr)_minmax(0,7fr)] md:px-8 md:py-28">
        <div className="md:sticky md:top-28 md:self-start">
          <SectionHead
            index="01"
            kicker="UPPDRAG"
            title="Från skiss till överlämnad handling."
            intro="GreenBridge arbetar över hela leveranskedjan. Svensk projekteringsdisciplin med lokal förankring i Ecuador — vi tar ansvar från samhällsdialog till besiktning och drift."
          />
          <Reveal delay={150}>
            <div className="blueprint-corners mt-8 border border-ink/15 bg-paper2/60 p-5">
              <p className="font-mono text-[11px] tracking-[0.2em] text-pine">PÅGÅENDE MODELL</p>
              <p className="mt-2 font-display text-xl font-semibold text-ink">EB-2049 · Kv. Chasqui</p>
              <p className="mt-1 text-sm leading-relaxed text-ink2">
                Systemhandling pågår — strukturrevision Z5 slutförd, fasadsystem i lokal eukalyptus 78&nbsp;% färdigprojekterad.
              </p>
            </div>
          </Reveal>
        </div>
        <div>
          {SERVICES.map((s, i) => (
            <Reveal key={s.n} delay={i * 90}>
              <article className="group relative border-t border-ink/15 py-7 transition-all duration-300 hover:bg-[rgba(30,70,52,0.045)] md:px-4">
                <div className="flex items-start gap-5">
                  <span className="pt-1 font-mono text-sm text-moss transition-colors group-hover:text-pine">{s.n}</span>
                  <div className="flex-1">
                    <h3 className="flex items-center justify-between font-display text-2xl font-semibold tracking-tight text-ink md:text-[27px]">
                      {s.t}
                      <svg
                        width="26"
                        height="26"
                        viewBox="0 0 26 26"
                        fill="none"
                        className="shrink-0 -translate-x-2 opacity-0 transition-all duration-300 group-hover:translate-x-0 group-hover:opacity-100"
                      >
                        <path d="M4 13h16m0 0l-6-6m6 6l-6 6" stroke="#1E4634" strokeWidth="1.8" />
                      </svg>
                    </h3>
                    <p className="mt-2 max-w-[58ch] text-[14.5px] leading-relaxed text-ink2">{s.d}</p>
                    <div className="mt-3 flex flex-wrap gap-1.5">
                      {s.tags.map((t) => (
                        <span key={t} className="border border-ink/20 px-2 py-[2px] font-mono text-[10px] tracking-widest text-ink/60">
                          {t}
                        </span>
                      ))}
                    </div>
                  </div>
                </div>
                <span className="absolute inset-x-0 bottom-0 h-[2px] origin-left scale-x-0 bg-pine transition-transform duration-500 group-hover:scale-x-100" />
              </article>
            </Reveal>
          ))}
          <Reveal delay={120}>
            <p className="mt-6 border-t border-ink/15 pt-5 font-mono text-[11px] tracking-wider text-ink/50">
              05 — ÖVRIGT: OMRÅDE 02/03: {`{`} 01, 02, 03, 04 {`}`} · RAMAVTAL RAM-2026
            </p>
          </Reveal>
        </div>
      </div>
    </section>
  );
}

/* ---------------------------------------------------------------- */
const PHASES = [
  { p: "Förstudie", lod: "LOD 100", d: "Volymstudie, solanalys, dialog med myndigheter (ARCOM, DMQ)." },
  { p: "Program", lod: "LOD 200", d: "Systemprinciper, funktionsprogram, budgetkalkyl." },
  { p: "Systemhandling", lod: "LOD 300", d: "Bärande stomme, jordbävningsdetaljer, MEP-samordning." },
  { p: "Produktion", lod: "LOD 400", d: "Produktionsritningar, prefab, upphandling via SERCOP." },
  { p: "Överlämning", lod: "LOD 500", d: "As-built digital tvilling, driftplan, garantiuppföljning." },
];

function Method() {
  return (
    <section id="metod" className="border-t hairline bg-ink text-paper">
      <div className="mx-auto max-w-7xl px-4 py-20 md:px-8 md:py-28">
        <div className="rv-wrap">
          <SectionHeadDark />
        </div>
        <div className="relative mt-14">
          <div className="absolute left-[9px] top-2 h-[calc(100%-16px)] w-[2px] bg-paper/15 md:left-0 md:top-[9px] md:h-[2px] md:w-full" />
          <div className="grid gap-10 md:grid-cols-5 md:gap-6">
            {PHASES.map((ph, i) => (
              <Reveal key={ph.p} delay={i * 110}>
                <div className="group relative pl-8 md:pl-0 md:pt-8">
                  <span className="absolute left-0 top-1 flex h-5 w-5 items-center justify-center bg-ink md:left-0 md:top-0">
                    <span className="h-[11px] w-[11px] rotate-45 border-2 border-fern bg-ink transition-all duration-300 group-hover:scale-125 group-hover:bg-fern" />
                  </span>
                  <p className="font-mono text-[10px] tracking-[0.22em] text-fern">{ph.lod}</p>
                  <h3 className="mt-1.5 font-display text-xl font-semibold tracking-tight text-paper">{ph.p}</h3>
                  <p className="mt-2 text-[13.5px] leading-relaxed text-paper/65">{ph.d}</p>
                  <p className="mt-3 font-mono text-[10px] text-paper/35">FASE {i + 1}/5</p>
                </div>
              </Reveal>
            ))}
          </div>
        </div>
        <Reveal delay={200}>
          <p className="mt-16 border-t border-paper/15 pt-5 font-mono text-[11px] tracking-wider text-paper/45">
            BIM-EXECUTION-PLAN ENL. SS-EN 17412 · KOLLABORATION I REVIT CLOUD + IFC 4.3 · MODELLGRANSKNING VARJE SPRINT
          </p>
        </Reveal>
      </div>
    </section>
  );
}

function SectionHeadDark() {
  const { ref, on } = useReveal<HTMLDivElement>();
  return (
    <div ref={ref} className={`rv ${on ? "on" : ""}`}>
      <p className="flex items-center gap-3 font-mono text-[11px] tracking-[0.24em] text-fern">
        <span className="inline-block h-[2px] w-8 bg-fern" />
        02 — METOD
      </p>
      <h2 className="mt-3 font-display text-4xl font-bold tracking-tight text-paper md:text-5xl">
        <span className={`mask-line ${on ? "on" : ""}`}>
          <span>En modell genom alla skeden.</span>
        </span>
      </h2>
      <p className="mt-4 max-w-[60ch] text-[15px] leading-relaxed text-paper/70">
        Samma Revit-modell bär projektet från första volymstudien till förvaltningsbar digital tvilling — full spårbarhet i varje
        skede, inga informationsförluster vid överlämning.
      </p>
    </div>
  );
}

/* ---------------------------------------------------------------- */
const MATERIALS = [
  {
    name: "Lokal eukalyptus",
    spec: "LIMTRÄ · FSC · λ 0,13 W/mK",
    note: "Fasadbågar & brise-soleil",
    bg: "#B4885E",
    kind: "wood",
  },
  {
    name: "Ecuadorianskt tegel",
    spec: "HANDSLAGET · 30 % RETUR",
    note: "Socklar & skorstenspartier",
    bg: "#A65B47",
    kind: "brick",
  },
  {
    name: "Lågklinkerbetong",
    spec: "C30/37 · 45 % FLYGASKA",
    note: "Stomme & bjälklag, Z5-duktil",
    bg: "#C9C5BB",
    kind: "concrete",
  },
  {
    name: "Naturfiberisolering",
    spec: "HAMPA/ULL · R 3,5 M²K/W",
    note: "Väggar & gröna taks uppbyggnad",
    bg: "#D8CFA8",
    kind: "fiber",
  },
];

function SwatchPattern({ kind }: { kind: string }) {
  if (kind === "wood")
    return (
      <svg className="h-full w-full" aria-hidden>
        <rect width="100%" height="100%" fill="#B4885E" />
        {[14, 30, 47, 63, 80, 96, 113, 128, 145].map((y, i) => (
          <path
            key={i}
            d={`M0 ${y} q 40 ${i % 2 ? 7 : -7}, 80 0 t 80 0 t 80 0`}
            stroke="#8F6A45"
            strokeWidth={i % 3 === 0 ? 2.4 : 1.1}
            fill="none"
            opacity="0.75"
          />
        ))}
        <ellipse cx="118" cy="72" rx="7" ry="12" fill="#8F6A45" opacity="0.5" />
      </svg>
    );
  if (kind === "brick")
    return (
      <svg className="h-full w-full" aria-hidden>
        <rect width="100%" height="100%" fill="#A65B47" />
        {[0, 1, 2, 3, 4, 5].map((r) => (
          <g key={r}>
            {[0, 1, 2, 3, 4].map((c) => (
              <rect
                key={c}
                x={c * 40 + (r % 2 ? -20 : 0) + 2}
                y={r * 26 + 2}
                width="36"
                height="22"
                fill={(r + c) % 3 === 0 ? "#B26A55" : (r + c) % 3 === 1 ? "#9E5542" : "#AA6049"}
              />
            ))}
          </g>
        ))}
      </svg>
    );
  if (kind === "fiber")
    return (
      <svg className="h-full w-full" aria-hidden>
        <rect width="100%" height="100%" fill="#D8CFA8" />
        {Array.from({ length: 14 }, (_, i) => (
          <path key={i} d={`M ${i * 16 - 10} 160 L ${i * 16 + 50} 0`} stroke="#B7AC7C" strokeWidth="3" opacity="0.7" />
        ))}
        {Array.from({ length: 14 }, (_, i) => (
          <path key={`b${i}`} d={`M ${i * 16 - 10} 0 L ${i * 16 + 50} 160`} stroke="#C4BA8E" strokeWidth="1.4" opacity="0.8" />
        ))}
      </svg>
    );
  return (
    <svg className="h-full w-full" aria-hidden>
      <rect width="100%" height="100%" fill="#C9C5BB" />
      {[
        [22, 30], [58, 70], [96, 22], [130, 58], [170, 90], [40, 110], [82, 138], [122, 118], [156, 30], [18, 84], [142, 142], [100, 88],
      ].map((p, i) => (
        <circle key={i} cx={p[0]} cy={p[1]} r={i % 3 === 0 ? 2.2 : 1.1} fill="#A8A396" opacity="0.85" />
      ))}
      <path d="M0 96 q 60 8, 120 2 t 100 -4" stroke="#B5B0A3" strokeWidth="1" fill="none" opacity="0.7" />
    </svg>
  );
}

function Materials() {
  return (
    <section id="material" className="border-t hairline">
      <div className="mx-auto max-w-7xl px-4 py-20 md:px-8 md:py-28">
        <SectionHead
          index="03"
          kicker="MATERIALPALETT"
          title="Lokalt material, nordisk precision."
          intro="Materialen väljs för höglandets dygnssvängningar och kustens fukt: hög termisk massa där kylan kommer på natten, ventilerade fasader där solen står lodrätt — och dokumenterat koldioxidavtryck för varje skikt."
        />
        <div className="mt-12 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
          {MATERIALS.map((m, i) => (
            <Reveal key={m.name} delay={i * 90}>
              <div className="group cursor-crosshair border border-ink/15 bg-paper transition-all duration-300 hover:-translate-y-1.5 hover:shadow-[0_22px_40px_-24px_rgba(23,27,24,0.4)]">
                <div className="h-36 overflow-hidden border-b border-ink/15">
                  <div className="h-full w-full transition-transform duration-500 group-hover:scale-110">
                    <SwatchPattern kind={m.kind} />
                  </div>
                </div>
                <div className="p-4">
                  <p className="font-display text-lg font-semibold text-ink">{m.name}</p>
                  <p className="mt-1 font-mono text-[10.5px] tracking-wider text-pine">{m.spec}</p>
                  <p className="mt-2 text-[13px] text-ink2">{m.note}</p>
                </div>
              </div>
            </Reveal>
          ))}
        </div>
        <Reveal delay={150}>
          <p className="mt-8 flex items-start gap-3 text-sm text-ink2">
            <svg width="18" height="18" viewBox="0 0 18 18" fill="none" className="mt-[2px] shrink-0">
              <path d="M9 1.5 16.5 5v4.2c0 4.2-3 7.2-7.5 7.3-4.5-.1-7.5-3.1-7.5-7.3V5L9 1.5Z" stroke="#1E4634" strokeWidth="1.4" />
              <path d="m6 8.7 2.1 2.1L12.3 6.6" stroke="#1E4634" strokeWidth="1.4" />
            </svg>
            + 92 % av byggmassan återvinningsbar enligt EU-taxonomin; infästningar demonterbara (Design for Disassembly).
          </p>
        </Reveal>
      </div>
    </section>
  );
}

/* ---------------------------------------------------------------- */
const COMPARE = [
  ["Jordbävning", "BBR / Eurokod 8 (låg zon)", "NEC-SE-DS · zon 5, Quito — duktila ramar, skjuvväggar"],
  ["Klimat", "Uppvärmningsdominerat", "Höjd 2 850 m: stark UV, 15 °C dygnsskillnad, 1 200 mm regn"],
  ["Upphandling", "LOU (EU-direktiv)", "SERCOP / Incop — offentlig portal, öppen utvärdering"],
  ["Certifiering", "Miljöbyggnad · BREEAM-SE", "EDGE + BREEAM International, dubbelrevision"],
  ["Energi", "Fjärrvärme, låg solvärme", "Solceller på tak, nattfri kyla, regnvattenkylning"],
];

function DualContext() {
  return (
    <section id="kontext" className="border-t hairline bg-paper2/50">
      <div className="mx-auto max-w-7xl px-4 py-20 md:px-8 md:py-28">
        <div className="grid gap-14 lg:grid-cols-[minmax(0,5fr)_minmax(0,7fr)]">
          <div>
            <SectionHead
              index="04"
              kicker="TVO KULTURER, ETT RITNINGSDISCIPLIN"
              title="Göteborg ⇄ Quito."
              intro="Ett fast tvåkontorsystem: projektering i Göteborg, byggnadsteknik och myndighetskontakt i Quito. Varje handling granskas mot båda regelverken innan utfärdande."
            />
            <Reveal delay={120}>
              <div className="blueprint-corners mt-8 border border-ink/15 bg-paper p-6">
                <svg viewBox="0 0 300 150" className="w-full">
                  <defs>
                    <marker id="arr" markerWidth="7" markerHeight="7" refX="5" refY="3.5" orient="auto">
                      <path d="M0 0 7 3.5 0 7Z" fill="#1E4634" />
                    </marker>
                  </defs>
                  <path d="M28 108 C 90 12, 210 8, 272 92" fill="none" stroke="#4E8F6E" strokeWidth="1.6" strokeDasharray="5 5" markerEnd="url(#arr)" />
                  <circle cx="28" cy="108" r="5" fill="#1E4634" />
                  <circle cx="272" cy="92" r="5" fill="#C9503C" />
                  <text x="24" y="128" fontFamily="IBM Plex Mono" fontSize="10" fill="#171B18">GÖTEBORG 57.7°N</text>
                  <text x="196" y="116" fontFamily="IBM Plex Mono" fontSize="10" fill="#171B18">QUITO 0.18°S</text>
                  <text x="118" y="38" fontFamily="IBM Plex Mono" fontSize="9" fill="#4E8F6E">10 380 KM · IFC-SYNK 2×/VECKA</text>
                </svg>
                <ul className="mt-5 space-y-2.5 text-sm text-ink2">
                  {[
                    "Skandinavisk trä- och stålexpertis",
                    "Ecuadoriansk ARQ + ingenjörslicens (SENECYT)",
                    "Modersmålsstöd: svenska, engelska, spanska, kichwa",
                  ].map((s) => (
                    <li key={s} className="flex items-start gap-2.5">
                      <span className="mt-[7px] inline-block h-[7px] w-[7px] rotate-45 bg-pine" />
                      {s}
                    </li>
                  ))}
                </ul>
              </div>
            </Reveal>
          </div>
          <div className="pt-2">
            <Reveal>
              <p className="mb-3 font-mono text-[11px] tracking-[0.22em] text-pine">REGELVERKSÖVERSÄTTNING — SYSTEM FÖR SYSTEM</p>
            </Reveal>
            <div className="border-t-2 border-ink">
              {COMPARE.map((row, i) => (
                <Reveal key={row[0]} delay={i * 70}>
                  <div className="group grid gap-1 border-b border-ink/12 py-4 transition-colors hover:bg-[rgba(30,70,52,0.05)] md:grid-cols-[150px_1fr_1.4fr] md:gap-4 md:px-3">
                    <p className="font-display text-[15px] font-semibold text-ink">{row[0]}</p>
                    <p className="text-sm text-ink2">
                      <span className="mr-2 font-mono text-[10px] tracking-wider text-ink/45">SE</span>
                      {row[1]}
                    </p>
                    <p className="text-sm font-medium text-pine">
                      <span className="mr-2 font-mono text-[10px] tracking-wider text-signal">EC</span>
                      {row[2]}
                    </p>
                  </div>
                </Reveal>
              ))}
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}

/* ---------------------------------------------------------------- */
const RENDERS = [
  { src: "https://image.qwenlm.ai/generated-images/5dcf0464-894c-4902-9dbf-23143bc870e8/_result.png", cap: "Söderfasad mot plaza — kvällsljus, kolonnad & kurvad ramp", id: "VIS-01", span: "md:col-span-7", aspect: "aspect-[16/10]" },
  { src: "https://image.qwenlm.ai/generated-images/61af5c5a-bbe4-481b-bbdc-86e5a5d228a2/_result.png", cap: "Takterrass plan 8 — pergola, planteringar, Pichincha i fonden", id: "VIS-02", span: "md:col-span-5 md:mt-20", aspect: "aspect-[4/3.4]" },
  { src: "https://image.qwenlm.ai/generated-images/bf086d67-cc9d-4b7d-827d-938eaeaf77d2/_result.png", cap: "Gatuplan — regnvattenbädd, lokal tegel, saluhallens entré", id: "VIS-03", span: "md:col-span-12", aspect: "aspect-[21/7] md:aspect-[21/6.5]" },
];

function Gallery() {
  return (
    <section id="visualiseringar" className="border-t hairline">
      <div className="mx-auto max-w-7xl px-4 py-20 md:px-8 md:py-28">
        <SectionHead
          index="05"
          kicker="VISUALISERINGAR"
          title="Presentationer som håller i nämnden."
          intro="Fotorealistiska renderingar ur samma Revit-modell — för detaljplanesamråd, anbudspresentationer och publika utställningar."
        />
        <div className="mt-12 grid gap-6 md:grid-cols-12">
          {RENDERS.map((r, i) => (
            <Reveal key={r.id} delay={i * 110} className={`${r.span} col-span-1`}>
              <figure className="group relative overflow-hidden border border-ink/15 bg-ink">
                <div className={`${r.aspect} overflow-hidden`}>
                  <img
                    src={r.src}
                    alt={r.cap}
                    loading="lazy"
                    className="h-full w-full object-cover transition-transform duration-700 ease-out group-hover:scale-[1.045]"
                  />
                </div>
                <span className="absolute left-3 top-3 bg-ink/85 px-2 py-[3px] font-mono text-[10px] tracking-widest text-paper">
                  {r.id}
                </span>
                <figcaption className="absolute inset-x-0 bottom-0 translate-y-2 bg-gradient-to-t from-ink/85 via-ink/45 to-transparent px-4 pb-3 pt-10 text-[13px] font-medium text-paper opacity-0 transition-all duration-400 group-hover:translate-y-0 group-hover:opacity-100">
                  {r.cap}
                </figcaption>
              </figure>
            </Reveal>
          ))}
        </div>
      </div>
    </section>
  );
}

/* ---------------------------------------------------------------- */
const TICKER_ITEMS = [
  "REVIT ACCELERATED GRAPHICS",
  "LOD 100 → 500",
  "NEC-SE-DS · ZON 5",
  "BREEAM INTERNATIONAL",
  "EDGE CERTIFIED",
  "SERCOP COMPLIANT",
  "GÖTEBORG 57.7°N",
  "QUITO 0.18°S",
  "SKANSEN → PICHINCHA",
  "BBR ↔ NEC",
  "EN 15978 LCA",
  "IFC 4.3",
];

export function Ticker() {
  return (
    <div className="overflow-hidden border-y hairline bg-pine text-paper/90">
      <div className="ticker-track py-3">
        {[0, 1].map((k) => (
          <div key={k} className="flex shrink-0 items-center" aria-hidden={k === 1}>
            {TICKER_ITEMS.map((t) => (
              <span key={`${k}${t}`} className="flex items-center font-mono text-[11px] tracking-[0.22em]">
                <span className="px-6">{t}</span>
                <span className="inline-block h-[7px] w-[7px] rotate-45 border border-fern/80" />
              </span>
            ))}
          </div>
        ))}
      </div>
    </div>
  );
}

/* ---------------------------------------------------------------- */
export function Footer() {
  return (
    <footer id="kontakt" className="bg-ink text-paper">
      <div className="mx-auto max-w-7xl px-4 pb-10 pt-20 md:px-8 md:pt-28">
        <Reveal>
          <div className="flex flex-col justify-between gap-8 border-b border-paper/15 pb-12 md:flex-row md:items-end">
            <div>
              <p className="font-mono text-[11px] tracking-[0.24em] text-fern">06 — KONTAKT</p>
              <h2 className="mt-3 font-display text-4xl font-bold tracking-tight md:text-6xl">
                Planerar. Projekterar.
                <br />
                <span className="text-fern">Bygger för Ecuador.</span>
              </h2>
            </div>
            <a
              href="mailto:uppdrag@greenbridge.se"
              className="group inline-flex w-fit items-center gap-3 border border-paper/40 px-6 py-4 font-mono text-[12px] tracking-[0.18em] text-paper transition-all duration-300 hover:border-fern hover:bg-fern hover:text-ink"
            >
              BEGÄR OFFERT
              <svg width="18" height="18" viewBox="0 0 18 18" fill="none" className="transition-transform duration-300 group-hover:translate-x-1.5">
                <path d="M3 9h11m0 0-4.5-4.5M14 9l-4.5 4.5" stroke="currentColor" strokeWidth="1.6" />
              </svg>
            </a>
          </div>
        </Reveal>

        {/* CAD title block */}
        <Reveal delay={120}>
          <div className="mt-12 grid border border-paper/30 text-[12.5px] md:grid-cols-4">
            {[
              ["PROJEKT", "EB-2049 · Kv. Chasqui", true],
              ["UPPDRAGSGIVARE", "DMQ · GreenBridge AB", false],
              ["STATUS", "Systemhandling", false],
              ["HANDLÄGGARE", "G. Lindqvist, LAR · S. Ycaza P., ARQ", false],
              ["DATUM", "2026-02", false],
              ["SKALA", "1:100", true],
              ["REV", "A3", true],
              ["GODKÄND", "C. Andrade, QA", false],
            ].map((cell, i) => (
              <div key={i} className={`border-paper/30 p-4 ${i % 4 !== 3 ? "md:border-r" : ""} ${i < 4 ? "border-b md:border-b" : ""} ${i > 3 ? "border-b border-t-0 md:border-b-0" : ""} ${i >= 4 ? "md:border-t" : ""}`}>
                <p className="font-mono text-[9.5px] tracking-[0.22em] text-paper/45">{cell[0]}</p>
                <p className={`mt-1.5 ${cell[2] ? "font-display text-xl font-semibold" : ""} text-paper/90`}>{cell[1]}</p>
              </div>
            ))}
          </div>
        </Reveal>

        <div className="mt-10 flex flex-col gap-6 md:flex-row md:items-center md:justify-between">
          <div className="flex items-center gap-3">
            <svg width="40" height="40" viewBox="0 0 40 40" fill="none">
              <rect x="1" y="1" width="38" height="38" stroke="#7FAE92" strokeWidth="1.5" />
              <path d="M6 28 20 10l14 18" stroke="#7FAE92" strokeWidth="2.2" fill="none" />
              <path d="M11 28h18M14 23h12M17 18h6" stroke="#F1EFE9" strokeWidth="1.6" />
            </svg>
            <div>
              <p className="font-display text-lg font-bold tracking-tight">GREENBRIDGE</p>
              <p className="font-mono text-[10px] tracking-[0.2em] text-paper/50">ENGINEERING CONSULTANTS AB</p>
            </div>
          </div>
          <div className="grid gap-5 font-mono text-[11px] leading-relaxed text-paper/60 sm:grid-cols-2">
            <p>
              SVERIGE — Kvarnbergagatan 4
              <br />
              411 05 Göteborg · +46 31 000 42 00
            </p>
            <p>
              ECUADOR — Av. República del Salvador N34-229
              <br />
              Quito 170507 · +593 2 000 42 00
            </p>
          </div>
          <p className="font-mono text-[10px] tracking-widest text-paper/35">
            © 2026 GREENBRIDGE AB · ORG.NR 556987-0042
          </p>
        </div>
      </div>
    </footer>
  );
}

export function AllSections() {
  return (
    <>
      <Ticker />
      <DataStrip />
      <Services />
      <Method />
      <Materials />
      <DualContext />
      <Gallery />
      <Ticker />
    </>
  );
}
