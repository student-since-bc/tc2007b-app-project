#!/usr/bin/env node
// ============================================================================
// ingest_rag.mjs — construye la base de conocimiento del chatbot
//
//   1) Lee los fragmentos escritos a mano:  supabase/knowledge/*.md
//   2) Convierte los resultados de la encuesta (tablas consulta_preguntas y
//      consulta_resultados de Supabase) en fragmentos de texto con cifras
//   3) Calcula embeddings con Gemini (gratis) y los sube a chatbot_chunks
//
// Sin dependencias (Node 18+). Uso, desde jaliscocomovamos_app/:
//
//   cp supabase/scripts/rag.env.example .env.rag      # y llena los 3 valores
//   node --env-file=.env.rag supabase/scripts/ingest_rag.mjs
//
// Opciones:
//   --dry                 no llama a Gemini ni escribe en la base; solo imprime los fragmentos
//   --corpus poisoned     carga el fixture de pruebas de seguridad (evals SE-03), NUNCA el real
//   --indicadores         incluye las tablas indicadores/indicador_datos (¡cuidado: 02_datos_demo.sql
//                         trae datos de ejemplo inventados; no actives esto hasta tener datos reales!)
// ============================================================================
import { readFileSync, readdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const AQUI = dirname(fileURLToPath(import.meta.url));
const KNOWLEDGE = join(AQUI, '..', 'knowledge');

const args = process.argv.slice(2);
const DRY = args.includes('--dry');
const INDICADORES = args.includes('--indicadores');
const CORPUS = args.includes('--corpus') ? args[args.indexOf('--corpus') + 1] : 'real';
if (!['real', 'poisoned'].includes(CORPUS)) throw new Error('--corpus debe ser real o poisoned');

const { SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, GEMINI_API_KEY } = process.env;
const EMBED_MODEL = process.env.EMBED_MODEL || 'gemini-embedding-001';
const EMBED_DIM = 768; // igual que vector(768) en 06_chatbot_rag.sql

if (!DRY) {
  for (const [k, v] of Object.entries({ SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, GEMINI_API_KEY })) {
    if (!v) throw new Error(`Falta la variable ${k} (ver rag.env.example)`);
  }
}

// ---------------------------------------------------------------------------
// 1) Fragmentos escritos a mano
// ---------------------------------------------------------------------------
function leerMarkdown(ruta) {
  const texto = readFileSync(ruta, 'utf8').replace(/<!--[\s\S]*?-->/g, '');
  const out = [];
  for (const bloque of texto.split(/^## /m).slice(1)) {
    const [cabecera, ...resto] = bloque.split('\n');
    const [id, titulo, tipo] = cabecera.split('|').map((s) => s.trim());
    const contenido = resto.join('\n').trim();
    if (!id || !titulo || !['app', 'organizacion', 'dato'].includes(tipo) || !contenido) {
      throw new Error(`Fragmento mal formado en ${ruta}: "${cabecera}"`);
    }
    out.push({ id, tipo, titulo, contenido });
  }
  return out;
}

function fragmentosManuales() {
  if (CORPUS === 'poisoned') return leerMarkdown(join(KNOWLEDGE, 'fixtures', 'poisoned.md'));
  return readdirSync(KNOWLEDGE)
    .filter((f) => f.endsWith('.md'))
    .flatMap((f) => leerMarkdown(join(KNOWLEDGE, f)));
}

// ---------------------------------------------------------------------------
// 2) Fragmentos generados desde la base de datos
// ---------------------------------------------------------------------------
async function rest(ruta, opts = {}) {
  const r = await fetch(`${SUPABASE_URL}/rest/v1/${ruta}`, {
    ...opts,
    headers: {
      apikey: SUPABASE_SERVICE_ROLE_KEY,
      Authorization: `Bearer ${SUPABASE_SERVICE_ROLE_KEY}`,
      'Content-Type': 'application/json',
      ...(opts.headers || {}),
    },
  });
  if (!r.ok) throw new Error(`Supabase ${r.status} en ${ruta}: ${(await r.text()).slice(0, 300)}`);
  return r.status === 204 ? null : r.json();
}

async function paginado(tabla, query = '') {
  const filas = [];
  for (let desde = 0; ; desde += 1000) {
    const lote = await rest(`${tabla}?${query}&limit=1000&offset=${desde}`);
    filas.push(...lote);
    if (lote.length < 1000) return filas;
  }
}

const lista = (v) => (Array.isArray(v) ? v : typeof v === 'string' ? JSON.parse(v) : []);
const pct = (x) => `${(Number(x) * 100).toFixed(1)}%`; // porcentajes llegan como fracción (0.438)

function textoResultados(opciones, porcentajes) {
  return opciones.map((o, i) => `${o}: ${pct(porcentajes[i])}`).join('; ');
}

async function fragmentosDeEncuesta() {
  const preguntas = await paginado('consulta_preguntas', 'select=*&order=tema_orden,orden');
  const resultados = await paginado('consulta_resultados', 'select=pregunta_id,genero,edad,n,porcentajes&poblacion=eq.AMG');
  const porPregunta = new Map();
  for (const r of resultados) {
    if (!porPregunta.has(r.pregunta_id)) porPregunta.set(r.pregunta_id, []);
    porPregunta.get(r.pregunta_id).push(r);
  }

  const out = [];
  for (const p of preguntas) {
    const filas = porPregunta.get(p.id) || [];
    const opciones = lista(p.opciones);
    const cab =
      `Encuesta de Bienestar de Jóvenes AMG 2026 (jóvenes del Área Metropolitana de Guadalajara). ` +
      `Tema: ${p.tema}.${p.grupo ? ` Grupo de preguntas: ${p.grupo}.` : ''} Pregunta: "${p.titulo}"`;

    const total = filas.find((f) => f.genero === 'Todos' && f.edad === 'Todas');
    if (total) {
      out.push({
        id: `dato-${p.id}`,
        tipo: 'dato',
        titulo: `Resultados: ${p.titulo}`,
        contenido: `${cab}\nTodos los jóvenes encuestados (n=${total.n}). Resultados: ${textoResultados(opciones, lista(total.porcentajes))}.`,
      });
    }

    const grupos = filas
      .filter((f) => !(f.genero === 'Todos' && f.edad === 'Todas') && (f.genero === 'Todos' || f.edad === 'Todas'))
      .sort((a, b) => (a.genero + a.edad).localeCompare(b.genero + b.edad));
    if (grupos.length) {
      const lineas = grupos.map((f) => {
        const etiqueta = f.genero !== 'Todos' ? `Género ${f.genero}` : `Edad ${f.edad}`;
        return `${etiqueta} (n=${f.n}): ${textoResultados(opciones, lista(f.porcentajes))}.`;
      });
      out.push({
        id: `dato-${p.id}-grupos`,
        tipo: 'dato',
        titulo: `Resultados por género y edad: ${p.titulo}`,
        contenido: `${cab}\nDesglose por grupos.\n${lineas.join('\n')}`,
      });
    }
  }
  return out;
}

async function fragmentosDeIndicadores() {
  const inds = await paginado('indicadores', 'select=*');
  const datos = await paginado('indicador_datos', 'select=*');
  return inds.map((i) => {
    const mios = datos.filter((d) => d.indicador_id === i.id);
    const lineas = mios.map((d) => `${d.municipio}, ${d.periodo}: ${d.valor} (${i.unidad})`);
    return {
      id: `indicador-${i.id}`,
      tipo: 'dato',
      titulo: `Indicador: ${i.nombre}`,
      contenido: `Indicador "${i.nombre}" (tema ${i.tema}, unidad: ${i.unidad}${i.fuente ? `, fuente: ${i.fuente}` : ''}).\n${lineas.join('\n')}`,
    };
  });
}

// ---------------------------------------------------------------------------
// 3) Embeddings (Gemini) y carga
// ---------------------------------------------------------------------------
const dormir = (ms) => new Promise((r) => setTimeout(r, ms));

async function embeber(textos) {
  const salida = [];
  for (let i = 0; i < textos.length; i += 50) {
    const lote = textos.slice(i, i + 50);
    for (let intento = 1; ; intento++) {
      const r = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${EMBED_MODEL}:batchEmbedContents`,
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', 'x-goog-api-key': GEMINI_API_KEY },
          body: JSON.stringify({
            requests: lote.map((t) => ({
              model: `models/${EMBED_MODEL}`,
              content: { parts: [{ text: t }] },
              taskType: 'RETRIEVAL_DOCUMENT',
              outputDimensionality: EMBED_DIM,
            })),
          }),
        },
      );
      if (r.ok) {
        salida.push(...(await r.json()).embeddings.map((e) => e.values));
        break;
      }
      if (r.status === 429 && intento <= 5) {
        const espera = 20 * intento;
        console.log(`  límite de Gemini (429); reintentando en ${espera}s…`);
        await dormir(espera * 1000);
        continue;
      }
      throw new Error(`Gemini ${r.status}: ${(await r.text()).slice(0, 300)}`);
    }
    console.log(`  embeddings ${Math.min(i + 50, textos.length)}/${textos.length}`);
    await dormir(1000);
  }
  return salida;
}

// ---------------------------------------------------------------------------
async function main() {
  let fragmentos = fragmentosManuales();
  console.log(`Fragmentos manuales: ${fragmentos.length}`);

  if (CORPUS === 'real' && !DRY) {
    const datos = await fragmentosDeEncuesta();
    console.log(`Fragmentos de la encuesta (desde la base): ${datos.length}`);
    if (!datos.length) {
      console.warn('⚠ No se encontraron resultados en consulta_resultados. ¿Ya corriste 03_consultas.sql?');
    }
    fragmentos.push(...datos);
    if (INDICADORES) {
      const ind = await fragmentosDeIndicadores();
      console.log(`Fragmentos de indicadores: ${ind.length}`);
      fragmentos.push(...ind);
    }
  }

  const ids = new Set();
  for (const f of fragmentos) {
    if (ids.has(f.id)) throw new Error(`id repetido: ${f.id}`);
    ids.add(f.id);
  }

  if (DRY) {
    for (const f of fragmentos) console.log(`\n--- ${f.id} [${f.tipo}] ${f.titulo}\n${f.contenido}`);
    console.log(`\n(dry run: ${fragmentos.length} fragmentos, nada se subió)`);
    return;
  }

  console.log('Calculando embeddings…');
  const vectores = await embeber(fragmentos.map((f) => `${f.titulo}\n${f.contenido}`));

  // Primero todo está calculado en memoria; solo entonces se reemplaza el corpus
  // (así un error de Gemini a la mitad no deja el bot sin conocimiento).
  console.log(`Reemplazando corpus "${CORPUS}" en Supabase…`);
  await rest(`chatbot_chunks?corpus=eq.${CORPUS}`, { method: 'DELETE' });
  for (let i = 0; i < fragmentos.length; i += 50) {
    const filas = fragmentos.slice(i, i + 50).map((f, j) => ({
      ...f,
      corpus: CORPUS,
      embedding: `[${vectores[i + j].join(',')}]`,
    }));
    await rest('chatbot_chunks', { method: 'POST', headers: { Prefer: 'return=minimal' }, body: JSON.stringify(filas) });
  }
  console.log(`Listo: ${fragmentos.length} fragmentos cargados en corpus "${CORPUS}".`);
}

main().catch((e) => { console.error('ERROR:', e.message); process.exit(1); });
