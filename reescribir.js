// Manda un texto al reescritor local usando el prompt real de la app.
//   node reescribir.js "texto crudo del dictado"
const fs = require("fs");

const CFG = process.env.APPDATA + "\\com.pais.handy\\settings_store.json";
const crudo = process.argv[2] || "";

const s = JSON.parse(fs.readFileSync(CFG, "utf8")).settings;
const plantilla = s.post_process_prompts.find(
  (p) => p.id === s.post_process_selected_prompt_id
).prompt;
const modelo = s.post_process_models.custom;

const cuerpo = JSON.stringify({
  model: modelo,
  messages: [{ role: "user", content: plantilla.replace("${output}", crudo) }],
  temperature: 0.1,
  stream: false,
});

const t0 = Date.now();
fetch("http://127.0.0.1:11434/v1/chat/completions", {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: cuerpo,
})
  .then((r) => r.json())
  .then((j) => {
    if (j.error) {
      console.log("ERROR del reescritor:", JSON.stringify(j.error));
      return;
    }
    const txt = j.choices[0].message.content.trim();
    console.log("=== PULIDO (" + modelo + ", " + (Date.now() - t0) + " ms) ===");
    console.log(txt);
    console.log("palabras:", txt.split(/\s+/).filter(Boolean).length);
  })
  .catch((e) => console.log("FALLO la conexion:", e.message));
