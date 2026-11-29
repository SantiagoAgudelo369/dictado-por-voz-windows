// Aplica la marca ORION al codigo fuente de Handy antes de compilar.
// Idempotente: correrlo dos veces deja el mismo resultado.
//   node marcar-fuente-orion.js
//
// Paleta, del manual Silencio Sideral: negro #000000, luz #FFFFFF y el
// gradiente cromo #1A1A1D -> #FFFFFF -> #4C4C52. Regla dura del Senor:
// el metal va como gradiente, jamas como tinta plana.

const fs = require("fs");
const path = require("path");

const RAIZ = "D:\\dictado-local\\src\\Handy";
const p = (...x) => path.join(RAIZ, ...x);

let cambios = 0;
const leer = (f) => fs.readFileSync(f, "utf8");
const guardar = (f, txt, antes) => {
  if (txt === antes) return false;
  if (!fs.existsSync(f + ".orig")) fs.copyFileSync(f, f + ".orig");
  fs.writeFileSync(f, txt, "utf8");
  cambios++;
  return true;
};

// ---------------------------------------------------------------- 1. paleta
const TEMA = p("src", "styles", "theme.css");
{
  const antes = leer(TEMA);
  let t = antes;
  const paleta = {
    "--light-color-text: #0f0f0f;": "--light-color-text: #0a0a0c;",
    "--light-color-background: #fbfbfb;": "--light-color-background: #ffffff;",
    "--light-color-logo-primary: #faa2ca;": "--light-color-logo-primary: #4c4c52;",
    "--light-color-logo-stroke: #382731;": "--light-color-logo-stroke: #1a1a1d;",
    "--dark-color-text: #fbfbfb;": "--dark-color-text: #ffffff;",
    "--dark-color-background: #2c2b29;": "--dark-color-background: #0a0a0c;",
    "--dark-color-logo-primary: #f28cbb;": "--dark-color-logo-primary: #c9c9d1;",
    "--dark-color-logo-stroke: #fad1ed;": "--dark-color-logo-stroke: #ffffff;",
    "--color-background-ui: #da5893;": "--color-background-ui: #4c4c52;",
  };
  for (const [de, a] of Object.entries(paleta)) t = t.split(de).join(a);
  console.log(guardar(TEMA, t, antes) ? "  paleta cromo aplicada    theme.css" : "  paleta ya estaba         theme.css");
}

// ------------------------------------------------- 2. cromado en el overlay
const OV = p("src", "overlay", "RecordingOverlay.css");
{
  const antes = leer(OV);
  let t = antes;

  if (!t.includes("--orion-cromo-punto")) {
    t = t.replace(
      "--s-accent: var(--color-logo-primary);",
      "--s-accent: var(--color-logo-primary);\n\n" +
        "  /* ORION: el metal va como gradiente, nunca como tinta plana */\n" +
        "  --orion-cromo-punto: radial-gradient(circle at 32% 26%, #ffffff 0%, #c9c9d1 46%, #4c4c52 100%);\n" +
        "  --orion-cromo-barra: linear-gradient(180deg, #4c4c52 0%, #ffffff 52%, #1a1a1d 100%);"
    );
  }

  t = t.replace(
    /(\.sdot\.ready\s*\{[^}]*?)background:\s*var\(--s-accent\);/,
    "$1background: var(--orion-cromo-punto);"
  );
  t = t.replace(
    /(\.swave i\s*\{[^}]*?)background:\s*var\(--s-accent\);/,
    "$1background: var(--orion-cromo-barra);"
  );

  console.log(guardar(OV, t, antes) ? "  cromado en punto y onda  RecordingOverlay.css" : "  cromado ya estaba        RecordingOverlay.css");
}

// ------------------------------------------------------------- 3. el nombre
const CONF = p("src-tauri", "tauri.conf.json");
{
  const antes = leer(CONF);
  // el identifier NO se toca: com.pais.handy es donde vive la configuracion
  // que ya quedo andando (modelo, prompt en espanol, atajos).
  const t = antes.replace('"productName": "Handy"', '"productName": "Orion Dictado"');
  console.log(guardar(CONF, t, antes) ? "  nombre -> Orion Dictado  tauri.conf.json" : "  nombre ya estaba         tauri.conf.json");
}

// ----------------------------------------------------------- verificacion
console.log("\n--- VERIFICACION (releido del disco) ---");
const tema = leer(TEMA);
const ov = leer(OV);
const conf = leer(CONF);
const rosaViva = /#faa2ca|#f28cbb|#da5893/.test(tema);
console.log("rosa fuera de theme.css :", !rosaViva);
console.log("punto cromado           :", ov.includes("background: var(--orion-cromo-punto)"));
console.log("onda cromada            :", ov.includes("background: var(--orion-cromo-barra)"));
console.log("productName             :", (conf.match(/"productName":\s*"([^"]+)"/) || [])[1]);
console.log("identifier intacto      :", conf.includes('"identifier": "com.pais.handy"'));
console.log("\narchivos tocados:", cambios, "(los originales quedaron como *.orig)");
