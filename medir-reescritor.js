// Compara el reescritor en GPU contra CPU, con un dictado tipico.
//   node medir-reescritor.js
const CRUDO =
  "bueno entonces este eh necesito que le mandes a carlos el reporte de los " +
  "leads de esta semana y que revise el workflow de la subcuenta " +
  "nueva porque digamos que no esta disparando el hsm";

const PROMPT =
  "Corrige este dictado en espanol: puntuacion, tildes y mayusculas. Quita " +
  "muletillas. Responde solo con el texto corregido.\n\n" + CRUDO;

async function medir(etiqueta, numGpu) {
  const t0 = Date.now();
  const r = await fetch("http://127.0.0.1:11434/api/chat", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      model: "qwen2.5:3b-instruct",
      messages: [{ role: "user", content: PROMPT }],
      stream: false,
      options: { temperature: 0.1, num_gpu: numGpu },
    }),
  });
  const j = await r.json();
  const ms = Date.now() - t0;
  const txt = (j.message && j.message.content ? j.message.content : "").trim();
  console.log(
    etiqueta.padEnd(22) + ms + " ms  ·  " +
    txt.split(/\s+/).filter(Boolean).length + " palabras"
  );
  return txt;
}

(async () => {
  console.log("primera pasada incluye cargar el modelo\n");
  await medir("GPU (carga)", 99);
  const g = await medir("GPU (caliente)", 99);
  console.log();
  await medir("CPU (carga)", 0);
  const c = await medir("CPU (caliente)", 0);
  console.log("\ntexto GPU: " + g);
  console.log("texto CPU: " + c);
})();
