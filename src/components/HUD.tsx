import type { ViewFlags } from "../three/Scene";

function Toggle({
  label,
  swatch,
  on,
  onClick,
}: {
  label: string;
  swatch: string;
  on: boolean;
  onClick: () => void;
}) {
  return (
    <button
      role="switch"
      aria-checked={on}
      onClick={onClick}
      className="group flex w-full items-center justify-between gap-3 py-[7px] text-left transition-colors hover:bg-[rgba(23,27,24,0.045)] px-2 -mx-2"
    >
      <span className="flex items-center gap-2.5 text-[13px] font-medium text-ink">
        <span
          className="inline-block h-2.5 w-2.5 rounded-[2px] border border-ink/20 transition-transform group-hover:scale-125"
          style={{ background: swatch }}
        />
        {label}
      </span>
      <span
        className={`relative h-[18px] w-9 shrink-0 rounded-[3px] border transition-colors duration-200 ${
          on ? "border-pine bg-pine" : "border-ink/30 bg-transparent"
        }`}
      >
        <span
          className={`absolute top-[2px] h-[12px] w-[14px] rounded-[2px] bg-paper shadow-sm transition-all duration-200 ${
            on ? "left-[19px]" : "left-[2px] bg-ink/40"
          }`}
        />
      </span>
    </button>
  );
}

function SliderRow({
  label,
  value,
  display,
  min,
  max,
  step,
  onChange,
  disabled,
}: {
  label: string;
  value: number;
  display: string;
  min: number;
  max: number;
  step: number;
  onChange: (v: number) => void;
  disabled?: boolean;
}) {
  return (
    <div className={`px-2 -mx-2 py-[7px] transition-opacity ${disabled ? "opacity-35 pointer-events-none" : ""}`}>
      <div className="mb-1.5 flex items-baseline justify-between">
        <span className="text-[13px] font-medium text-ink">{label}</span>
        <span className="font-mono text-[11px] text-pine">{display}</span>
      </div>
      <input
        type="range"
        className="gb-range"
        min={min}
        max={max}
        step={step}
        value={value}
        onChange={(e) => onChange(parseFloat(e.target.value))}
      />
    </div>
  );
}

export default function HUD({
  view,
  patch,
  onReset,
  panelOpen,
  setPanelOpen,
}: {
  view: ViewFlags;
  patch: (p: Partial<ViewFlags>) => void;
  onReset: () => void;
  panelOpen: boolean;
  setPanelOpen: (b: boolean) => void;
}) {
  const sunHour = 6.5 + view.sun * 11.5;
  const hh = Math.floor(sunHour);
  const mm = Math.round((sunHour - hh) * 60);
  const az = Math.round(26 + 126 * view.sun);

  return (
    <>
      {/* ---------- title block ---------- */}
      <div className="pointer-events-none absolute left-4 top-20 z-10 max-w-[min(92vw,560px)] md:left-8 md:top-24">
        <p className="font-mono text-[10px] tracking-[0.22em] text-pine md:text-[11px]">
          GREENBRIDGE · ENGINEERING CONSULTANTS — GÖTEBORG / QUITO
        </p>
        <h1 className="mt-2 font-display text-[13vw] leading-[0.92] tracking-tight text-ink sm:text-6xl md:text-7xl font-bold">
          Kv. Chasqui
        </h1>
        <p className="mt-3 max-w-[42ch] text-sm leading-snug text-ink2 md:text-[15px]">
          Mixed-use civic quarter adapted to Andean highland climate — Scandinavian planning rigour,
          Ecuadorian seismic structure, BIM level LOD&nbsp;400.
        </p>
        <div className="pointer-events-auto mt-4 flex flex-wrap gap-1.5">
          {["EB-2049", "SKALA 1:100", "BREEAM INT'L", "NEC-SE-DS", "REV A3"].map((t) => (
            <span
              key={t}
              className="border border-ink/25 bg-paper/70 px-2 py-[3px] font-mono text-[10px] tracking-widest text-ink2 backdrop-blur-[2px] transition-colors hover:border-pine hover:text-pine"
            >
              {t}
            </span>
          ))}
        </div>
      </div>

      {/* ---------- control panel ---------- */}
      <div
        className={`absolute right-3 top-20 z-20 w-[252px] origin-top-right border border-ink/15 bg-paper/92 shadow-[0_18px_50px_-20px_rgba(23,27,24,0.35)] backdrop-blur-md transition-all duration-300 md:right-6 md:top-24 ${
          panelOpen ? "scale-100 opacity-100" : "pointer-events-none scale-95 opacity-0 md:pointer-events-auto md:scale-100 md:opacity-100"
        }`}
      >
        <div className="flex items-center justify-between border-b border-ink/10 px-4 py-2.5">
          <span className="font-mono text-[11px] font-semibold tracking-[0.18em] text-ink">VYKONTROLLER</span>
          <button
            onClick={() => setPanelOpen(false)}
            className="text-ink/50 transition-colors hover:text-signal md:hidden"
            aria-label="Stäng panel"
          >
            <svg width="14" height="14" viewBox="0 0 14 14" fill="none">
              <path d="M2 2l10 10M12 2L2 12" stroke="currentColor" strokeWidth="1.6" />
            </svg>
          </button>
        </div>
        <div className="px-4 py-2">
          <Toggle label="Strukturram (röd)" swatch="#C9503C" on={view.structure} onClick={() => patch({ structure: !view.structure })} />
          <Toggle label="Wireframe (grön)" swatch="#4C9C77" on={view.wire} onClick={() => patch({ wire: !view.wire })} />
          <Toggle label="Omfattningslådor" swatch="#4E8F6E" on={view.scope} onClick={() => patch({ scope: !view.scope })} />
          <Toggle label="Snittvy" swatch="#171B18" on={view.section} onClick={() => patch({ section: !view.section })} />
          <SliderRow
            label="Snitthöjd"
            value={view.sectionH}
            display={`${view.sectionH.toFixed(1)} m`}
            min={5}
            max={26}
            step={0.1}
            onChange={(v) => patch({ sectionH: v })}
            disabled={!view.section}
          />
          <div className="my-1 border-t border-dashed border-ink/15" />
          <Toggle label="Rotera vy" swatch="#7FAE92" on={view.rotate} onClick={() => patch({ rotate: !view.rotate })} />
          <SliderRow
            label="Solstånd"
            value={view.sun}
            display={`${String(hh).padStart(2, "0")}:${String(mm).padStart(2, "0")} · ${az}°`}
            min={0}
            max={1}
            step={0.01}
            onChange={(v) => patch({ sun: v })}
          />
        </div>
        <div className="border-t border-ink/10 p-3">
          <button
            onClick={onReset}
            className="w-full border border-ink bg-ink px-3 py-2 font-mono text-[11px] tracking-[0.16em] text-paper transition-all duration-200 hover:-translate-y-[1px] hover:bg-pine hover:border-pine active:translate-y-0"
          >
            ÅTERSTÄLL VY ⌂
          </button>
        </div>
      </div>

      {/* ---------- mobile panel trigger ---------- */}
      <button
        onClick={() => setPanelOpen(true)}
        className={`absolute bottom-16 right-4 z-20 border border-ink bg-paper px-3 py-2 font-mono text-[11px] tracking-widest text-ink shadow-lg transition-all active:scale-95 md:hidden ${
          panelOpen ? "opacity-0" : "opacity-100"
        }`}
      >
        KONTROLLER
      </button>

      {/* ---------- interaction hint ---------- */}
      <div className="pointer-events-none absolute bottom-14 left-4 z-10 hidden font-mono text-[10px] tracking-wider text-ink/55 lg:block md:left-8">
        <p>DRA — ROTERA&nbsp;&nbsp;·&nbsp;&nbsp;SCROLL — ZOOM&nbsp;&nbsp;·&nbsp;&nbsp;HÖGERKLICK — PANORERA</p>
      </div>

      {/* ---------- status bar ---------- */}
      <div className="absolute inset-x-0 bottom-0 z-10 flex h-9 items-center justify-between gap-4 border-t border-paper/15 bg-ink px-4 font-mono text-[10.5px] tracking-wider text-paper/85 md:px-6">
        <span className="flex items-center gap-2">
          <span className="pulse-dot inline-block h-2 w-2 rounded-full bg-wire" />
          LIVE-MODELL · SYNKAD
        </span>
        <span className="hidden items-center gap-5 md:flex">
          <span>
            SNITT&nbsp;<span className="text-fern">{view.section ? `${view.sectionH.toFixed(1)} m` : "AV"}</span>
          </span>
          <span>
            SOL&nbsp;<span className="text-fern">{`${String(hh).padStart(2, "0")}:${String(mm).padStart(2, "0")}`}</span>
          </span>
          <span>
            AZIMUT&nbsp;<span className="text-fern">{az}°</span>
          </span>
        </span>
        <span className="hidden sm:block">REVIT-STIL ACCELERERAD GRAFIK · 1:100 · N&nbsp;↑</span>
      </div>
    </>
  );
}
