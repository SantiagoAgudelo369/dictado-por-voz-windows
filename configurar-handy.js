// Deja Handy configurado: espanol, GPU, reescritor local con Ollama.
// Correr con Handy CERRADO.  node configurar-handy.js
// Idempotente y con copia de seguridad.

const fs = require("fs");
const path = require("path");

const CFG = path.join(process.env.APPDATA, "com.pais.handy", "settings_store.json");
const PROMPT_FILE = "D:\\dictado-local\\prompt-dictado-es.txt";
const PROMPT_ID = "dictado_es";

if (!fs.existsSync(CFG)) throw new Error("No existe el settings de Handy: " + CFG);

const sello = new Date().toISOString().replace(/[:.]/g, "-").slice(0, 19);
const bak = CFG + ".bak-" + sello;
fs.copyFileSync(CFG, bak);
console.log("copia de seguridad:", bak);

const store = JSON.parse(fs.readFileSync(CFG, "utf8"));
const s = store.settings;

const cambios = {
  selected_model: "turbo",
  selected_language: "es",
  transcribe_gpu_device: 1,
  experimental_enabled: true,
  post_process_enabled: true,
  post_process_provider_id: "custom",
  post_process_selected_prompt_id: PROMPT_ID,
  push_to_talk: true,
  extra_recording_buffer_ms: 300,
  vad_enabled: true,
  audio_feedback: true,
  autostart_enabled: true,
  append_trailing_space: true,
};
for (const [k, v] of Object.entries(cambios)) {
  console.log("  " + k.padEnd(33), JSON.stringify(s[k]), "->", JSON.stringify(v));
  s[k] = v;
}

s.post_process_models = s.post_process_models || {};
s.post_process_models.custom = "qwen2.5:3b-instruct";
console.log("  post_process_models.custom        -> qwen2.5:3b-instruct");

const texto = fs.readFileSync(PROMPT_FILE, "utf8");
s.post_process_prompts = (s.post_process_prompts || []).filter((p) => p.id !== PROMPT_ID);
s.post_process_prompts.push({ id: PROMPT_ID, name: "Dictado en español", prompt: texto });
console.log("  post_process_prompts              -> +Dictado en español");

// ctrl+space choca con el cambio de idioma de Windows y con los IDE
s.bindings.transcribe.current_binding = "ctrl+alt+space";
s.bindings.transcribe_with_post_process.current_binding = "ctrl+shift+space";
console.log("  binding transcribe                -> ctrl+alt+space");
console.log("  binding transcribe_with_post_process -> ctrl+shift+space");

fs.writeFileSync(CFG, JSON.stringify(store, null, 2), "utf8");
console.log("\nescrito:", CFG);

const v = JSON.parse(fs.readFileSync(CFG, "utf8")).settings;
console.log("\n--- VERIFICACION (releido del disco) ---");
console.log("modelo=%s idioma=%s gpu=%s", v.selected_model, v.selected_language, v.transcribe_gpu_device);
console.log("postproc=%s proveedor=%s modelo_llm=%s", v.post_process_enabled, v.post_process_provider_id, v.post_process_models.custom);
console.log("prompt_sel=%s prompts=%d largo_prompt=%d", v.post_process_selected_prompt_id, v.post_process_prompts.length, texto.length);
console.log("atajo_crudo=%s atajo_pulido=%s", v.bindings.transcribe.current_binding, v.bindings.transcribe_with_post_process.current_binding);
