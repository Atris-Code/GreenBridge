import { useCallback, useState } from "react";
import Scene, { type ViewFlags } from "./three/Scene";
import HUD from "./components/HUD";
import { AllSections, Footer } from "./components/Sections";

const NAV = [
  ["UPPDRAG", "#uppdrag"],
  ["METOD", "#metod"],
  ["MATERIAL", "#material"],
  ["KONTEXT", "#kontext"],
  ["VISUALISERINGAR", "#visualiseringar"],
  ["KONTAKT", "#kontakt"],
] as const;

function Header() {
  return (
    <header className="fixed inset-x-0 top-0 z-40 flex h-14 items-center justify-between border-b border-ink/12 bg-paper/85 px-4 backdrop-blur-md md:px-8">
      <a href="#modell" className="flex items-center gap-2.5">
        <svg width="30" height="30" viewBox="0 0 40 40" fill="none" className="transition-transform duration-300 hover:rotate-3">
          <rect x="1" y="1" width="38" height="38" stroke="#1E4634" strokeWidth="2" />
          <path d="M6 28 20 10l14 18" stroke="#1E4634" strokeWidth="2.6" fill="none" />
          <path d="M11 28h18M14 23h12M17 18h6" stroke="#4C9C77" strokeWidth="1.8" />
        </svg>
        <span className="font-display text-[17px] font-bold tracking-tight text-ink">
          GREEN<span className="text-pine">BRIDGE</span>
        </span>
      </a>
      <nav className="hidden items-center gap-6 lg:flex">
        {NAV.map(([label, href]) => (
          <a
            key={href}
            href={href}
            className="group relative font-mono text-[11px] tracking-[0.16em] text-ink2 transition-colors hover:text-pine"
          >
            {label}
            <span className="absolute -bottom-1 left-0 h-[2px] w-full origin-left scale-x-0 bg-pine transition-transform duration-300 group-hover:scale-x-100" />
          </a>
        ))}
      </nav>
      <div className="flex items-center gap-4">
        <span className="hidden font-mono text-[10px] tracking-widest text-ink/50 md:block">
          57.7°N&nbsp;→&nbsp;0.18°S
        </span>
        <a
          href="#kontakt"
          className="border border-ink bg-ink px-3.5 py-2 font-mono text-[10.5px] tracking-[0.16em] text-paper transition-all duration-200 hover:-translate-y-[1px] hover:border-pine hover:bg-pine active:translate-y-0"
        >
          OFFERT
        </a>
      </div>
    </header>
  );
}

export default function App() {
  const [view, setView] = useState<ViewFlags>({
    wire: false,
    structure: true,
    scope: true,
    rotate: true,
    section: false,
    sectionH: 18,
    sun: 0.42,
  });
  const [resetToken, setResetToken] = useState(0);
  const [panelOpen, setPanelOpen] = useState(false);

  const patch = useCallback((p: Partial<ViewFlags>) => setView((v) => ({ ...v, ...p })), []);
  const onReset = useCallback(() => setResetToken((t) => t + 1), []);

  return (
    <div className="grain font-body text-ink">
      <Header />

      {/* ---------- live BIM viewer ---------- */}
      <section
        id="modell"
        className="relative h-[100svh] min-h-[600px] overflow-hidden"
        style={{
          backgroundImage:
            "radial-gradient(1300px 640px at 62% 26%, #FAF9F3 0%, #F1EFE9 52%, #E6E3D8 100%)",
        }}
      >
        <div className="absolute inset-0">
          <Scene view={view} resetToken={resetToken} />
        </div>
        <HUD view={view} patch={patch} onReset={onReset} panelOpen={panelOpen} setPanelOpen={setPanelOpen} />
      </section>

      <AllSections />
      <Footer />
    </div>
  );
}
