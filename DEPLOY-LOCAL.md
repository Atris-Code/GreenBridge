# GreenBridge — Despliegue local

Este entorno no puede exportar un archivo `.zip` binario directamente, por eso el proyecto
incluye un **script autoinstalador** que recrea la copia completa en tu máquina y genera el
`.zip` por ti (si el sistema tiene el comando `zip`; en macOS y casi todo Linux viene incluido).

## 1 · Generar la copia del proyecto (+ ZIP)

```bash
bash setup-greenbridge.sh            # crea ./greenbridge-app  y  greenbridge-app-src.zip
bash setup-greenbridge.sh mi-copia   # opcional: elegir otro nombre de carpeta
```

El script escribe los 10 archivos del proyecto con su contenido exacto:

```
greenbridge-app/
├── index.html
├── package.json            (dependencias limpias y fijadas)
├── vite.config.js
├── tsconfig.json
└── src/
    ├── main.tsx
    ├── index.css           (tema Tailwind v4 + animaciones)
    ├── App.tsx
    ├── hooks/useReveal.ts
    ├── three/Scene.tsx     (canvas, sol dinámico, plano de corte, controles)
    ├── three/Building.tsx  (modelo BIM: torre, podio, rampa, cubiertas…)
    └── components/
        ├── HUD.tsx         (panel VYKONTROLLER + barra de estado)
        └── Sections.tsx    (secciones de contenido y footer)
```

> **Windows:** ejecútalo desde **Git Bash** o **WSL** (`bash setup-greenbridge.sh`).

## 2 · Instalar y correr

```bash
cd greenbridge-app
npm install
npm run dev        # → http://localhost:3000
```

Producción:

```bash
npm run build      # genera ./dist (sitio estático, servible con cualquier host)
npm run preview    # vista previa local del build
```

Requisitos: **Node.js ≥ 18** y conexión a internet durante `npm install`.

## 3 · Notas

- **Fuentes** (Space Grotesk / IBM Plex) y las **3 imágenes de la galería** se cargan de red.
  Para un despliegue 100 % offline: descarga las imágenes de `RENDERS` en
  `src/components/Sections.tsx`, guárdalas en `public/` y cambia las URLs a rutas locales.
- El visor 3D usa WebGL: cualquier navegador moderno (Chrome, Edge, Firefox, Safari).
- Stack: Vite 6 · React 18 · TypeScript · Tailwind CSS v4 · three.js (react-three-fiber 8 / drei 9).
