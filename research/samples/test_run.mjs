// 在 Node 中用 mock 宿主环境运行「bootstrap + 打包后的 drpy2 + 规则 JS」，验证宿主接口约定
import fs from 'node:fs';
import vm from 'node:vm';
import { execFileSync } from 'node:child_process';

const UA = 'Mozilla/5.0 (iPhone; CPU iPhone OS 16_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1';

function decode(buffer) {
  try { return new TextDecoder('utf-8', { fatal: false }).decode(buffer); } catch (e) {}
  return buffer.toString('utf8');
}

function curl(url, opt) {
  opt = (opt && typeof opt === 'object') ? opt : {};
  const method = String(opt.method || 'GET').toUpperCase();
  const headers = opt.headers || {};
  const args = ['-sL', '--compressed', '--max-time', '20', '-A', UA];
  for (const [k, v] of Object.entries(headers)) {
    if (k.toLowerCase() === 'user-agent') continue;
    args.push('-H', `${k}: ${v}`);
  }
  let input = '';
  if (method === 'POST') {
    args.push('-X', 'POST');
    if (opt.body !== undefined && opt.body !== null && String(opt.body).length) {
      args.push('--data-binary', '@-');
      input = String(opt.body);
    }
  }
  args.push(String(url));
  try {
    const out = execFileSync('curl', args, { input, maxBuffer: 64 * 1024 * 1024, timeout: 25000, stdio: ['pipe', 'pipe', 'ignore'], windowsHide: true });
    return { status: 200, buffer: out };
  } catch (e) {
    return { status: 500, buffer: Buffer.alloc(0) };
  }
}

let reqCount = 0;
const sandbox = {
  __host_log: (m) => { if (process.env.JSLOG) console.error('[JS]', String(m).slice(0, 300)); },
  __host_sleep: () => {},
  __host_req: (url, opt) => { reqCount++; const r = curl(url, opt); return decode(r.buffer); },
  __host_req_meta: (url, opt) => { reqCount++; const r = curl(url, opt); return JSON.stringify({ content: decode(r.buffer), headers: { 'content-type': 'text/html' } }); },
  __host_get: () => '',
  __host_set: () => {},
  __host_del: () => {},
  TextDecoder: globalThis.TextDecoder,
  TextEncoder: globalThis.TextEncoder,
  URL: globalThis.URL,
  Buffer,
};
sandbox.globalThis = sandbox;
const ctx = vm.createContext(sandbox);

const bootstrap = fs.readFileSync('bootstrap.js', 'utf8');
const bundle = fs.readFileSync('bundle_out.js', 'utf8');
try {
  vm.runInContext(bootstrap + '\n' + bundle + '\nglobalThis.__api = (__exports && __exports.default) ? __exports.default : __exports;', ctx, { filename: 'bundle.js' });
} catch (e) {
  console.error('EVAL FAILED:', e && e.stack ? e.stack.slice(0, 1500) : e);
  process.exit(1);
}
const rawApi = sandbox.__api;
function norm(x) { if (typeof x === 'string') { const t = x.trim(); if (t.charAt(0) === '{' || t.charAt(0) === '[') { try { return JSON.parse(t); } catch (e) {} } } return x; }
const api = {};
for (const k of Object.keys(rawApi)) { api[k] = (typeof rawApi[k] === 'function') ? (async (...args) => norm(await rawApi[k](...args))) : rawApi[k]; }
console.log('exports keys:', Object.keys(api || {}).slice(0, 20).join(','));

const ruleURL = process.argv[2];
const mode = process.argv[3] || 'home';
(async () => {
  try {
    if (ruleURL) {
      if (fs.existsSync(ruleURL)) {
        await api.init(fs.readFileSync(ruleURL, 'utf8'));
      } else {
        await api.init(ruleURL);
      }
    }
    if (mode === 'home' || mode === 'all') {
      let r = await api.home(false);
      let s = JSON.stringify(r);
      console.log('HOME:', s ? s.slice(0, 500) : String(r));
      let cls = r && r.class;
      let firstId = Array.isArray(cls) && cls.length ? (cls[0].type_id || cls[0].id) : '1';
      r = await api.category(String(firstId), 1, false, {});
      s = JSON.stringify(r);
      console.log('CATEGORY:', s ? s.slice(0, 700) : String(r));
      const list = r && r.list;
      if (Array.isArray(list) && list.length) {
        const vid = list[0].vod_id;
        r = await api.detail(String(vid));
        s = JSON.stringify(r);
        console.log('DETAIL:', s ? s.slice(0, 500) : String(r));
        const d = r && r.list && r.list[0];
        if (d && d.vod_play_from && d.vod_play_url) {
          const flags = String(d.vod_play_from).split('$$$');
          const groups = String(d.vod_play_url).split('$$$');
          const eps = groups[0].split('#');
          const first = eps[0] || '';
          const idx = first.indexOf('$');
          const flag = flags[0];
          const epURL = idx >= 0 ? first.slice(idx + 1) : first;
          r = await api.play(flag, epURL, []);
          s = JSON.stringify(r);
          console.log('PLAY:', s ? s.slice(0, 500) : String(r));
        }
      }
      r = await api.search('庆余年', false, 1);
      s = JSON.stringify(r);
      console.log('SEARCH:', s ? s.slice(0, 400) : String(r));
    }
  } catch (e) {
    console.error('CALL FAILED:', e && e.stack ? e.stack.slice(0, 1200) : e);
  }
  console.log('reqCount:', reqCount);
})();
