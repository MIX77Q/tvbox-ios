// TVBox iOS · JavaScriptCore 宿主桥接脚本
// 在打包后的 JS 蜘蛛（drpy2 等）执行之前加载，提供 req / fetch / local / pdfh / pdfa / pd 等宿主能力。
// 本文件同时被 Node 测试脚本（research/samples/test_run.mjs）直接加载，保证测试与 App 行为一致。

var __api = null;
globalThis.__tbxLastHeaders = {};

// drpy2 的 request() 会读取 res.content / res.headers。通过原型 getter 让原始字符串也具备这两个属性，
// 这样 req() 仍然返回 primitive string，不破坏规则脚本里的 typeof 判断。
try {
  Object.defineProperty(String.prototype, 'content', {
    get: function () { return String(this); }, configurable: true
  });
  Object.defineProperty(String.prototype, 'headers', {
    get: function () { return globalThis.__tbxLastHeaders || {}; }, configurable: true
  });
} catch (e) {}

globalThis.console = {
  log: function () {
    try { __host_log(Array.prototype.slice.call(arguments).map(function (x) { return String(x); }).join(' ')); } catch (e) {}
  },
  info: function () {}, warn: function () {}, error: function () {}, debug: function () {}
};
globalThis.log = function (m) { try { __host_log(String(m)); } catch (e) {} };
globalThis.print = globalThis.log;
globalThis.sleep = function (ms) { try { __host_sleep(Number(ms) || 0); } catch (e) {} };

globalThis.req = function (url, opt) {
  try {
    if (opt && typeof opt === 'object' && opt.withHeaders) {
      var raw = __host_req_meta(String(url), opt);
      var parsed = JSON.parse(raw || '{}');
      globalThis.__tbxLastHeaders = parsed.headers || {};
      return parsed.content || '';
    }
    globalThis.__tbxLastHeaders = {};
    return __host_req(String(url), (opt === undefined || opt === null) ? null : opt);
  } catch (e) { return ''; }
};
globalThis.fetch = function (url, opt) {
  try { return __host_req(String(url), (opt === undefined || opt === null) ? null : opt); } catch (e) { return ''; }
};
globalThis.getProxy = function (arg) { return ''; };
globalThis.setItem = function (k, v) { __host_set(String(k), String(v)); };
globalThis.getItem = function (k) { return __host_get(String(k)); };
globalThis.deleteItem = function (k) { __host_del(String(k)); };

// drpy2 约定：local.get(prefix, key, fallback) / local.set(prefix, key, value) / local.delete(prefix, key)
globalThis.local = {
  get: function (prefix, key, fallback) {
    var v = __host_get(String(prefix) + '\u0001' + String(key));
    if (v === null || v === undefined || v === '') { return (fallback === undefined) ? '' : fallback; }
    return v;
  },
  set: function (prefix, key, value) {
    __host_set(String(prefix) + '\u0001' + String(key), (typeof value === 'string') ? value : JSON.stringify(value));
  },
  delete: function (prefix, key) { __host_del(String(prefix) + '\u0001' + String(key)); }
};

globalThis.joinUrl = function (from, to) {
  from = from || ''; to = to || '';
  if (/^https?:\/\//i.test(to)) { return to; }
  if (to.indexOf('//') === 0) { return 'https:' + to; }
  var m = /^(https?:\/\/[^\/]+)(\/.*)?$/i.exec(from);
  if (!m) { return to; }
  var origin = m[1];
  var basePath = m[2] || '/';
  if (to.charAt(0) === '/') { return origin + to; }
  if (to.indexOf('./') === 0) { to = to.slice(2); }
  while (to.indexOf('../') === 0) { to = to.slice(3); basePath = basePath.replace(/\/[^\/]*\/?$/, '/'); }
  return origin + basePath.replace(/[^\/]*$/, '') + to;
};

globalThis.batchFetch = function (urls) {
  var out = [];
  if (!urls || !urls.length) { return out; }
  for (var i = 0; i < urls.length; i++) {
    try { out.push(__host_req(String(urls[i]), null)); } catch (e) { out.push(''); }
  }
  return out;
};

// ---------------------------------------------------------------------------
// pdfh / pdfa / pd：drpy 规则里的 HTML 选择器 DSL（如 "a&&href"、".list&&li&&a&&Text"）
// drpy-core-lite 只带了 cheerio 的 jinja2 / jp 两个方法，没有 HTML 解析与 CSS 选择器，
// 所以这里内置一个精简的 HTML 解析器 + 选择器引擎（tag / #id / .class / [attr] / 后代 / > /
// :eq :lt :gt :first :last :contains :not）。
// ---------------------------------------------------------------------------

var __TBX_VOID = { area: 1, base: 1, br: 1, col: 1, embed: 1, hr: 1, img: 1, input: 1, link: 1, meta: 1, param: 1, source: 1, track: 1, wbr: 1 };
var __TBX_TAGS = {
  a: 1, li: 1, div: 1, span: 1, p: 1, img: 1, ul: 1, ol: 1, dl: 1, dd: 1, dt: 1, h1: 1, h2: 1, h3: 1, h4: 1, h5: 1, h6: 1,
  em: 1, b: 1, strong: 1, tr: 1, td: 1, th: 1, table: 1, tbody: 1, section: 1, article: 1, figure: 1, figcaption: 1, source: 1,
  video: 1, audio: 1, iframe: 1, option: 1, select: 1, input: 1, button: 1, label: 1, small: 1, i: 1, u: 1, s: 1, font: 1,
  br: 1, script: 1, style: 1, header: 1, footer: 1, nav: 1, main: 1, aside: 1, form: 1, textarea: 1, time: 1, mark: 1, center: 1
};

function __tbxDecodeEntities(text) {
  if (!text || text.indexOf('&') < 0) { return text || ''; }
  return text.replace(/&(#x[0-9a-fA-F]+|#\d+|amp|lt|gt|quot|apos|nbsp|#39);/g, function (all, code) {
    switch (code) {
      case 'amp': return '&';
      case 'lt': return '<';
      case 'gt': return '>';
      case 'quot': return '"';
      case 'apos': return "'";
      case 'nbsp': return ' ';
      case '#39': return "'";
      default:
        try {
          if (code.charAt(1) === 'x' || code.charAt(1) === 'X') { return String.fromCodePoint(parseInt(code.slice(2), 16)); }
          return String.fromCodePoint(parseInt(code.slice(1), 10));
        } catch (e) { return all; }
    }
  });
}

function __tbxEscapeAttr(value) {
  return String(value).replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

function __tbxParseHTML(html) {
  html = String(html || '');
  var lowerHtml = html.toLowerCase();
  var root = { tag: '#root', attrs: {}, children: [], parent: null };
  var stack = [root];
  var top = function () { return stack[stack.length - 1]; };
  var pushText = function (text) {
    if (text) { top().children.push({ tag: '#text', text: text, parent: top() }); }
  };
  var len = html.length;
  var i = 0;
  while (i < len) {
    var lt = html.indexOf('<', i);
    if (lt < 0) { pushText(html.slice(i)); break; }
    if (lt > i) { pushText(html.slice(i, lt)); }
    if (html.substr(lt, 4) === '<!--') {
      var endComment = html.indexOf('-->', lt + 4);
      i = endComment < 0 ? len : endComment + 3;
      continue;
    }
    var nextChar = html.charAt(lt + 1);
    if (nextChar === '!' || nextChar === '?') {
      var endDecl = html.indexOf('>', lt);
      i = endDecl < 0 ? len : endDecl + 1;
      continue;
    }
    if (nextChar === '/') {
      var endClose = html.indexOf('>', lt);
      if (endClose < 0) { break; }
      var closeName = html.slice(lt + 2, endClose).trim().toLowerCase().split(/\s+/)[0];
      for (var k = stack.length - 1; k >= 1; k--) {
        if (stack[k].tag === closeName) { stack.length = k; break; }
      }
      i = endClose + 1;
      continue;
    }
    // 开始标签：跳过引号里的 '>'
    var j = lt + 1;
    var quote = null;
    while (j < len) {
      var ch = html.charAt(j);
      if (quote) { if (ch === quote) { quote = null; } }
      else if (ch === '"' || ch === "'") { quote = ch; }
      else if (ch === '>') { break; }
      j++;
    }
    if (j >= len) { pushText(html.slice(lt)); break; }
    var inner = html.slice(lt + 1, j);
    var selfClose = /\/\s*$/.test(inner);
    if (selfClose) { inner = inner.replace(/\/\s*$/, ''); }
    var nameMatch = /^([A-Za-z][\w:-]*)/.exec(inner);
    if (!nameMatch) { pushText(html.slice(lt, j + 1)); i = j + 1; continue; }
    var tagName = nameMatch[1].toLowerCase();
    var attrs = {};
    var attrText = inner.slice(nameMatch[0].length);
    var attrRe = /([^\s=\/'"<>]+)(?:\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'=<>`]+)))?/g;
    var am;
    while ((am = attrRe.exec(attrText)) !== null) {
      var attrName = am[1].toLowerCase();
      var attrValue = am[2] !== undefined ? am[2] : (am[3] !== undefined ? am[3] : (am[4] !== undefined ? am[4] : ''));
      if (!(attrName in attrs)) { attrs[attrName] = __tbxDecodeEntities(attrValue); }
    }
    // 常见隐式闭合
    var cur = top();
    if (cur.tag === tagName && (tagName === 'p' || tagName === 'li' || tagName === 'option' || tagName === 'dt' || tagName === 'dd' || tagName === 'tr' || tagName === 'td' || tagName === 'th')) {
      stack.pop();
    }
    if ((tagName === 'td' || tagName === 'th') && (top().tag === 'td' || top().tag === 'th')) { stack.pop(); }

    var node = { tag: tagName, attrs: attrs, children: [], parent: top() };
    top().children.push(node);
    i = j + 1;

    if (tagName === 'script' || tagName === 'style') {
      var closeIdx = lowerHtml.indexOf('</' + tagName, i);
      if (closeIdx < 0) {
        node.children.push({ tag: '#text', text: html.slice(i), parent: node });
        i = len;
      } else {
        node.children.push({ tag: '#text', text: html.slice(i, closeIdx), parent: node });
        var gt = html.indexOf('>', closeIdx);
        i = gt < 0 ? len : gt + 1;
      }
      continue;
    }
    if (!selfClose && !__TBX_VOID[tagName]) { stack.push(node); }
  }
  return root;
}

function __tbxText(node) {
  if (!node) { return ''; }
  if (node.tag === '#text') { return __tbxDecodeEntities(node.text || ''); }
  if (node.tag === 'script' || node.tag === 'style') { return ''; }
  var out = '';
  var children = node.children || [];
  for (var i = 0; i < children.length; i++) { out += __tbxText(children[i]); }
  return out;
}

function __tbxIsElement(node) {
  return node && node.tag && node.tag.charAt(0) !== '#';
}

function __tbxSerialize(node, innerOnly) {
  if (!node) { return ''; }
  if (node.tag === '#text') { return node.text || ''; }
  if (!__tbxIsElement(node)) {
    var rootOut = '';
    var rc = node.children || [];
    for (var r = 0; r < rc.length; r++) { rootOut += __tbxSerialize(rc[r], false); }
    return rootOut;
  }
  var out = '';
  if (!innerOnly) {
    out += '<' + node.tag;
    for (var name in node.attrs) {
      if (Object.prototype.hasOwnProperty.call(node.attrs, name)) {
        out += ' ' + name + '="' + __tbxEscapeAttr(node.attrs[name]) + '"';
      }
    }
    out += '>';
  }
  var children = node.children || [];
  for (var i = 0; i < children.length; i++) { out += __tbxSerialize(children[i], false); }
  if (!innerOnly && !__TBX_VOID[node.tag]) { out += '</' + node.tag + '>'; }
  return out;
}

function __tbxCollectDescendants(node, out) {
  var children = node.children || [];
  for (var i = 0; i < children.length; i++) {
    var child = children[i];
    if (__tbxIsElement(child)) {
      out.push(child);
      __tbxCollectDescendants(child, out);
    }
  }
}

function __tbxUnquote(text) {
  text = String(text || '').trim();
  if ((text.charAt(0) === '"' && text.charAt(text.length - 1) === '"') || (text.charAt(0) === "'" && text.charAt(text.length - 1) === "'")) {
    return text.slice(1, -1);
  }
  return text;
}

// 解析一个简单选择器（不含空格 / '>'）：返回 { tag, id, classes, attrs, contains, not, pos }
function __tbxParseSimple(token) {
  var simple = { tag: null, id: null, classes: [], attrs: [], contains: [], not: [], pos: [] };
  var s = String(token || '').trim();
  if (!s) { simple.tag = '*'; return simple; }

  s = s.replace(/:contains\((?:"([^"]*)"|'([^']*)'|([^)]*))\)/gi, function (all, d, sq, bare) {
    simple.contains.push(d !== undefined ? d : (sq !== undefined ? sq : bare));
    return '';
  });
  s = s.replace(/:not\(([^)]*)\)/gi, function (all, inner) {
    simple.not.push(inner.trim());
    return '';
  });
  s = s.replace(/:(eq|lt|gt)\(\s*(-?\d+)\s*\)/gi, function (all, kind, num) {
    simple.pos.push({ k: kind.toLowerCase(), n: parseInt(num, 10) });
    return '';
  });
  s = s.replace(/:(first|last|even|odd)\b/gi, function (all, kind) {
    simple.pos.push({ k: kind.toLowerCase(), n: 0 });
    return '';
  });
  s = s.replace(/:nth-child\(\s*(\d+)\s*\)/gi, function (all, num) {
    simple.pos.push({ k: 'nth', n: parseInt(num, 10) - 1 });
    return '';
  });
  s = s.replace(/:[\w-]+(?:\([^)]*\))?/g, ''); // 其余不支持的伪类直接忽略

  var attrRe = /\[([^\]]+)\]/g;
  var am;
  while ((am = attrRe.exec(s)) !== null) {
    var body = am[1].trim();
    var m = /^([^\s~|^$*!=]+)\s*(?:([~|^$*!]?=)\s*(?:"([^"]*)"|'([^']*)'|([^\s\]]+)))?$/.exec(body);
    if (m) {
      var value = m[3] !== undefined ? m[3] : (m[4] !== undefined ? m[4] : (m[5] !== undefined ? m[5] : ''));
      simple.attrs.push({ name: m[1].toLowerCase(), op: m[2] || null, value: value });
    }
  }
  s = s.replace(/\[[^\]]*\]/g, '');

  var tagMatch = /^([A-Za-z*][\w-]*)/.exec(s);
  if (tagMatch) {
    simple.tag = tagMatch[1].toLowerCase();
    s = s.slice(tagMatch[0].length);
  }
  var idMatch = /#([-\w]+)/.exec(s);
  if (idMatch) { simple.id = idMatch[1]; }
  var clsRe = /\.([-\w]+)/g;
  var cm;
  while ((cm = clsRe.exec(s)) !== null) { simple.classes.push(cm[1]); }
  return simple;
}

function __tbxMatchSimple(node, simple) {
  if (!__tbxIsElement(node)) { return false; }
  if (simple.tag && simple.tag !== '*' && node.tag !== simple.tag) { return false; }
  if (simple.id && node.attrs.id !== simple.id) { return false; }
  if (simple.classes.length) {
    var classText = ' ' + (node.attrs['class'] || '') + ' ';
    for (var i = 0; i < simple.classes.length; i++) {
      if (classText.indexOf(' ' + simple.classes[i] + ' ') < 0) { return false; }
    }
  }
  for (var a = 0; a < simple.attrs.length; a++) {
    var rule = simple.attrs[a];
    var actual = node.attrs[rule.name];
    if (actual === undefined || actual === null) { return false; }
    actual = String(actual);
    if (rule.op === '=') { if (actual !== rule.value) { return false; } }
    else if (rule.op === '!=') { if (actual === rule.value) { return false; } }
    else if (rule.op === '^=') { if (actual.indexOf(rule.value) !== 0) { return false; } }
    else if (rule.op === '$=') { if (actual.length < rule.value.length || actual.lastIndexOf(rule.value) !== actual.length - rule.value.length) { return false; } }
    else if (rule.op === '*=') { if (actual.indexOf(rule.value) < 0) { return false; } }
    else if (rule.op === '~=') { if ((' ' + actual + ' ').indexOf(' ' + rule.value + ' ') < 0) { return false; } }
    else if (rule.op === '|=') { if (actual !== rule.value && actual.indexOf(rule.value + '-') !== 0) { return false; } }
  }
  if (simple.contains.length) {
    var text = __tbxText(node).replace(/\s+/g, ' ');
    for (var c = 0; c < simple.contains.length; c++) {
      if (text.indexOf(simple.contains[c]) < 0) { return false; }
    }
  }
  if (simple.not.length) {
    for (var n = 0; n < simple.not.length; n++) {
      if (__tbxMatchSimple(node, __tbxParseSimple(simple.not[n]))) { return false; }
    }
  }
  return true;
}

function __tbxApplyPos(list, posList) {
  var result = list;
  for (var i = 0; i < posList.length; i++) {
    var pos = posList[i];
    var n = pos.n;
    if (pos.k === 'eq') { result = (n < 0 ? result.slice(n) : result.slice(n)).slice(0, 1); }
    else if (pos.k === 'lt') { result = n < 0 ? result.slice(0, result.length + n) : result.slice(0, n); }
    else if (pos.k === 'gt') { result = result.slice(n + 1); }
    else if (pos.k === 'first') { result = result.slice(0, 1); }
    else if (pos.k === 'last') { result = result.slice(-1); }
    else if (pos.k === 'even') { result = result.filter(function (_, idx) { return idx % 2 === 0; }); }
    else if (pos.k === 'odd') { result = result.filter(function (_, idx) { return idx % 2 === 1; }); }
    else if (pos.k === 'nth') { result = (n < 0 ? result.slice(n) : result.slice(n)).slice(0, 1); }
  }
  return result;
}

function __tbxUnique(list) {
  var out = [];
  var seen = [];
  for (var i = 0; i < list.length; i++) {
    if (seen.indexOf(list[i]) < 0) { seen.push(list[i]); out.push(list[i]); }
  }
  return out;
}

// 把选择器切成 [{ combinator, simple }]，支持后代（空格）、直接子元素（>）与兄弟（+ / ~）。
// 注意：空白只在 [] / () / 引号之外才作为分隔符，属性值里的空格不能拆开（如 [data-id="a b"]）。
function __tbxParseChain(selector) {
  var steps = [];
  var s = String(selector || '').trim();
  if (!s) { return steps; }
  var tokens = [];
  var buf = '';
  var depth = 0;
  var quote = null;
  for (var i = 0; i < s.length; i++) {
    var ch = s.charAt(i);
    if (quote) {
      buf += ch;
      if (ch === quote) { quote = null; }
      continue;
    }
    if (ch === '"' || ch === "'") { quote = ch; buf += ch; continue; }
    if (ch === '[' || ch === '(') { depth++; buf += ch; continue; }
    if (ch === ']' || ch === ')') { depth = Math.max(0, depth - 1); buf += ch; continue; }
    if (depth === 0 && (ch === ' ' || ch === '\t' || ch === '\n' || ch === '\r' || ch === '>' || ch === '+' || ch === '~')) {
      if (buf) { tokens.push(buf); buf = ''; }
      if (ch === '>' || ch === '+' || ch === '~') { tokens.push(ch); }
      continue;
    }
    buf += ch;
  }
  if (buf) { tokens.push(buf); }

  var combinator = ' ';
  for (var t = 0; t < tokens.length; t++) {
    var token = tokens[t];
    if (token === '>' || token === '+' || token === '~') { combinator = token; continue; }
    steps.push({ combinator: steps.length === 0 ? ' ' : combinator, simple: __tbxParseSimple(token) });
    combinator = ' ';
  }
  return steps;
}

// 在 roots 的后代中执行选择器
function __tbxSelect(roots, selector) {
  var steps = __tbxParseChain(selector);
  if (!steps.length) { return []; }
  var current = roots;
  for (var si = 0; si < steps.length; si++) {
    var step = steps[si];
    var pool = [];
    if (si === 0 || step.combinator === ' ') {
      for (var r = 0; r < current.length; r++) { __tbxCollectDescendants(current[r], pool); }
    } else if (step.combinator === '>') {
      for (var c = 0; c < current.length; c++) {
        var kids = current[c].children || [];
        for (var k = 0; k < kids.length; k++) { if (__tbxIsElement(kids[k])) { pool.push(kids[k]); } }
      }
    } else if (step.combinator === '+' || step.combinator === '~') {
      var taken = [];
      for (var s = 0; s < current.length; s++) {
        var parent = current[s].parent;
        if (!parent) { continue; }
        var siblings = parent.children || [];
        var idx = siblings.indexOf(current[s]);
        if (step.combinator === '+') {
          for (var n1 = idx + 1; n1 < siblings.length; n1++) {
            if (__tbxIsElement(siblings[n1])) { pool.push(siblings[n1]); break; }
          }
        } else {
          for (var n2 = idx + 1; n2 < siblings.length; n2++) {
            if (__tbxIsElement(siblings[n2])) { pool.push(siblings[n2]); }
          }
        }
        taken.push(current[s]);
      }
      pool = __tbxUnique(pool);
    }
    var matched = [];
    for (var p = 0; p < pool.length; p++) {
      if (__tbxMatchSimple(pool[p], step.simple)) { matched.push(pool[p]); }
    }
    matched = __tbxUnique(matched);
    matched = __tbxApplyPos(matched, step.simple.pos);
    current = matched;
    if (!current.length) { break; }
  }
  return current;
}

function __tbxExtract(node, token) {
  var t = String(token || '').trim();
  var lower = t.toLowerCase();
  if (!t || lower === 'outerhtml' || lower === 'body') { return __tbxSerialize(node, false); }
  if (lower === 'text' || lower === 'textnodes' || lower === 'textnode') {
    return __tbxText(node).replace(/\s+/g, ' ').trim();
  }
  if (lower === 'html' || lower === 'innerhtml') { return __tbxSerialize(node, true); }
  if (node.attrs) {
    var value = node.attrs[lower];
    if (value !== undefined && value !== null) { return String(value); }
  }
  return '';
}

globalThis.pdfh = function (html, parse) {
  try {
    parse = String(parse || '').trim();
    if (!parse) { return ''; }
    var root = __tbxParseHTML(html);
    var tokens = parse.split('&&').map(function (part) { return part.trim(); });
    var current = __tbxSelect([root], tokens[0] || '*');
    if (!current.length) { return ''; }
    for (var i = 1; i < tokens.length; i++) {
      var token = tokens[i];
      if (!token) { continue; }
      if (i === tokens.length - 1) { return __tbxExtract(current[0], token); }
      var next = __tbxSelect(current, token);
      if (!next.length) { return ''; }
      current = next;
    }
    return __tbxSerialize(current[0], false);
  } catch (e) {
    try { __host_log('pdfh error: ' + e + ' | parse=' + parse); } catch (ignore) {}
    return '';
  }
};

globalThis.pdfa = function (html, parse) {
  try {
    parse = String(parse || '').trim();
    if (!parse) { return []; }
    var root = __tbxParseHTML(html);
    var tokens = parse.split('&&').map(function (part) { return part.trim(); });
    var current = __tbxSelect([root], tokens[0] || '*');
    if (!current.length) { return []; }
    var last = tokens.length > 1 ? tokens[tokens.length - 1] : '';
    var mid = tokens.slice(1, tokens.length > 1 ? tokens.length - 1 : 1);
    for (var i = 0; i < mid.length; i++) {
      if (!mid[i]) { continue; }
      current = __tbxSelect(current, mid[i]);
      if (!current.length) { return []; }
    }
    var lastLower = last.toLowerCase();
    var extractor = last === '' || lastLower === 'text' || lastLower === 'textnodes' || lastLower === 'textnode' ||
      lastLower === 'html' || lastLower === 'innerhtml' || lastLower === 'outerhtml' || lastLower === 'body';
    var target = current;
    var extractToken = last;
    var selectorLike = /^[.#\[]/.test(last) || (__TBX_TAGS[lastLower] === 1 && /^[A-Za-z][\w-]*$/.test(last));
    if (!extractor && selectorLike) {
      target = __tbxSelect(current, last);
      extractToken = '';
    }
    var out = [];
    for (var k = 0; k < target.length; k++) {
      var value = __tbxExtract(target[k], extractToken);
      if (value !== '' && value !== null && value !== undefined) { out.push(String(value)); }
    }
    return out;
  } catch (e) {
    try { __host_log('pdfa error: ' + e + ' | parse=' + parse); } catch (ignore) {}
    return [];
  }
};

globalThis.pd = function (html, parse, uri) {
  try {
    var ret = globalThis.pdfh(html, parse);
    if (!ret) { return ''; }
    if (/^https?:\/\//i.test(ret)) { return ret; }
    return globalThis.joinUrl(uri || '', ret);
  } catch (e) { return ''; }
};
