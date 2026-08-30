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
