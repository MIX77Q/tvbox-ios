# -*- coding: utf-8 -*-
"""验证 lxml 兼容层（lxml/etree.py）与 pyquery 兼容层的基础行为。

在 research/ 目录下执行：python lxml_test.py
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.abspath(os.path.join(HERE, "..", "ios", "TVBox", "Resources", "python")))

from lxml import etree
from pyquery import PyQuery as pq

HTML = """
<!DOCTYPE html>
<html>
<head><title>测试站 - 首页</title>
<meta property="og:title" content="《示例影片》">
<meta property="og:image" content="https://img.example.com/cover.jpg">
<meta name="description" content="这是简介">
</head>
<body>
<ul class="stui-vodlist clearfix">
  <li class="col-lg-6"><a class="stui-vodlist__thumb lazy" href="/voddetail/1001.html" title="影片一" data-original="/upload/1.jpg"><span class="pic-text text-right">HD</span></a><h4 class="title"><a href="/voddetail/1001.html">影片一</a></h4></li>
  <li class="col-lg-6"><a class="stui-vodlist__thumb" href="/voddetail/1002.html" title="影片二"><img class="lazy" data-original="/upload/2.jpg" alt="影片二"><span class="pic-text">更新至10集</span></a><h4 class="title"><a href="/voddetail/1002.html">影片二</a></h4></li>
  <li class="col-lg-6"><a class="stui-vodlist__thumb" href="/voddetail/1003.html" title="影片三"><img src="/upload/3.jpg" alt="影片三"><span class="pic-text">完结</span></a><h4 class="title"><a href="/voddetail/1003.html">影片三</a></h4></li>
</ul>
<div class="module-info-heading"><h1 class="page-title">示例影片</h1>
<p>导演: 张三</p><span class="module-info-item-title">主演：</span><span>李四 / 王五</span></div>
<div class="vod_content"><p>这是第一段简介。</p><p>这是第二段简介。</p></div>
<div class="module-tab-item" data-dropdown-value="line_a"><span>线路A</span></div>
<div class="module-tab-item" data-dropdown-value="line_b"><span>线路B</span></div>
<div id="detailPlayNumTab"><a class="Tab active" href="#tab1">线路A</a><a class="Tab" href="#tab2">线路B</a></div>
<ul class="stui-content__playlist"><li><a href="/vodplay/1001-1-1.html">第01集</a></li><li><a href="/vodplay/1001-1-2.html">第02集</a></li></ul>
<div class="detail"><h1>详情标题</h1><div class="vod_content">详情简介</div></div>
<span class="video-tag-icon">动作 / 科幻</span>
<div id="page"><a href="/vodshow/1---2---.html" class="page-link">下一页</a><a class="page-link">尾页</a></div>
<label>标签一</label><label>标签二</label>
<div id="download-list"><a data-id="d1" data-json='{"u":"x"}'>下载一</a></div>
<div id="rows"><div class="module-row-info"><a href="/igojs/1.html">A</a><a href="/igokj/2.html">B</a></div></div>
<p class="sqjj_a">剧情简介A</p><p class="zkjj_a">展开简介B</p>
<ul><li class="dx-vod"><a href="/igojs/9.html" data-index="1">九</a></li></ul>
<div class="list"><a class="cover-area" href="/igojs/5.html" title="封面标题">cover</a><a class="cover-area" href="/igojs/6.html"><img src="/x.jpg"></a></div>
<div class="item-auxiliary"><small>备注1</small><small>备注2</small></div>
<div class="vod_remarks">12集全</div>
<script>var foo = "<div class='fake'>假内容</div>";</script>
</body>
</html>
"""

failures = []


def check(label, got, expected):
    ok = got == expected
    if not ok:
        failures.append(label)
    print("%s %-58s got=%r%s" % ("OK  " if ok else "FAIL", label, got,
                                  "" if ok else "  expected=%r" % (expected,)))


root = etree.HTML(HTML)
print("root.tag =", root.tag, "| body exists:", root.xpath("//body") != [])

# ---- 选择器 ----
check("//title/text()", root.xpath("//title/text()"), ["测试站 - 首页"])
check("//a[contains(@class,'stui-vodlist__thumb')] len", len(root.xpath("//a[contains(@class,'stui-vodlist__thumb')]")), 3)
check("//ul[contains(@class,'stui-vodlist')]/li len", len(root.xpath("//ul[contains(@class,'stui-vodlist')]/li")), 3)
check("//h1[@class='page-title']/text()", root.xpath("//h1[@class='page-title']/text()"), ["示例影片"])
check("//meta[@property='og:title']/@content", root.xpath("//meta[@property=\"og:title\"]/@content"), ["《示例影片》"])
check("string(//div[contains(@class,'vod_content')]//h1) empty", root.xpath("string(//div[contains(@class,\"vod_content\")]//h1)"), "")
check("string((//div[contains(@class,'vod_content')])[1])",
      root.xpath("string((//div[contains(@class,\"vod_content\")])[1])"), "这是第一段简介。这是第二段简介。")
check("string(//div[contains(@class,'detail')]//h1)",
      root.xpath("string(//div[contains(@class,\"detail\")]//h1)"), "详情标题")
check("string(//span[contains(@class,'video-tag-icon')])",
      root.xpath("string(//span[contains(@class,\"video-tag-icon\")])"), "动作 / 科幻")
check("//li[.//img and .//a] len", len(root.xpath("//li[.//img and .//a]")), 2)
check("//li[.//img and .//a[contains(@href,'vod-read')]] len",
      len(root.xpath("//li[.//img and .//a[contains(@href, \"vod-read\")]]")), 0)
check("//div[@id='detailPlayNumTab']//a[contains(@class,'Tab')]/text()",
      root.xpath("//div[@id=\"detailPlayNumTab\"]//a[contains(@class,\"Tab\")]/text()"), ["线路A", "线路B"])
check("//li[contains(@class,'dx-vod')] len", len(root.xpath("//li[contains(@class,\"dx-vod\")]")), 1)
check("//a[contains(text(), '尾页')] len", len(root.xpath("//a[contains(text(), \"尾页\")]")), 1)
check("//div[contains(@class,'module-tab-item')]/@data-dropdown-value",
      root.xpath("//div[contains(@class,\"module-tab-item\")]/@data-dropdown-value"), ["line_a", "line_b"])
check("//div[@id='rows'].../a len",
      len(root.xpath("//div[@id=\"rows\"]//div[@class=\"module-row-info\"]//a")), 2)
check("//p[@class='sqjj_a'] len", len(root.xpath("//p[@class=\"sqjj_a\"]")), 1)
check("//meta[@name='description']/@content", root.xpath("//meta[@name=\"description\"]/@content"), ["这是简介"])

# 变量
divs = root.xpath("//*[@id=$id]", id="download-list")
check("//*[@id=$id] (variable) len", len(divs), 1)
if divs:
    a = divs[0].xpath(".//a")[0]
    check("attr data-id via get", a.get("data-id"), "d1")
    check("attr data-json via xpath ./@data-json", a.xpath("./@data-json"), ['{"u":"x"}'])
    check("itertext", "".join(a.itertext()), "下载一")

# 列表项内部相对路径
items = root.xpath("//ul[contains(@class,\"stui-vodlist\")]/li")
if items:
    li = items[0]
    check("li .//a len", len(li.xpath(".//a")), 2)
    a0 = li.xpath(".//a")[0]
    check("li a.get('href')", a0.get("href"), "/voddetail/1001.html")
    check("li a.get('title')", a0.get("title"), "影片一")
    check("li a.tag", a0.tag, "a")
    check("li a.text", a0.text, None)
    span = li.xpath(".//span[contains(@class,'pic-text')]")[0]
    check("span text", (span.text or "").strip(), "HD")
    check("li .//img len (first li has no img)", len(li.xpath(".//img")), 0)
    check("li .//text() contains 影片一", "影片一" in "".join(li.xpath(".//text()")), True)

# 并集
h3h4 = root.xpath(".//h3/text() | .//h4/a/text()")
check("union .//h3/text() | .//h4/a/text()", h3h4, ["影片一", "影片二", "影片三"])
check("h4/text() 只取直接文本(空, 与 lxml 一致)", root.xpath(".//h4/text()"), [])
check("union //h1/text() | //div[...]//h1/text() len",
      len(root.xpath("//h1/text() | //div[contains(@class, \"module-info-heading\")]//h1/text()")), 2)

# not(self::...)
all_text = root.xpath(".//div[@class='detail']//*[not(self::label)]/text()")
check("descendant with not(self::label) non-empty", any("详情" in t for t in all_text), True)
labels = root.xpath("//label")
check("labels not excluded where not used", len(labels), 2)

# 文本节点 / 序列化
check("script 里的标签不被当成元素", root.xpath(".//div[@class='fake']"), [])
check("script 文本仍是 text 节点(lxml 行为)", any("fake" in t for t in root.xpath("//script/text()")), True)
s = etree.tostring(root, encoding="unicode")
check("tostring 包含 title", "<title>测试站 - 首页</title>" in s, True)
check("tostring 包含 meta", '<meta property="og:title" content="《示例影片》">' in s, True)
check("tostring 保留文本与标签", "这是第一段简介。" in s and "</html>" in s, True)

# 位置谓词与 ..
last_h4 = root.xpath("//h4[last()]/a/text()")
check("//h4[last()]/a/text()", last_h4, ["影片三"])
second_li = root.xpath("//ul[contains(@class,'stui-vodlist')]/li[2]/@class")
check("li[2] 位置谓词", second_li, ["col-lg-6"])
via_parent = root.xpath("//a[contains(@href, '/igokj/2.html')]/../a[2]/text()")
check(".. 父轴", via_parent, ["B"])

# Element.find / findall
check("root.find('title').text", root.find("title").text, "测试站 - 首页")
check("root.findall('.//h4') len", len(root.findall(".//h4")), 3)


# ---- 更复杂的 XPath 模式（37电影网 / 厂长影视 / 咕噜影视 等实际用到） ----
HTML2 = """
<div class="module-items">
 <div class="module-card-item">
   <a class="module-card-item-poster" href="/voddetail/2001.html" title="卡片一"><img data-original="/u/1.jpg"></a>
   <div class="module-info-heading"><h1>卡片一</h1></div>
   <div class="module-item-note">更新至3集</div>
 </div>
 <div class="module-card-item">
   <a class="module-card-item-poster" href="/voddetail/2002.html"><img src="/u/2.jpg" alt="卡片二"></a>
   <div class="module-item-note">HD中字</div>
 </div>
</div>
<ul><li class="dx-vod" data-id="55" data-json="{&quot;name&quot;:&quot;JSON片&quot;,&quot;link&quot;:&quot;/igojs/55.html&quot;}"><a class="cover-area" href="/igojs/55.html" title="JSON片"><span class="vod_remarks">HD</span></a></li></ul>
<div class="grid"><a href="/igojs/77.html" class="cover-area" data-original="/u/77.jpg"><img src="/u/77.jpg"></a></div>
<div class="vod_remarks">全12集</div>
"""
root2 = etree.HTML(HTML2)
cls = '//*[contains(concat(" ", normalize-space(@class), " "), " %s ")]'
check("concat/normalize-space 类名匹配", len(root2.xpath(cls % "module-card-item")), 2)
check("concat 类名不误匹配子串", len(root2.xpath(cls % "module-item")), 0)
check("concat 类名匹配单类", len(root2.xpath(cls % "dx-vod")), 1)
n0 = root2.xpath(cls % "module-card-item")[0]
check("item .//div[contains(@class,'module-item-note')]/text()",
      n0.xpath('.//div[contains(@class,"module-item-note")]/text()'), ["更新至3集"])
check("item .//a[contains(@class,'module-card-item-poster')] len",
      len(n0.xpath('.//a[contains(@class,"module-card-item-poster")]')), 1)
check("item .//img/@data-original", n0.xpath(".//img/@data-original"), ["/u/1.jpg"])
check("item itertext 标题", "".join(n0.xpath('.//div[contains(@class,"module-info-heading")]//h1')[0].itertext()), "卡片一")
check("item string(.) 含 更新至3集", "更新至3集" in n0.xpath("string(.)"), True)
li2 = root2.xpath('//li[contains(@class,"dx-vod")]')[0]
check("./@data-id", li2.xpath("./@data-id"), ["55"])
# HTMLParser 会解码 &quot;，属性值应还原为合法 JSON 片段
check("./@data-json 实体已解码", li2.xpath("./@data-json"), ['{"name":"JSON片","link":"/igojs/55.html"}'])
check("//a[contains(@href,'/igojs/') and (contains(@class,'cover-area') or .//img)]/.. len",
      len(root2.xpath('//a[contains(@href,"/igojs/") and (contains(@class,"cover-area") or .//img)]/..')), 2)
anc = root2.xpath('//a[contains(@href,"/igojs/") and (contains(@class,"cover-area") or .//img)]/..')
check("父节点 .//a[contains(@class,'cover-area')]/@title", anc[0].xpath('.//a[contains(@class,"cover-area")]/@title'), ["JSON片"])
check("父节点2 .//img/@src", anc[1].xpath(".//img/@src"), ["/u/77.jpg"])
check("contains(@class,'vod_remarks')/text()", root2.xpath('.//*[contains(@class,"vod_remarks")]/text()')[0].strip(), "HD")

# ---- pyquery ----
d = pq(HTML)
check("pq d('h1').eq(0).text()", d("h1").eq(0).text(), "示例影片")
check("pq d('title').text()", d("title").text(), "测试站 - 首页")
check("pq d('a.stui-vodlist__thumb').attr('href')", d("a.stui-vodlist__thumb").attr("href"), "/voddetail/1001.html")
check("pq d('.detail-image-wrapper img').eq(0) empty", len(d(".detail-image-wrapper img").eq(0)), 0)
check("pq d('.vod-episodes') empty text", d(".vod-episodes").text(), "")
h4s = d("h4.title a")
check("pq h4.title a len", len(h4s), 3)
names = [x.text() for x in d("h4.title a").items()]
check("pq items text", names, ["影片一", "影片二", "影片三"])
item0 = list(d("ul.stui-vodlist li").items())[0]
check("pq item0('a').attr('href')", item0("a").eq(0).attr("href"), "/voddetail/1001.html")
check("pq item0.find('span.pic-text').text()", item0.find("span.pic-text").text(), "HD")
small = d(".item-auxiliary small")
check("pq eq(1).text()", small.eq(1).text(), "备注2")
check("pq bool empty", bool(d(".not-exist")), False)
check("pq selector list", len(d("h4.title, p.sqjj_a")), 4)

print()
print("FAILURES:", failures if failures else "none")
sys.exit(1 if failures else 0)
