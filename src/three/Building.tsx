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
