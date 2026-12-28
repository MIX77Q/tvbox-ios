// 用与 Swift JSBundler 相同的正则改写逻辑，在 Node 里验证 drpy2 + drpy-core-lite 能否被打包成普通脚本
import fs from 'node:fs';

const files = {
  'https://x/drpy2.min.js': fs.readFileSync('drpy2.min.js', 'utf8'),
  'https://x/drpy-core-lite.min.js': fs.readFileSync('drpy-core-lite.min.js', 'utf8'),
};
const mainURL = 'https://x/drpy2.min.js';
const moduleCode = {}, exportBody = {}, order = [], loaded = new Set(), visiting = new Set();

function jsString(s) { return JSON.stringify(s); }

function replaceMatches(pattern, text, body) {
  const re = new RegExp(pattern, 'g');
  const out = [];
  let m, last = 0, changed = false;
  const matches = [];
  while ((m = re.exec(text)) !== null) {
    matches.push(m);
    if (m[0].length === 0) re.lastIndex++;
  }
  if (!matches.length) return text;
  let result = text;
  for (let i = matches.length - 1; i >= 0; i--) {
    const m = matches[i];
    const rep = body(m);
    result = result.slice(0, m.index) + rep + result.slice(m.index + m[0].length);
  }
  return result;
}

function bindingList(raw) {
  return raw.split(',').map(p => p.trim().split(/\s+/).filter(Boolean)).filter(t => t.length).map(t => t.length >= 3 && t[1] === 'as' ? `${t[0]}: ${t[2]}` : t[0]).join(', ');
}

function loadModule(key) {
  if (loaded.has(key)) return key;
  if (visiting.has(key)) return key;
  visiting.add(key);
  const raw = files[key] ?? '';
  const transformed = transform(raw, key);
  moduleCode[key] = transformed;
  visiting.delete(key);
  loaded.add(key);
  order.push(key);
  return key;
}

function transform(code, selfKey) {
  let text = code;
  const loadDependency = (spec) => {
    let resolved = spec;
    if (resolved.startsWith('./')) resolved = 'https://x/' + resolved.slice(2);
    if (!files[resolved]) { console.error('missing dep', spec); return null; }
    return loadModule(resolved);
  };

  text = replaceMatches('import\\s+([A-Za-z_$][\\w$]*)\\s*,\\s*\\{([^}]*)\\}\\s*from\\s*["\']([^"\']+)["\']\\s*;?', text, (m) => {
    const ref = `__mods[${jsString(loadDependency(m[3]))}]`;
    return `const ${m[1]} = ${ref}.default; const { ${bindingList(m[2])} } = ${ref};`;
  });
  text = replaceMatches('import\\s*\\*\\s*as\\s+([A-Za-z_$][\\w$]*)\\s+from\\s*["\']([^"\']+)["\']\\s*;?', text, (m) => `const ${m[1]} = __mods[${jsString(loadDependency(m[2]))}];`);
  text = replaceMatches('import\\s*\\{([^}]*)\\}\\s*from\\s*["\']([^"\']+)["\']\\s*;?', text, (m) => `const { ${bindingList(m[1])} } = __mods[${jsString(loadDependency(m[2]))}];`);
  text = replaceMatches('import\\s+([A-Za-z_$][\\w$]*)\\s+from\\s*["\']([^"\']+)["\']\\s*;?', text, (m) => `const ${m[1]} = __mods[${jsString(loadDependency(m[2]))}].default;`);
  text = replaceMatches('import\\s*["\']([^"\']+)["\']\\s*;?', text, (m) => { loadDependency(m[1]); return ''; });

  const baseLiteral = jsString('https://x/drpy2.min.js');
  text = replaceMatches('import\\.meta\\.url', text, () => baseLiteral);
  text = replaceMatches('import\\.meta(?![\\w$.])', text, () => `({ url: ${baseLiteral} })`);

  const mapping = [];
  let hasDefault = false;
  text = replaceMatches('export\\s+default\\s+', text, () => { hasDefault = true; return 'var __default = '; });
  text = replaceMatches('export\\s*\\{[^}]*\\}\\s*from\\s*["\'][^"\']+["\']\\s*;?', text, () => '');
  text = replaceMatches('export\\s*\\{([^}]*)\\}\\s*;?', text, (m) => {
    for (const raw of m[1].split(',')) {
      const t = raw.trim().split(/\s+/).filter(Boolean);
      if (!t.length) continue;
      if (t.length >= 3 && t[1] === 'as') mapping.push([t[2], t[0]]); else mapping.push([t[0], t[0]]);
    }
    return '';
  });
  text = replaceMatches('export\\s+(async\\s+function|function|class|const|let|var)\\s+([A-Za-z_$][\\w$]*)', text, (m) => {
    mapping.push([m[2], m[2]]);
    return `${m[1]} ${m[2]}`;
  });

  const entries = mapping.map(([e, l]) => `"${e}": ${l}`);
  if (hasDefault) entries.push('"default": __default');
  exportBody[selfKey] = entries.join(', ');
  return text;
}

const mainKey = mainURL;
const main = transform(files[mainKey], mainKey);
let script = 'var __mods = {};\n';
for (const key of order) {
  script += `__mods[${jsString(key)}] = (function(){\n${moduleCode[key]}\nreturn {${exportBody[key]}};\n})();\n`;
}
script += "(function(){ try { for (var __k in __mods) { var __m = __mods[__k]; if (!__m) { continue; } for (var __n in __m) { if (typeof globalThis[__n] === 'undefined') { try { globalThis[__n] = __m[__n]; } catch(e){} } } } if (!globalThis.__cheerio && globalThis.cheerio) { globalThis.__cheerio = globalThis.cheerio; } } catch(e){} })();\n";
script += `var __exports = (function(){\n${main}\nreturn {${exportBody[mainKey] ?? ''}};\n})();\n__exports;\n`;
fs.writeFileSync('bundle_out.js', script);
console.log('bundle bytes:', script.length, 'modules:', order, 'exports:', Object.fromEntries(Object.entries(exportBody).map(([k, v]) => [k, v.slice(0, 160)])));
console.log('leftover import/export tokens:', (script.match(/^\s*(import|export)\s/gm) || []).length);
