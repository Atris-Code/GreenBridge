#!/usr/bin/env bash
# ============================================================
#  GreenBridge — generador de proyecto local
#  Recrea el proyecto completo y (si `zip` está disponible)
#  genera greenbridge-src.zip listo para desplegar.
#
#  Uso:   bash setup-greenbridge.sh [carpeta-destino]
#  Req.:  Node.js >= 18 · npm >= 9
#  Corre en macOS, Linux y Windows (Git Bash / WSL)
# ============================================================
set -euo pipefail

TARGET="${1:-greenbridge-app}"

if [ -e "$TARGET" ]; then
  echo "⚠  La carpeta '$TARGET' ya existe. Elimínala o elige otro nombre."
  exit 1
fi

mkdir -p "$TARGET/src/components" "$TARGET/src/three" "$TARGET/src/hooks"
echo "→ Creando proyecto en ./$TARGET"

# ---------------- package.json ----------------
cat > "$TARGET/package.json" <<'GB_EOF'
{
  "name": "greenbridge-visualization",
  "private": true,
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview",
    "typecheck": "tsc --noEmit"
  },
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "three": "^0.160.0",
    "@react-three/fiber": "^8.15.0",
    "@react-three/drei": "^9.96.0"
  },
  "devDependencies": {
    "@tailwindcss/vite": "^4.1.7",
    "@types/react": "^18.2.0",
    "@types/react-dom": "^18.2.0",
    "@types/three": "^0.160.0",
    "@vitejs/plugin-react": "^4.3.4",
    "tailwindcss": "^4.1.7",
    "typescript": "^5.7.0",
    "vite": "^6.3.5"
  }
}
GB_EOF

# ---------------- vite.config.js ----------------
cat > "$TARGET/vite.config.js" <<'GB_EOF'
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";
import tailwindcss from "@tailwindcss/vite";

export default defineConfig({
  plugins: [react(), tailwindcss()],
  server: {
    host: "0.0.0.0",
    port: 3000,
    strictPort: true,
    hmr: {
      port: 3000,
    },
  },
});
GB_EOF

# ---------------- tsconfig.json ----------------
cat > "$TARGET/tsconfig.json" <<'GB_EOF'
{
  "compilerOptions": {
    "target": "ES2020",
    "module": "ESNext",
    "lib": ["ES2020", "DOM", "DOM.Iterable"],
    "jsx": "react-jsx",
    "moduleResolution": "bundler",
    "strict": true,
    "skipLibCheck": true,
    "esModuleInterop": true,
    "isolatedModules": true,
    "noEmit": true,
    "allowImportingTsExtensions": true
  },
  "include": ["src"]
}
GB_EOF

# ---------------- index.html ----------------
cat > "$TARGET/index.html" <<'GB_EOF'
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <meta
      name="description"
      content="GreenBridge — Swedish construction consultancy for public and private works in Ecuador. BIM-level 3D visualization, seismic-safe design, sustainable materials."
    />
    <title>GreenBridge — Swedish Engineering · Ecuador Works</title>
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
    <link
      href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;600;700&family=IBM+Plex+Sans:ital,wght@0,400;0,500;0,600;1,400&family=IBM+Plex+Mono:wght@400;500;600&display=swap"
      rel="stylesheet"
    />
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/src/main.tsx"></script>
  </body>
</html>
GB_EOF

# ---------------- src/main.tsx ----------------
cat > "$TARGET/src/main.tsx" <<'GB_EOF'
import React from "react";
import ReactDOM from "react-dom/client";
import "./index.css";
import App from "./App.tsx";

ReactDOM.createRoot(document.getElementById("root")!).render(<App />);
GB_EOF

# ---------------- src/index.css ----------------
cat > "$TARGET/src/index.css" <<'GB_EOF'
@import "tailwindcss";

@theme {
  --font-display: "Space Grotesk", "IBM Plex Sans", sans-serif;
  --font-body: "IBM Plex Sans", sans-serif;
  --font-mono: "IBM Plex Mono", monospace;

  --color-paper: #f1efe9;
  --color-paper2: #e9e6dd;
  --color-ink: #171b18;
  --color-ink2: #2a302b;
  --color-pine: #1e4634;
  --color-pine2: #16352a;
  --color-moss: #4e8f6e;
  --color-fern: #7fae92;
  --color-wire: #4c9c77;
  --color-signal: #c9503c;
  --color-wood: #b4885e;
  --color-sand: #ddd9cf;
  --color-linefaint: rgba(23, 27, 24, 0.14);
}

html {
  scroll-behavior: smooth;
}

body {
  font-family: var(--font-body);
  background-color: var(--color-paper);
  color: var(--color-ink);
  background-image:
    linear-gradient(rgba(23, 27, 24, 0.028) 1px, transparent 1px),
    linear-gradient(90deg, rgba(23, 27, 24, 0.028) 1px, transparent 1px);
  background-size: 56px 56px;
  overflow-x: hidden;
}

::selection {
  background: var(--color-pine);
  color: var(--color-paper);
}

/* ---------- grain overlay ---------- */
.grain::after {
  content: "";
  position: fixed;
  inset: -50%;
  width: 200%;
  height: 200%;
  pointer-events: none;
  z-index: 70;
  opacity: 0.05;
  background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='240' height='240'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.85' numOctaves='3' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)'/%3E%3C/svg%3E");
}

/* ---------- scroll reveal ---------- */
.rv {
  opacity: 0;
  transform: translateY(26px);
  transition:
    opacity 0.85s cubic-bezier(0.2, 0.7, 0.2, 1),
    transform 0.85s cubic-bezier(0.2, 0.7, 0.2, 1);
}
.rv.on {
  opacity: 1;
  transform: none;
}

/* line-mask reveal for display headlines */
.mask-line {
  display: block;
  overflow: hidden;
}
.mask-line > span {
  display: block;
  transform: translateY(110%);
  transition: transform 1s cubic-bezier(0.19, 1, 0.22, 1);
}
.rv.on .mask-line > span,
.mask-line.on > span {
  transform: translateY(0);
}

/* ---------- ticker ---------- */
@keyframes ticker {
  from {
    transform: translateX(0);
  }
  to {
    transform: translateX(-50%);
  }
}
.ticker-track {
  display: flex;
  width: max-content;
  animation: ticker 38s linear infinite;
}
.ticker-track:hover {
  animation-play-state: paused;
}

/* ---------- pulse dot ---------- */
@keyframes pulse-dot {
  0%,
  100% {
    box-shadow: 0 0 0 0 rgba(76, 156, 119, 0.55);
  }
  70% {
    box-shadow: 0 0 0 9px rgba(76, 156, 119, 0);
  }
}
.pulse-dot {
  animation: pulse-dot 2.2s ease-out infinite;
}

/* ---------- slow spin (compass) ---------- */
@keyframes drift-slow {
  0%,
  100% {
    transform: translateY(0px);
  }
  50% {
    transform: translateY(-7px);
  }
}
.drift-slow {
  animation: drift-slow 6s ease-in-out infinite;
}

/* ---------- range slider ---------- */
input[type="range"].gb-range {
  -webkit-appearance: none;
  appearance: none;
  width: 100%;
  height: 3px;
  border-radius: 2px;
  background: linear-gradient(90deg, var(--color-moss), var(--color-fern));
  outline: none;
  cursor: ew-resize;
}
input[type="range"].gb-range::-webkit-slider-thumb {
  -webkit-appearance: none;
  appearance: none;
  width: 15px;
  height: 15px;
  border-radius: 2px;
  background: var(--color-ink);
  border: 2px solid var(--color-paper);
  box-shadow: 0 1px 6px rgba(23, 27, 24, 0.4);
  transform: rotate(45deg);
  transition: transform 0.15s ease;
}
input[type="range"].gb-range::-webkit-slider-thumb:hover {
  transform: rotate(45deg) scale(1.2);
}
input[type="range"].gb-range::-moz-range-thumb {
  width: 13px;
  height: 13px;
  border-radius: 2px;
  background: var(--color-ink);
  border: 2px solid var(--color-paper);
  transform: rotate(45deg);
}

/* ---------- misc ---------- */
.blueprint-corners {
  position: relative;
}
.blueprint-corners::before,
.blueprint-corners::after {
  content: "";
  position: absolute;
  width: 14px;
  height: 14px;
  border-color: var(--color-moss);
  border-style: solid;
  opacity: 0.9;
}
.blueprint-corners::before {
  top: -1px;
  left: -1px;
  border-width: 2px 0 0 2px;
}
.blueprint-corners::after {
  bottom: -1px;
  right: -1px;
  border-width: 0 2px 2px 0;
}

.hairline {
  border-color: var(--color-linefaint);
}

canvas {
  touch-action: none;
}
GB_EOF

# ---------------- src/hooks/useReveal.ts ----------------
cat > "$TARGET/src/hooks/useReveal.ts" <<'GB_EOF'
import { useEffect, useRef, useState } from "react";

/** IntersectionObserver-based scroll reveal. Returns a ref + visible flag. */
export function useReveal<T extends HTMLElement = HTMLDivElement>(threshold = 0.18) {
  const ref = useRef<T | null>(null);
  const [on, setOn] = useState(false);

  useEffect(() => {
    const el = ref.current;
    if (!el) return;
    if (typeof IntersectionObserver === "undefined") {
      setOn(true);
      return;
    }
    const io = new IntersectionObserver(
      (entries) => {
        entries.forEach((e) => {
          if (e.isIntersecting) {
            setOn(true);
            io.disconnect();
          }
        });
      },
      { threshold, rootMargin: "0px 0px -8% 0px" }
    );
    io.observe(el);
    return () => io.disconnect();
  }, [threshold]);

  return { ref, on };
}

/** Animated count-up once visible. */
export function useCountUp(target: number, duration = 1600) {
  const { ref, on } = useReveal<HTMLSpanElement>(0.4);
  const [val, setVal] = useState(0);

  useEffect(() => {
    if (!on) return;
    let raf = 0;
    const t0 = performance.now();
    const tick = (t: number) => {
      const p = Math.min(1, (t - t0) / duration);
      const eased = 1 - Math.pow(1 - p, 3);
      setVal(Math.round(target * eased));
      if (p < 1) raf = requestAnimationFrame(tick);
    };
    raf = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(raf);
  }, [on, target, duration]);

  return { ref, val };
}
GB_EOF

# ---------------- src/App.tsx ----------------
cat > "$TARGET/src/App.tsx" <<'GB_EOF'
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
GB_EOF

# ---------------- src/three/Scene.tsx ----------------
cat > "$TARGET/src/three/Scene.tsx" <<'GB_EOF'
import { useEffect, useMemo, useRef } from "react";
import * as THREE from "three";
import { Canvas, useFrame, useThree } from "@react-three/fiber";
import { OrbitControls, Grid, ContactShadows } from "@react-three/drei";
import type { OrbitControls as OrbitControlsImpl } from "three-stdlib";
import { BuildingComplex } from "./Building";

export type ViewFlags = {
  wire: boolean;
  structure: boolean;
  scope: boolean;
  rotate: boolean;
  section: boolean;
  sectionH: number;
  sun: number;
};

/* local clipping must be enabled on the renderer */
function ClippingEnabler() {
  const gl = useThree((s) => s.gl);
  useEffect(() => {
    gl.localClippingEnabled = true;
  }, [gl]);
  return null;
}

function SunRig({ sun }: { sun: number }) {
  const dir = useRef<THREE.DirectionalLight>(null);
  const hemi = useRef<THREE.HemisphereLight>(null);
  const cA = useMemo(() => new THREE.Color("#FFF3DC"), []);
  const cB = useMemo(() => new THREE.Color("#FFB87E"), []);
  const tmp = useMemo(() => new THREE.Color(), []);

  useFrame(() => {
    if (!dir.current || !hemi.current) return;
    const az = THREE.MathUtils.lerp(0.45, 2.65, sun);
    const elev = Math.sin(Math.PI * (0.16 + 0.68 * sun));
    dir.current.position.set(Math.cos(az) * 58, Math.max(12, elev * 55), Math.sin(az) * 42);
    const warmth = 1 - Math.sin(Math.PI * THREE.MathUtils.clamp(sun, 0.05, 0.95));
    tmp.copy(cA).lerp(cB, warmth * 0.85);
    dir.current.color.copy(tmp);
    dir.current.intensity = 1.15 + 2.0 * Math.sin(Math.PI * THREE.MathUtils.clamp(sun, 0.06, 0.94));
    hemi.current.intensity = 0.8 + 0.45 * (1 - warmth * 0.55);
  });

  return (
    <>
      <hemisphereLight ref={hemi} args={["#DCE8E2", "#B8B2A4", 0.95]} />
      <directionalLight
        ref={dir}
        castShadow
        intensity={2.4}
        shadow-mapSize-width={2048}
        shadow-mapSize-height={2048}
        shadow-camera-left={-55}
        shadow-camera-right={55}
        shadow-camera-top={55}
        shadow-camera-bottom={-55}
        shadow-camera-far={160}
        shadow-bias={-0.0004}
        shadow-normalBias={0.04}
      />
      <directionalLight position={[-28, 20, -24]} intensity={0.5} color="#D8E6DE" />
      <ambientLight intensity={0.14} />
    </>
  );
}

function SectionPlane({ planes, enabled, height }: { planes: THREE.Plane[]; enabled: boolean; height: number }) {
  useFrame((_, dt) => {
    const target = enabled ? height : 140;
    const p = planes[0];
    p.constant = THREE.MathUtils.damp(p.constant, target, 6, dt);
  });
  return null;
}

export default function Scene({
  view,
  resetToken,
}: {
  view: ViewFlags;
  resetToken: number;
}) {
  const planes = useMemo(() => [new THREE.Plane(new THREE.Vector3(0, -1, 0), 140)], []);
  const controls = useRef<OrbitControlsImpl>(null);

  useEffect(() => {
    if (resetToken > 0) controls.current?.reset();
  }, [resetToken]);

  return (
    <Canvas
      shadows
      dpr={[1, 2]}
      camera={{ position: [36, 24, 46], fov: 38, near: 0.5, far: 400 }}
      onCreated={({ gl }) => {
        gl.localClippingEnabled = true;
        gl.toneMapping = THREE.ACESFilmicToneMapping;
        gl.toneMappingExposure = 1.06;
      }}
      style={{ background: "transparent" }}
    >
      <ClippingEnabler />
      <fog attach="fog" args={["#EFEEE7", 110, 240]} />
      <SunRig sun={view.sun} />
      <SectionPlane planes={planes} enabled={view.section} height={view.sectionH} />

      <BuildingComplex clip={planes} wire={view.wire} structure={view.structure} scope={view.scope} />

      <ContactShadows
        key={view.section ? "cs-cut" : "cs-full"}
        position={[0, 0.07, 4]}
        opacity={0.32}
        scale={110}
        blur={2.4}
        far={32}
        resolution={1024}
        color="#22302A"
        frames={1}
      />
      <Grid
        position={[0, 0.11, 4]}
        args={[108, 108]}
        cellSize={2.5}
        cellThickness={0.55}
        cellColor="#C3CDC4"
        sectionSize={12.5}
        sectionThickness={1}
        sectionColor="#A7BCAE"
        fadeDistance={170}
        fadeStrength={1.1}
      />

      <OrbitControls
        ref={controls}
        makeDefault
        enableDamping
        dampingFactor={0.08}
        autoRotate={view.rotate}
        autoRotateSpeed={0.55}
        target={[0, 7.5, 2]}
        minDistance={22}
        maxDistance={115}
        maxPolarAngle={Math.PI / 2.04}
        minPolarAngle={0.12}
      />
    </Canvas>
  );
}
GB_EOF

# ---------------- src/three/Building.tsx ----------------
cat > "$TARGET/src/three/Building.tsx" <<'GB_EOF'
import { useMemo } from "react";
import * as THREE from "three";
import { Instances, Instance, Line, Edges } from "@react-three/drei";

/* ------------------------------------------------------------------ */
/*  palette                                                            */
/* ------------------------------------------------------------------ */
export const PAL = {
  concrete: "#E9E6DF",
  slab: "#F0EDE5",
  dark: "#3C423E",
  pier: "#4A504B",
  glass: "#8FB0BD",
  glassDark: "#5F7F8C",
  wood: "#B4885E",
  woodDark: "#8F6A45",
  green: "#3E6B4F",
  green2: "#4C7D5C",
  green3: "#35604A",
  grass: "#7E9F6F",
  soil: "#4E4238",
  ground: "#DBD7CC",
  plaza: "#E8E5DB",
  road: "#CBC7BD",
  person: "#2E3531",
  tank: "#9FB4AE",
  wire: "#4C9C77",
  red: "#C9503C",
  moss: "#4E8F6E",
};

type Clip = THREE.Plane[];

function Mat({
  c,
  r = 0.85,
  m = 0.02,
  clip,
  side,
  o = 1,
}: {
  c: string;
  r?: number;
  m?: number;
  clip: Clip;
  side?: THREE.Side;
  o?: number;
}) {
  return (
    <meshStandardMaterial
      color={c}
      roughness={r}
      metalness={m}
      clippingPlanes={clip}
      clipShadows
      side={side}
      transparent={o < 1}
      opacity={o}
    />
  );
}

/* ------------------------------------------------------------------ */
/*  floor-by-floor facade strips                                       */
/* ------------------------------------------------------------------ */
function FacadeStrips({ clip }: { clip: Clip }) {
  const towerFloors = useMemo(
    () =>
      Array.from({ length: 6 }, (_, i) => ({
        y: 7 + i * 3,
        south: i !== 3,
      })),
    []
  );

  const mullions = useMemo(() => {
    const arr: { p: [number, number, number] }[] = [];
    towerFloors.forEach(({ y }) => {
      const gy = y + 1.375;
      // north + south faces
      for (let x = -11.25; x <= 11.25; x += 1.5) {
        arr.push({ p: [x, gy, 7.52] }, { p: [x, gy, -7.52] });
      }
      // east + west faces
      for (let z = -6.75; z <= 6.75; z += 1.5) {
        arr.push({ p: [12.02, gy, z] }, { p: [-12.02, gy, z] });
      }
    });
    return arr;
  }, [towerFloors]);

  const slats = useMemo(() => {
    const arr: [number, number, number][] = [];
    towerFloors.forEach(({ y, south }) => {
      if (!south) return;
      for (let x = -11.4; x <= 11.4; x += 0.6) arr.push([x, y + 1.42, 7.95]);
    });
    // ground-floor colonnade ceiling slats on podium south
    for (let x = -14.4; x <= 14.4; x += 0.6) arr.push([x, 3.32, 9.35]);
    return arr;
  }, [towerFloors]);

  const balconySlats = useMemo(() => {
    const arr: { p: [number, number, number]; rz: boolean }[] = [];
    for (let i = 1; i <= 5; i++) {
      const y = 7 + i * 3 + 0.62;
      for (const zc of [-3.4, 3.4]) {
        for (let k = 0; k < 9; k++) {
          const z = zc - 1.15 + k * 0.29;
          arr.push({ p: [-14.28, y, z], rz: false }, { p: [14.28, y, z], rz: false });
        }
      }
    }
    return arr;
  }, []);

  return (
    <group>
      {/* tower glass per floor */}
      {towerFloors.map(({ y }, i) => (
        <group key={i}>
          <mesh position={[0, y + 1.375, 7.35]} castShadow>
            <boxGeometry args={[23.7, 2.4, 0.2]} />
            <Mat c={i === 3 ? PAL.wood : PAL.glass} r={i === 3 ? 0.6 : 0.16} m={i === 3 ? 0 : 0.55} clip={clip} />
          </mesh>
          <mesh position={[0, y + 1.375, -7.35]} castShadow>
            <boxGeometry args={[23.7, 2.4, 0.2]} />
            <Mat c={PAL.glass} r={0.16} m={0.55} clip={clip} />
          </mesh>
          <mesh position={[11.85, y + 1.375, 0]} castShadow>
            <boxGeometry args={[0.2, 2.4, 14.7]} />
            <Mat c={PAL.glass} r={0.16} m={0.55} clip={clip} />
          </mesh>
          <mesh position={[-11.85, y + 1.375, 0]} castShadow>
            <boxGeometry args={[0.2, 2.4, 14.7]} />
            <Mat c={PAL.glass} r={0.16} m={0.55} clip={clip} />
          </mesh>
          {/* slab band with crisp edges */}
          <mesh position={[0, y, 0]} castShadow receiveShadow>
            <boxGeometry args={[24.6, 0.35, 15.6]} />
            <Mat c={PAL.slab} r={0.8} clip={clip} />
            <Edges color={PAL.pier} />
          </mesh>
        </group>
      ))}

      {/* podium glass + slabs */}
      <mesh position={[0, 1.925, 8.85]} castShadow>
        <boxGeometry args={[29.7, 3.15, 0.2]} />
        <Mat c={PAL.glassDark} r={0.2} m={0.5} clip={clip} />
      </mesh>
      <mesh position={[0, 1.925, -8.85]} castShadow>
        <boxGeometry args={[29.7, 3.15, 0.2]} />
        <Mat c={PAL.glass} r={0.2} m={0.5} clip={clip} />
      </mesh>
      <mesh position={[14.85, 1.925, 0]} castShadow>
        <boxGeometry args={[0.2, 3.15, 17.7]} />
        <Mat c={PAL.glass} r={0.2} m={0.5} clip={clip} />
      </mesh>
      <mesh position={[-14.85, 1.925, 0]} castShadow>
        <boxGeometry args={[0.2, 3.15, 17.7]} />
        <Mat c={PAL.glass} r={0.2} m={0.5} clip={clip} />
      </mesh>
      <mesh position={[0, 5.425, 8.85]} castShadow>
        <boxGeometry args={[29.7, 2.75, 0.2]} />
        <Mat c={PAL.glass} r={0.2} m={0.5} clip={clip} />
      </mesh>
      <mesh position={[0, 5.425, -8.85]} castShadow>
        <boxGeometry args={[29.7, 2.75, 0.2]} />
        <Mat c={PAL.glass} r={0.2} m={0.5} clip={clip} />
      </mesh>
      <mesh position={[0, 3.5, 0]} castShadow receiveShadow>
        <boxGeometry args={[30.6, 0.35, 18.6]} />
        <Mat c={PAL.slab} r={0.8} clip={clip} />
        <Edges color={PAL.pier} />
      </mesh>
      {/* podium roof slab */}
      <mesh position={[0, 7, 0]} castShadow receiveShadow>
        <boxGeometry args={[31, 0.4, 19]} />
        <Mat c={PAL.concrete} r={0.8} clip={clip} />
        <Edges color={PAL.pier} />
      </mesh>
      {/* podium base slab */}
      <mesh position={[0, -0.05, 0]} receiveShadow>
        <boxGeometry args={[30.8, 0.35, 18.8]} />
        <Mat c={PAL.concrete} r={0.9} clip={clip} />
      </mesh>
      {/* core pier accent */}
      <mesh position={[9.5, 16, -7.3]} castShadow>
        <boxGeometry args={[4.6, 18, 0.5]} />
        <Mat c={PAL.pier} r={0.75} clip={clip} />
      </mesh>

      {/* mullions */}
      <Instances limit={mullions.length} castShadow>
        <boxGeometry args={[0.09, 2.4, 0.09]} />
        <meshStandardMaterial color={PAL.dark} roughness={0.5} metalness={0.3} clippingPlanes={clip} clipShadows />
        {mullions.map((m, i) => (
          <Instance key={i} position={m.p} />
        ))}
      </Instances>

      {/* brise-soleil wood slats */}
      <Instances limit={slats.length} castShadow>
        <boxGeometry args={[0.1, 2.65, 0.16]} />
        <meshStandardMaterial color={PAL.wood} roughness={0.7} clippingPlanes={clip} clipShadows />
        {slats.map((p, i) => (
          <Instance key={i} position={p} />
        ))}
      </Instances>

      {/* balconies west + east */}
      {Array.from({ length: 5 }, (_, i) => 10.18 + i * 3).map((y, i) => (
        <group key={`balc${i}`}>
          {[-1, 1].map((s) =>
            [-3.4, 3.4].map((zc) => (
              <group key={`${s}${zc}`}>
                <mesh position={[s * 13.15, y - 0.18, zc]} castShadow>
                  <boxGeometry args={[2.3, 0.18, 2.7]} />
                  <Mat c={PAL.slab} r={0.8} clip={clip} />
                </mesh>
                <mesh position={[s * 14.24, y + 0.32, zc]} castShadow>
                  <boxGeometry args={[0.08, 0.95, 2.7]} />
                  <Mat c={PAL.glassDark} r={0.3} m={0.4} o={0.55} clip={clip} />
                </mesh>
                <mesh position={[s * 14.24, y + 0.85, zc]}>
                  <boxGeometry args={[0.16, 0.07, 2.8]} />
                  <Mat c={PAL.woodDark} r={0.6} clip={clip} />
                </mesh>
              </group>
            ))
          )}
        </group>
      ))}
      <Instances limit={balconySlats.length}>
        <boxGeometry args={[0.05, 0.85, 0.05]} />
        <meshStandardMaterial color={PAL.woodDark} roughness={0.65} clippingPlanes={clip} />
        {balconySlats.map((s, i) => (
          <Instance key={i} position={s.p} />
        ))}
      </Instances>

      {/* colonnade columns */}
      <Instances limit={9} castShadow>
        <cylinderGeometry args={[0.28, 0.28, 3.5, 12]} />
        <meshStandardMaterial color={PAL.pier} roughness={0.8} clippingPlanes={clip} clipShadows />
        {Array.from({ length: 9 }, (_, i) => -12 + i * 3).map((x, i) => (
          <Instance key={i} position={[x, 1.75, 8.2]} />
        ))}
      </Instances>

      {/* tower roof slab */}
      <mesh position={[0, 25, 0]} castShadow receiveShadow>
        <boxGeometry args={[24.6, 0.4, 15.6]} />
        <Mat c={PAL.concrete} r={0.8} clip={clip} />
        <Edges color={PAL.pier} />
      </mesh>
    </group>
  );
}

/* ------------------------------------------------------------------ */
/*  west wing (3 storeys, green roof)                                  */
/* ------------------------------------------------------------------ */
function Wing({ clip }: { clip: Clip }) {
  return (
    <group>
      <mesh position={[16, 1.925, 2]}>
        <boxGeometry args={[9.7, 3.15, 13.7]} />
        <Mat c={PAL.glass} r={0.2} m={0.5} clip={clip} />
      </mesh>
      <mesh position={[16, 3.5, 2]} castShadow>
        <boxGeometry args={[10.5, 0.3, 14.5]} />
        <Mat c={PAL.slab} r={0.8} clip={clip} />
        <Edges color={PAL.pier} />
      </mesh>
      <mesh position={[16, 5.425, 2]}>
        <boxGeometry args={[9.7, 2.75, 13.7]} />
        <Mat c={PAL.glass} r={0.2} m={0.5} clip={clip} />
      </mesh>
      <mesh position={[16, 7, 2]} castShadow receiveShadow>
        <boxGeometry args={[10.8, 0.35, 14.8]} />
        <Mat c={PAL.concrete} r={0.8} clip={clip} />
        <Edges color={PAL.pier} />
      </mesh>
      {/* wing green roof */}
      <mesh position={[16, 7.24, 2]} receiveShadow>
        <boxGeometry args={[9.6, 0.14, 13.6]} />
        <Mat c={PAL.grass} r={0.95} clip={clip} />
      </mesh>
      {[
        [13, 7.5, -2],
        [18.5, 7.5, 5.5],
        [19, 7.5, -3],
      ].map((p, i) => (
        <mesh key={i} position={p as [number, number, number]} castShadow scale={[1, 0.72, 1]}>
          <sphereGeometry args={[0.62, 10, 8]} />
          <Mat c={i % 2 ? PAL.green2 : PAL.green} r={0.95} clip={clip} />
        </mesh>
      ))}
      {/* skylights */}
      {[
        [14.2, 7.55, 2.2],
        [17.8, 7.55, 2.2],
      ].map((p, i) => (
        <mesh key={`sk${i}`} position={p as [number, number, number]}>
          <boxGeometry args={[2.2, 0.5, 3]} />
          <Mat c={PAL.glassDark} r={0.15} m={0.5} clip={clip} />
        </mesh>
      ))}
      {/* parapet */}
      {[
        [16, 7.72, 9.28, 10.8, 0.7, 0.16],
        [16, 7.72, -5.28, 10.8, 0.7, 0.16],
        [21.28, 7.72, 2, 0.16, 0.7, 14.4],
      ].map((b, i) => (
        <mesh key={`par${i}`} position={[b[0], b[1], b[2]]}>
          <boxGeometry args={[b[3], b[4], b[5]]} />
          <Mat c={PAL.dark} r={0.7} clip={clip} />
        </mesh>
      ))}
    </group>
  );
}

/* ------------------------------------------------------------------ */
/*  rooftop amenities                                                  */
/* ------------------------------------------------------------------ */
function Pergola({
  pos,
  w = 6.4,
  d = 3.4,
  clip,
}: {
  pos: [number, number, number];
  w?: number;
  d?: number;
  clip: Clip;
}) {
  const posts: [number, number][] = [
    [-w / 2 + 0.2, -d / 2 + 0.2],
    [w / 2 - 0.2, -d / 2 + 0.2],
    [-w / 2 + 0.2, d / 2 - 0.2],
    [w / 2 - 0.2, d / 2 - 0.2],
    [0, -d / 2 + 0.2],
    [0, d / 2 - 0.2],
  ];
  const slats = Array.from({ length: 13 }, (_, i) => -w / 2 + 0.3 + (i * (w - 0.6)) / 12);
  return (
    <group position={pos}>
      {posts.map((p, i) => (
        <mesh key={i} position={[p[0], 1.3, p[1]]} castShadow>
          <boxGeometry args={[0.16, 2.6, 0.16]} />
          <Mat c={PAL.woodDark} r={0.65} clip={clip} />
        </mesh>
      ))}
      {[-d / 2 + 0.2, d / 2 - 0.2].map((z, i) => (
        <mesh key={`b${i}`} position={[0, 2.62, z]} castShadow>
          <boxGeometry args={[w, 0.26, 0.14]} />
          <Mat c={PAL.woodDark} r={0.65} clip={clip} />
        </mesh>
      ))}
      {slats.map((x, i) => (
        <mesh key={`s${i}`} position={[x, 2.8, 0]} castShadow>
          <boxGeometry args={[0.07, 0.1, d + 0.3]} />
          <Mat c={PAL.wood} r={0.65} clip={clip} />
        </mesh>
      ))}
    </group>
  );
}

function Umbrella({ pos, clip }: { pos: [number, number, number]; clip: Clip }) {
  return (
    <group position={pos}>
      <mesh position={[0, 1.15, 0]} castShadow>
        <cylinderGeometry args={[0.045, 0.045, 2.3, 8]} />
        <Mat c={PAL.dark} r={0.5} m={0.3} clip={clip} />
      </mesh>
      <mesh position={[0, 2.32, 0]} castShadow>
        <coneGeometry args={[1.5, 0.55, 8, 1, true]} />
        <Mat c="#EDEAE0" r={0.8} clip={clip} side={THREE.DoubleSide} />
      </mesh>
      <mesh position={[0, 2.62, 0]}>
        <sphereGeometry args={[0.05, 8, 6]} />
        <Mat c={PAL.dark} clip={clip} />
      </mesh>
    </group>
  );
}

function Bench({ pos, rot = 0, clip }: { pos: [number, number, number]; rot?: number; clip: Clip }) {
  return (
    <group position={pos} rotation={[0, rot, 0]}>
      <mesh position={[0, 0.42, 0]} castShadow>
        <boxGeometry args={[1.8, 0.09, 0.52]} />
        <Mat c={PAL.wood} r={0.6} clip={clip} />
      </mesh>
      {[-0.75, 0.75].map((x, i) => (
        <mesh key={i} position={[x, 0.2, 0]}>
          <boxGeometry args={[0.12, 0.4, 0.46]} />
          <Mat c={PAL.dark} r={0.7} clip={clip} />
        </mesh>
      ))}
    </group>
  );
}

function Planter({ pos, clip, s = 1 }: { pos: [number, number, number]; clip: Clip; s?: number }) {
  return (
    <group position={pos} scale={s}>
      <mesh position={[0, 0.26, 0]} castShadow>
        <boxGeometry args={[1.7, 0.52, 0.62]} />
        <Mat c={PAL.concrete} r={0.85} clip={clip} />
      </mesh>
      {[-0.5, 0.05, 0.55].map((x, i) => (
        <mesh key={i} position={[x, 0.68, i === 1 ? 0.08 : -0.04]} scale={[1, 0.7, 1]} castShadow>
          <sphereGeometry args={[0.3, 9, 7]} />
          <Mat c={[PAL.green, PAL.green2, PAL.green3][i]} r={0.95} clip={clip} />
        </mesh>
      ))}
    </group>
  );
}

function Roofscape({ clip }: { clip: Clip }) {
  return (
    <group>
      {/* ---- podium roof (level 2 terrace) ---- */}
      <mesh position={[-6.5, 7.26, 3.4]} receiveShadow>
        <boxGeometry args={[13, 0.12, 8.5]} />
        <Mat c={PAL.grass} r={0.95} clip={clip} />
      </mesh>
      <mesh position={[8.5, 7.26, -4.2]} receiveShadow>
        <boxGeometry args={[9, 0.12, 6.5]} />
        <Mat c={PAL.grass} r={0.95} clip={clip} />
      </mesh>
      <Pergola pos={[-8.5, 7.2, -3.6]} clip={clip} />
      <Umbrella pos={[5.5, 7.2, 4.6]} clip={clip} />
      <Umbrella pos={[-0.5, 7.2, -5.2]} clip={clip} />
      <Bench pos={[-5.5, 7.2, -1.8]} rot={0.3} clip={clip} />
      <Bench pos={[8.5, 7.2, -2.5]} rot={-0.5} clip={clip} />
      <Bench pos={[2.5, 7.2, 5.8]} clip={clip} />
      {[-12.5, -8.5, 9, 12.8].map((x, i) => (
        <Planter key={i} pos={[x, 7.2, 8.4]} clip={clip} />
      ))}
      {[-13.8, -13.8].map((x, i) => (
        <Planter key={`w${i}`} pos={[x, 7.2, -6 + i * 5]} clip={clip} s={0.9} />
      ))}
      {/* roof parapet podium */}
      {[
        [0, 7.55, 9.35, 31, 0.75, 0.18],
        [0, 7.55, -9.35, 31, 0.75, 0.18],
        [-15.35, 7.55, 0, 0.18, 0.75, 18.9],
      ].map((b, i) => (
        <mesh key={`pp${i}`} position={[b[0], b[1], b[2]]}>
          <boxGeometry args={[b[3], b[4], b[5]]} />
          <Mat c={PAL.dark} r={0.7} clip={clip} />
        </mesh>
      ))}

      {/* ---- tower roof amenities ---- */}
      {[
        [0, 25.65, 7.65, 24.6, 0.9, 0.2],
        [0, 25.65, -7.65, 24.6, 0.9, 0.2],
        [12.2, 25.65, 0, 0.2, 0.9, 15.5],
        [-12.2, 25.65, 0, 0.2, 0.9, 15.5],
      ].map((b, i) => (
        <mesh key={`tp${i}`} position={[b[0], b[1], b[2]]}>
          <boxGeometry args={[b[3], b[4], b[5]]} />
          <Mat c={PAL.pier} r={0.7} clip={clip} />
        </mesh>
      ))}
      <Pergola pos={[-4.5, 25.2, -1.8]} w={5.6} d={3} clip={clip} />
      <Umbrella pos={[6.2, 25.2, 3.2]} clip={clip} />
      <Bench pos={[-4.5, 25.2, 0.6]} clip={clip} />
      <Bench pos={[3, 25.2, -4]} rot={1.2} clip={clip} />
      {[
        [-10.5, 25.2, 6],
        [10.5, 25.2, 6],
        [-10.5, 25.2, -6],
        [10.5, 25.2, -6],
      ].map((p, i) => (
        <Planter key={`rp${i}`} pos={p as [number, number, number]} clip={clip} />
      ))}
      {/* stair bulkhead */}
      <mesh position={[7.5, 26.55, -4]} castShadow>
        <boxGeometry args={[4, 2.7, 3.4]} />
        <Mat c={PAL.concrete} r={0.8} clip={clip} />
        <Edges color={PAL.pier} />
      </mesh>
      <mesh position={[6.6, 26.2, -2.28]}>
        <boxGeometry args={[1.1, 2.1, 0.08]} />
        <Mat c={PAL.dark} r={0.5} clip={clip} />
      </mesh>
      {/* solar array */}
      {[-8.5, -5.8].map((x, i) => (
        <group key={`sol${i}`}>
          {[0, 1.7].map((z, j) => (
            <mesh key={j} position={[x, 25.55, 3.6 + z]} rotation={[-0.32, 0, 0]} castShadow>
              <boxGeometry args={[2.3, 0.07, 1.35]} />
              <Mat c="#23303A" r={0.35} m={0.55} clip={clip} />
            </mesh>
          ))}
        </group>
      ))}
    </group>
  );
}

/* ------------------------------------------------------------------ */
/*  rainwater harvesting                                               */
/* ------------------------------------------------------------------ */
function Rainwater({ clip }: { clip: Clip }) {
  return (
    <group>
      <mesh position={[-17.6, 1.8, -6.5]} castShadow>
        <cylinderGeometry args={[1.3, 1.3, 3.6, 18]} />
        <Mat c={PAL.tank} r={0.4} m={0.35} clip={clip} />
      </mesh>
      <mesh position={[-17.6, 3.7, -6.5]}>
        <cylinderGeometry args={[1.36, 1.36, 0.18, 18]} />
        <Mat c={PAL.dark} r={0.5} clip={clip} />
      </mesh>
      {/* downpipe from podium roof */}
      <mesh position={[-15.2, 5.2, -8]}>
        <cylinderGeometry args={[0.08, 0.08, 4.4, 8]} />
        <Mat c={PAL.dark} r={0.5} clip={clip} />
      </mesh>
      <mesh position={[-16.4, 3.05, -7.3]} rotation={[0, 0.6, Math.PI / 2 - 0.5]}>
        <cylinderGeometry args={[0.08, 0.08, 2.6, 8]} />
        <Mat c={PAL.dark} r={0.5} clip={clip} />
      </mesh>
      {/* gravel infiltration bed + rain garden */}
      <mesh position={[-17.6, 0.08, -6.5]} receiveShadow>
        <cylinderGeometry args={[2.6, 2.8, 0.16, 20]} />
        <Mat c="#B9B4A8" r={1} clip={clip} />
      </mesh>
      {[
        [-19.6, 0.5, -4.6],
        [-15.9, 0.45, -4.2],
        [-19.2, 0.4, -8.6],
      ].map((p, i) => (
        <mesh key={i} position={p as [number, number, number]} scale={[1, 0.66, 1]}>
          <sphereGeometry args={[0.5, 9, 7]} />
          <Mat c={[PAL.green2, PAL.green3, PAL.green][i]} r={0.95} clip={clip} />
        </mesh>
      ))}
    </group>
  );
}

/* ------------------------------------------------------------------ */
/*  helical access ramp                                                */
/* ------------------------------------------------------------------ */
function ribbonGeometry(rOut: number, rIn: number, lift: number, n = 72) {
  const a0 = THREE.MathUtils.degToRad(190);
  const a1 = THREE.MathUtils.degToRad(90);
  const pos: number[] = [];
  const idx: number[] = [];
  for (let i = 0; i <= n; i++) {
    const t = i / n;
    const a = a0 + (a1 - a0) * t;
    const y = lift * t;
    const cx = 2 + Math.cos(a);
    const cz = 20 - Math.sin(a);
    pos.push(2 + rOut * Math.cos(a), y, 20 - rOut * Math.sin(a));
    pos.push(2 + rIn * Math.cos(a), y, 20 - rIn * Math.sin(a));
    void cx;
    void cz;
  }
  for (let i = 0; i < n; i++) {
    const a = 2 * i;
    idx.push(a, a + 1, a + 2, a + 1, a + 3, a + 2);
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute("position", new THREE.Float32BufferAttribute(pos, 3));
  g.setIndex(idx);
  g.computeVertexNormals();
  return g;
}

function sideGeometry(r: number, lift: number, h: number, n = 72) {
  const a0 = THREE.MathUtils.degToRad(190);
  const a1 = THREE.MathUtils.degToRad(90);
  const pos: number[] = [];
  const idx: number[] = [];
  for (let i = 0; i <= n; i++) {
    const t = i / n;
    const a = a0 + (a1 - a0) * t;
    const y = lift * t;
    pos.push(2 + r * Math.cos(a), y, 20 - r * Math.sin(a));
    pos.push(2 + r * Math.cos(a), y - h, 20 - r * Math.sin(a));
  }
  for (let i = 0; i < n; i++) {
    const a = 2 * i;
    idx.push(a, a + 2, a + 1, a + 1, a + 2, a + 3);
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute("position", new THREE.Float32BufferAttribute(pos, 3));
  g.setIndex(idx);
  g.computeVertexNormals();
  return g;
}

function railCurve(r: number, lift: number, h: number) {
  const pts: THREE.Vector3[] = [];
  const a0 = THREE.MathUtils.degToRad(190);
  const a1 = THREE.MathUtils.degToRad(90);
  for (let i = 0; i <= 40; i++) {
    const t = i / 40;
    const a = a0 + (a1 - a0) * t;
    pts.push(new THREE.Vector3(2 + r * Math.cos(a), lift * t + h, 20 - r * Math.sin(a)));
  }
  return new THREE.CatmullRomCurve3(pts);
}

function HelicalRamp({ clip }: { clip: Clip }) {
  const deckTop = useMemo(() => ribbonGeometry(12.1, 9.9, 3.5), []);
  const deckBottom = useMemo(() => ribbonGeometry(12.1, 9.9, 3.5 - 0.001), []);
  const outerSide = useMemo(() => sideGeometry(12.1, 3.5, 0.3), []);
  const innerSide = useMemo(() => sideGeometry(9.9, 3.5, 0.3), []);
  const railOut = useMemo(() => new THREE.TubeGeometry(railCurve(12.05, 3.5, 0.95), 64, 0.05, 6), []);
  const railIn = useMemo(() => new THREE.TubeGeometry(railCurve(9.95, 3.5, 0.95), 64, 0.05, 6), []);

  const posts = useMemo(() => {
    const arr: [number, number, number][] = [];
    const a0 = THREE.MathUtils.degToRad(190);
    const a1 = THREE.MathUtils.degToRad(90);
    for (let i = 0; i <= 24; i++) {
      const t = i / 24;
      const a = a0 + (a1 - a0) * t;
      const y = 3.5 * t;
      arr.push([2 + 12.05 * Math.cos(a), y + 0.475, 20 - 12.05 * Math.sin(a)]);
      arr.push([2 + 9.95 * Math.cos(a), y + 0.475, 20 - 9.95 * Math.sin(a)]);
    }
    return arr;
  }, []);

  return (
    <group>
      <mesh geometry={deckTop} castShadow receiveShadow>
        <Mat c="#E4E1D8" r={0.85} clip={clip} side={THREE.DoubleSide} />
      </mesh>
      <mesh geometry={deckBottom} position={[0, -0.3, 0]}>
        <Mat c="#D6D2C7" r={0.85} clip={clip} side={THREE.DoubleSide} />
      </mesh>
      <mesh geometry={outerSide} castShadow>
        <Mat c="#DCD8CD" r={0.85} clip={clip} side={THREE.DoubleSide} />
      </mesh>
      <mesh geometry={innerSide}>
        <Mat c="#DCD8CD" r={0.85} clip={clip} side={THREE.DoubleSide} />
      </mesh>
      <mesh geometry={railOut} castShadow>
        <Mat c={PAL.dark} r={0.5} m={0.3} clip={clip} />
      </mesh>
      <mesh geometry={railIn}>
        <Mat c={PAL.dark} r={0.5} m={0.3} clip={clip} />
      </mesh>
      <Instances limit={posts.length}>
        <cylinderGeometry args={[0.035, 0.035, 0.95, 6]} />
        <meshStandardMaterial color={PAL.dark} roughness={0.5} metalness={0.3} clippingPlanes={clip} />
        {posts.map((p, i) => (
          <Instance key={i} position={p} />
        ))}
      </Instances>

      {/* landing slab + entrance */}
      <mesh position={[2, 3.36, 10.35]} castShadow receiveShadow>
        <boxGeometry args={[6, 0.28, 2.7]} />
        <Mat c={PAL.slab} r={0.8} clip={clip} />
      </mesh>
      <mesh position={[2, 1.9, 9.02]}>
        <boxGeometry args={[5.4, 3.4, 0.22]} />
        <Mat c="#242B27" r={0.4} m={0.2} clip={clip} />
      </mesh>
      {/* entrance canopy + slim columns */}
      <mesh position={[2, 6.32, 10.4]} castShadow>
        <boxGeometry args={[7, 0.22, 3.2]} />
        <Mat c={PAL.slab} r={0.75} clip={clip} />
        <Edges color={PAL.pier} />
      </mesh>
      {[-1.2, 5.2].map((x, i) => (
        <mesh key={i} position={[x, 4.95, 11.7]} castShadow>
          <cylinderGeometry args={[0.07, 0.07, 2.75, 8]} />
          <Mat c={PAL.dark} r={0.5} m={0.3} clip={clip} />
        </mesh>
      ))}
    </group>
  );
}

/* ------------------------------------------------------------------ */
/*  landscape: ground, trees, people                                   */
/* ------------------------------------------------------------------ */
function Person({ pos, rot = 0, s = 1, clip }: { pos: [number, number, number]; rot?: number; s?: number; clip: Clip }) {
  return (
    <group position={pos} rotation={[0, rot, 0]} scale={s}>
      <mesh position={[0, 0.78, 0]} castShadow>
        <capsuleGeometry args={[0.16, 0.7, 4, 8]} />
        <Mat c={PAL.person} r={1} clip={clip} />
      </mesh>
      <mesh position={[0, 1.57, 0]} castShadow>
        <sphereGeometry args={[0.115, 10, 8]} />
        <Mat c={PAL.person} r={1} clip={clip} />
      </mesh>
    </group>
  );
}

function Tree({
  pos,
  s = 1,
  kind = "round",
  clip,
}: {
  pos: [number, number, number];
  s?: number;
  kind?: "round" | "cone";
  clip: Clip;
}) {
  if (kind === "cone") {
    return (
      <group position={pos} scale={s}>
        <mesh position={[0, 0.7, 0]} castShadow>
          <cylinderGeometry args={[0.12, 0.18, 1.4, 8]} />
          <Mat c="#6B5641" r={0.9} clip={clip} />
        </mesh>
        <mesh position={[0, 2, 0]} castShadow>
          <coneGeometry args={[0.95, 2.4, 9]} />
          <Mat c={PAL.green3} r={0.95} clip={clip} />
        </mesh>
        <mesh position={[0, 3.3, 0]} castShadow>
          <coneGeometry args={[0.62, 1.7, 9]} />
          <Mat c="#2C5240" r={0.95} clip={clip} />
        </mesh>
      </group>
    );
  }
  return (
    <group position={pos} scale={s}>
      <mesh position={[0, 0.8, 0]} castShadow>
        <cylinderGeometry args={[0.13, 0.2, 1.6, 8]} />
        <Mat c="#6B5641" r={0.9} clip={clip} />
      </mesh>
      <mesh position={[0, 2.25, 0]} castShadow>
        <sphereGeometry args={[1.45, 12, 10]} />
        <Mat c={PAL.green} r={0.95} clip={clip} />
      </mesh>
      <mesh position={[0.9, 1.85, 0.35]} castShadow>
        <sphereGeometry args={[1.05, 11, 9]} />
        <Mat c={PAL.green2} r={0.95} clip={clip} />
      </mesh>
      <mesh position={[-0.85, 1.95, -0.3]} castShadow>
        <sphereGeometry args={[0.95, 11, 9]} />
        <Mat c={PAL.green3} r={0.95} clip={clip} />
      </mesh>
    </group>
  );
}

export function Landscape({ clip }: { clip: Clip }) {
  return (
    <group>
      {/* ground + plaza + road */}
      <mesh rotation={[-Math.PI / 2, 0, 0]} position={[0, -0.02, 0]} receiveShadow>
        <circleGeometry args={[190, 64]} />
        <Mat c={PAL.ground} r={1} clip={clip} />
      </mesh>
      <mesh position={[0, 0.02, 7]} receiveShadow>
        <boxGeometry args={[52, 0.06, 40]} />
        <Mat c={PAL.plaza} r={0.95} clip={clip} />
      </mesh>
      <mesh position={[0, 0.015, -16]} receiveShadow>
        <boxGeometry args={[90, 0.05, 7.5]} />
        <Mat c={PAL.road} r={0.95} clip={clip} />
      </mesh>
      <mesh position={[0, 0.03, -11.9]} receiveShadow>
        <boxGeometry args={[90, 0.05, 3]} />
        <Mat c="#E2DED4" r={0.95} clip={clip} />
      </mesh>
      {/* lawn patches */}
      <mesh rotation={[-Math.PI / 2, 0, 0]} position={[24, 0.068, 17]} receiveShadow>
        <circleGeometry args={[9, 24]} />
        <Mat c="#AEBBA2" r={1} clip={clip} />
      </mesh>
      <mesh rotation={[-Math.PI / 2, 0, 0]} position={[-24, 0.068, 10]} receiveShadow>
        <circleGeometry args={[7, 24]} />
        <Mat c="#AEBBA2" r={1} clip={clip} />
      </mesh>

      {/* trees */}
      <Tree pos={[-22, 0, 14]} s={1.15} clip={clip} />
      <Tree pos={[-19, 0, 22]} s={0.9} clip={clip} />
      <Tree pos={[24, 0, 14]} s={1.2} clip={clip} />
      <Tree pos={[27, 0, 22]} s={0.95} clip={clip} />
      <Tree pos={[18, 0, 24]} s={1} clip={clip} />
      <Tree pos={[26, 0, -8]} kind="cone" s={1.1} clip={clip} />
      <Tree pos={[-25, 0, 1]} kind="cone" s={1.25} clip={clip} />
      <Tree pos={[-21, 0, -6]} s={1} clip={clip} />
      <Tree pos={[30, 0, 2]} s={0.85} clip={clip} />

      {/* street shrubs */}
      {[
        [-12, 0.4, 21],
        [9, 0.38, 22.5],
        [14, 0.42, 20],
        [-17, 0.4, 19],
      ].map((p, i) => (
        <mesh key={i} position={p as [number, number, number]} scale={[1, 0.62, 1]}>
          <sphereGeometry args={[0.55, 9, 7]} />
          <Mat c={[PAL.green2, PAL.green, PAL.green3, PAL.green2][i]} r={0.95} clip={clip} />
        </mesh>
      ))}

      {/* wayfinding monolith */}
      <group position={[-9, 0, 19]} rotation={[0, 0.35, 0]}>
        <mesh position={[0, 1.2, 0]} castShadow>
          <boxGeometry args={[0.35, 2.4, 1.5]} />
          <Mat c="#1E4634" r={0.6} clip={clip} />
        </mesh>
        <mesh position={[0.19, 1.55, 0]}>
          <boxGeometry args={[0.02, 0.5, 1.1]} />
          <Mat c={PAL.plaza} r={0.8} clip={clip} />
        </mesh>
      </group>

      {/* people for scale */}
      <Person pos={[6, 0.06, 15]} rot={0.6} clip={clip} />
      <Person pos={[8.3, 0.06, 16.1]} rot={-2.4} s={0.94} clip={clip} />
      <Person pos={[-2.5, 0.06, 16.5]} rot={1.8} clip={clip} />
      <Person pos={[-5, 0.06, 13.2]} rot={0.2} s={1.04} clip={clip} />
      <Person pos={[12.5, 0.06, 12.5]} rot={-1.2} s={0.96} clip={clip} />
      <Person pos={[-11, 0.06, 17.5]} rot={0.9} clip={clip} />
      <Person pos={[3.2, 0.06, 20]} rot={2.9} s={0.9} clip={clip} />
      {/* on the ramp */}
      <Person pos={[-6.43, 1.78, 12.93]} rot={1.1} clip={clip} />
      <Person pos={[-1.76, 2.83, 9.66]} rot={1.35} s={0.95} clip={clip} />
      {/* on landing */}
      <Person pos={[4.6, 3.52, 10.4]} rot={-2.7} clip={clip} />
      {/* podium roof terrace */}
      <Person pos={[-5.8, 7.32, 2.2]} rot={0.5} clip={clip} />
      <Person pos={[8.2, 7.32, -2.2]} rot={-2} s={0.95} clip={clip} />
      <Person pos={[-3.2, 7.32, -4.6]} rot={1.4} clip={clip} />
      {/* tower roof */}
      <Person pos={[1.2, 25.32, 2.4]} rot={-0.8} clip={clip} />
      <Person pos={[-6.2, 25.32, -3]} rot={0.7} s={0.97} clip={clip} />
    </group>
  );
}

/* ------------------------------------------------------------------ */
/*  technical overlays                                                 */
/* ------------------------------------------------------------------ */
function rectLoop(w: number, d: number, y: number): [number, number, number][] {
  const x = w / 2;
  const z = d / 2;
  return [
    [-x, y, -z],
    [x, y, -z],
    [x, y, z],
    [-x, y, z],
    [-x, y, -z],
  ];
}

export function WireOverlay() {
  const floors = useMemo(() => {
    const ys: number[] = [0.2, 3.5, 7];
    for (let y = 10; y <= 25; y += 3) ys.push(y);
    return ys;
  }, []);
  return (
    <group>
      {[
        { p: [0, 3.5, 0] as const, s: [30, 7, 18] as const },
        { p: [0, 16, 0] as const, s: [24, 18, 15] as const },
        { p: [16, 3.5, 2] as const, s: [10, 7, 14] as const },
      ].map((b, i) => (
        <mesh key={i} position={b.p as unknown as [number, number, number]}>
          <boxGeometry args={b.s as unknown as [number, number, number]} />
          <meshBasicMaterial color={PAL.wire} wireframe transparent opacity={0.28} depthWrite={false} />
        </mesh>
      ))}
      {floors.map((y, i) => (
        <Line
          key={`f${i}`}
          points={y <= 7 ? rectLoop(30, 18, y) : rectLoop(24, 15, y)}
          color={PAL.wire}
          lineWidth={1}
          transparent
          opacity={0.75}
        />
      ))}
    </group>
  );
}

export function StructureOverlay() {
  const positions = useMemo(() => {
    const seg: number[] = [];
    const v = (x: number, y1: number, y2: number, z: number) => seg.push(x, y1, z, x, y2, z);
    const bx = (x1: number, x2: number, y: number, z: number) => seg.push(x1, y, z, x2, y, z);
    const bz = (x: number, y: number, z1: number, z2: number) => seg.push(x, y, z1, x, y, z2);

    // tower columns + beams
    const tx = [-12, -6, 0, 6, 12];
    const tz = [-7.5, -2.5, 2.5, 7.5];
    const ty = [7, 10, 13, 16, 19, 22, 25];
    tx.forEach((x) => tz.forEach((z) => v(x, 7, 25, z)));
    ty.forEach((y) => {
      tz.forEach((z) => bx(-12, 12, y, z));
      tx.forEach((x) => bz(x, y, -7.5, 7.5));
    });
    // podium
    const px = [-15, -7.5, 0, 7.5, 15];
    const pz = [-9, 0, 9];
    px.forEach((x) => pz.forEach((z) => v(x, 0, 7, z)));
    [3.5, 7].forEach((y) => {
      pz.forEach((z) => bx(-15, 15, y, z));
      px.forEach((x) => bz(x, y, -9, 9));
    });
    // wing
    [11, 16, 21].forEach((x) => [-5, 2, 9].forEach((z) => v(x, 0, 7, z)));
    [3.5, 7].forEach((y) => {
      [-5, 2, 9].forEach((z) => bx(11, 21, y, z));
      [11, 16, 21].forEach((x) => bz(x, y, -5, 9));
    });
    return new Float32Array(seg);
  }, []);

  return (
    <lineSegments>
      <bufferGeometry>
        <bufferAttribute attach="attributes-position" args={[positions, 3]} />
      </bufferGeometry>
      <lineBasicMaterial color={PAL.red} transparent opacity={0.55} />
    </lineSegments>
  );
}

function boxEdges(
  cx: number,
  cy: number,
  cz: number,
  w: number,
  h: number,
  d: number
): [number, number, number][][] {
  const x0 = cx - w / 2;
  const x1 = cx + w / 2;
  const y0 = cy - h / 2;
  const y1 = cy + h / 2;
  const z0 = cz - d / 2;
  const z1 = cz + d / 2;
  const c = (x: number, y: number, z: number): [number, number, number] => [x, y, z];
  return [
    // bottom + top loops
    [c(x0, y0, z0), c(x1, y0, z0), c(x1, y0, z1), c(x0, y0, z1), c(x0, y0, z0)],
    [c(x0, y1, z0), c(x1, y1, z0), c(x1, y1, z1), c(x0, y1, z1), c(x0, y1, z0)],
    // verticals
    [c(x0, y0, z0), c(x0, y1, z0)],
    [c(x1, y0, z0), c(x1, y1, z0)],
    [c(x1, y0, z1), c(x1, y1, z1)],
    [c(x0, y0, z1), c(x0, y1, z1)],
  ];
}

export function ScopeBoxes() {
  const A = useMemo(() => boxEdges(0, 16.3, 0, 27, 20.6, 17), []);
  const B = useMemo(() => boxEdges(-1, 3, 16.5, 32, 6, 13), []);
  return (
    <group>
      {[...A, ...B].map((pts, i) => (
        <Line
          key={i}
          points={pts}
          color={PAL.moss}
          lineWidth={1.4}
          dashed
          dashSize={0.75}
          gapSize={0.4}
          transparent
          opacity={0.9}
        />
      ))}
      {/* corner grips on scope A */}
      {[
        [-13.5, 6, -8.5],
        [13.5, 6, -8.5],
        [13.5, 6, 8.5],
        [-13.5, 6, 8.5],
        [-13.5, 26.6, -8.5],
        [13.5, 26.6, -8.5],
        [13.5, 26.6, 8.5],
        [-13.5, 26.6, 8.5],
      ].map((p, i) => (
        <mesh key={i} position={p as [number, number, number]}>
          <boxGeometry args={[0.55, 0.55, 0.55]} />
          <meshBasicMaterial color={PAL.moss} />
        </mesh>
      ))}
    </group>
  );
}

/* ------------------------------------------------------------------ */
/*  assembled complex                                                  */
/* ------------------------------------------------------------------ */
export function BuildingComplex({
  clip,
  wire,
  structure,
  scope,
}: {
  clip: Clip;
  wire: boolean;
  structure: boolean;
  scope: boolean;
}) {
  return (
    <group>
      <FacadeStrips clip={clip} />
      <Wing clip={clip} />
      <Roofscape clip={clip} />
      <Rainwater clip={clip} />
      <HelicalRamp clip={clip} />
      <Landscape clip={clip} />
      {wire && <WireOverlay />}
      {structure && <StructureOverlay />}
      {scope && <ScopeBoxes />}
    </group>
  );
}
GB_EOF

# ---------------- src/components/HUD.tsx ----------------
cat > "$TARGET/src/components/HUD.tsx" <<'GB_EOF'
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
GB_EOF

echo "→ Escribiendo src/components/Sections.tsx …"

# ---------------- src/components/Sections.tsx ----------------
cat > "$TARGET/src/components/Sections.tsx" <<'GB_EOF'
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
GB_EOF

echo "→ Proyecto creado en ./$TARGET"

# ---------------- generar ZIP si está disponible ----------------
if command -v zip >/dev/null 2>&1; then
  ( cd "$(dirname "$TARGET")" && zip -rq "$(basename "$TARGET")-src.zip" "$(basename "$TARGET")" )
  echo "→ ZIP generado: $(basename "$TARGET")-src.zip"
else
  echo "→ (zip no instalado — se omite la compresión; instala 'zip' o comprime la carpeta manualmente)"
fi

cat <<'GB_MSG'

✔  LISTO — despliegue local:

   cd greenbridge-app
   npm install
   npm run dev          →  http://localhost:3000

   Producción:
   npm run build  ·  npm run preview

   Requisitos: Node.js ≥ 18 · conexión a internet la primera vez
   (fuentes de Google y las 3 imágenes de la galería se cargan de red).
GB_MSG
