package com.github.catvod.spider;

import android.content.Context;
import android.content.SharedPreferences;
import android.text.TextUtils;
import android.util.Base64;
import com.github.catvod.crawler.Spider;
import com.github.catvod.crawler.SpiderApi;
import com.github.catvod.spider.merge.b.n;
import com.github.catvod.spider.merge.b.p;
import com.github.catvod.spider.merge.cYh;
import com.github.catvod.spider.merge.d.C0059d;
import com.github.catvod.spider.merge.e0.C0123g;
import com.github.catvod.spider.merge.h.C0149b;
import com.github.catvod.spider.merge.j.j;
import com.github.catvod.spider.merge.j.k;
import com.github.catvod.spider.merge.j.m;
import com.github.catvod.spider.merge.k.AbstractC0158a;
import com.github.catvod.spider.merge.k.AbstractC0159b;
import com.github.catvod.spider.merge.k.C0164g;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.InetAddress;
import java.net.URLDecoder;
import java.net.URLEncoder;
import java.net.UnknownHostException;
import java.nio.charset.Charset;
import java.security.InvalidAlgorithmParameterException;
import java.security.InvalidKeyException;
import java.security.NoSuchAlgorithmException;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.LinkedList;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import javax.crypto.Cipher;
import javax.crypto.NoSuchPaddingException;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import okhttp3.Call;
import okhttp3.MediaType;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* loaded from: C:\Users\ONE\WorkBuddy\2026-12-29-05-28-55\research\xbpq\classes.dex */
public class XBPQ extends Spider {
    public static String K = "";
    private static HashMap<String, String> L;
    private Context C;
    private PushAgent D;
    private String G;
    private String b;
    private int e;
    private String o;
    private boolean a = false;
    private String c = "";
    private boolean d = false;
    private String f = "";
    private String g = null;
    private boolean h = false;
    private boolean i = false;
    private boolean j = false;
    private List<String> k = null;
    private JSONObject l = null;
    private boolean m = false;
    private String n = "";
    private int p = 0;
    private boolean q = false;
    private String r = "";
    private String s = "";
    private boolean t = false;
    private int u = 0;
    private int v = 3;
    private String w = "";
    private String x = "";
    private boolean y = false;
    private String z = "";
    private String A = "";
    protected JSONObject B = null;
    private boolean E = true;
    private HashMap<String, String> F = null;
    private int H = 0;
    private SpiderApi I = null;
    private String J = "9978";

    private JSONObject A(String str, String str2, String str3, String str4) throws JSONException {
        String str5 = str3;
        String strD = "\\&";
        String strD2 = "#";
        try {
            JSONObject jSONObject = new JSONObject();
            JSONArray jSONArray = new JSONArray();
            boolean zEquals = str.equals("by");
            String strD3 = "全部";
            String strD4 = "cateId";
            String strD5 = "--";
            String strD6 = "v";
            String strD7 = "n";
            if (!zEquals && !str.equals(strD4)) {
                jSONObject.put(strD7, strD3);
                jSONObject.put(strD6, "");
                jSONArray.put(jSONObject);
                jSONObject = new JSONObject();
                if (str5.indexOf(strD5) >= 0) {
                    str5 = str5.split(strD5)[1];
                }
            }
            boolean zEquals2 = str.equals(strD4);
            if (zEquals2) {
                jSONObject.put(strD7, strD3);
                jSONObject.put(strD6, str5.split(strD5)[0]);
                jSONArray.put(jSONObject);
                jSONObject = new JSONObject();
                if (str5.indexOf(strD5) >= 0) {
                    str5 = str5.split(strD5)[1];
                }
            }
            if (str5.indexOf(strD2) >= 0) {
                int iIndexOf = str5.indexOf(strD2);
                String strD8 = "\\$";
                if (iIndexOf >= 0) {
                    String[] strArrSplit = str5.split(strD2);
                    for (String str6 : strArrSplit) {
                        jSONObject.put(strD7, str6.split(strD8)[0]);
                        jSONObject.put(strD6, str6.split(strD8)[1]);
                        jSONArray.put(jSONObject);
                        jSONObject = new JSONObject();
                    }
                } else {
                    jSONObject.put(strD7, str5.split(strD8)[0]);
                    jSONObject.put(strD6, str5.split(strD8)[1]);
                    jSONArray.put(jSONObject);
                }
            } else if (str5.indexOf("&") >= 0) {
                String[] strArrSplit2 = str5.split(strD);
                String[] strArrSplit3 = ("".equals(str4) || "*".equals(str4)) ? strArrSplit2 : str4.split(strD);
                for (int i = 0; i < strArrSplit2.length; i++) {
                    jSONObject.put(strD7, strArrSplit2[i]);
                    jSONObject.put(strD6, strArrSplit3[i]);
                    jSONArray.put(jSONObject);
                    jSONObject = new JSONObject();
                }
            }
            JSONObject jSONObject2 = new JSONObject();
            jSONObject2.put("key", str);
            jSONObject2.put("name", str2);
            jSONObject2.put("value", jSONArray);
            return jSONObject2;
        } catch (Exception e) {
            if (this.m) {
                Init.show(this.G + "调试->getRType出错：" + e.toString());
            }
            SpiderApi spiderApi = this.I;
            if (spiderApi == null) {
                return null;
            }
            com.github.catvod.spider.merge.i.b.a(e, C0059d.b("getRType()错误-->"), spiderApi);
            return null;
        }
    }

    private String B(String str) {
        return C(str, "");
    }

    /* JADX WARN: Removed duplicated region for block: B:87:0x021f  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    private String C(String str, String str2) {
        String str3;
        JSONObject jSONObject;
        String strD;
        String strOptString = this.B.optString(str);
        String str4 = "";
        if (str.equals("主页url") && strOptString.isEmpty()) {
            strOptString = this.B.optString("首页推荐链接");
            if (strOptString.isEmpty()) {
                strOptString = this.B.optString("网站地址");
                if (strOptString.isEmpty()) {
                    strOptString = this.B.optString("url");
                    if (strOptString.isEmpty()) {
                        strOptString = this.B.optString("homeUrl");
                        if (strOptString.isEmpty()) {
                            String strOptString2 = this.B.optString("分类url");
                            if (strOptString2.isEmpty()) {
                                strOptString2 = this.B.optString("分类链接");
                                boolean zIsEmpty = strOptString2.isEmpty();
                                String strD2 = "http";
                                if (zIsEmpty || !strOptString2.startsWith(strD2)) {
                                    strOptString2 = this.B.optString("分类页");
                                    if (strOptString2.isEmpty()) {
                                        strOptString2 = this.B.optString("class_url");
                                        if (strOptString2.isEmpty()) {
                                            strOptString2 = this.B.optString("cateUrl");
                                            if (strOptString2.isEmpty()) {
                                                strOptString2 = this.B.optString("搜索url");
                                                if (!strOptString2.startsWith(strD2)) {
                                                    strOptString2 = "";
                                                }
                                                if (strOptString2.isEmpty()) {
                                                    strOptString2 = this.B.optString("搜索链接");
                                                    if (!strOptString2.startsWith(strD2)) {
                                                        strOptString2 = "";
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            int iIndexOf = strOptString2.indexOf("/webparse/");
                            strOptString = strOptString2.replaceAll(iIndexOf > 0 ? ".*/webparse/(https?\\://[^/]+)/.*" : ".*(https?\\://[^/]+)/.*", "$1");
                        }
                    }
                }
            }
        }
        if (str.equals("分类")) {
            if (strOptString.isEmpty()) {
                strOptString = this.B.optString("分类名称");
                if (strOptString.isEmpty()) {
                    strOptString = this.B.optString("class_name");
                    if (!strOptString.isEmpty()) {
                        jSONObject = this.B;
                        strD = "class_value";
                    }
                } else {
                    jSONObject = this.B;
                    strD = "分类名称替换词";
                }
                strOptString = R(strOptString, jSONObject.optString(strD));
            } else if (strOptString.indexOf("&") >= 0) {
                jSONObject = this.B;
                strD = "分类值";
                strOptString = R(strOptString, jSONObject.optString(strD));
            }
        }
        boolean zIsEmpty2 = strOptString.isEmpty();
        String strD3 = "空";
        if (zIsEmpty2 || strOptString.equals(strD3)) {
            return (str.equals("搜索后缀") && strOptString.equals(strD3)) ? "" : str2;
        }
        if (str.equals("剧情") || str.equals("地区") || str.equals("类型") || str.equals("年份") || str.equals("排序")) {
            return strOptString;
        }
        String strD4 = "||";
        if (strOptString.indexOf(strD4) >= 0) {
            String strD5 = "--";
            if (strOptString.indexOf(strD5) >= 0) {
                String[] strArrSplit = strOptString.split("\\|\\|");
                int length = strArrSplit.length;
                int i = 0;
                while (true) {
                    if (i < length) {
                        String str5 = strArrSplit[i];
                        if (str5.indexOf(this.r) >= 0) {
                            str3 = str5.split(strD5)[1];
                            break;
                        }
                        i++;
                    } else if (strOptString.indexOf(strD4) >= 0) {
                        String[] strArrSplit2 = strArrSplit[0].split(strD5);
                        str3 = strArrSplit2.length > 1 ? strArrSplit2[1] : strArrSplit2[0];
                    }
                }
                return str3;
            }
            str4 = strOptString;
        }
        return str4;
    }

    private String D(String str, String str2, String str3) {
        return C(str, C(str2, str3));
    }

    private String E(String str, String str2, String str3, String str4) {
        return C(str, C(str2, C(str3, str4)));
    }

    private String F(String str, String str2, String str3, String str4, String str5) {
        return C(str, C(str2, C(str3, C(str4, str5))));
    }

    private String G(String str, String str2, String str3, String str4, String str5, String str6) {
        return C(str, C(str2, C(str3, C(str4, C(str5, str6)))));
    }

    private String H(String str, String str2, String str3, String str4, String str5, String str6) {
        return C(str, C(str2, C(str3, C(str4, C(str5, C(str6, ""))))));
    }

    private String K(String str) {
        Charset charset;
        String strD = "时间戳";
        if (str.indexOf(strD) >= 0) {
            StringBuilder sbB = C0059d.b("");
            sbB.append(new Date().getTime());
            str = str.replace(strD, sbB.toString());
        }
        if (str.indexOf(":9978/") > 0) {
            String str2 = this.J;
            String strD2 = "9978";
            if (!strD2.equals(str2)) {
                str = str.replace(strD2, this.J);
            }
        }
        if (str.indexOf("md5(") > 0) {
            String strReplaceAll = str.replaceAll("md5\\((.*?)\\)", "$1");
            if (strReplaceAll.indexOf(",iso") > 0) {
                strReplaceAll = strReplaceAll.split(",")[0];
                charset = m.c;
            } else {
                charset = m.b;
            }
            str = str.replaceAll("md5\\(.*?\\)", m.a(strReplaceAll, charset));
        }
        if (str.indexOf("+url:") <= 0) {
            return str;
        }
        String[] strArrSplit = str.split("\\+url\\:");
        if (strArrSplit.length <= 1) {
            return strArrSplit[0];
        }
        if (str.indexOf("$sub:") <= 0) {
            return strArrSplit[0] + j(strArrSplit[1]);
        }
        String[] strArrSplit2 = strArrSplit[1].split("\\$sub\\:");
        if (strArrSplit2.length > 1) {
            return strArrSplit[0] + c0(j(strArrSplit2[0]), strArrSplit2[1], "").get(0).trim();
        }
        return strArrSplit[0] + j(strArrSplit2[0]);
    }

    private String L(String str) {
        if (str.length() < 1) {
            return str;
        }
        String strReplaceAll = str.replaceAll("\\&#?[a-zA-Z0-9]{1,10};", "");
        String strD = "<[^>]*>";
        String strD2 = "/";
        String strReplaceAll2 = strReplaceAll.replaceAll(strD, strD2).replaceAll("[><]", "");
        String strD3 = " ";
        String strD4 = "空空空";
        String strReplaceAll3 = strReplaceAll2.replaceAll(strD3, strD4).replaceAll("\\s+", "").replaceAll(strD4, strD3).replaceAll("/+", strD2);
        while (strReplaceAll3.startsWith(strD2)) {
            strReplaceAll3 = strReplaceAll3.substring(1, strReplaceAll3.length());
        }
        while (strReplaceAll3.endsWith(strD2)) {
            strReplaceAll3 = strReplaceAll3.substring(0, strReplaceAll3.length() - 1);
        }
        return strReplaceAll3;
    }

    private void M() throws JSONException {
        String str;
        String strReplaceAll;
        String str2;
        String strReplaceAll2;
        String strD = "\\$";
        String strD2 = "PicNeedProxy";
        String strD3 = "图片是否需要代理";
        String strD4 = "图片代理";
        String strD5 = "http";
        String strD6 = "&&";
        String strD7 = ".*(https?\\://[^/]+)/.*";
        String strD8 = "1";
        String strD9 = "0";
        String strD10 = "域名跳转";
        String strD11 = "搜索链接";
        String strD12 = "搜索url";
        String strD13 = "/";
        String strD14 = "$1";
        String strD15 = ";;";
        try {
            String strReplaceAll3 = (B("主页url") + strD13).replaceAll(strD7, strD14);
            this.f = strReplaceAll3;
            this.G = strReplaceAll3;
            this.G = strReplaceAll3.split("://")[1].split(strD13)[0].replace(".", "_");
            String strG = G("分类url", "分类链接", "分类页", "class_url", "cateUrl", "");
            this.b = strG;
            if (strG.indexOf(strD15) >= 0) {
                if (this.b.split(strD15).length > 1) {
                    this.s = this.b.split(strD15)[1];
                }
                this.b = this.b.split(strD15)[0];
            } else if (D(strD12, strD11, "").indexOf(strD15) < 0) {
                this.s = "";
            } else if (D(strD12, strD11, "").split(strD15).length > 1) {
                this.s = D(strD12, strD11, "").split(strD15)[1];
            }
            if (B(strD10).indexOf(strD6) > 0 || this.s.indexOf("域") >= 0) {
                String strD16 = D("发布页", "域名发布页", "");
                if (!strD16.startsWith(strD5)) {
                    strD16 = this.f;
                }
                String strJ = j(strD16);
                if (B(strD10).indexOf(strD6) > 0) {
                    strReplaceAll2 = Y(strJ, B(strD10), "").get(0).trim();
                    str = strD14;
                } else {
                    ArrayList<String> arrayListY = Y(strJ, "<a*href=\"&&\"[包含:http]", "");
                    if (arrayListY.size() < 1) {
                        arrayListY = Y(strJ, "<a*href='&&'[包含:http]", "");
                    }
                    if (this.s.matches(".*域\\d.*")) {
                        str = strD14;
                        strReplaceAll = this.s.replaceAll(".*域(\\d).*", str);
                    } else {
                        str = strD14;
                        strReplaceAll = "";
                    }
                    int i = strReplaceAll.matches("\\d") ? Integer.parseInt(strReplaceAll) - 1 : 0;
                    if (i <= 0 || arrayListY.size() <= i) {
                        if (arrayListY.size() > 0) {
                            str2 = arrayListY.get(0);
                        }
                        strReplaceAll2 = (strJ + strD13).replaceAll(strD7, str);
                    } else {
                        str2 = arrayListY.get(i);
                    }
                    strJ = str2.trim();
                    strReplaceAll2 = (strJ + strD13).replaceAll(strD7, str);
                }
                if (strReplaceAll2 != null && strReplaceAll2.startsWith(strD5)) {
                    String str3 = this.f;
                    this.g = str3;
                    this.f = strReplaceAll2;
                    this.b = this.b.replace(str3, strReplaceAll2);
                }
            } else {
                str = strD14;
            }
            try {
                if (this.s.indexOf("阿里") >= 0) {
                    this.B.put("跳转链接", "https://www.aliyundrive.com/s/+aliyundrive.com/s/&&\"");
                }
            } catch (JSONException unused) {
            }
            boolean zEquals = E(strD4, strD3, strD2, strD9).equals(strD8);
            String strD17 = "是";
            this.h = zEquals || E(strD4, strD3, strD2, strD9).equals(strD17) || this.s.indexOf("t") >= 0;
            String strD18 = this.s.indexOf("T") >= 0 ? strD8 : D("调试", "debug", "");
            this.o = strD18;
            this.m = strD18.length() > 0 && !strD9.equals(this.o);
            if (this.o.indexOf("$") >= 0) {
                this.p = Integer.parseInt(this.o.split(strD)[1]);
                this.o = this.o.split(strD)[0];
            }
            this.y = F("倒序", "倒序播放", "是否反转选集序列", "epi_reverse", "0").equals(strD8) || F("倒序", "倒序播放", "是否反转选集序列", "epi_reverse", "0").equals(strD17) || (this.s.indexOf("d0") < 0 && this.s.indexOf("d") >= 0);
            if (this.s.indexOf("o") >= 0) {
                String strReplaceAll4 = this.s.replaceAll(".*o(\\d+).*", str);
                if (strReplaceAll4.length() > 0) {
                    this.v = Integer.parseInt(strReplaceAll4);
                }
            }
        } catch (Exception e) {
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                com.github.catvod.spider.merge.i.b.a(e, C0059d.b("初始化全局变量错误！-->"), spiderApi);
            }
        }
    }

    private String N(String str) {
        String strD = "转义井号";
        return str.indexOf(strD) >= 0 ? str.replace(strD, "#") : str;
    }

    private String O(String str, String str2, String str3) {
        try {
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                spiderApi.log("请求跳转播放链接源码，webUrl--> " + str);
            }
            String strJ = j(str);
            SpiderApi spiderApi2 = this.I;
            if (spiderApi2 != null) {
                if (strJ == null) {
                    spiderApi2.log("未获取到跳转源码");
                    strJ = "";
                } else {
                    boolean z = this.m;
                    String strD = "获取到跳转源码--> ";
                    spiderApi2.log(z ? strD + strJ : strD + strJ.split("<meta http")[0].split(",\\{")[0] + "......");
                }
            }
            if (str2.length() <= 0) {
                str2 = "\"url\"*\"&&\",";
            }
            String strD2 = "&&";
            if (strJ != null && strJ.startsWith("{") && strJ.endsWith("}") && str2.indexOf(strD2) < 0) {
                JSONObject jSONObject = new JSONObject(strJ);
                if (str2.indexOf(".") < 0) {
                    jSONObject.optString(str2).getClass();
                } else {
                    u(strJ, str2);
                }
            } else if (strJ != null && str2.indexOf(strD2) >= 0) {
                ArrayList<String> arrayListY = Y(strJ, str3, "");
                for (int i = 0; i < arrayListY.size(); i++) {
                    String str4 = arrayListY.get(i);
                    if (str4.length() > 10) {
                        ArrayList<String> arrayListY2 = Y(str4, str2, "");
                        for (int i2 = 0; i2 < arrayListY2.size(); i2++) {
                            String strTrim = arrayListY2.get(i2).trim();
                            try {
                                if (this.s.indexOf("u0") < 0) {
                                    strTrim = URLDecoder.decode(strTrim);
                                }
                            } catch (Exception e) {
                                if (this.m) {
                                    Init.show(this.G + "调试->跳转Url解码出错：" + e.toString());
                                }
                                SpiderApi spiderApi3 = this.I;
                                if (spiderApi3 != null) {
                                    spiderApi3.log("跳转Url解码错误！-->" + e.toString());
                                }
                            }
                            if (strTrim.length() > 10) {
                                return strTrim;
                            }
                        }
                    }
                }
            }
            return str;
        } catch (Exception e2) {
            if (this.m) {
                Init.show(this.G + "调试->jumpCut出错：" + e2.toString());
            }
            SpiderApi spiderApi4 = this.I;
            if (spiderApi4 != null) {
                com.github.catvod.spider.merge.i.b.a(e2, C0059d.b("jumpCut()错误！-->"), spiderApi4);
            }
            return str;
        }
    }

    private String P(String str, String str2) throws JSONException, InterruptedException {
        StringBuilder sb;
        StringBuilder sb2;
        String strD = "code";
        if (str2.length() < 1 || this.u >= this.v) {
            return str2;
        }
        if (str2.indexOf("检测中") >= 0 && str2.indexOf("跳转中") >= 0 && str2.indexOf("btwaf") >= 0) {
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                spiderApi.log("过宝塔盾--> " + str2);
            }
            String str3 = Y(str2, "btwaf=&&\"", "").get(0);
            StringBuilder sbB = C0059d.b(str);
            String strD2 = "?";
            if (str.indexOf(strD2) >= 0) {
                strD2 = "&";
            }
            sbB.append(strD2);
            sbB.append("btwaf=");
            sbB.append(str3);
            String string = sbB.toString();
            this.u++;
            String strJ = j(string);
            this.t = true;
            return strJ;
        }
        boolean zContains = str2.contains("正在进行人机识别");
        String strD3 = "http";
        if (!zContains) {
            String strD4 = "输入验证码";
            if (str2.indexOf(strD4) < 0 && str2.indexOf("滑动验证") < 0) {
                return str2;
            }
            try {
                SpiderApi spiderApi2 = this.I;
                if (spiderApi2 != null) {
                    spiderApi2.log("OCR辅助验证--> " + str2);
                }
                boolean z = str2.indexOf(strD4) >= 0;
                JSONObject jSONObjectY = y(B("验证"), z);
                String str4 = this.z;
                String string2 = jSONObjectY.getString("str");
                String string3 = jSONObjectY.getString("codeUrl");
                String strE = E("ocr", "Ocr", "OCR", "");
                String strD5 = "1";
                if (!z) {
                    if (strE.length() < 1 || !strE.startsWith(strD3)) {
                        strE = "https://ocr1.wogg.link/";
                    }
                    strD5 = "3";
                } else if (strE.length() < 1 || !strE.startsWith(strD3)) {
                    strE = "https://ocr.wogg.link/";
                }
                J("");
                JSONObject jSONObjectO = o(string2, strE, strD5);
                String string4 = jSONObjectO.getString(strD);
                this.z = jSONObjectO.getString("cookie");
                if (string4.length() <= 0 || this.z.length() <= 0) {
                    this.z = str4;
                    int i = this.u + 1;
                    this.u = i;
                    if (i >= this.v) {
                        return str2;
                    }
                    P(str, str2);
                }
                HashMap<String, String> mapR = r(string2);
                if (z) {
                    if (new JSONObject(C0149b.c(getProxyDownloadUrl(string3 + string4), new HashMap(), mapR)).optInt(strD) != 1) {
                        this.z = str4;
                        int i2 = this.u + 1;
                        this.u = i2;
                        if (i2 >= this.v) {
                            return str2;
                        }
                        P(str, str2);
                    }
                } else {
                    if (!C0164g.g(getProxyDownloadUrl(string3 + string4), mapR).contains("ok")) {
                        this.z = str4;
                        int i3 = this.u + 1;
                        this.u = i3;
                        if (i3 >= this.v) {
                            return str2;
                        }
                        P(str, str2);
                    }
                }
                this.u++;
                return j(str);
            } catch (Exception e) {
                SpiderApi spiderApi3 = this.I;
                if (spiderApi3 == null) {
                    return str2;
                }
                com.github.catvod.spider.merge.i.b.a(e, C0059d.b("jumpbtwaf()错误-->"), spiderApi3);
                return str2;
            }
        }
        SpiderApi spiderApi4 = this.I;
        if (spiderApi4 != null) {
            spiderApi4.log("人机验证--> " + str2);
        }
        String strTrim = Y(str2, "src=\"&&\"", "").get(0).trim();
        if (strTrim.length() <= 0) {
            return str2;
        }
        HashMap map = new HashMap();
        boolean zStartsWith = strTrim.startsWith(strD3);
        String strD6 = "/";
        if (!zStartsWith) {
            if (strTrim.startsWith(strD6)) {
                sb2 = new StringBuilder();
                sb2.append(this.f);
            } else {
                sb2 = new StringBuilder();
                sb2.append(this.f);
                sb2.append(strD6);
            }
            sb2.append(strTrim);
            strTrim = sb2.toString();
        }
        String strH = C0164g.h(getProxyDownloadUrl(strTrim), r(strTrim), map);
        String strTrim2 = Y(strH, "var key=\"&&\"", "").get(0).trim();
        String strTrim3 = Y(strH, ",value=\"&&\"", "").get(0).trim();
        String string5 = "";
        for (int i4 = 0; i4 < strTrim3.length(); i4++) {
            StringBuilder sbB2 = C0059d.b(string5);
            sbB2.append(Integer.toString(strTrim3.charAt(i4)));
            string5 = sbB2.toString();
        }
        String strA = m.a(string5, m.b);
        String strTrim4 = Y(strH, "c.get(\"&&\\&", "").get(0).trim();
        if (!strTrim4.startsWith(strD3)) {
            if (strTrim4.startsWith(strD6)) {
                sb = new StringBuilder();
                sb.append(this.f);
            } else {
                sb = new StringBuilder();
                sb.append(this.f);
                sb.append(strD6);
            }
            sb.append(strTrim4);
            strTrim4 = sb.toString();
        }
        String str5 = strTrim4 + "&key=" + strTrim2 + "&value=" + strA;
        C0164g.h(getProxyDownloadUrl(str5), r(str5), map);
        for (Map.Entry entry : map.entrySet()) {
            if (((String) entry.getKey()).equals("set-cookie") || ((String) entry.getKey()).equals("Set-Cookie")) {
                int length = this.z.length();
                String strD7 = ";";
                this.z = length < 1 ? TextUtils.join(strD7, (Iterable) entry.getValue()) : this.z + strD7 + TextUtils.join(strD7, (Iterable) entry.getValue());
                this.u++;
                return j(str);
            }
        }
        this.u++;
        return j(str);
    }

    private String Q(String str) {
        String strD = "转义左括号";
        if (str.indexOf(strD) >= 0) {
            str = str.replace(strD, "[");
        }
        String strD2 = "转义右括号";
        return str.indexOf(strD2) >= 0 ? str.replace(strD2, "]") : str;
    }

    private String R(String str, String str2) {
        if (str2.equals("*") || str2.isEmpty()) {
            str2 = str;
        }
        String strD = "\\&";
        String[] strArrSplit = str.split(strD);
        String[] strArrSplit2 = str2.split(strD);
        int i = 0;
        String strB = "";
        while (i < strArrSplit.length) {
            String strD2 = i < strArrSplit.length + (-1) ? "#" : "";
            StringBuilder sbB = C0059d.b(strB);
            sbB.append(strArrSplit[i]);
            sbB.append("$");
            strB = n.b(sbB, strArrSplit2[i], strD2);
            i++;
        }
        return strB;
    }

    private String S(String str, String str2) {
        String strReplaceAll;
        String strD;
        String str3;
        if (str.length() <= 1) {
            return "";
        }
        String[] strArrSplit = str.split("#");
        if (strArrSplit.length == 1) {
            strReplaceAll = strArrSplit[0].replaceAll(".*(http.*)", "$1");
        } else if (strArrSplit.length > 1) {
            int length = strArrSplit.length;
            int i = 0;
            while (true) {
                strD = "\\$";
                if (i >= length) {
                    str3 = "";
                    break;
                }
                String str4 = strArrSplit[i];
                if (str2.equals(str4.split(strD)[0])) {
                    str3 = str4.split(strD)[1];
                    break;
                }
                i++;
            }
            strReplaceAll = str3.length() < 1 ? strArrSplit[0].split(strD)[1] : str3;
        } else {
            strReplaceAll = "";
        }
        return (strReplaceAll == null || !strReplaceAll.startsWith("http")) ? "" : strReplaceAll;
    }

    private void T(Map<String, List<String>> map) {
        if (map.isEmpty()) {
            return;
        }
        SpiderApi spiderApi = this.I;
        if (spiderApi != null) {
            StringBuilder sbB = C0059d.b("响应--> ");
            sbB.append(map.toString());
            spiderApi.log(sbB.toString());
        }
        StringBuilder sb = new StringBuilder();
        String strD = "set-cookie";
        List<String> list = map.get(strD);
        String strD2 = ";";
        if (list != null && !map.get(strD).isEmpty()) {
            Iterator<String> it = map.get(strD).iterator();
            while (it.hasNext()) {
                sb.append(it.next().split(strD2)[0]);
                sb.append(strD2);
            }
        }
        String strD3 = "Set-cookie";
        if (map.get(strD3) != null && !map.get(strD3).isEmpty()) {
            for (String str : map.get(strD3)) {
                if (sb.indexOf(str.split(strD2)[0]) < 0) {
                    sb.append(str.split(strD2)[0]);
                    sb.append(strD2);
                }
            }
        }
        String strD4 = "Set-Cookie";
        if (map.get(strD4) != null && !map.get(strD4).isEmpty()) {
            for (String str2 : map.get(strD4)) {
                if (sb.indexOf(str2.split(strD2)[0]) < 0) {
                    sb.append(str2.split(strD2)[0]);
                    sb.append(strD2);
                }
            }
        }
        String strD5 = "set-Cookie";
        if (map.get(strD5) != null && !map.get(strD5).isEmpty()) {
            for (String str3 : map.get(strD5)) {
                if (sb.indexOf(str3.split(strD2)[0]) < 0) {
                    sb.append(str3.split(strD2)[0]);
                    sb.append(strD2);
                }
            }
        }
        if (sb.toString().length() < 3) {
            return;
        }
        for (String strSubstring : sb.toString().split(strD2)) {
            String str4 = this.z;
            String strD6 = "=";
            int iIndexOf = str4.indexOf(strSubstring.split(strD6)[0]);
            String strD7 = "0";
            if (iIndexOf < 0) {
                if (this.z.length() >= 1 && !strD7.equals(this.z)) {
                    strSubstring = this.z + strD2 + strSubstring;
                }
            } else if (!strSubstring.endsWith(strD6) && !strD7.equals(strSubstring.split(strD6)[1])) {
                String strReplaceAll = n.b(new StringBuilder(), this.z, strD2).replaceAll(n.b(new StringBuilder(), strSubstring.split(strD6)[0], "=.*?;"), strSubstring + strD2);
                this.z = strReplaceAll;
                strSubstring = strReplaceAll.substring(0, strReplaceAll.length() - 1);
            }
            this.z = strSubstring;
        }
    }

    private static String V(String str) {
        if (str.length() < 1) {
            return str;
        }
        Matcher matcher = Pattern.compile("(\\\\u(\\w{4}))").matcher(str);
        while (matcher.find()) {
            str = str.replace(matcher.group(1), ((char) Integer.parseInt(matcher.group(2), 16)) + "");
        }
        return str.replaceAll("\\\\", "");
    }

    /*  JADX ERROR: Type inference failed
        jadx.core.utils.exceptions.JadxOverflowException: Type inference error: updates count limit reached
        	at jadx.core.utils.ErrorsCounter.addError(ErrorsCounter.java:59)
        	at jadx.core.utils.ErrorsCounter.error(ErrorsCounter.java:31)
        	at jadx.core.dex.attributes.nodes.NotificationAttrNode.addError(NotificationAttrNode.java:19)
        	at jadx.core.dex.visitors.typeinference.TypeInferenceVisitor.visit(TypeInferenceVisitor.java:77)
        */
    private org.json.JSONObject W(java.lang.String r70, java.lang.String r71, boolean r72) throws org.json.JSONException, java.lang.InterruptedException, java.lang.NumberFormatException {
        /*
            Method dump skipped, instructions count: 7836
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.github.catvod.spider.XBPQ.W(java.lang.String, java.lang.String, boolean):org.json.JSONObject");
    }

    private void X(String str) {
        String strD = "简介";
        if (B(strD).length() > 0) {
            p.l = L(Y(str, B(strD), "").get(0));
        }
        String strD2 = "导演";
        if (B(strD2).length() > 0) {
            p.m = L(Y(str, B(strD2), "").get(0));
        }
        String strD3 = "主演";
        String strD4 = "演员";
        if (D(strD3, strD4, "").length() > 0) {
            p.n = L(Y(str, D(strD3, strD4, ""), "").get(0));
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:34:0x00c6  */
    /* JADX WARN: Removed duplicated region for block: B:48:0x0102 A[SYNTHETIC] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    private ArrayList<String> Y(String str, String str2, String str3) throws JSONException, InterruptedException {
        String strJ;
        ArrayList<String> arrayListC0;
        ArrayList<String> arrayList = new ArrayList<>();
        String strD = "\\+";
        if (str2.indexOf(strD) >= 0) {
            str2 = str2.replace(strD, "转义加号");
        }
        String strD2 = "\\(";
        if (str2.indexOf(strD2) >= 0) {
            str2 = str2.replace(strD2, "转义左小括号");
        }
        String strD3 = "\\)";
        if (str2.indexOf(strD3) >= 0) {
            str2 = str2.replace(strD3, "转义右小括号");
        }
        if (str2.indexOf("+") < 0) {
            return c0(str, str2, str3);
        }
        String[] strArrSplit = str2.split(strD);
        StringBuilder sb = new StringBuilder();
        for (String str4 : strArrSplit) {
            if (!str4.isEmpty()) {
                if (str4.startsWith("url:")) {
                    String strSubstring = str4.substring(4);
                    if (strSubstring.indexOf("$sub:") > 0) {
                        String[] strArrSplit2 = strSubstring.split("\\$sub\\:");
                        if (strArrSplit2.length > 1) {
                            arrayListC0 = c0(j(strArrSplit2[0]), strArrSplit2[1], "");
                        } else {
                            strSubstring = strArrSplit2[0];
                        }
                    }
                    strJ = j(strSubstring);
                    if (!strJ.isEmpty()) {
                        if (strJ.startsWith("http") && !sb.toString().trim().endsWith("=") && !sb.toString().trim().endsWith("解析")) {
                            sb = new StringBuilder();
                        }
                        sb.append(strJ);
                    }
                } else {
                    arrayListC0 = c0(str, str4, "");
                }
                strJ = arrayListC0.get(0).trim();
                if (!strJ.isEmpty()) {
                }
            }
        }
        arrayList.add(sb.toString());
        return arrayList;
    }

    /* JADX WARN: Removed duplicated region for block: B:153:0x041c A[EDGE_INSN: B:153:0x041c->B:154:0x041d BREAK  A[LOOP:1: B:147:0x0404->B:151:0x0417]] */
    /* JADX WARN: Removed duplicated region for block: B:169:0x0466 A[Catch: all -> 0x0546, TryCatch #0 {all -> 0x0546, blocks: (B:11:0x0069, B:13:0x006f, B:14:0x0079, B:16:0x007f, B:17:0x0089, B:19:0x008f, B:20:0x0099, B:23:0x00ac, B:25:0x00b2, B:27:0x00b8, B:29:0x00be, B:31:0x00c4, B:32:0x00c8, B:34:0x00cc, B:36:0x00d2, B:38:0x00de, B:39:0x00e0, B:41:0x00e6, B:42:0x00f0, B:44:0x00f6, B:45:0x0100, B:47:0x0106, B:48:0x0110, B:51:0x0122, B:52:0x012c, B:54:0x0138, B:55:0x0148, B:58:0x015b, B:60:0x0161, B:63:0x016a, B:66:0x0177, B:68:0x017d, B:72:0x01c4, B:69:0x01a4, B:71:0x01aa, B:73:0x01c8, B:75:0x01d4, B:76:0x01f2, B:90:0x0225, B:92:0x022b, B:93:0x0235, B:95:0x023b, B:96:0x0245, B:99:0x0251, B:101:0x0267, B:103:0x026d, B:104:0x0281, B:107:0x0293, B:109:0x029f, B:111:0x02a5, B:113:0x02b9, B:115:0x02bf, B:117:0x02d2, B:119:0x02dc, B:120:0x02e0, B:116:0x02ce, B:112:0x02b3, B:122:0x02e4, B:124:0x0300, B:138:0x038f, B:139:0x03b4, B:141:0x03ba, B:144:0x03ea, B:146:0x03fe, B:148:0x0406, B:157:0x0426, B:159:0x0432, B:161:0x0446, B:163:0x044e, B:166:0x0460, B:170:0x046f, B:172:0x047b, B:174:0x048b, B:176:0x0494, B:178:0x049e, B:179:0x04ae, B:183:0x04be, B:187:0x04cd, B:184:0x04c3, B:191:0x04e0, B:192:0x04e4, B:194:0x04f0, B:196:0x0500, B:198:0x0509, B:200:0x0511, B:201:0x051d, B:205:0x0529, B:210:0x0535, B:207:0x052d, B:214:0x053c, B:169:0x0466, B:125:0x0307, B:127:0x0313, B:128:0x0322, B:130:0x0325, B:131:0x034a, B:132:0x034c, B:133:0x0361, B:135:0x0364, B:136:0x0389, B:77:0x01f9, B:79:0x01fd, B:81:0x0203, B:83:0x0209, B:86:0x0212, B:87:0x021f), top: B:229:0x0069 }] */
    /* JADX WARN: Removed duplicated region for block: B:189:0x04da  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    private ArrayList<String> Z(String str, String str2, String str3) {
        int iIndexOf;
        String strD;
        String strD2;
        int i;
        String strReplaceAll;
        String strReplaceAll2;
        String strI;
        int length;
        int i2;
        String strI2;
        boolean z;
        Matcher matcher;
        int i3;
        StringBuilder sb;
        String str4 = str;
        String strReplaceAll3 = str2;
        String strD3 = "\\]";
        String strD4 = "\\[";
        String strD5 = "整页";
        String strD6 = "转义右小括号";
        String strD7 = "转义左小括号";
        String strD8 = "转义加号";
        String strD9 = "\\$\\$";
        String strD10 = "\\*";
        String strD11 = "&&";
        ArrayList<String> arrayList = new ArrayList<>();
        if ((str2.isEmpty() && str3.isEmpty()) || strReplaceAll3.equals("空$$空") || strReplaceAll3.equals("空")) {
            arrayList.add(str4);
            return arrayList;
        }
        try {
            if (strReplaceAll3.indexOf(strD8) >= 0) {
                strReplaceAll3 = strReplaceAll3.replace(strD8, "+");
            }
            if (strReplaceAll3.indexOf(strD7) >= 0) {
                strReplaceAll3 = strReplaceAll3.replace(strD7, "(");
            }
            if (strReplaceAll3.indexOf(strD6) >= 0) {
                strReplaceAll3 = strReplaceAll3.replace(strD6, ")");
            }
            iIndexOf = strReplaceAll3.indexOf(strD11);
            strD = "替换";
            strD2 = "$$";
            i = 1;
        } catch (Throwable th) {
            if (this.m) {
                Init.show(this.G + "调试->subContentExt出错：" + th.toString());
            }
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                StringBuilder sbB = C0059d.b("subContentExt()错误-->");
                sbB.append(th.toString());
                spiderApi.log(sbB.toString());
            }
        }
        if (iIndexOf < 0 && strReplaceAll3.indexOf(strD2) < 0 && strReplaceAll3.length() > 0 && str3.length() < 1) {
            if (strReplaceAll3.indexOf(strD) >= 0) {
                strReplaceAll3 = a0(strReplaceAll3, str4);
            }
            arrayList.add(strReplaceAll3);
            return arrayList;
        }
        if (strReplaceAll3.endsWith(strD5)) {
            strReplaceAll3 = strReplaceAll3.replace(strD5, "");
            if (this.x.length() > 0) {
                str4 = this.x;
            }
        }
        if (strReplaceAll3.indexOf(strD4) >= 0) {
            strReplaceAll3 = strReplaceAll3.replace(strD4, "转义左括号");
        }
        if (strReplaceAll3.indexOf(strD3) >= 0) {
            strReplaceAll3 = strReplaceAll3.replace(strD3, "转义右括号");
        }
        if (strReplaceAll3.indexOf(strD10) >= 0) {
            strReplaceAll3 = strReplaceAll3.replace(strD10, "转义星号");
        }
        int iIndexOf2 = strReplaceAll3.indexOf("\\&");
        String strD12 = "转义连接符";
        if (iIndexOf2 >= 0) {
            strReplaceAll3 = strReplaceAll3.replace("\\&", strD12);
        }
        if (strReplaceAll3.indexOf("\\#") >= 0) {
            strReplaceAll3 = strReplaceAll3.replace("\\#", "转义井号");
        }
        int iIndexOf3 = strReplaceAll3.indexOf(strD11);
        String strD13 = "[";
        String strD14 = "\\&\\&";
        if (iIndexOf3 >= 0) {
            if (strReplaceAll3.split(strD14) != null && strReplaceAll3.split(strD14).length >= 1) {
                int length2 = strReplaceAll3.split(strD14).length;
                String strD15 = "截取到末尾";
                if (length2 == 1) {
                    if (strReplaceAll3.startsWith(strD11)) {
                        str4 = "从头截取" + str4;
                        sb = new StringBuilder();
                        sb.append("从头截取");
                        sb.append(strReplaceAll3);
                    } else if (strReplaceAll3.endsWith(strD11)) {
                        str4 = str4 + strD15;
                        sb = new StringBuilder();
                        sb.append(strReplaceAll3);
                        sb.append(strD15);
                    }
                    strReplaceAll3 = sb.toString();
                }
                strReplaceAll = strReplaceAll3.split(strD14)[1];
                if (strReplaceAll.startsWith(strD13)) {
                    strReplaceAll = strD15 + strReplaceAll;
                    str4 = str4 + strD15;
                }
                strReplaceAll3 = strReplaceAll3.split(strD14)[0];
            }
            arrayList.add(str4);
            return arrayList;
        }
        if (strReplaceAll3.indexOf(strD2) >= 0) {
            if (strReplaceAll3.split(strD9) != null && strReplaceAll3.split(strD14).length >= 2) {
                strReplaceAll = strReplaceAll3.split(strD9)[1];
                strReplaceAll3 = strReplaceAll3.split(strD9)[0];
            }
            arrayList.add(str4);
            return arrayList;
        }
        strReplaceAll = str3;
        if (strReplaceAll3.indexOf(strD12) >= 0) {
            strReplaceAll3 = strReplaceAll3.replace(strD12, "&");
        }
        if (strReplaceAll.indexOf(strD12) >= 0) {
            strReplaceAll = strReplaceAll.replace(strD12, "&");
        }
        int iIndexOf4 = strReplaceAll3.indexOf(strD13);
        String strD16 = "$1";
        if (iIndexOf4 >= 0) {
            strReplaceAll2 = strReplaceAll3.replaceAll(".*(\\[.*)", strD16);
            strReplaceAll3 = strReplaceAll3.replaceAll("\\[.*", "");
        } else {
            strReplaceAll2 = "";
        }
        if (strReplaceAll.indexOf(strD13) >= 0) {
            strReplaceAll2 = strReplaceAll.replaceAll(".*(\\[.*)", strD16);
            strReplaceAll = strReplaceAll.replaceAll("\\[.*", "");
        }
        boolean zMatches = strReplaceAll3.matches("-?\\d+");
        String strD17 = "-";
        if (zMatches && strReplaceAll.matches("-?\\d+")) {
            String strSubstring = str4.substring(strReplaceAll3.startsWith(strD17) ? str4.length() - Integer.parseInt(strReplaceAll3.replace(strD17, "")) : Integer.parseInt(strReplaceAll3) - 1, strReplaceAll.startsWith(strD17) ? (str4.length() - Integer.parseInt(strReplaceAll.replace(strD17, ""))) + 1 : Integer.parseInt(strReplaceAll));
            if (strReplaceAll2.indexOf(strD) > 0) {
                strSubstring = a0(strReplaceAll2, strSubstring);
            }
            arrayList.add(strSubstring);
            return arrayList;
        }
        String strQ = Q(strReplaceAll3);
        String strQ2 = Q(strReplaceAll);
        String strN = N(strQ);
        String strN2 = N(strQ2);
        if (strN.indexOf("*") < 0) {
            strI2 = i(strN);
            i2 = 1;
        } else {
            if (strN.indexOf("**") < 0) {
                String[] strArrSplit = strN.split(strD10);
                strI = i(e0(strArrSplit[0]));
                for (int i4 = 1; i4 < strArrSplit.length; i4++) {
                    strI = strI + "([^>]*?)" + i(e0(strArrSplit[i4]));
                }
                length = strArrSplit.length;
            } else {
                String[] strArrSplit2 = strN.split("\\*\\*");
                strI = i(e0(strArrSplit2[0]));
                for (int i5 = 1; i5 < strArrSplit2.length; i5++) {
                    strI = strI + "([\\S\\s]*?)" + i(e0(strArrSplit2[i5]));
                }
                length = strArrSplit2.length;
            }
            String str5 = strI;
            i2 = length;
            strI2 = str5;
        }
        Matcher matcher2 = Pattern.compile(strI2 + "([\\S\\s]*?)" + i(strN2)).matcher(str4);
        int i6 = 0;
        while (matcher2.find()) {
            i6 += i;
            String strA0 = a0(strReplaceAll2, matcher2.group(i2) + "<序号>" + i6);
            int iIndexOf5 = strReplaceAll2.indexOf("[包含:");
            String strD18 = "#";
            if (iIndexOf5 >= 0) {
                String strQ3 = Q(strReplaceAll2.replaceAll(".*\\[包含:(.*?)\\].*", strD16));
                if (strQ3.isEmpty()) {
                    z = true;
                    break;
                }
                for (String str6 : strQ3.split(strD18)) {
                    if (strA0.indexOf(e0(N(str6))) >= 0) {
                        z = true;
                        break;
                    }
                }
                z = false;
            }
            String strD19 = "不要";
            if (z) {
                if (strReplaceAll2.indexOf("[不包含:") >= 0) {
                    String strQ4 = Q(strReplaceAll2.replaceAll(".*\\[不包含:(.*?)\\].*", strD16));
                    if (!strQ4.isEmpty()) {
                        String[] strArrSplit3 = strQ4.split(strD18);
                        int length3 = strArrSplit3.length;
                        int i7 = 0;
                        while (true) {
                            if (i7 >= length3) {
                                z = true;
                                break;
                            }
                            if (strA0.indexOf(e0(N(strArrSplit3[i7]))) >= 0) {
                                z = false;
                                break;
                            }
                            i7++;
                        }
                    }
                }
                if (!z) {
                    arrayList.add(strD19);
                    matcher = matcher2;
                    i3 = i2;
                } else if (strReplaceAll2.indexOf("[含序号:") >= 0) {
                    String strReplaceAll4 = strReplaceAll2.replaceAll(".*\\[含序号:(.*?)\\].*", strD16);
                    if (!strReplaceAll4.isEmpty()) {
                        String[] strArrSplit4 = strReplaceAll4.split(strD18);
                        int length4 = strArrSplit4.length;
                        boolean z2 = false;
                        int i8 = 0;
                        while (true) {
                            if (i8 >= length4) {
                                matcher = matcher2;
                                i3 = i2;
                                z = z2;
                                break;
                            }
                            matcher = matcher2;
                            String str7 = strArrSplit4[i8];
                            if (str7.indexOf(strD17) < 0) {
                                i3 = i2;
                                if (Integer.parseInt(str7) == i6) {
                                    z = true;
                                    break;
                                }
                            } else {
                                String[] strArrSplit5 = str7.split(strD17);
                                i3 = i2;
                                int i9 = Integer.parseInt(strArrSplit5[0]);
                                while (true) {
                                    String[] strArr = strArrSplit5;
                                    if (i9 > Integer.parseInt(strArrSplit5[1])) {
                                        break;
                                    }
                                    if (i9 == i6) {
                                        z2 = true;
                                        break;
                                    }
                                    i9++;
                                    strArrSplit5 = strArr;
                                }
                            }
                            i8++;
                            matcher2 = matcher;
                            i2 = i3;
                        }
                    } else {
                        matcher = matcher2;
                        i3 = i2;
                    }
                    if (z) {
                        if (strReplaceAll2.indexOf("[不含序号:") >= 0) {
                            String strReplaceAll5 = strReplaceAll2.replaceAll(".*\\[不含序号:(.*?)\\].*", strD16);
                            if (!strReplaceAll5.isEmpty()) {
                                String[] strArrSplit6 = strReplaceAll5.split(strD18);
                                int length5 = strArrSplit6.length;
                                int i10 = 0;
                                boolean z3 = true;
                                while (true) {
                                    if (i10 >= length5) {
                                        z = z3;
                                        break;
                                    }
                                    String str8 = strArrSplit6[i10];
                                    if (str8.indexOf(strD17) < 0) {
                                        if (Integer.parseInt(str8) == i6) {
                                            z = false;
                                            break;
                                        }
                                    } else {
                                        String[] strArrSplit7 = str8.split(strD17);
                                        int i11 = Integer.parseInt(strArrSplit7[0]);
                                        while (true) {
                                            if (i11 > Integer.parseInt(strArrSplit7[1])) {
                                                break;
                                            }
                                            if (i11 == i6) {
                                                z3 = false;
                                                break;
                                            }
                                            i11++;
                                        }
                                    }
                                    i10++;
                                }
                            }
                        }
                        if (z) {
                            arrayList.add(strA0);
                        } else {
                            arrayList.add(strD19);
                        }
                    } else {
                        arrayList.add(strD19);
                    }
                }
            }
            i = 1;
            matcher2 = matcher;
            i2 = i3;
        }
        if (arrayList.isEmpty()) {
            arrayList.add("");
        }
        return arrayList;
    }

    private String a0(String str, String str2) {
        String str3;
        String str4;
        String strI;
        StringBuilder sb;
        String strD = "\\*";
        String strD2 = ">>";
        String strD3 = "##";
        String strD4 = "$1";
        String strD5 = "*";
        String strD6 = ">>>";
        try {
            String strReplaceAll = str2.replaceAll(".*<序号>(.*)", strD4);
            String strReplaceAll2 = str2.replaceAll("<序号>.*", "");
            if (str.indexOf("替换") >= 0) {
                String strReplaceAll3 = str.replaceAll(".*\\[仅?替换[:：](.*?)\\].*", strD4);
                char c = 0;
                if (strReplaceAll3.indexOf(strD3) >= 0) {
                    return Y(strReplaceAll2, strReplaceAll3.replace(strD3, "&&"), "").get(0).trim();
                }
                String strReplace = Q(strReplaceAll3).replace("<序号>", strReplaceAll);
                if (!strReplace.isEmpty()) {
                    String[] strArrSplit = strReplace.split("#");
                    int length = strArrSplit.length;
                    int i = 0;
                    while (i < length) {
                        String strN = N(strArrSplit[i]);
                        if (strN.indexOf(strD6) < 0) {
                            str3 = strN.split(strD2)[c];
                            str4 = strN.split(strD2)[1];
                        } else {
                            str3 = strN.split(strD6)[c] + ">";
                            str4 = strN.split(strD6)[1];
                        }
                        String strF0 = f0(str4);
                        int iIndexOf = str3.indexOf(strD5);
                        String strD7 = "空";
                        if (iIndexOf >= 0 && strF0.length() > 0) {
                            if (strF0.equals(strD7)) {
                                strF0 = "";
                            }
                            boolean zStartsWith = str3.startsWith(strD5);
                            String strD8 = "([\\S\\s]*?)";
                            if (zStartsWith) {
                                String strE0 = e0(str3.substring(1, str3.length()));
                                sb = new StringBuilder();
                                sb.append(strD8);
                                sb.append(i(strE0));
                            } else if (str3.endsWith(strD5)) {
                                String strE02 = e0(str3.substring(0, str3.length() - 1));
                                sb = new StringBuilder();
                                sb.append(i(strE02));
                                sb.append(strD8);
                            } else {
                                strI = i(e0(str3.split(strD)[0])) + strD8 + i(e0(str3.split(strD)[1]));
                            }
                            strI = sb.toString();
                        } else if (strF0.length() <= 0) {
                            continue;
                            i++;
                            c = 0;
                        } else {
                            if (str3.equals(strD7)) {
                                return strF0;
                            }
                            if (strF0.equals(strD7)) {
                                strF0 = "";
                            }
                            strI = i(e0(str3));
                        }
                        strReplaceAll2 = strReplaceAll2.replaceAll(strI, strF0);
                        i++;
                        c = 0;
                    }
                }
            }
            return strReplaceAll2;
        } catch (Exception e) {
            if (this.m) {
                Init.show(this.G + "调试->替换出错，请检查：" + str + "->" + e.toString());
            }
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                com.github.catvod.spider.merge.i.b.a(e, C0059d.b("替换tH()错误！-->"), spiderApi);
            }
            return str2;
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:61:0x0198 A[PHI: r10
  0x0198: PHI (r10v4 java.lang.String) = (r10v3 java.lang.String), (r10v3 java.lang.String), (r10v14 java.lang.String), (r10v14 java.lang.String) binds: [B:58:0x0190, B:60:0x0196, B:38:0x013a, B:40:0x0140] A[DONT_GENERATE, DONT_INLINE]] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    private ArrayList<String> b0(String str, String str2, String str3) throws NumberFormatException {
        int i;
        String str4;
        String strTrim;
        ArrayList<String> arrayList = new ArrayList<>();
        if (str2.indexOf("Base64") < 0) {
            return Z(str, str2, str3);
        }
        int iIndexOf = str2.indexOf("B[");
        String strD = "$1";
        String strD2 = "&&";
        String strReplace = iIndexOf >= 0 ? str2.replaceAll(".*B\\[(.*?)\\].*", strD).replace("##", strD2) : "";
        String strD3 = "替换";
        if (strReplace != null && strReplace.indexOf(strD3) > 0) {
            strReplace = n.a(strReplace, "]");
        }
        String strReplaceAll = str2.replaceAll(".*Base64\\((.*?)\\).*", strD);
        if (strReplaceAll.matches(".*,\\d")) {
            i = Integer.parseInt(strReplaceAll.substring(strReplaceAll.length() - 1, strReplaceAll.length()));
            strReplaceAll = strReplaceAll.substring(0, strReplaceAll.length() - 2);
        } else {
            i = 1;
        }
        boolean zIsEmpty = strReplaceAll.isEmpty();
        String strD4 = "Base64.URL_SAFE模式";
        String strD5 = "Base64.NO_WRAP模式";
        String strD6 = "Base64.NO_PADDING模式";
        if (zIsEmpty) {
            if (i == 2) {
                str4 = new String(Base64.decode(str, 1));
                if (this.m) {
                    Init.show(strD6);
                }
            } else if (i == 3) {
                str4 = new String(Base64.decode(str, 2));
                if (this.m) {
                    Init.show(strD5);
                }
            } else if (i == 4) {
                str4 = new String(Base64.decode(str, 8));
                if (this.m) {
                    Init.show(strD4);
                }
            } else {
                str4 = new String(Base64.decode(str, 0));
            }
            strTrim = str4;
            if (strReplace.indexOf(strD2) >= 0 || strReplace.indexOf(strD3) > 0) {
            }
        } else {
            if (i == 2) {
                strTrim = new String(Base64.decode(Z(str, strReplaceAll, str3).get(0).trim(), 1));
                if (this.m) {
                    Init.show(strD6);
                }
            } else if (i == 3) {
                String str5 = new String(Base64.decode(Z(str, strReplaceAll, str3).get(0).trim(), 2));
                if (this.m) {
                    Init.show(strD5);
                }
                strTrim = str5;
            } else if (i == 4) {
                strTrim = new String(Base64.decode(Z(str, strReplaceAll, str3).get(0).trim(), 8));
                if (this.m) {
                    Init.show(strD4);
                }
            } else {
                strTrim = "";
            }
            if (i == 1) {
                strTrim = new String(Base64.decode(Z(str, strReplaceAll, str3).get(0).trim(), 0));
            }
            if (strReplace.indexOf(strD2) >= 0 || strReplace.indexOf(strD3) > 0) {
                strTrim = Z(strTrim, strReplace, "").get(0).trim();
            }
        }
        arrayList.add(strTrim);
        return arrayList;
    }

    /* JADX WARN: Removed duplicated region for block: B:38:0x00e5 A[PHI: r11
  0x00e5: PHI (r11v3 java.lang.String) = (r11v2 java.lang.String), (r11v2 java.lang.String), (r11v13 java.lang.String), (r11v13 java.lang.String) binds: [B:35:0x00dd, B:37:0x00e3, B:30:0x00cc, B:32:0x00d2] A[DONT_GENERATE, DONT_INLINE]] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    private ArrayList<String> c0(String str, String str2, String str3) {
        String strDecode;
        ArrayList<String> arrayList = new ArrayList<>();
        if (str2.indexOf("urlDecode") < 0) {
            return b0(str, str2, str3);
        }
        int iIndexOf = str2.indexOf("B[");
        String strD = "$1";
        String strReplaceAll = iIndexOf >= 0 ? str2.replaceAll(".*(B\\[.*?\\]).*", strD) : "";
        int iIndexOf2 = str2.indexOf("D[");
        String strD2 = "&&";
        String strReplace = iIndexOf2 >= 0 ? str2.replaceAll(".*D\\[(.*?)\\].*", strD).replace("##", strD2) : "";
        String strD3 = "替换";
        if (strReplace != null && strReplace.indexOf(strD3) > 0) {
            strReplace = n.a(strReplace, "]");
        }
        String strReplaceAll2 = str2.replaceAll(".*urlDecode\\((.*?)\\).*", strD);
        if (strReplaceAll2.isEmpty()) {
            strDecode = URLDecoder.decode(str);
            if (strReplace.indexOf(strD2) >= 0 || strReplace.indexOf(strD3) > 0) {
            }
        } else {
            if (strReplaceAll2.indexOf("Base64") >= 0) {
                String strD4 = ")";
                if (strReplaceAll == null || strReplaceAll.length() < 1) {
                    strReplaceAll2 = n.a(strReplaceAll2, strD4);
                } else {
                    strReplaceAll2 = strReplaceAll2 + strD4 + strReplaceAll;
                }
            }
            strDecode = URLDecoder.decode(b0(str, strReplaceAll2, str3).get(0).trim());
            if (strReplace.indexOf(strD2) >= 0 || strReplace.indexOf(strD3) > 0) {
                strDecode = Z(strDecode, strReplace, "").get(0).trim();
            }
        }
        arrayList.add(strDecode);
        return arrayList;
    }

    private JSONObject e(String str, String str2, boolean z, HashMap<String, String> map) throws JSONException, NumberFormatException {
        String strD = "0";
        String strD2 = "k0";
        String strD3 = "c";
        try {
            this.x = "";
            JSONObject jSONObjectX = x(str, str2, z, map);
            JSONArray jSONArray = new JSONArray();
            String strD4 = "list";
            if (jSONObjectX != null) {
                jSONArray = jSONObjectX.getJSONArray(strD4);
            }
            int length = jSONArray.length();
            String strD5 = "<a&&</a>";
            String strD6 = "搜索";
            if (length < 1 && this.w.length() < 1) {
                if (strD6.equals(this.r) && this.s.indexOf(strD2) >= 0) {
                    this.s = this.s.replace(strD2, "");
                }
                if (this.s.indexOf(strD3) < 0) {
                    this.s += strD3;
                }
                SpiderApi spiderApi = this.I;
                if (spiderApi != null) {
                    spiderApi.log("自动模式<li>未截取到数据，尝试用<a>再截取一次");
                }
                this.w = strD5;
                jSONObjectX = x(str, str2, z, map);
            }
            if (jSONObjectX != null) {
                jSONArray = jSONObjectX.getJSONArray(strD4);
            }
            if (jSONArray.length() < 1 && strD5.equals(this.w)) {
                SpiderApi spiderApi2 = this.I;
                if (spiderApi2 != null) {
                    spiderApi2.log("自动模式<a>未截取到数据，尝试用<div>再截取一次");
                }
                this.w = "<div&&</div>";
                jSONObjectX = x(str, str2, z, map);
                if (strD6.equals(this.r)) {
                    this.w = "";
                }
            }
            final String strB = B("浏览器");
            if ((strB.length() < 1 && this.s.indexOf("L") >= 0) || "1".equals(strB)) {
                strB = this.f;
            }
            final String strN = n(strB);
            if (!strD6.equals(this.r) && strB.startsWith("http") && !strD.equals(this.A)) {
                try {
                    Init.run(new Runnable() { // from class: com.github.catvod.spider.a
                        @Override // java.lang.Runnable
                        public final void run() {
                            final XBPQ xbpq = this.c;
                            String str3 = strB;
                            String str4 = strN;
                            String str5 = XBPQ.K;
                            xbpq.getClass();
                            k.A("内置网页浏览器", str3, str4, new j() { // from class: com.github.catvod.spider.XBPQ.1
                                @Override // com.github.catvod.spider.merge.j.j
                                public void vertifyCode(String str6) {
                                    if (str6.indexOf("$$$") > 1) {
                                        String[] strArrSplit = str6.split("\\$\\$\\$");
                                        String str7 = strArrSplit[0];
                                        String strD7 = "#";
                                        XBPQ.K = str7.split(strD7)[0];
                                        XBPQ.this.z = strArrSplit[0].split(strD7)[1];
                                        SharedPreferences.Editor editorEdit = Init.d.edit();
                                        editorEdit.putString(n.b(new StringBuilder(), XBPQ.this.G, "_ua"), strArrSplit[0].split(strD7)[0]);
                                        editorEdit.putString(XBPQ.this.G, strArrSplit[0].split(strD7)[1]);
                                        editorEdit.apply();
                                    }
                                    XBPQ.this.A = "0";
                                }
                            });
                        }
                    }, 200);
                    if (!strD.equals(this.A)) {
                        this.A = "";
                    }
                } catch (Exception e) {
                    if (this.m) {
                        Init.show(this.G + "调试->内置浏览器运行出错：" + e.toString());
                    }
                    SpiderApi spiderApi3 = this.I;
                    if (spiderApi3 != null) {
                        spiderApi3.log("内置浏览器运行()错误！-->" + e.toString());
                    }
                }
            }
            this.x = "";
            return jSONObjectX;
        } catch (JSONException e2) {
            if (this.m) {
                Init.show(this.G + "调试->category出错：" + e2.toString());
            }
            SpiderApi spiderApi4 = this.I;
            if (spiderApi4 != null) {
                StringBuilder sbB = C0059d.b("category()错误！-->");
                sbB.append(e2.toString());
                spiderApi4.log(sbB.toString());
            }
            this.x = "";
            return null;
        }
    }

    private String e0(String str) {
        String strD = "转义星号";
        return str.indexOf(strD) >= 0 ? str.replace(strD, "*") : str;
    }

    private String f0(String str) {
        String strD = "\\*";
        try {
            if (str.length() < 0) {
                return "";
            }
            if (str.indexOf("*") < 0) {
                return e0(str);
            }
            Matcher matcher = Pattern.compile(i(e0(str.split(strD)[0])) + "([\\S\\s]*?)" + i(e0(str.split(strD)[1]))).matcher(this.x);
            if (matcher.find()) {
                return matcher.group(1).replaceAll("\\&#?[a-zA-Z0-9]{1,10};", "").replaceAll("<[^>]*>", "").replaceAll("[><]", "").trim();
            }
            if (this.m) {
                Init.show("替换未获取到有效截取内容");
            }
            return "";
        } catch (Exception e) {
            if (this.m) {
                Init.show(this.G + "调试->替换截取出错：" + e.toString());
            }
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                com.github.catvod.spider.merge.i.b.a(e, C0059d.b("替换截取xhSubCut()错误！-->"), spiderApi);
            }
            return "";
        }
    }

    private String fixCover(String str, String str2) {
        try {
            return "proxy://do=xbpq&site=" + str2 + "&pic=" + str + "&sourcekey=" + B("指定代理");
        } catch (Exception e) {
            if (this.m) {
                Init.show(this.G + "调试->fixCover出错：" + e.toString());
            }
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                com.github.catvod.spider.merge.i.b.a(e, C0059d.b("fixCover()错误-->"), spiderApi);
            }
            return str;
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:14:0x0071 A[Catch: Exception -> 0x0195, TRY_ENTER, TryCatch #0 {Exception -> 0x0195, blocks: (B:3:0x001e, B:6:0x003d, B:10:0x005c, B:11:0x005f, B:14:0x0071, B:18:0x0090, B:19:0x0093, B:22:0x00a5, B:26:0x00c4, B:27:0x00c7, B:29:0x00cd, B:31:0x00d9, B:34:0x00f6, B:37:0x00ff, B:39:0x0111, B:38:0x0107, B:40:0x0114, B:42:0x011a, B:46:0x012c, B:49:0x0138, B:53:0x015d, B:54:0x0160, B:57:0x0172, B:61:0x0191, B:58:0x0177, B:60:0x017d, B:50:0x013d, B:52:0x0143, B:23:0x00aa, B:25:0x00b0, B:15:0x0076, B:17:0x007c, B:7:0x0042, B:9:0x0048), top: B:72:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:15:0x0076 A[Catch: Exception -> 0x0195, TryCatch #0 {Exception -> 0x0195, blocks: (B:3:0x001e, B:6:0x003d, B:10:0x005c, B:11:0x005f, B:14:0x0071, B:18:0x0090, B:19:0x0093, B:22:0x00a5, B:26:0x00c4, B:27:0x00c7, B:29:0x00cd, B:31:0x00d9, B:34:0x00f6, B:37:0x00ff, B:39:0x0111, B:38:0x0107, B:40:0x0114, B:42:0x011a, B:46:0x012c, B:49:0x0138, B:53:0x015d, B:54:0x0160, B:57:0x0172, B:61:0x0191, B:58:0x0177, B:60:0x017d, B:50:0x013d, B:52:0x0143, B:23:0x00aa, B:25:0x00b0, B:15:0x0076, B:17:0x007c, B:7:0x0042, B:9:0x0048), top: B:72:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:22:0x00a5 A[Catch: Exception -> 0x0195, TRY_ENTER, TryCatch #0 {Exception -> 0x0195, blocks: (B:3:0x001e, B:6:0x003d, B:10:0x005c, B:11:0x005f, B:14:0x0071, B:18:0x0090, B:19:0x0093, B:22:0x00a5, B:26:0x00c4, B:27:0x00c7, B:29:0x00cd, B:31:0x00d9, B:34:0x00f6, B:37:0x00ff, B:39:0x0111, B:38:0x0107, B:40:0x0114, B:42:0x011a, B:46:0x012c, B:49:0x0138, B:53:0x015d, B:54:0x0160, B:57:0x0172, B:61:0x0191, B:58:0x0177, B:60:0x017d, B:50:0x013d, B:52:0x0143, B:23:0x00aa, B:25:0x00b0, B:15:0x0076, B:17:0x007c, B:7:0x0042, B:9:0x0048), top: B:72:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:23:0x00aa A[Catch: Exception -> 0x0195, TryCatch #0 {Exception -> 0x0195, blocks: (B:3:0x001e, B:6:0x003d, B:10:0x005c, B:11:0x005f, B:14:0x0071, B:18:0x0090, B:19:0x0093, B:22:0x00a5, B:26:0x00c4, B:27:0x00c7, B:29:0x00cd, B:31:0x00d9, B:34:0x00f6, B:37:0x00ff, B:39:0x0111, B:38:0x0107, B:40:0x0114, B:42:0x011a, B:46:0x012c, B:49:0x0138, B:53:0x015d, B:54:0x0160, B:57:0x0172, B:61:0x0191, B:58:0x0177, B:60:0x017d, B:50:0x013d, B:52:0x0143, B:23:0x00aa, B:25:0x00b0, B:15:0x0076, B:17:0x007c, B:7:0x0042, B:9:0x0048), top: B:72:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:29:0x00cd A[Catch: Exception -> 0x0195, TryCatch #0 {Exception -> 0x0195, blocks: (B:3:0x001e, B:6:0x003d, B:10:0x005c, B:11:0x005f, B:14:0x0071, B:18:0x0090, B:19:0x0093, B:22:0x00a5, B:26:0x00c4, B:27:0x00c7, B:29:0x00cd, B:31:0x00d9, B:34:0x00f6, B:37:0x00ff, B:39:0x0111, B:38:0x0107, B:40:0x0114, B:42:0x011a, B:46:0x012c, B:49:0x0138, B:53:0x015d, B:54:0x0160, B:57:0x0172, B:61:0x0191, B:58:0x0177, B:60:0x017d, B:50:0x013d, B:52:0x0143, B:23:0x00aa, B:25:0x00b0, B:15:0x0076, B:17:0x007c, B:7:0x0042, B:9:0x0048), top: B:72:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:41:0x0119  */
    /* JADX WARN: Removed duplicated region for block: B:44:0x012a  */
    /* JADX WARN: Removed duplicated region for block: B:45:0x012b  */
    /* JADX WARN: Removed duplicated region for block: B:49:0x0138 A[Catch: Exception -> 0x0195, TRY_ENTER, TryCatch #0 {Exception -> 0x0195, blocks: (B:3:0x001e, B:6:0x003d, B:10:0x005c, B:11:0x005f, B:14:0x0071, B:18:0x0090, B:19:0x0093, B:22:0x00a5, B:26:0x00c4, B:27:0x00c7, B:29:0x00cd, B:31:0x00d9, B:34:0x00f6, B:37:0x00ff, B:39:0x0111, B:38:0x0107, B:40:0x0114, B:42:0x011a, B:46:0x012c, B:49:0x0138, B:53:0x015d, B:54:0x0160, B:57:0x0172, B:61:0x0191, B:58:0x0177, B:60:0x017d, B:50:0x013d, B:52:0x0143, B:23:0x00aa, B:25:0x00b0, B:15:0x0076, B:17:0x007c, B:7:0x0042, B:9:0x0048), top: B:72:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:50:0x013d A[Catch: Exception -> 0x0195, TryCatch #0 {Exception -> 0x0195, blocks: (B:3:0x001e, B:6:0x003d, B:10:0x005c, B:11:0x005f, B:14:0x0071, B:18:0x0090, B:19:0x0093, B:22:0x00a5, B:26:0x00c4, B:27:0x00c7, B:29:0x00cd, B:31:0x00d9, B:34:0x00f6, B:37:0x00ff, B:39:0x0111, B:38:0x0107, B:40:0x0114, B:42:0x011a, B:46:0x012c, B:49:0x0138, B:53:0x015d, B:54:0x0160, B:57:0x0172, B:61:0x0191, B:58:0x0177, B:60:0x017d, B:50:0x013d, B:52:0x0143, B:23:0x00aa, B:25:0x00b0, B:15:0x0076, B:17:0x007c, B:7:0x0042, B:9:0x0048), top: B:72:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:57:0x0172 A[Catch: Exception -> 0x0195, TRY_ENTER, TryCatch #0 {Exception -> 0x0195, blocks: (B:3:0x001e, B:6:0x003d, B:10:0x005c, B:11:0x005f, B:14:0x0071, B:18:0x0090, B:19:0x0093, B:22:0x00a5, B:26:0x00c4, B:27:0x00c7, B:29:0x00cd, B:31:0x00d9, B:34:0x00f6, B:37:0x00ff, B:39:0x0111, B:38:0x0107, B:40:0x0114, B:42:0x011a, B:46:0x012c, B:49:0x0138, B:53:0x015d, B:54:0x0160, B:57:0x0172, B:61:0x0191, B:58:0x0177, B:60:0x017d, B:50:0x013d, B:52:0x0143, B:23:0x00aa, B:25:0x00b0, B:15:0x0076, B:17:0x007c, B:7:0x0042, B:9:0x0048), top: B:72:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:58:0x0177 A[Catch: Exception -> 0x0195, TryCatch #0 {Exception -> 0x0195, blocks: (B:3:0x001e, B:6:0x003d, B:10:0x005c, B:11:0x005f, B:14:0x0071, B:18:0x0090, B:19:0x0093, B:22:0x00a5, B:26:0x00c4, B:27:0x00c7, B:29:0x00cd, B:31:0x00d9, B:34:0x00f6, B:37:0x00ff, B:39:0x0111, B:38:0x0107, B:40:0x0114, B:42:0x011a, B:46:0x012c, B:49:0x0138, B:53:0x015d, B:54:0x0160, B:57:0x0172, B:61:0x0191, B:58:0x0177, B:60:0x017d, B:50:0x013d, B:52:0x0143, B:23:0x00aa, B:25:0x00b0, B:15:0x0076, B:17:0x007c, B:7:0x0042, B:9:0x0048), top: B:72:0x001e }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    private JSONArray g(String str, String str2, String str3, String str4, String str5) throws NumberFormatException {
        JSONObject jSONObjectA;
        int iIndexOf;
        JSONObject jSONObjectA2;
        int iIndexOf2;
        JSONObject jSONObjectA3;
        String string;
        int iIndexOf3;
        JSONObject jSONObjectA4;
        int iIndexOf4;
        JSONObject jSONObjectA5;
        String strD = "时长";
        String strD2 = "-";
        String strD3 = "$";
        try {
            JSONArray jSONArray = new JSONArray();
            int iIndexOf5 = str.indexOf(strD3);
            String strD4 = "类型";
            String strD5 = "cateId";
            String strD6 = "&";
            if (iIndexOf5 < 0) {
                if (str.indexOf(strD6) >= 0) {
                    jSONObjectA = A(strD5, strD4, str, D("类型值", "筛选子分类替换词", ""));
                }
                iIndexOf = str2.indexOf(strD3);
                String strD7 = "剧情";
                String strD8 = "class";
                if (iIndexOf >= 0) {
                    if (str2.indexOf(strD6) >= 0) {
                        jSONObjectA2 = A(strD8, strD7, str2, D("剧情值", "筛选类型替换词", ""));
                    }
                    iIndexOf2 = str3.indexOf(strD3);
                    String strD9 = "地区";
                    String strD10 = "area";
                    if (iIndexOf2 < 0) {
                        if (str3.indexOf(strD6) >= 0) {
                            jSONObjectA3 = A(strD10, strD9, str3, D("地区值", "筛选地区替换词", ""));
                        }
                        if (str4.indexOf(strD2) >= 0 || str4.indexOf("--") >= 0) {
                            string = str4;
                        } else {
                            int i = Integer.parseInt(str4.split(strD2)[1]);
                            int i2 = Integer.parseInt(str4.split(strD2)[0]);
                            if (i2 > i) {
                                i2 = i;
                                i = i2;
                            }
                            StringBuilder sb = new StringBuilder();
                            while (i >= i2) {
                                if (i == i2) {
                                    sb.append(String.valueOf(i));
                                } else {
                                    sb.append(String.valueOf(i));
                                    sb.append(strD6);
                                }
                                i--;
                            }
                            string = sb.toString();
                        }
                        String strD11 = "年份";
                        if (B(strD).length() > 0) {
                            strD = strD11;
                        }
                        iIndexOf3 = string.indexOf(strD3);
                        String strD12 = "year";
                        if (iIndexOf3 >= 0) {
                            if (string.indexOf(strD6) >= 0) {
                                jSONObjectA4 = A(strD12, strD, string, E("年份值", "时长值", "筛选年份替换词", ""));
                            }
                            iIndexOf4 = str5.indexOf(strD3);
                            String strD13 = "排序";
                            String strD14 = "by";
                            if (iIndexOf4 < 0) {
                                if (str5.indexOf(strD6) >= 0) {
                                    jSONObjectA5 = A(strD14, strD13, str5, D("排序值", "筛选排序替换词", ""));
                                }
                                return jSONArray;
                            }
                            jSONObjectA5 = A(strD14, strD13, str5, "");
                            jSONArray.put(jSONObjectA5);
                            return jSONArray;
                        }
                        jSONObjectA4 = A(strD12, strD, string, "");
                        jSONArray.put(jSONObjectA4);
                        iIndexOf4 = str5.indexOf(strD3);
                        String strD132 = "排序";
                        String strD142 = "by";
                        if (iIndexOf4 < 0) {
                        }
                        jSONArray.put(jSONObjectA5);
                        return jSONArray;
                    }
                    jSONObjectA3 = A(strD10, strD9, str3, "");
                    jSONArray.put(jSONObjectA3);
                    if (str4.indexOf(strD2) >= 0) {
                        string = str4;
                    }
                    String strD112 = "年份";
                    if (B(strD).length() > 0) {
                    }
                    iIndexOf3 = string.indexOf(strD3);
                    String strD122 = "year";
                    if (iIndexOf3 >= 0) {
                    }
                    jSONArray.put(jSONObjectA4);
                    iIndexOf4 = str5.indexOf(strD3);
                    String strD1322 = "排序";
                    String strD1422 = "by";
                    if (iIndexOf4 < 0) {
                    }
                    jSONArray.put(jSONObjectA5);
                    return jSONArray;
                }
                jSONObjectA2 = A(strD8, strD7, str2, "");
                jSONArray.put(jSONObjectA2);
                iIndexOf2 = str3.indexOf(strD3);
                String strD92 = "地区";
                String strD102 = "area";
                if (iIndexOf2 < 0) {
                }
                jSONArray.put(jSONObjectA3);
                if (str4.indexOf(strD2) >= 0) {
                }
                String strD1122 = "年份";
                if (B(strD).length() > 0) {
                }
                iIndexOf3 = string.indexOf(strD3);
                String strD1222 = "year";
                if (iIndexOf3 >= 0) {
                }
                jSONArray.put(jSONObjectA4);
                iIndexOf4 = str5.indexOf(strD3);
                String strD13222 = "排序";
                String strD14222 = "by";
                if (iIndexOf4 < 0) {
                }
                jSONArray.put(jSONObjectA5);
                return jSONArray;
            }
            jSONObjectA = A(strD5, strD4, str, "");
            jSONArray.put(jSONObjectA);
            iIndexOf = str2.indexOf(strD3);
            String strD72 = "剧情";
            String strD82 = "class";
            if (iIndexOf >= 0) {
            }
            jSONArray.put(jSONObjectA2);
            iIndexOf2 = str3.indexOf(strD3);
            String strD922 = "地区";
            String strD1022 = "area";
            if (iIndexOf2 < 0) {
            }
            jSONArray.put(jSONObjectA3);
            if (str4.indexOf(strD2) >= 0) {
            }
            String strD11222 = "年份";
            if (B(strD).length() > 0) {
            }
            iIndexOf3 = string.indexOf(strD3);
            String strD12222 = "year";
            if (iIndexOf3 >= 0) {
            }
            jSONArray.put(jSONObjectA4);
            iIndexOf4 = str5.indexOf(strD3);
            String strD132222 = "排序";
            String strD142222 = "by";
            if (iIndexOf4 < 0) {
            }
            jSONArray.put(jSONObjectA5);
            return jSONArray;
        } catch (Exception e) {
            if (this.m) {
                Init.show(this.G + "调试->creatFilter出错：" + e.toString());
            }
            SpiderApi spiderApi = this.I;
            if (spiderApi == null) {
                return null;
            }
            com.github.catvod.spider.merge.i.b.a(e, C0059d.b("creatFilter()错误-->"), spiderApi);
            return null;
        }
    }

    private String h(String str) {
        String str2;
        AbstractC0158a abstractC0158a = new AbstractC0158a() { // from class: com.github.catvod.spider.XBPQ.3
            @Override // com.github.catvod.spider.merge.k.AbstractC0160c
            protected final void onFailure(Call call, Exception exc) {
            }

            @Override // com.github.catvod.spider.merge.k.AbstractC0160c
            protected final /* bridge */ /* synthetic */ void onResponse(Response response) {
            }
        };
        String str3 = this.s;
        String strTrim = str.indexOf(";post") > 0 ? str.split(";post;")[1].trim() : "";
        String str4 = str.split(";")[0];
        if (this.s.indexOf("J") < 0 || str4.indexOf("outerHTML") >= 0 || str4.indexOf("innerHTML") >= 0 || this.I == null) {
            str2 = str4;
        } else {
            str2 = this.I.getAddress(true) + "webparse/" + str4 + "<<eval" + (str3.matches(".*Jb?\\d+.*") ? str3.replaceAll(".*Jb?(\\d+).*", "$1") : "") + (this.s.indexOf("Jb") >= 0 ? ":document.body.innerHTML" : ":document.documentElement.outerHTML");
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                spiderApi.log("正在使用代理--> " + str2);
            }
        }
        HashMap<String, String> mapR = !"搜索".equals(this.r) ? r(str4) : I(str4);
        if (strTrim.length() > 2) {
            LinkedHashMap linkedHashMap = new LinkedHashMap();
            for (String str5 : strTrim.split("\\&")) {
                String strD = "=";
                if (!str5.endsWith(strD)) {
                    int iIndexOf = str5.indexOf(strD);
                    linkedHashMap.put(str5.substring(0, iIndexOf), str5.substring(iIndexOf + 1));
                }
            }
            if (strTrim.isEmpty()) {
                C0164g.e(C0164g.b(), getProxyDownloadUrl(str2), null, mapR, abstractC0158a);
            } else {
                C0164g.e(C0164g.b(), getProxyDownloadUrl(str2), linkedHashMap, mapR, abstractC0158a);
            }
        } else {
            C0164g.c(C0164g.b(), getProxyDownloadUrl(str2), mapR, abstractC0158a);
        }
        try {
            byte[] bArrBytes = abstractC0158a.getResult().body().bytes();
            return bArrBytes != null ? new String(bArrBytes, this.s.indexOf("g") >= 0 ? "GBK" : E("编码", "网页编码格式", "Coding_format", "UTF-8")) : "";
        } catch (IOException e) {
            if (this.m) {
                Init.show(this.G + "调试->deEnCode出错：" + e.toString());
            }
            SpiderApi spiderApi2 = this.I;
            if (spiderApi2 != null) {
                StringBuilder sbB = C0059d.b("deEnCode()错误-->");
                sbB.append(e.toString());
                spiderApi2.log(sbB.toString());
            }
            return "";
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:179:0x05ae A[Catch: Exception -> 0x05f9, PHI: r5
  0x05ae: PHI (r5v86 java.lang.String) = (r5v69 java.lang.String), (r5v42 java.lang.String) binds: [B:177:0x05ab, B:142:0x049d] A[DONT_GENERATE, DONT_INLINE], TryCatch #2 {Exception -> 0x05f9, blocks: (B:78:0x0302, B:80:0x0311, B:81:0x0329, B:83:0x0331, B:85:0x0337, B:87:0x0341, B:89:0x0349, B:182:0x05c7, B:91:0x034f, B:93:0x035d, B:95:0x0369, B:97:0x0375, B:100:0x038b, B:103:0x03a8, B:106:0x03d6, B:108:0x03e6, B:114:0x0406, B:110:0x03f6, B:112:0x03fe, B:115:0x0414, B:117:0x041c, B:120:0x0426, B:122:0x042c, B:123:0x0432, B:125:0x0439, B:127:0x0441, B:129:0x044d, B:131:0x0459, B:133:0x0465, B:136:0x0473, B:138:0x047f, B:141:0x0493, B:179:0x05ae, B:143:0x049f, B:145:0x04ab, B:146:0x04c7, B:148:0x04d3, B:149:0x04de, B:151:0x04ea, B:152:0x04f5, B:154:0x0501, B:155:0x050c, B:157:0x0518, B:158:0x0523, B:160:0x052f, B:161:0x053a, B:163:0x0546, B:164:0x0551, B:166:0x0557, B:167:0x0565, B:169:0x0585, B:170:0x058e, B:172:0x0595, B:174:0x059d, B:176:0x05a3, B:183:0x05d7, B:186:0x05e5), top: B:211:0x0302 }] */
    /* JADX WARN: Removed duplicated region for block: B:185:0x05e4  */
    /* JADX WARN: Removed duplicated region for block: B:186:0x05e5 A[Catch: Exception -> 0x05f9, TRY_LEAVE, TryCatch #2 {Exception -> 0x05f9, blocks: (B:78:0x0302, B:80:0x0311, B:81:0x0329, B:83:0x0331, B:85:0x0337, B:87:0x0341, B:89:0x0349, B:182:0x05c7, B:91:0x034f, B:93:0x035d, B:95:0x0369, B:97:0x0375, B:100:0x038b, B:103:0x03a8, B:106:0x03d6, B:108:0x03e6, B:114:0x0406, B:110:0x03f6, B:112:0x03fe, B:115:0x0414, B:117:0x041c, B:120:0x0426, B:122:0x042c, B:123:0x0432, B:125:0x0439, B:127:0x0441, B:129:0x044d, B:131:0x0459, B:133:0x0465, B:136:0x0473, B:138:0x047f, B:141:0x0493, B:179:0x05ae, B:143:0x049f, B:145:0x04ab, B:146:0x04c7, B:148:0x04d3, B:149:0x04de, B:151:0x04ea, B:152:0x04f5, B:154:0x0501, B:155:0x050c, B:157:0x0518, B:158:0x0523, B:160:0x052f, B:161:0x053a, B:163:0x0546, B:164:0x0551, B:166:0x0557, B:167:0x0565, B:169:0x0585, B:170:0x058e, B:172:0x0595, B:174:0x059d, B:176:0x05a3, B:183:0x05d7, B:186:0x05e5), top: B:211:0x0302 }] */
    /* JADX WARN: Removed duplicated region for block: B:196:0x0605  */
    /* JADX WARN: Removed duplicated region for block: B:199:0x062a  */
    /* JADX WARN: Removed duplicated region for block: B:214:0x05d7 A[EDGE_INSN: B:214:0x05d7->B:183:0x05d7 BREAK  A[LOOP:1: B:74:0x02d9->B:182:0x05c7], SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:40:0x01b6 A[Catch: Exception -> 0x05fb, TryCatch #1 {Exception -> 0x05fb, blocks: (B:15:0x00c4, B:17:0x00ce, B:19:0x00dc, B:21:0x00ec, B:25:0x00f4, B:26:0x0102, B:28:0x0108, B:38:0x019f, B:31:0x0116, B:33:0x0187, B:35:0x018d, B:37:0x0193, B:39:0x01a3, B:40:0x01b6, B:42:0x01c5, B:44:0x01cd, B:45:0x01d1, B:47:0x01d7, B:48:0x01f6, B:50:0x020d, B:52:0x0218, B:54:0x0222, B:55:0x0226, B:69:0x0296, B:73:0x02d4, B:74:0x02d9, B:76:0x02e2, B:72:0x029e, B:58:0x023b, B:60:0x0241, B:62:0x0247, B:64:0x0255, B:66:0x0287, B:65:0x0280), top: B:210:0x00c4 }] */
    /* JADX WARN: Removed duplicated region for block: B:71:0x029c  */
    /* JADX WARN: Removed duplicated region for block: B:72:0x029e A[Catch: Exception -> 0x05fb, TryCatch #1 {Exception -> 0x05fb, blocks: (B:15:0x00c4, B:17:0x00ce, B:19:0x00dc, B:21:0x00ec, B:25:0x00f4, B:26:0x0102, B:28:0x0108, B:38:0x019f, B:31:0x0116, B:33:0x0187, B:35:0x018d, B:37:0x0193, B:39:0x01a3, B:40:0x01b6, B:42:0x01c5, B:44:0x01cd, B:45:0x01d1, B:47:0x01d7, B:48:0x01f6, B:50:0x020d, B:52:0x0218, B:54:0x0222, B:55:0x0226, B:69:0x0296, B:73:0x02d4, B:74:0x02d9, B:76:0x02e2, B:72:0x029e, B:58:0x023b, B:60:0x0241, B:62:0x0247, B:64:0x0255, B:66:0x0287, B:65:0x0280), top: B:210:0x00c4 }] */
    /* JADX WARN: Removed duplicated region for block: B:76:0x02e2 A[Catch: Exception -> 0x05fb, TRY_LEAVE, TryCatch #1 {Exception -> 0x05fb, blocks: (B:15:0x00c4, B:17:0x00ce, B:19:0x00dc, B:21:0x00ec, B:25:0x00f4, B:26:0x0102, B:28:0x0108, B:38:0x019f, B:31:0x0116, B:33:0x0187, B:35:0x018d, B:37:0x0193, B:39:0x01a3, B:40:0x01b6, B:42:0x01c5, B:44:0x01cd, B:45:0x01d1, B:47:0x01d7, B:48:0x01f6, B:50:0x020d, B:52:0x0218, B:54:0x0222, B:55:0x0226, B:69:0x0296, B:73:0x02d4, B:74:0x02d9, B:76:0x02e2, B:72:0x029e, B:58:0x023b, B:60:0x0241, B:62:0x0247, B:64:0x0255, B:66:0x0287, B:65:0x0280), top: B:210:0x00c4 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    private String l() {
        String str;
        SpiderApi spiderApi;
        String strB;
        String str2;
        String str3;
        String strSubstring;
        String str4;
        List<com.github.catvod.spider.merge.f0.b> listA;
        int i;
        LinkedList linkedList;
        String str5;
        String str6;
        String str7;
        List<com.github.catvod.spider.merge.f0.b> list;
        String str8;
        JSONObject jSONObjectOptJSONObject;
        String strD = "\\s";
        if (this.c.length() < 3) {
            String strD2 = "/@href";
            String strD3 = "直播";
            String strD4 = "\\[";
            String strD5 = "[";
            String strD6 = "不要";
            String strD7 = "分类二次截取";
            String strD8 = "cateManual";
            String strD9 = "/";
            String strD10 = "http";
            String strD11 = "分类数组";
            String strD12 = "$";
            String strD13 = "\\.";
            String strD14 = "分类";
            String str9 = strD9;
            String strB2 = B(strD14);
            String strD15 = "电影$1#连续剧$2#综艺$3#动漫$4";
            try {
                strB = B("主页url");
                str2 = strD10;
                String str10 = this.g;
                if (str10 != null) {
                    str3 = strD2;
                    strB = strB.replace(str10, this.f);
                } else {
                    str3 = strD2;
                }
            } catch (Exception e) {
                e = e;
                str = strD;
            }
            if (strB2.indexOf(strD12) >= 0) {
                str = strD;
            } else {
                int iIndexOf = B(strD11).indexOf("&&");
                String strD16 = "分类ID";
                String str11 = strD3;
                String strD17 = "分类标题";
                String str12 = strD;
                String strD18 = "#";
                String strD19 = "//";
                if (iIndexOf >= 0) {
                    try {
                    } catch (Exception e2) {
                        e = e2;
                        str = str12;
                    }
                    if (B(strD11).startsWith(strD19)) {
                        StringBuilder sb = new StringBuilder();
                        if (B(strD8).isEmpty() || (jSONObjectOptJSONObject = this.B.optJSONObject(strD8)) == null) {
                            com.github.catvod.spider.merge.f0.a aVarG0 = g0(strB);
                            if (strB2.length() < 1 && B(strD11).startsWith(strD19)) {
                                strB2 = B(strD11);
                            }
                            String strD20 = "ul";
                            String strD21 = "a";
                            if (strB2.length() < 1) {
                                str4 = "";
                            } else if (strB2.startsWith(strD19) || strB2.indexOf(strD13) < 0) {
                                str4 = "";
                                listA = aVarG0.a(strB2.startsWith(strD19) ? strD19 + strD20 + "[(contains(//text(),'" + strB2 + "') or contains(//text(),'连续剧') or contains(//@title,'連續劇') or contains(//text(),'电视剧') or contains(//@title,'電視劇') or contains(//text(),'剧集') or contains(//@title,'劇集') or contains(//text(),'电影') or contains(//@title,'電影') or contains(//text(),'无码') or contains(//@title,'无码') or contains(//text(),'無碼') or contains(//@title,'無碼') or contains(//text(),'国产') or contains(//@title,'國產') or contains(//text(),'亚洲') or contains(//@title,'亚洲') or contains(//text(),'亞洲') or contains(//@title,'亞洲')) and not(contains(//@data-original,'/') or contains(//@data-src,'/') or contains(//@src,'/') or contains(//@background,'/'))]" + str4 + strD19 + strD21 + "[not(contains(//text(),'页') or contains(//text(),'讯') or contains(//text(),'新') or contains(//text(),'追剧') or contains(//text(),'热搜') or contains(//text(),'榜单') or contains(//text(),'会员') or contains(//text(),'排行') or contains(//text(),'留言') or contains(//text(),'私人') or contains(//text(),'影院') or contains(//text(),'网') or contains(//text(),'影视') or contains(//text(),'联系') or contains(//text(),'专题') or contains(//text(),'明星') or contains(//text(),'角色') or contains(//text(),'图') or contains(//text(),'节目') or contains(//text(),'韩娱') or contains(//text(),'演员') or contains(//text(),'文章') or contains(//text(),'其他') or contains(//text(),'音乐') or contains(//text(),'推荐') or contains(//text(),'APP') or contains(//text(),'下载'))]" : strB2);
                                i = 0;
                                while (true) {
                                    linkedList = (LinkedList) listA;
                                    if (i < linkedList.size()) {
                                        break;
                                    }
                                    str = str12;
                                    try {
                                        String strTrim = ((com.github.catvod.spider.merge.f0.b) linkedList.get(i)).c(D(strD17, "cateName", "//text()")).a().replaceAll(str, "").trim();
                                        if (strTrim.length() < 2) {
                                            strTrim = ((com.github.catvod.spider.merge.f0.b) linkedList.get(i)).c("/@title").a().trim();
                                        }
                                        if (strTrim.length() > 9 || strTrim.length() < 2 || sb.toString().indexOf(strTrim) >= 0) {
                                            str5 = str2;
                                            str6 = str11;
                                            str7 = strD17;
                                            list = listA;
                                        } else {
                                            str6 = str11;
                                            if ((strTrim.indexOf(str6) < 0 || strB2.indexOf(str6) >= 0) && (this.s.indexOf("!") < 0 || (strTrim.indexOf("理") < 0 && strTrim.indexOf("福") < 0 && strTrim.indexOf("美女") < 0))) {
                                                str7 = strD17;
                                                String str13 = str3;
                                                String strE = E(strD16, "分类链接", "cateId", str13);
                                                str5 = str2;
                                                if (strE.startsWith(str5)) {
                                                    strE = str13;
                                                }
                                                String strTrim2 = ((com.github.catvod.spider.merge.f0.b) linkedList.get(i)).c(strE).a().trim();
                                                int iIndexOf2 = strTrim2.indexOf("search");
                                                str3 = str13;
                                                String strD22 = "s";
                                                list = listA;
                                                String strD23 = "s0";
                                                if (iIndexOf2 >= 0) {
                                                    if ((sb.toString().indexOf("剧") < 0 && sb.toString().indexOf("劇") < 0) || (this.s.indexOf(strD23) < 0 && this.s.indexOf(strD22) >= 0)) {
                                                        sb.append(strTrim);
                                                        sb.append(strD12);
                                                        sb.append(strTrim);
                                                        sb.append(strD18);
                                                    }
                                                } else if (this.s.indexOf(strD23) >= 0 || this.s.indexOf(strD22) < 0) {
                                                    if (strTrim2.startsWith(str5)) {
                                                        strTrim2 = strTrim2.replace(this.f, "");
                                                    }
                                                    if (strTrim2.length() >= 2) {
                                                        str8 = str9;
                                                        if (strTrim2.indexOf(str8) >= 0 && strTrim2.indexOf("detail") < 0 && strTrim2.indexOf("Detail") < 0 && strTrim2.indexOf("show") < 0 && strTrim2.indexOf("play") < 0) {
                                                            String strReplaceAll = strTrim2.matches("/.*?[-_~/]\\d+[-_~/][10].*") ? strTrim2.replaceAll("/.*?[/-_~/](\\d+)[[-_~/]][10].*", "$1") : strTrim2;
                                                            if (strReplaceAll == null || !strReplaceAll.matches("\\d+")) {
                                                                if (strTrim2.matches(".*id[-_~/=].*")) {
                                                                    strTrim2 = str8 + strTrim2.split("id[-_~/=]")[1];
                                                                }
                                                                if (strTrim2.endsWith(".html")) {
                                                                    strTrim2 = strTrim2.substring(0, strTrim2.length() - 5);
                                                                }
                                                                if (strTrim2.endsWith("K")) {
                                                                    strTrim2 = strTrim2.substring(0, strTrim2.length() - 1);
                                                                }
                                                                if (strTrim2.endsWith("/1/index")) {
                                                                    strTrim2 = strTrim2.substring(0, strTrim2.length() - 6);
                                                                }
                                                                if (strTrim2.endsWith("/index")) {
                                                                    strTrim2 = strTrim2.substring(0, strTrim2.length() - 6);
                                                                }
                                                                if (strTrim2.endsWith("-1")) {
                                                                    strTrim2 = strTrim2.substring(0, strTrim2.length() - 2);
                                                                }
                                                                if (strTrim2.endsWith("~1")) {
                                                                    strTrim2 = strTrim2.substring(0, strTrim2.length() - 2);
                                                                }
                                                                if (!strTrim2.startsWith(str5)) {
                                                                    strTrim2 = strTrim2.substring(strTrim2.lastIndexOf(str8) + 1, strTrim2.length());
                                                                }
                                                                strReplaceAll = strTrim2.replace("index", "").replace("-----------", "");
                                                                if (strReplaceAll.startsWith("m-")) {
                                                                    strReplaceAll = strReplaceAll.substring(2, strReplaceAll.length());
                                                                }
                                                                if (strReplaceAll.length() >= 1 && strReplaceAll.length() <= 21 && !strReplaceAll.startsWith(str5) && sb.toString().indexOf(strReplaceAll) < 0) {
                                                                    sb.append(strTrim);
                                                                    sb.append(strD12);
                                                                    sb.append(strReplaceAll);
                                                                    sb.append(strD18);
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                            } else {
                                                str7 = strD17;
                                                str8 = str9;
                                                str5 = str2;
                                                list = listA;
                                            }
                                            i++;
                                            str9 = str8;
                                            str12 = str;
                                            listA = list;
                                            strD17 = str7;
                                            str11 = str6;
                                            str2 = str5;
                                        }
                                        str8 = str9;
                                        i++;
                                        str9 = str8;
                                        str12 = str;
                                        listA = list;
                                        strD17 = str7;
                                        str11 = str6;
                                        str2 = str5;
                                    } catch (Exception e3) {
                                        e = e3;
                                    }
                                    e = e3;
                                    if (this.m) {
                                        Init.show(this.G + "调试->createCate出错：" + e.toString());
                                    }
                                    spiderApi = this.I;
                                    if (spiderApi != null) {
                                        com.github.catvod.spider.merge.i.b.a(e, C0059d.b("createCate()错误-->"), spiderApi);
                                    }
                                }
                                str = str12;
                                strB2 = sb.toString().length() >= 6 ? strD15 : sb.toString().substring(0, sb.toString().length() - 1);
                            } else {
                                if (strB2.split(strD13)[0].indexOf(strD5) >= 0) {
                                    strD20 = strB2.split(strD13)[0].split(strD4)[0];
                                    str4 = strD5 + strB2.split(strD13)[0].split(strD4)[1];
                                } else {
                                    strD20 = strB2.split(strD13)[0];
                                    str4 = "";
                                }
                                strD21 = strB2.split(strD13)[1];
                            }
                            strB2 = "萝莉";
                            if (strB2.startsWith(strD19)) {
                            }
                            listA = aVarG0.a(strB2.startsWith(strD19) ? strD19 + strD20 + "[(contains(//text(),'" + strB2 + "') or contains(//text(),'连续剧') or contains(//@title,'連續劇') or contains(//text(),'电视剧') or contains(//@title,'電視劇') or contains(//text(),'剧集') or contains(//@title,'劇集') or contains(//text(),'电影') or contains(//@title,'電影') or contains(//text(),'无码') or contains(//@title,'无码') or contains(//text(),'無碼') or contains(//@title,'無碼') or contains(//text(),'国产') or contains(//@title,'國產') or contains(//text(),'亚洲') or contains(//@title,'亚洲') or contains(//text(),'亞洲') or contains(//@title,'亞洲')) and not(contains(//@data-original,'/') or contains(//@data-src,'/') or contains(//@src,'/') or contains(//@background,'/'))]" + str4 + strD19 + strD21 + "[not(contains(//text(),'页') or contains(//text(),'讯') or contains(//text(),'新') or contains(//text(),'追剧') or contains(//text(),'热搜') or contains(//text(),'榜单') or contains(//text(),'会员') or contains(//text(),'排行') or contains(//text(),'留言') or contains(//text(),'私人') or contains(//text(),'影院') or contains(//text(),'网') or contains(//text(),'影视') or contains(//text(),'联系') or contains(//text(),'专题') or contains(//text(),'明星') or contains(//text(),'角色') or contains(//text(),'图') or contains(//text(),'节目') or contains(//text(),'韩娱') or contains(//text(),'演员') or contains(//text(),'文章') or contains(//text(),'其他') or contains(//text(),'音乐') or contains(//text(),'推荐') or contains(//text(),'APP') or contains(//text(),'下载'))]" : strB2);
                            i = 0;
                            while (true) {
                                linkedList = (LinkedList) listA;
                                if (i < linkedList.size()) {
                                }
                                e = e3;
                                if (this.m) {
                                }
                                spiderApi = this.I;
                                if (spiderApi != null) {
                                }
                                i++;
                                str9 = str8;
                                str12 = str;
                                listA = list;
                                strD17 = str7;
                                str11 = str6;
                                str2 = str5;
                            }
                            str = str12;
                            if (sb.toString().length() >= 6) {
                            }
                        } else {
                            Iterator<String> itKeys = jSONObjectOptJSONObject.keys();
                            while (itKeys.hasNext()) {
                                String next = itKeys.next();
                                sb.append(next.trim());
                                sb.append(strD12);
                                sb.append(jSONObjectOptJSONObject.getString(next).trim());
                                sb.append(strD18);
                            }
                            strSubstring = sb.toString().substring(0, sb.toString().length() - 1);
                        }
                    } else {
                        String strJ = j(strB);
                        String str14 = !B(strD7).isEmpty() ? Y(strJ, B(strD7), "").get(0) : strJ;
                        if (!str14.isEmpty()) {
                            strJ = str14;
                        }
                        ArrayList<String> arrayListY = Y(strJ, B(strD11), "");
                        StringBuilder sb2 = new StringBuilder();
                        for (int i2 = 0; i2 < arrayListY.size(); i2++) {
                            if (!arrayListY.get(i2).equals(strD6)) {
                                String strTrim3 = Y(arrayListY.get(i2) + "</a>", B(strD17), ">&&</a>").get(0).replaceAll("\\&#?[a-zA-Z0-9]{1,10};", "").replaceAll("<[^>]*>", "").replaceAll("[><]", "").trim();
                                String str15 = Y(arrayListY.get(i2), B(strD16), "href=\"&&\"").get(0);
                                if (!strTrim3.equals(strD6) && !strTrim3.isEmpty() && !str15.isEmpty()) {
                                    sb2.append(strTrim3);
                                    sb2.append(strD12);
                                    sb2.append(str15);
                                    sb2.append(strD18);
                                }
                            }
                        }
                        strSubstring = sb2.toString().substring(0, sb2.toString().length() - 1);
                    }
                    strB2 = strSubstring;
                    str = str12;
                }
            }
            this.c = strB2.replace("電影", "电影").replace("連續劇", "连续剧").replace("電視劇", "电视剧").replace("劇集", "剧集").replace("動漫", "动漫").replace("綜藝", "综艺").replaceAll(str, "");
            if (this.I != null && B(strD14).length() < 1) {
                SpiderApi spiderApi2 = this.I;
                StringBuilder sbB = C0059d.b("自动获取分类--> ");
                sbB.append(this.c);
                spiderApi2.log(sbB.toString());
            }
        }
        return this.c;
    }

    public static Object[] loadPic(Map<String, String> map) {
        try {
            String str = map.get("site");
            String str2 = map.get("pic");
            if (L == null) {
                HashMap<String, String> map2 = new HashMap<>();
                L = map2;
                map2.put("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/94.0.4606.54 Safari/537.36");
                L.put("referer", str);
            }
            AbstractC0158a abstractC0158a = new AbstractC0158a() { // from class: com.github.catvod.spider.XBPQ.7
                @Override // com.github.catvod.spider.merge.k.AbstractC0160c
                protected final void onFailure(Call call, Exception exc) {
                }

                @Override // com.github.catvod.spider.merge.k.AbstractC0160c
                protected final /* bridge */ /* synthetic */ void onResponse(Response response) {
                }
            };
            C0164g.c(C0164g.b(), str2, L, abstractC0158a);
            if (abstractC0158a.getResult().code() != 200) {
                return null;
            }
            String strD = abstractC0158a.getResult().headers().get("Content-Type");
            if (strD == null) {
                strD = "application/octet-stream";
            }
            System.out.println(str2);
            System.out.println(strD);
            return new Object[]{200, strD, abstractC0158a.getResult().body().byteStream()};
        } catch (Throwable unused) {
            return null;
        }
    }

    private JSONObject m(String str, String str2) throws JSONException {
        String string;
        StringBuilder sb;
        String str3;
        StringBuilder sb2;
        String str4;
        StringBuilder sb3;
        String strD = "空";
        try {
            if (str2.equals("post") || str2.equals("空#post#空")) {
                str2 = "空#" + this.f + "/index.php/ajax/verify_check?type=show&verify={code};post;#空";
            }
            String[] strArrSplit = str2.split("#");
            int length = str2.length();
            String strD2 = "/index.php/ajax/verify_check?type=search&verify=";
            String strD3 = "/index.php/ajax/verify_check?type=show&verify=";
            String strD4 = "/index.php/verify/index.html?";
            String strD5 = "y";
            String strD6 = "搜索";
            if (length < 1) {
                if (strD6.equals(this.r)) {
                    sb3 = new StringBuilder();
                    sb3.append(this.f);
                    sb3.append(strD2);
                } else {
                    sb3 = new StringBuilder();
                    sb3.append(this.f);
                    sb3.append(strD3);
                }
                string = sb3.toString();
                if (this.s.indexOf(strD5) >= 0) {
                    str = this.f + strD4;
                }
            } else {
                if (this.s.indexOf(strD5) >= 0) {
                    str = this.f + strD4;
                }
                boolean zEquals = strD.equals(strArrSplit[0]);
                String strD7 = "http";
                String strD8 = "/";
                if (!zEquals) {
                    if (strArrSplit[0].startsWith(strD7)) {
                        str = strArrSplit[0];
                    } else {
                        if (strArrSplit[0].startsWith(strD8)) {
                            sb2 = new StringBuilder();
                            sb2.append(this.f);
                            str4 = strArrSplit[0];
                        } else {
                            sb2 = new StringBuilder();
                            sb2.append(this.f);
                            sb2.append(strD8);
                            str4 = strArrSplit[0];
                        }
                        sb2.append(str4);
                        str = sb2.toString();
                    }
                }
                if (strD6.equals(this.r)) {
                    string = this.f + strD2;
                    if (!strD.equals(strArrSplit[2])) {
                        if (strArrSplit[2].startsWith(strD7)) {
                            string = strArrSplit[2];
                        } else {
                            if (strArrSplit[2].startsWith(strD8)) {
                                sb = new StringBuilder();
                                sb.append(this.f);
                                str3 = strArrSplit[2];
                            } else {
                                sb = new StringBuilder();
                                sb.append(this.f);
                                sb.append(strD8);
                                str3 = strArrSplit[2];
                            }
                            sb.append(str3);
                            string = sb.toString();
                        }
                    }
                } else {
                    string = this.f + strD3;
                    if (!strD.equals(strArrSplit[1])) {
                        if (strArrSplit[1].startsWith(strD7)) {
                            string = strArrSplit[1];
                        } else {
                            if (strArrSplit[1].startsWith(strD8)) {
                                sb = new StringBuilder();
                                sb.append(this.f);
                                str3 = strArrSplit[1];
                            } else {
                                sb = new StringBuilder();
                                sb.append(this.f);
                                sb.append(strD8);
                                str3 = strArrSplit[1];
                            }
                            sb.append(str3);
                            string = sb.toString();
                        }
                    }
                }
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("str", str);
            jSONObject.put("codeUrl", string);
            return jSONObject;
        } catch (Exception e) {
            SpiderApi spiderApi = this.I;
            if (spiderApi == null) {
                return null;
            }
            com.github.catvod.spider.merge.i.b.a(e, C0059d.b("getCodeUrl()错误-->"), spiderApi);
            return null;
        }
    }

    private JSONObject o(String str, String str2, String str3) throws JSONException, IOException {
        String str4;
        String proxyDownloadUrl = getProxyDownloadUrl(str);
        String strD = "3";
        String strD2 = "1";
        String strD3 = "User-Agent";
        try {
            Response responseExecute = C0164g.b().newCall(new Request.Builder().url(proxyDownloadUrl).addHeader(strD3, J("")).build()).execute();
            String str5 = responseExecute.headers().get("Set-Cookie");
            InputStream inputStreamByteStream = responseExecute.body().byteStream();
            byte[] bArr = new byte[1024];
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            while (true) {
                int i = inputStreamByteStream.read(bArr);
                if (i == -1) {
                    break;
                }
                byteArrayOutputStream.write(bArr, 0, i);
            }
            String strReplaceAll = Base64.encodeToString(byteArrayOutputStream.toByteArray(), 0).replaceAll("\\s", "");
            if (str3.equals(strD2)) {
                str4 = "{\"ocr_type\":1,\"img\":\"" + strReplaceAll + "\",\"backgroundlmg\":\"None\"}";
            } else {
                str4 = "";
            }
            if (str3.equals(strD)) {
                str4 = "{\"ocr_type\":3,\"img\":\"" + strReplaceAll + "\"}";
            }
            JSONObject jSONObject = new JSONObject(C0164g.b().newCall(new Request.Builder().url(str2).post(RequestBody.create(MediaType.parse("application/json"), str4)).addHeader(strD3, J("")).build()).execute().body().string());
            JSONObject jSONObject2 = new JSONObject();
            boolean zEquals = str3.equals(strD2);
            String strD4 = "result";
            String strD5 = "code";
            String strD6 = "cookie";
            if (zEquals) {
                jSONObject2.put(strD6, str5);
                jSONObject2.put(strD5, jSONObject.getString(strD4));
                return jSONObject2;
            }
            if (!str3.equals(strD)) {
                return null;
            }
            jSONObject2.put(strD6, str5);
            jSONObject2.put(strD5, jSONObject.getJSONObject(strD4).getString("target").replaceAll("[\\[\\]]", ""));
            return jSONObject2;
        } catch (Exception e) {
            SpiderApi spiderApi = this.I;
            if (spiderApi == null) {
                return null;
            }
            com.github.catvod.spider.merge.i.b.a(e, C0059d.b("getDatas()错误-->"), spiderApi);
            return null;
        }
    }

    private String p(String str, String str2) {
        if (str.indexOf(str2) < 0) {
            return "";
        }
        StringBuilder sb = new StringBuilder();
        String strD = "#";
        sb.append(strD);
        sb.append(str);
        sb.append(strD);
        return sb.toString().replaceAll(".*" + str2 + "\\$([^#]+?)#.*", "$1");
    }

    /* JADX WARN: Removed duplicated region for block: B:95:0x02fd  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    private JSONObject q() throws JSONException {
        String strD;
        String str;
        String strD2;
        String strD3;
        String str2;
        String str3;
        String str4;
        String str5;
        String str6;
        String str7;
        String str8;
        String str9;
        String str10;
        String strS;
        String str11;
        String strS2;
        String str12;
        String str13;
        String strS3;
        String str14;
        String strS4;
        String str15;
        String strD4 = "{by}";
        String strD5 = "{year}";
        String strD6 = "{area}";
        String strD7 = "{class}";
        String strD8 = "电视剧";
        String strD9 = "#";
        try {
            String str16 = this.c;
            ArrayList arrayList = new ArrayList();
            String[] strArrSplit = str16.split(strD9);
            int length = strArrSplit.length;
            String strD10 = "连续剧";
            String str17 = "";
            int i = 0;
            CharSequence charSequence = strD10;
            String str18 = "";
            String str19 = str18;
            String str20 = str19;
            while (true) {
                strD = "电影";
                str = str18;
                strD2 = "\\$";
                if (i >= length) {
                    break;
                }
                int i2 = length;
                String str21 = strArrSplit[i];
                String str22 = strD9;
                arrayList.add(str21.split(strD2)[1]);
                boolean zEquals = strD8.equals(str21.split(strD2)[0]);
                String str23 = strD8;
                String strD11 = "剧集";
                String[] strArr = strArrSplit;
                String strD12 = "电视";
                if (zEquals) {
                    str20 = str21.split(strD2)[1];
                    str18 = str;
                    charSequence = str23;
                } else {
                    if (strD12.equals(str21.split(strD2)[0])) {
                        str15 = str21.split(strD2)[1];
                        charSequence = strD12;
                    } else if (strD11.equals(str21.split(strD2)[0])) {
                        str15 = str21.split(strD2)[1];
                        charSequence = strD11;
                    } else if (strD10.equals(str21.split(strD2)[0])) {
                        str15 = str21.split(strD2)[1];
                    } else if (strD.equals(str21.split(strD2)[0])) {
                        str18 = str21.split(strD2)[1];
                    } else {
                        if ("动漫".equals(str21.split(strD2)[0])) {
                            str19 = str21.split(strD2)[1];
                        }
                        str18 = str;
                    }
                    str20 = str15;
                    str18 = str;
                }
                i++;
                length = i2;
                strD8 = str23;
                strD9 = str22;
                strArrSplit = strArr;
            }
            String str24 = strD9;
            String[] strArr2 = strArrSplit;
            String strD13 = D("类型", "筛选子分类名称", "0");
            String str25 = this.b;
            String strD14 = D("剧情", "筛选类型名称", "");
            int iIndexOf = str25.indexOf(strD7);
            CharSequence charSequenceD = "--";
            String str26 = strD13;
            CharSequence charSequenceD2 = "--&";
            String str27 = strD7;
            String strD15 = "&";
            String str28 = strD;
            String strD16 = "\\&+";
            String str29 = strD2;
            String strD17 = "[替换";
            if ((iIndexOf < 0 || !strD14.isEmpty()) && strD14.indexOf(strD17) < 0) {
                strD3 = strD14;
            } else {
                strD3 = "电影--喜剧&爱情&动作&科幻&剧情&战争&警匪&犯罪&动画&奇幻&武侠&冒险&枪战&恐怖&悬疑&青春&古装&历史&运动&儿童&伦理||连续剧--古装&神话&战争&偶像&爱情&喜剧&家庭&犯罪&悬疑&恐怖&武侠&动作&奇幻&剧情&伦理&历史||综艺--脱口秀&真人秀&情感&旅游&音乐&舞蹈&美食&纪实&生活||动漫--科幻&热血&搞笑&冒险&校园&动作&运动||纪录片--纪录&历史&传记&音乐&歌舞&短片&科幻";
                if (!strD10.equals(charSequence)) {
                    strD3 = strD3.replace(strD10, charSequence);
                }
                if (strD14.indexOf(strD17) >= 0) {
                    strD14 = a0(strD14, strD3).replaceAll(strD16, strD15).replace(charSequenceD2, charSequenceD);
                    strD3 = strD14;
                }
            }
            String str30 = strD3;
            String strD18 = D("地区", "筛选地区名称", "");
            if ((str25.indexOf(strD6) < 0 || !strD18.isEmpty()) && strD18.indexOf(strD17) < 0) {
                str2 = strD18;
            } else {
                String strD19 = "电影--大陆&香港&台湾&美国&法国&英国&日本&韩国&德国&泰国&印度&俄罗斯&意大利&西班牙&加拿大||连续剧--大陆&香港&台湾&美国&法国&英国&日本&韩国&德国&泰国&印度&俄罗斯&意大利&西班牙&加拿大||综艺--大陆&香港&台湾&日本&韩国&美国&英国||动漫--大陆&日本&韩国&美国&英国&法国||纪录片--大陆&香港&台湾&美国&法国&英国&日本&韩国&德国&泰国&印度&俄罗斯&意大利&西班牙&加拿大";
                if (!strD10.equals(charSequence)) {
                    strD19 = strD19.replace(strD10, charSequence);
                }
                if (strD18.indexOf(strD17) >= 0) {
                    strD18 = a0(strD18, strD19).replaceAll(strD16, strD15).replace(charSequenceD2, charSequenceD);
                    str2 = strD18;
                } else {
                    str2 = strD19;
                }
            }
            String strE = E("年份", "时长", "筛选年份名称", "");
            if (str25.indexOf(strD5) >= 0 && strE.isEmpty()) {
                int year = new Date().getYear() + 1900;
                StringBuilder sb = new StringBuilder();
                sb.append(year - 15);
                sb.append("-");
                sb.append(year);
                strE = sb.toString();
            }
            String str31 = strE;
            String strD20 = D("排序", "筛选排序名称", "");
            if (str25.indexOf(strD4) >= 0 && strD20.isEmpty()) {
                strD20 = "时间$time#人气$hits#评分$score";
            }
            String str32 = strD20;
            JSONObject jSONObject = new JSONObject();
            new JSONArray();
            String strE2 = E("特殊分类", "特殊分类url", "特殊分类链接", "");
            Iterator it = arrayList.iterator();
            int i3 = 0;
            while (it.hasNext()) {
                String str33 = (String) it.next();
                String str34 = str29;
                String str35 = strArr2[i3].split(str34)[0];
                if (str35.indexOf("剧") < 0 || str35.indexOf("番剧") >= 0) {
                    if (str35.indexOf("片") < 0) {
                        str3 = str28;
                        if (str35.indexOf(str3) >= 0) {
                        }
                        str4 = (str35.indexOf("番") < 0 || str35.indexOf("动画") >= 0 || str35.indexOf("哔哩") >= 0) ? str19 : str33;
                        str28 = str3;
                        str5 = str4;
                    } else {
                        str3 = str28;
                    }
                    if (str35.indexOf("纪录片") < 0 && str35.indexOf("动画片") < 0) {
                        str28 = str3;
                        str5 = str33;
                        str4 = str;
                    } else if (str35.indexOf("番") < 0) {
                        str28 = str3;
                        str5 = str4;
                    }
                } else {
                    str4 = str33;
                    str5 = str20;
                }
                if (strE2.length() > 0) {
                    str29 = str34;
                    if (strE2.indexOf("$") >= 0 && strE2.indexOf(str35) >= 0) {
                        StringBuilder sb2 = new StringBuilder();
                        sb2.append(strE2);
                        str6 = str32;
                        String str36 = str24;
                        sb2.append(str36);
                        String string = sb2.toString();
                        str24 = str36;
                        StringBuilder sb3 = new StringBuilder();
                        str7 = str17;
                        sb3.append(".*");
                        sb3.append(str35);
                        sb3.append(".*?\\$(.*?)#.*");
                        String strReplaceAll = string.replaceAll(sb3.toString(), "$1");
                        String strS5 = strReplaceAll.indexOf(strD5) > 0 ? s(i3, str33, str31) : str7;
                        if (strReplaceAll.indexOf(strD6) > 0) {
                            strS3 = s(i3, str4, str2);
                            str9 = str27;
                        } else {
                            str9 = str27;
                            strS3 = str7;
                        }
                        if (strReplaceAll.indexOf(str9) > 0) {
                            str10 = str30;
                            strS = s(i3, str5, str10);
                            str11 = strS3;
                        } else {
                            str10 = str30;
                            str11 = strS3;
                            strS = str7;
                        }
                        if (strReplaceAll.indexOf("{cateId}") > 0) {
                            str14 = str26;
                            strS4 = s(i3, str33, str14);
                        } else {
                            str14 = str26;
                            strS4 = str7;
                        }
                        str12 = strReplaceAll.indexOf(strD4) < 0 ? str7 : str6;
                        String str37 = strS5;
                        str8 = str14;
                        strS2 = strS4;
                        str13 = str37;
                    }
                    String str38 = str8;
                    String str39 = str11;
                    String str40 = strD4;
                    String str41 = str13;
                    int i4 = i3;
                    jSONObject.put(str33, g(strS2, strS, str39, str41, str12));
                    i3 = i4 + 1;
                    str30 = str10;
                    strD4 = str40;
                    str17 = str7;
                    str26 = str38;
                    str27 = str9;
                    str32 = str6;
                } else {
                    str29 = str34;
                }
                str6 = str32;
                str7 = str17;
                str8 = str26;
                str9 = str27;
                str10 = str30;
                String strS6 = s(i3, str33, str31);
                String strS7 = s(i3, str4, str2);
                strS = s(i3, str5, str10);
                str11 = strS7;
                strS2 = s(i3, str33, str8);
                str12 = str6;
                str13 = strS6;
                String str382 = str8;
                String str392 = str11;
                String str402 = strD4;
                String str412 = str13;
                int i42 = i3;
                jSONObject.put(str33, g(strS2, strS, str392, str412, str12));
                i3 = i42 + 1;
                str30 = str10;
                strD4 = str402;
                str17 = str7;
                str26 = str382;
                str27 = str9;
                str32 = str6;
            }
            return jSONObject;
        } catch (Exception e) {
            if (this.m) {
                Init.show(this.G + "调试->getFilterData出错：" + e.toString());
            }
            SpiderApi spiderApi = this.I;
            if (spiderApi == null) {
                return null;
            }
            com.github.catvod.spider.merge.i.b.a(e, C0059d.b("getFilterData()错误-->"), spiderApi);
            return null;
        }
    }

    private String s(int i, String str, String str2) {
        StringBuilder sb;
        String str3;
        String string;
        StringBuilder sb2;
        String str4;
        String strD = "#";
        String strReplaceAll = n.b(C0059d.b(strD), this.c, strD).replaceAll(".*#(.*?)\\$" + str + "#.*", "$1");
        String strD2 = "||";
        int iIndexOf = str2.indexOf(strD2);
        String strD3 = "--";
        if (iIndexOf < 0 && str2.indexOf(strD3) < 0) {
            return str2;
        }
        int iIndexOf2 = str2.indexOf(strD3);
        String strD4 = "\\|\\|";
        if (iIndexOf2 < 0) {
            return str + strD3 + str2.split(strD4)[i];
        }
        int iIndexOf3 = str2.indexOf(strD2);
        Object objD = "0";
        if (iIndexOf3 < 0) {
            if (strReplaceAll.equals(str2.split(strD3)[0])) {
                sb = new StringBuilder(str);
                sb.append(strD3);
                str3 = str2.split(strD3)[1];
                sb.append(str3);
                string = sb.toString();
                break;
            }
            string = objD;
        } else {
            for (String str5 : str2.split(strD4)) {
                if (strReplaceAll.equals(str5.split(strD3)[0])) {
                    sb = new StringBuilder(str);
                    sb.append(strD3);
                    str3 = str5.split(strD3)[1];
                    sb.append(str3);
                    string = sb.toString();
                    break;
                }
            }
            string = objD;
        }
        if (string.equals(objD)) {
            if (str2.indexOf(strD2) < 0) {
                String str6 = str2.split(strD3)[0];
                StringBuilder sbB = C0059d.b("");
                sbB.append(i + 1);
                if (str6.equals(sbB.toString())) {
                    sb2 = new StringBuilder(str);
                    sb2.append(strD3);
                    str4 = str2.split(strD3)[1];
                    sb2.append(str4);
                    return sb2.toString();
                }
            } else {
                String[] strArrSplit = str2.split(strD4);
                for (String str7 : strArrSplit) {
                    String str8 = str7.split(strD3)[0];
                    StringBuilder sbB2 = C0059d.b("");
                    sbB2.append(i + 1);
                    if (str8.equals(sbB2.toString())) {
                        sb2 = new StringBuilder(str);
                        sb2.append(strD3);
                        str4 = str7.split(strD3)[1];
                        sb2.append(str4);
                        return sb2.toString();
                    }
                }
            }
        }
        return string;
    }

    private JSONArray t(String str, String str2) throws JSONException, NumberFormatException {
        try {
            if (str2.length() < 1) {
                return new JSONArray(str);
            }
            if (str2.indexOf("&&") >= 0) {
                str2 = "data";
            }
            JSONArray jSONArray = new JSONArray();
            int iIndexOf = str2.indexOf("[");
            String str3 = "";
            String strD = "$1";
            if (iIndexOf >= 0) {
                String strReplaceAll = str2.replaceAll(".*\\[(.*?)\\].*", strD);
                str2 = str2.replaceAll("\\[.*", "");
                str3 = strReplaceAll;
            }
            String[] strArrSplit = str2.split("\\.");
            int i = 0;
            for (int i2 = 0; i2 < strArrSplit.length; i2++) {
                JSONObject jSONObject = new JSONObject(str);
                if (i2 == strArrSplit.length - 1) {
                    if (jSONObject.get(strArrSplit[i2]) instanceof JSONObject) {
                        jSONArray.put(jSONObject.getJSONObject(strArrSplit[i2]));
                        return jSONArray;
                    }
                    JSONArray jSONArray2 = jSONObject.getJSONArray(strArrSplit[i2]);
                    int length = jSONArray2.length();
                    if (str3 == null || str3.length() <= 0) {
                        return jSONArray2;
                    }
                    int iIndexOf2 = str3.indexOf(",");
                    String strD2 = "\\d+";
                    if (iIndexOf2 >= 0 || !str3.matches(strD2)) {
                        String strReplaceAll2 = str3.replaceAll("(.*),.*", strD);
                        String strReplaceAll3 = str3.replaceAll(".*,(.*)", strD);
                        if (strReplaceAll3 != null && strReplaceAll3.length() > 0 && strReplaceAll3.matches(strD2) && Integer.parseInt(strReplaceAll3) < length) {
                            length = Integer.parseInt(strReplaceAll3);
                        }
                        if (strReplaceAll2 != null && strReplaceAll2.length() > 0 && strReplaceAll2.matches(strD2) && Integer.parseInt(strReplaceAll2) <= length) {
                            i = Integer.parseInt(strReplaceAll2) - 1;
                        }
                    } else {
                        if (length > Integer.parseInt(str3)) {
                            length = Integer.parseInt(str3);
                        }
                        i = length - 1;
                    }
                    while (i < length) {
                        jSONArray.put(jSONArray2.getJSONObject(i));
                        i++;
                    }
                    return jSONArray;
                }
                str = jSONObject.getJSONObject(strArrSplit[i2]).toString();
            }
            return null;
        } catch (JSONException e) {
            if (this.m) {
                Init.show(this.G + "调试->getJsonArray出错：" + e.toString());
            }
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                StringBuilder sbB = C0059d.b("getJsonArray()错误！-->");
                sbB.append(e.toString());
                spiderApi.log(sbB.toString());
            }
            return null;
        }
    }

    private String u(String str, String str2) throws JSONException, InterruptedException, NumberFormatException {
        String string;
        String strJ;
        String str3 = "";
        if (str2.indexOf("替换") >= 0) {
            String strReplaceAll = str2.replaceAll(".*(\\[仅?替换[:：][^\\]]+?\\]).*", "$1");
            str2 = str2.replaceAll("\\[仅?替换[:：]([^\\]]+?)\\]", "");
            str3 = strReplaceAll;
        }
        if (str2.indexOf("+") < 0) {
            string = v(str, str2);
        } else {
            String[] strArrSplit = str2.split("\\+");
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < strArrSplit.length; i++) {
                if (strArrSplit[i].startsWith("url:")) {
                    String strSubstring = strArrSplit[i].substring(4);
                    if (strSubstring.indexOf("$sub:") > 0) {
                        String[] strArrSplit2 = strSubstring.split("\\$sub\\:");
                        if (strArrSplit2.length > 1) {
                            strJ = v(j(strArrSplit2[0]), strArrSplit2[1]);
                        } else {
                            strSubstring = strArrSplit2[0];
                            strJ = j(strSubstring);
                        }
                    } else {
                        strJ = j(strSubstring);
                    }
                } else {
                    strJ = v(str, strArrSplit[i]);
                }
                if (strJ.length() > 0) {
                    if (strJ.startsWith("http") && !sb.toString().trim().endsWith("=") && !sb.toString().trim().endsWith("解析")) {
                        sb = new StringBuilder();
                    }
                    sb.append(strJ);
                }
            }
            string = sb.toString();
        }
        return a0(str3, string);
    }

    private String v(String str, String str2) throws NumberFormatException {
        String strD = "'";
        String strD2 = "整页";
        if (str2.endsWith(strD2)) {
            str2 = str2.replace(strD2, "");
            if (this.x.length() > 0) {
                str = this.x;
            }
        }
        try {
            if (str2.indexOf(strD) >= 0) {
                return str2.replace(strD, "");
            }
            if (str2.indexOf("&&") >= 0 || str2.length() < 1) {
                str2 = "data";
            }
            if (str2.indexOf("].") < 0) {
                return w(str, str2);
            }
            String strD3 = ",";
            String[] strArrSplit = str2.split("\\]\\.");
            int length = strArrSplit.length;
            String strD4 = "]";
            if (length > 2) {
                for (int i = 0; i < strArrSplit.length - 2; i++) {
                    str = t(str, strArrSplit[i] + strD4).getJSONObject(0).toString();
                }
            }
            String strReplaceAll = strArrSplit[strArrSplit.length - 1];
            String str3 = strArrSplit[strArrSplit.length - 2] + strD4;
            if (strReplaceAll.indexOf("(") >= 0) {
                strD3 = strReplaceAll.replaceAll(".*\\((.*?)\\).*", "$1");
                strReplaceAll = strReplaceAll.replaceAll("\\(.*", "");
            }
            JSONArray jSONArrayT = t(str, str3);
            StringBuilder sb = new StringBuilder();
            if (jSONArrayT == null || jSONArrayT.length() <= 0) {
                return "";
            }
            for (int i2 = 0; i2 < jSONArrayT.length(); i2++) {
                String string = jSONArrayT.getJSONObject(i2).toString();
                if (i2 == jSONArrayT.length() - 1) {
                    strD3 = "";
                }
                sb.append(w(string, strReplaceAll));
                sb.append(strD3);
            }
            return sb.toString();
        } catch (JSONException e) {
            if (this.m) {
                Init.show(this.G + "调试->getJsonArrayStringAction出错：" + e.toString());
            }
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                StringBuilder sbB = C0059d.b("getJsonArrayStringAction()错误！-->");
                sbB.append(e.toString());
                spiderApi.log(sbB.toString());
            }
            return "";
        }
    }

    private String w(String str, String str2) throws JSONException {
        boolean z;
        String strReplaceAll;
        JSONObject jSONObjectPut;
        try {
            if (str2.indexOf("&&") >= 0 || str2.length() < 1) {
                str2 = "data";
            }
            if (str2.endsWith(";json;")) {
                str2 = str2.substring(0, str2.length() - 6);
                z = true;
            } else {
                z = false;
            }
            if (str2.indexOf("[") < 0) {
                String[] strArrSplit = str2.split("\\.");
                for (int i = 0; i < strArrSplit.length; i++) {
                    JSONObject jSONObject = new JSONObject(str);
                    if (i == strArrSplit.length - 1) {
                        if (z) {
                            Object obj = jSONObject.get(strArrSplit[i]);
                            if (obj instanceof JSONObject) {
                                jSONObjectPut = (JSONObject) obj;
                            } else if (obj instanceof JSONArray) {
                                jSONObjectPut = new JSONObject().put(strArrSplit[i], (JSONArray) obj);
                            } else {
                                strReplaceAll = "";
                            }
                            strReplaceAll = jSONObjectPut.toString();
                        } else {
                            strReplaceAll = jSONObject.optString(strArrSplit[i]).trim().replaceAll("\\]", "").replaceAll("\\[", "").replaceAll("\"", "");
                        }
                        return strReplaceAll != null ? strReplaceAll : "";
                    }
                    str = jSONObject.getJSONObject(strArrSplit[i]).toString();
                }
            }
            return "";
        } catch (JSONException e) {
            if (this.m) {
                Init.show(this.G + "调试->getJsonString出错：" + e.toString());
            }
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                StringBuilder sbB = C0059d.b("getJsonString()错误！-->");
                sbB.append(e.toString());
                spiderApi.log(sbB.toString());
            }
            return "";
        }
    }

    /*  JADX ERROR: Type inference failed
        jadx.core.utils.exceptions.JadxOverflowException: Type inference error: updates count limit reached
        	at jadx.core.utils.ErrorsCounter.addError(ErrorsCounter.java:59)
        	at jadx.core.utils.ErrorsCounter.error(ErrorsCounter.java:31)
        	at jadx.core.dex.attributes.nodes.NotificationAttrNode.addError(NotificationAttrNode.java:19)
        	at jadx.core.dex.visitors.typeinference.TypeInferenceVisitor.visit(TypeInferenceVisitor.java:77)
        */
    private org.json.JSONObject x(java.lang.String r63, java.lang.String r64, boolean r65, java.util.HashMap<java.lang.String, java.lang.String> r66) throws org.json.JSONException, java.lang.NumberFormatException {
        /*
            Method dump skipped, instructions count: 8309
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.github.catvod.spider.XBPQ.x(java.lang.String, java.lang.String, boolean, java.util.HashMap):org.json.JSONObject");
    }

    /* JADX WARN: Removed duplicated region for block: B:64:0x0208  */
    /* JADX WARN: Removed duplicated region for block: B:65:0x0209 A[Catch: Exception -> 0x025a, TryCatch #0 {Exception -> 0x025a, blocks: (B:2:0x0000, B:6:0x0037, B:8:0x003f, B:10:0x005a, B:12:0x008a, B:76:0x0242, B:9:0x004d, B:11:0x006c, B:16:0x00a5, B:18:0x00be, B:62:0x01ff, B:65:0x0209, B:67:0x0211, B:68:0x0214, B:70:0x021c, B:71:0x0228, B:73:0x023c, B:72:0x022c, B:21:0x00d9, B:23:0x00e1, B:24:0x00e5, B:26:0x00ed, B:27:0x00f9, B:61:0x01fb, B:28:0x00fe, B:29:0x010e, B:32:0x0129, B:34:0x0131, B:35:0x0135, B:37:0x013d, B:38:0x014a, B:39:0x015a, B:41:0x0184, B:44:0x018e, B:46:0x0196, B:47:0x0199, B:49:0x01a1, B:50:0x01af, B:51:0x01c0, B:54:0x01c9, B:56:0x01d1, B:57:0x01d4, B:59:0x01dc, B:60:0x01ea), top: B:84:0x0000 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    private JSONObject y(String str, boolean z) throws JSONException {
        String string;
        String string2;
        StringBuilder sb;
        String str2;
        StringBuilder sb2;
        String str3;
        String string3;
        String string4;
        StringBuilder sb3;
        StringBuilder sb4;
        try {
            String[] strArrSplit = str.split("#");
            int length = str.length();
            String strD = "/index.php/ajax/verify_check?type=search&verify=";
            String strD2 = "/index.php/ajax/verify_check?type=show&verify=";
            String strD3 = "/extend/vercode/check.php?tn_r=";
            String strD4 = "/index.php/verify/index.html?";
            String strD5 = "/extend/vercode/tncode.php?";
            String strD6 = "搜索";
            if (length < 1) {
                if (z) {
                    if (strD6.equals(this.r)) {
                        sb4 = new StringBuilder();
                        sb4.append(this.f);
                        sb4.append(strD);
                    } else {
                        sb4 = new StringBuilder();
                        sb4.append(this.f);
                        sb4.append(strD2);
                    }
                    string4 = sb4.toString();
                    sb3 = new StringBuilder();
                    sb3.append(this.f);
                    sb3.append(strD4);
                } else {
                    string4 = this.f + strD3;
                    sb3 = new StringBuilder();
                    sb3.append(this.f);
                    sb3.append(strD5);
                }
                string = sb3.toString();
            } else {
                String strD7 = "http";
                String strD8 = "空";
                String strD9 = "/";
                if (z) {
                    string = this.f + strD4;
                    if (strD6.equals(this.r)) {
                        string2 = this.f + strD;
                        if (!strD8.equals(strArrSplit[2])) {
                            if (strArrSplit[2].startsWith(strD7)) {
                                string2 = strArrSplit[2];
                            } else {
                                if (strArrSplit[2].startsWith(strD9)) {
                                    sb = new StringBuilder();
                                    sb.append(this.f);
                                    str2 = strArrSplit[2];
                                } else {
                                    sb = new StringBuilder();
                                    sb.append(this.f);
                                    sb.append(strD9);
                                    str2 = strArrSplit[2];
                                }
                                sb.append(str2);
                                string2 = sb.toString();
                            }
                        }
                        if (!strD8.equals(strArrSplit[0])) {
                            if (strArrSplit[0].startsWith(strD7)) {
                                string3 = strArrSplit[0];
                            } else {
                                if (strArrSplit[0].startsWith(strD9)) {
                                    sb2 = new StringBuilder();
                                    sb2.append(this.f);
                                    str3 = strArrSplit[0];
                                } else {
                                    sb2 = new StringBuilder();
                                    sb2.append(this.f);
                                    sb2.append(strD9);
                                    str3 = strArrSplit[0];
                                }
                                sb2.append(str3);
                                string3 = sb2.toString();
                            }
                            string = string3;
                        }
                        string4 = string2;
                    } else {
                        string2 = this.f + strD2;
                        if (!strD8.equals(strArrSplit[1])) {
                            if (strArrSplit[1].startsWith(strD7)) {
                                string2 = strArrSplit[1];
                            } else {
                                if (strArrSplit[1].startsWith(strD9)) {
                                    sb = new StringBuilder();
                                    sb.append(this.f);
                                    str2 = strArrSplit[1];
                                } else {
                                    sb = new StringBuilder();
                                    sb.append(this.f);
                                    sb.append(strD9);
                                    str2 = strArrSplit[1];
                                }
                                sb.append(str2);
                                string2 = sb.toString();
                            }
                        }
                        if (!strD8.equals(strArrSplit[0])) {
                        }
                        string4 = string2;
                    }
                } else {
                    string = this.f + strD5;
                    string2 = this.f + strD3;
                    if (strD6.equals(this.r)) {
                        if (!strD8.equals(strArrSplit[2])) {
                            if (strArrSplit[2].startsWith(strD7)) {
                                string2 = strArrSplit[2];
                            } else {
                                if (strArrSplit[2].startsWith(strD9)) {
                                    sb = new StringBuilder();
                                    sb.append(this.f);
                                    str2 = strArrSplit[2];
                                } else {
                                    sb = new StringBuilder();
                                    sb.append(this.f);
                                    sb.append(strD9);
                                    str2 = strArrSplit[2];
                                }
                                sb.append(str2);
                                string2 = sb.toString();
                            }
                        }
                        if (!strD8.equals(strArrSplit[0])) {
                        }
                        string4 = string2;
                    } else {
                        if (!strD8.equals(strArrSplit[1])) {
                            if (strArrSplit[1].startsWith(strD7)) {
                                string2 = strArrSplit[1];
                            } else {
                                if (strArrSplit[1].startsWith(strD9)) {
                                    sb = new StringBuilder();
                                    sb.append(this.f);
                                    str2 = strArrSplit[1];
                                } else {
                                    sb = new StringBuilder();
                                    sb.append(this.f);
                                    sb.append(strD9);
                                    str2 = strArrSplit[1];
                                }
                                sb.append(str2);
                                string2 = sb.toString();
                            }
                        }
                        if (!strD8.equals(strArrSplit[0])) {
                        }
                        string4 = string2;
                    }
                }
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("str", string);
            jSONObject.put("codeUrl", string4);
            return jSONObject;
        } catch (Exception e) {
            SpiderApi spiderApi = this.I;
            if (spiderApi == null) {
                return null;
            }
            com.github.catvod.spider.merge.i.b.a(e, C0059d.b("getOcrUrl()错误-->"), spiderApi);
            return null;
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:31:0x015d  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    protected final HashMap<String, String> I(String str) {
        String string;
        String strReplaceAll;
        HashMap<String, String> map = new HashMap<>();
        String strF = F("搜索请求头", "搜索请求头参数", "search_header", "SHeaders", "");
        if (!"搜索".equals(this.r) || strF.length() <= 1) {
            strF = G("请求头", "请求头参数", "ua", "Headers", "UserAgent", "");
        }
        int length = strF.length();
        String strD = ";";
        String strD2 = "#";
        String strD3 = "$";
        if (length > 1) {
            String strD4 = "@";
            if (strF.indexOf(strD4) > 0) {
                strF = strF.replace(strD4, strD3).replace("&&", strD2).replace("；；", strD);
            }
        }
        map.put("User-Agent", J(strF));
        String strN = n(str);
        int iIndexOf = this.s.indexOf("c0");
        String strD5 = "Cookie";
        if (iIndexOf < 0 && strN.length() > 1) {
            map.put(strD5, strN);
        }
        String strD6 = "Referer";
        if (strF.indexOf(strD6) >= 0 || this.s.indexOf("r1") < 0) {
            if (strF.indexOf(strD6) < 0 && this.s.indexOf("r") >= 0) {
                StringBuilder sb = new StringBuilder();
                StringBuilder sb2 = new StringBuilder();
                sb2.append(str);
                String strD7 = "/";
                sb2.append(strD7);
                sb.append(sb2.toString().replaceAll(".*(https?\\://[^/]+)/.*", "$1"));
                sb.append(strD7);
                string = sb.toString();
            }
            strReplaceAll = strF.replaceAll(".*电脑#", "").replaceAll(".*手机#", "").replaceAll(".*_UA#", "");
            if (strReplaceAll.indexOf(strD3) >= 0) {
                for (String str2 : strReplaceAll.split(strD2)) {
                    String strD8 = "\\$";
                    if (!strD5.equals(str2.split(strD8)[0])) {
                        if (!"cookie".equals(str2.split(strD8)[0])) {
                            map.put(str2.split(strD8)[0], str2.split(strD8)[1].equals("空") ? "" : str2.split(strD8)[1]);
                        }
                    }
                }
            }
            return map;
        }
        string = str.split(strD)[0];
        map.put(strD6, string);
        strReplaceAll = strF.replaceAll(".*电脑#", "").replaceAll(".*手机#", "").replaceAll(".*_UA#", "");
        if (strReplaceAll.indexOf(strD3) >= 0) {
        }
        return map;
    }

    /* JADX WARN: Removed duplicated region for block: B:66:0x01e1  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    protected final String J(String str) {
        String strB = B("登录");
        if (!"搜索".equals(this.r)) {
            if (K.length() > 1) {
                return K;
            }
            if (this.s.indexOf("c") < 0 && (strB.length() > 1 || this.s.indexOf("y") >= 0 || this.s.indexOf("Y") >= 0 || this.s.indexOf("L") >= 0 || this.s.indexOf("点击") >= 0 || B("验证").length() > 0 || B("浏览器").length() > 0)) {
                String string = Init.d.getString(this.G + "_ua", "");
                if (string.length() > 1) {
                    K = string;
                    return string;
                }
            }
        }
        if (str.length() < 1) {
            str = G("请求头", "请求头参数", "ua", "Headers", "UserAgent", "");
        }
        String strD = "@";
        String strD2 = "$";
        String strReplace = str.replace(strD, strD2);
        String strD3 = "&&";
        String strD4 = "#";
        String strTrim = strReplace.replace(strD3, strD4).replace("；；", ";").trim();
        boolean zIsEmpty = strTrim.isEmpty();
        String strD5 = "A";
        String strD6 = "a";
        String strD7 = "MOBILE_UA";
        String strD8 = "Mozilla/5.0 (Linux; Android 11; Ghxi Build/RKQ1.200826.002; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/76.0.3809.89 Mobile Safari/537.36";
        String strD9 = "手机";
        if (zIsEmpty || strTrim.indexOf(strD9) >= 0 || strTrim.indexOf(strD7) >= 0 || strTrim.indexOf("电脑") >= 0 || strTrim.indexOf("PC_UA") >= 0 || (strTrim.indexOf("User-Agent") < 0 && (this.s.indexOf(strD6) >= 0 || this.s.indexOf(strD5) >= 0 || this.s.indexOf("W") >= 0))) {
            strTrim = (strTrim.indexOf(strD9) >= 0 || strTrim.indexOf(strD7) >= 0 || this.s.indexOf(strD6) >= 0 || this.s.indexOf(strD5) >= 0) ? strD8 : "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/94.0.4606.54 Safari/537.36";
        } else if (strTrim.indexOf("User-Agent$") >= 0) {
            strTrim = (strTrim + strD4).replaceAll(".*User-Agent\\$(.*?)#.*", "$1");
        } else if (strTrim.indexOf(strD2) >= 0) {
        }
        K = strTrim;
        return strTrim;
    }

    final String U(String str) {
        return com.github.catvod.spider.merge.N.a.l(str).p0();
    }

    public String categoryContent(String str, String str2, boolean z, HashMap<String, String> map) throws JSONException, NumberFormatException {
        SpiderApi spiderApi = this.I;
        if (spiderApi != null) {
            spiderApi.log("categoryContent(tid=" + str + ", pg=" + str2 + ", filter=" + z + ", extend=" + map.toString() + ")");
        }
        JSONObject jSONObjectE = e(str, str2, z, map);
        return jSONObjectE != null ? jSONObjectE.toString() : "";
    }

    protected final String d0(String str, String str2, String str3, String str4) throws JSONException, InterruptedException {
        String string;
        HashMap<String, String> mapI;
        String str5 = this.A;
        String strD = "0";
        if (strD.equals(str5)) {
            return str3;
        }
        int i = this.H + 1;
        this.H = i;
        String strD2 = "c";
        if (i == 2 && this.s.indexOf(strD2) < 0) {
            this.s = n.b(new StringBuilder(), this.s, strD2);
        }
        if (this.H == 4) {
            this.H = 0;
            return str3;
        }
        String strD3 = "###";
        String str6 = str2.split(strD3)[1];
        String str7 = str2.split(strD3)[0];
        try {
            JSONObject jSONObjectM = m(str7, str4);
            final String string2 = jSONObjectM.getString("str");
            str4 = jSONObjectM.getString("codeUrl");
            if (str3.indexOf("输入验证码") >= 0) {
                k.i = "请输入验证码";
            } else {
                int iIndexOf = str3.indexOf("滑动验证");
                String strD4 = "人机验证";
                if (iIndexOf >= 0 || str3.indexOf(strD4) >= 0) {
                    k.i = strD4;
                } else {
                    k.i = "网页浏览";
                    string2 = str7;
                }
            }
            final String str8 = this.z;
            Init.run(new Runnable() { // from class: com.github.catvod.spider.c
                @Override // java.lang.Runnable
                public final void run() {
                    final XBPQ xbpq = this.c;
                    String str9 = string2;
                    final String str10 = str8;
                    String str11 = XBPQ.K;
                    xbpq.getClass();
                    k.A("本站需要验证", str9, str10, new j() { // from class: com.github.catvod.spider.XBPQ.4
                        @Override // com.github.catvod.spider.merge.j.j
                        public void vertifyCode(String str12) {
                            int iIndexOf2 = str12.indexOf("$$$");
                            String strD5 = "0";
                            if (iIndexOf2 <= 1) {
                                XBPQ.this.A = strD5;
                                return;
                            }
                            String[] strArrSplit = str12.split("\\$\\$\\$");
                            XBPQ.this.A = strArrSplit.length > 1 ? strArrSplit[1] : "1";
                            SharedPreferences.Editor editorEdit = Init.d.edit();
                            String strB = n.b(new StringBuilder(), XBPQ.this.G, "_ua");
                            String str13 = strArrSplit[0];
                            String strD6 = "#";
                            editorEdit.putString(strB, str13.split(strD6)[0]);
                            XBPQ.K = strArrSplit[0].split(strD6)[0];
                            XBPQ.this.z = strArrSplit[0].split(strD6)[1];
                            if (str10.length() > 2) {
                                String str14 = str10;
                                String strD7 = ";";
                                for (String str15 : str14.split(strD7)) {
                                    String str16 = XBPQ.this.z;
                                    String strD8 = "=";
                                    if (str16.indexOf(str15.split(strD8)[0]) < 0) {
                                        XBPQ xbpq2 = XBPQ.this;
                                        if (xbpq2.z.length() >= 1 && !strD5.equals(XBPQ.this.z)) {
                                            str15 = XBPQ.this.z + strD7 + str15;
                                        }
                                        xbpq2.z = str15;
                                    } else {
                                        XBPQ.this.z = n.b(new StringBuilder(), XBPQ.this.z, strD7).replaceAll(n.b(new StringBuilder(), str15.split(strD8)[0], "=.*?;"), str15 + strD7);
                                        XBPQ xbpq3 = XBPQ.this;
                                        xbpq3.z = xbpq3.z.substring(0, XBPQ.this.z.length() - 1);
                                    }
                                }
                            }
                            editorEdit.putString(XBPQ.this.G, XBPQ.this.z);
                            editorEdit.apply();
                        }
                    });
                }
            }, 200);
            while ("".equals(this.A)) {
                try {
                    Thread.sleep(500L);
                } catch (Exception e) {
                    if (this.m) {
                        Init.show(this.G + "调试->webViewDialog睡眠错：" + e.toString());
                    }
                    SpiderApi spiderApi = this.I;
                    if (spiderApi != null) {
                        spiderApi.log("webViewDialog睡眠错误-->" + e.toString());
                    }
                }
            }
        } catch (Exception e2) {
            if (this.m) {
                Init.show(this.G + "调试->验证出错：" + e2.toString());
            }
            SpiderApi spiderApi2 = this.I;
            if (spiderApi2 != null) {
                com.github.catvod.spider.merge.i.b.a(e2, C0059d.b("验证错误-->"), spiderApi2);
            }
        }
        if ("1".equals(this.A)) {
            this.A = "";
        }
        if (!"".equals(this.A) && !strD.equals(this.A) && this.s.indexOf("Y") < 0) {
            String strD5 = "{code}";
            if (str4.indexOf(strD5) > 0) {
                string = str4.replace(strD5, this.A);
            } else {
                StringBuilder sbB = C0059d.b(str4);
                sbB.append(this.A);
                string = sbB.toString();
            }
            if ("搜索".equals(this.r)) {
                mapI = I(str7);
            } else if (this.s.indexOf(strD2) >= 0) {
                mapI = r(str7);
            } else {
                this.s = n.b(new StringBuilder(), this.s, strD2);
                mapI = r(str7);
                this.s = this.s.replace(strD2, "");
            }
            if (this.m) {
                Init.show(this.z);
            }
            try {
                if (string.indexOf(";post;") < 0) {
                    C0149b.g(getProxyDownloadUrl(string), mapI);
                } else {
                    AbstractC0159b abstractC0159b = new AbstractC0159b() { // from class: com.github.catvod.spider.XBPQ.5
                        @Override // com.github.catvod.spider.merge.k.AbstractC0160c
                        protected final void onFailure(Call call, Exception exc) {
                        }

                        @Override // com.github.catvod.spider.merge.k.AbstractC0160c
                        protected final /* bridge */ /* synthetic */ void onResponse(String str9) {
                        }
                    };
                    C0164g.e(C0164g.b(), getProxyDownloadUrl(string.split(";")[0]), null, mapI, abstractC0159b);
                    String result = abstractC0159b.getResult();
                    boolean z = this.m;
                    String strD6 = "验证失败";
                    if (z) {
                        Init.show(result != null ? result : strD6);
                    }
                    SpiderApi spiderApi3 = this.I;
                    if (spiderApi3 != null) {
                        if (("验证结果--> " + result) == null) {
                            result = strD6;
                        }
                        spiderApi3.log(result);
                    }
                }
            } catch (Exception e3) {
                if (this.m) {
                    Init.show(this.G + "调试->webViewDialog验证后post错：" + e3.toString());
                }
                SpiderApi spiderApi4 = this.I;
                if (spiderApi4 != null) {
                    com.github.catvod.spider.merge.i.b.a(e3, C0059d.b("webViewDialog验证后post错误-->"), spiderApi4);
                }
            }
            if (!strD.equals(this.A)) {
                this.A = "";
            }
        }
        if (strD.equals(this.A)) {
            return str3;
        }
        if ("fetch".equals(str)) {
            str3 = j(str6);
        }
        return "fetchPost".equals(str) ? k(str6) : str3;
    }

    public String decrypt(String str, String str2, String str3, String str4) throws NoSuchPaddingException, NoSuchAlgorithmException, InvalidKeyException, InvalidAlgorithmParameterException {
        try {
            SecretKeySpec secretKeySpec = new SecretKeySpec(str3.getBytes("UTF-8"), "AES");
            Cipher cipher = Cipher.getInstance("AES/CTR/PKCS5Padding");
            cipher.init(2, secretKeySpec, new IvParameterSpec(str4.getBytes()));
            return new String(cipher.doFinal(Base64.decode(str, 0)), str2);
        } catch (Exception e) {
            SpiderApi spiderApi = this.I;
            if (spiderApi == null) {
                return null;
            }
            com.github.catvod.spider.merge.i.b.a(e, C0059d.b("decrypt()错误-->"), spiderApi);
            return null;
        }
    }

    public String detailContent(List<String> list) {
        return XBPQParser.detailContent(detailContentInternal(list), this.B);
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:1006:0x2474  */
    /* JADX WARN: Removed duplicated region for block: B:1014:0x2542  */
    /* JADX WARN: Removed duplicated region for block: B:1019:0x2553 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1026:0x256e  */
    /* JADX WARN: Removed duplicated region for block: B:1034:0x2600  */
    /* JADX WARN: Removed duplicated region for block: B:1039:0x2611 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1046:0x262c  */
    /* JADX WARN: Removed duplicated region for block: B:1054:0x26ee  */
    /* JADX WARN: Removed duplicated region for block: B:1059:0x26f9 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1065:0x2712 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1067:0x271e A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1081:0x2755  */
    /* JADX WARN: Removed duplicated region for block: B:1087:0x278c A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1092:0x27d0 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1103:0x2814 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1126:0x293a A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1127:0x2957 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:121:0x0491  */
    /* JADX WARN: Removed duplicated region for block: B:1258:0x2feb  */
    /* JADX WARN: Removed duplicated region for block: B:1276:0x3031 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1279:0x3056 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1282:0x307c A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1294:0x30eb A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1310:0x3155 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1311:0x315c  */
    /* JADX WARN: Removed duplicated region for block: B:1315:0x3173 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1350:0x3224 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1380:0x32f4 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1391:0x3351 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1392:0x3363 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:1445:0x2fec A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:144:0x0518 A[Catch: Exception -> 0x0717, TRY_ENTER, TRY_LEAVE, TryCatch #24 {Exception -> 0x0717, blocks: (B:133:0x04d6, B:144:0x0518), top: B:1455:0x04d6 }] */
    /* JADX WARN: Removed duplicated region for block: B:1506:0x2376 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:1508:0x2466 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:1510:0x2560 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:1513:0x261e A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:1514:0x2706 A[EDGE_INSN: B:1514:0x2706->B:1063:0x2706 BREAK  A[LOOP:11: B:1057:0x26f5->B:1062:0x2703], SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:1569:0x16fa A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:224:0x0730 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:227:0x073d A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:230:0x0760 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:234:0x076e A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:269:0x0911  */
    /* JADX WARN: Removed duplicated region for block: B:398:0x0db5  */
    /* JADX WARN: Removed duplicated region for block: B:403:0x0dc7 A[PHI: r2
  0x0dc7: PHI (r2v89 char) = (r2v88 char), (r2v167 char) binds: [B:397:0x0db3, B:402:0x0dc6] A[DONT_GENERATE, DONT_INLINE]] */
    /* JADX WARN: Removed duplicated region for block: B:404:0x0dc9 A[Catch: all -> 0x0c8f, TRY_LEAVE, TryCatch #31 {all -> 0x0c8f, blocks: (B:361:0x0c4a, B:370:0x0d34, B:374:0x0d3e, B:376:0x0d4a, B:378:0x0d56, B:380:0x0d5d, B:382:0x0d63, B:384:0x0d6f, B:386:0x0d86, B:399:0x0db7, B:401:0x0dbd, B:415:0x0dfe, B:420:0x0e0e, B:423:0x0e1a, B:404:0x0dc9, B:390:0x0d97, B:392:0x0da3, B:394:0x0da9), top: B:1469:0x0c4a }] */
    /* JADX WARN: Removed duplicated region for block: B:409:0x0de7  */
    /* JADX WARN: Removed duplicated region for block: B:437:0x0e66 A[Catch: all -> 0x0eb8, TryCatch #11 {all -> 0x0eb8, blocks: (B:435:0x0e5a, B:438:0x0e70, B:440:0x0e77, B:443:0x0e8d, B:442:0x0e83, B:437:0x0e66, B:471:0x0f9b, B:473:0x0fa4, B:480:0x0fd4, B:482:0x0fe0, B:494:0x1012, B:506:0x1058, B:508:0x1064, B:512:0x107c, B:514:0x1088, B:518:0x10a0), top: B:1429:0x0e5a }] */
    /* JADX WARN: Removed duplicated region for block: B:494:0x1012 A[Catch: all -> 0x0eb8, TRY_ENTER, TRY_LEAVE, TryCatch #11 {all -> 0x0eb8, blocks: (B:435:0x0e5a, B:438:0x0e70, B:440:0x0e77, B:443:0x0e8d, B:442:0x0e83, B:437:0x0e66, B:471:0x0f9b, B:473:0x0fa4, B:480:0x0fd4, B:482:0x0fe0, B:494:0x1012, B:506:0x1058, B:508:0x1064, B:512:0x107c, B:514:0x1088, B:518:0x10a0), top: B:1429:0x0e5a }] */
    /* JADX WARN: Removed duplicated region for block: B:496:0x1022 A[Catch: all -> 0x158c, TRY_ENTER, TryCatch #27 {all -> 0x158c, blocks: (B:522:0x10ad, B:461:0x0eeb, B:466:0x0f21, B:469:0x0f62, B:478:0x0fc8, B:484:0x0fe5, B:486:0x0ff1, B:489:0x0ffa, B:491:0x1001, B:496:0x1022, B:498:0x102e, B:500:0x1034, B:502:0x1040, B:504:0x104c, B:510:0x1070, B:516:0x1094, B:477:0x0fb3), top: B:1461:0x10ad }] */
    /* JADX WARN: Removed duplicated region for block: B:607:0x12e9  */
    /* JADX WARN: Removed duplicated region for block: B:641:0x13bd  */
    /* JADX WARN: Removed duplicated region for block: B:661:0x1425 A[ADDED_TO_REGION] */
    /* JADX WARN: Removed duplicated region for block: B:680:0x1484 A[Catch: all -> 0x14e8, TRY_ENTER, TRY_LEAVE, TryCatch #2 {all -> 0x14e8, blocks: (B:662:0x1427, B:664:0x142d, B:666:0x1433, B:668:0x143b, B:670:0x1441, B:672:0x1447, B:680:0x1484), top: B:1411:0x1427 }] */
    /* JADX WARN: Removed duplicated region for block: B:709:0x14f2  */
    /* JADX WARN: Removed duplicated region for block: B:739:0x15ba A[Catch: all -> 0x1674, TryCatch #8 {all -> 0x1674, blocks: (B:734:0x1567, B:713:0x1502, B:737:0x1590, B:739:0x15ba, B:741:0x15cd, B:743:0x15df, B:745:0x15f1, B:747:0x15f7, B:749:0x160a, B:751:0x161c, B:753:0x162e, B:754:0x1631, B:756:0x1638, B:758:0x163f, B:760:0x1645, B:762:0x1660, B:763:0x1663, B:764:0x1667), top: B:1423:0x1567 }] */
    /* JADX WARN: Removed duplicated region for block: B:756:0x1638 A[Catch: all -> 0x1674, TryCatch #8 {all -> 0x1674, blocks: (B:734:0x1567, B:713:0x1502, B:737:0x1590, B:739:0x15ba, B:741:0x15cd, B:743:0x15df, B:745:0x15f1, B:747:0x15f7, B:749:0x160a, B:751:0x161c, B:753:0x162e, B:754:0x1631, B:756:0x1638, B:758:0x163f, B:760:0x1645, B:762:0x1660, B:763:0x1663, B:764:0x1667), top: B:1423:0x1567 }] */
    /* JADX WARN: Removed duplicated region for block: B:775:0x16ab A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:778:0x16d0 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:783:0x171a  */
    /* JADX WARN: Removed duplicated region for block: B:788:0x1798 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:794:0x17b1 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:804:0x17db A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:817:0x187d  */
    /* JADX WARN: Removed duplicated region for block: B:824:0x18b4 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:842:0x1961  */
    /* JADX WARN: Removed duplicated region for block: B:845:0x196b A[Catch: Exception -> 0x0048, TRY_ENTER, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:93:0x0373 A[Catch: Exception -> 0x0048, TRY_ENTER, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:974:0x2358  */
    /* JADX WARN: Removed duplicated region for block: B:979:0x2369 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Removed duplicated region for block: B:986:0x2384  */
    /* JADX WARN: Removed duplicated region for block: B:994:0x2448  */
    /* JADX WARN: Removed duplicated region for block: B:999:0x2459 A[Catch: Exception -> 0x0048, TryCatch #42 {Exception -> 0x0048, blocks: (B:3:0x001e, B:5:0x0022, B:8:0x004c, B:10:0x0065, B:12:0x007d, B:14:0x0091, B:16:0x00a3, B:18:0x00b1, B:20:0x00bf, B:22:0x00cc, B:24:0x0102, B:23:0x00f2, B:25:0x0109, B:27:0x010c, B:29:0x0113, B:31:0x0122, B:33:0x012e, B:36:0x0142, B:51:0x01d3, B:53:0x01d7, B:55:0x01e5, B:59:0x01f6, B:61:0x0214, B:63:0x0218, B:65:0x021d, B:67:0x022b, B:69:0x0239, B:72:0x0251, B:74:0x026f, B:76:0x0290, B:78:0x029c, B:80:0x02b2, B:83:0x02b8, B:90:0x032c, B:93:0x0373, B:95:0x0377, B:97:0x037b, B:99:0x0383, B:822:0x18a1, B:824:0x18b4, B:826:0x18c3, B:827:0x18db, B:829:0x18e7, B:831:0x18fd, B:834:0x1903, B:845:0x196b, B:848:0x1975, B:850:0x197c, B:853:0x198b, B:855:0x19ef, B:857:0x19f8, B:859:0x1a1c, B:861:0x1a3f, B:863:0x1a4b, B:865:0x1a57, B:867:0x1a63, B:869:0x1a6f, B:871:0x1a7b, B:891:0x1b10, B:892:0x1cca, B:894:0x1cd0, B:895:0x1cda, B:897:0x1ce0, B:898:0x1cec, B:900:0x1d50, B:901:0x1d7c, B:903:0x1dba, B:904:0x1de6, B:906:0x1e23, B:908:0x1e59, B:910:0x1e5f, B:911:0x1e90, B:913:0x1e96, B:914:0x1ec7, B:916:0x1ed3, B:921:0x1eee, B:922:0x1fa2, B:924:0x1fac, B:925:0x1fb6, B:927:0x1fbc, B:928:0x1fcc, B:931:0x1fdc, B:934:0x1fe3, B:936:0x2022, B:937:0x2053, B:939:0x205f, B:942:0x2074, B:943:0x211e, B:945:0x2128, B:946:0x2132, B:948:0x2138, B:949:0x2148, B:951:0x214e, B:954:0x2155, B:957:0x2275, B:962:0x2283, B:965:0x2291, B:967:0x2297, B:969:0x229d, B:979:0x2369, B:984:0x2378, B:987:0x2386, B:989:0x238c, B:991:0x2392, B:999:0x2459, B:1004:0x2468, B:1007:0x2476, B:1009:0x247c, B:1011:0x2482, B:1019:0x2553, B:1024:0x2562, B:1027:0x2570, B:1029:0x2576, B:1031:0x257c, B:1039:0x2611, B:1044:0x2620, B:1047:0x262e, B:1049:0x2634, B:1051:0x263a, B:1059:0x26f9, B:1062:0x2703, B:1063:0x2706, B:1065:0x2712, B:1068:0x2727, B:1070:0x272d, B:1072:0x2733, B:1075:0x2741, B:1077:0x2747, B:1079:0x274d, B:1090:0x27b8, B:1092:0x27d0, B:1094:0x27f9, B:1124:0x28ac, B:1126:0x293a, B:1378:0x32dc, B:1380:0x32f4, B:1382:0x32fb, B:1388:0x334a, B:1383:0x3304, B:1385:0x3308, B:1386:0x331b, B:1387:0x3320, B:1389:0x334d, B:1391:0x3351, B:1393:0x337f, B:1392:0x3363, B:1127:0x2957, B:1130:0x2966, B:1132:0x296e, B:1134:0x2974, B:1136:0x2981, B:1138:0x29d4, B:1140:0x29e6, B:1142:0x29f3, B:1144:0x2a1f, B:1146:0x2a47, B:1274:0x302d, B:1276:0x3031, B:1277:0x3052, B:1279:0x3056, B:1280:0x3072, B:1282:0x307c, B:1284:0x3092, B:1286:0x30a4, B:1288:0x30af, B:1290:0x30ba, B:1291:0x30db, B:1292:0x30e8, B:1294:0x30eb, B:1295:0x30f0, B:1301:0x30fe, B:1304:0x3119, B:1305:0x312d, B:1306:0x3142, B:1300:0x30f8, B:1308:0x3147, B:1310:0x3155, B:1312:0x315e, B:1313:0x3170, B:1315:0x3173, B:1317:0x3185, B:1319:0x318f, B:1325:0x319f, B:1327:0x31a4, B:1347:0x3212, B:1330:0x31b1, B:1322:0x3199, B:1331:0x31c0, B:1333:0x31d0, B:1335:0x31d8, B:1337:0x31e2, B:1339:0x31e9, B:1344:0x31f9, B:1342:0x31f0, B:1346:0x320b, B:1348:0x321e, B:1350:0x3224, B:1352:0x3234, B:1354:0x323b, B:1356:0x3253, B:1357:0x3256, B:1359:0x325c, B:1361:0x3268, B:1362:0x3282, B:1363:0x3285, B:1366:0x328c, B:1367:0x328f, B:1370:0x3296, B:1372:0x329c, B:1373:0x32b1, B:1374:0x32bc, B:1376:0x32c2, B:1096:0x27ff, B:1099:0x2806, B:1101:0x280a, B:1103:0x2814, B:1105:0x281c, B:1107:0x2849, B:1108:0x284b, B:1110:0x284f, B:1111:0x2857, B:1113:0x2863, B:1121:0x288e, B:1114:0x286a, B:1116:0x2874, B:1117:0x2881, B:1119:0x2889, B:1067:0x271e, B:1053:0x2644, B:1042:0x261b, B:1033:0x2586, B:1022:0x255d, B:1013:0x248c, B:1002:0x2463, B:993:0x239c, B:982:0x2373, B:973:0x22ac, B:960:0x227f, B:941:0x206b, B:920:0x1ee3, B:873:0x1a87, B:875:0x1a8d, B:877:0x1a93, B:879:0x1a99, B:881:0x1a9f, B:883:0x1aa5, B:885:0x1aab, B:887:0x1ab7, B:890:0x1acd, B:889:0x1ac3, B:1085:0x277e, B:1086:0x2785, B:1087:0x278c, B:835:0x190e, B:837:0x1912, B:838:0x1923, B:840:0x195c, B:839:0x1928, B:830:0x18ec, B:101:0x03b8, B:103:0x03bc, B:105:0x03c5, B:107:0x03de, B:109:0x03e4, B:111:0x0410, B:112:0x0415, B:114:0x041b, B:116:0x0428, B:120:0x048c, B:117:0x0462, B:118:0x0473, B:119:0x0478, B:123:0x0495, B:125:0x049d, B:127:0x04b5, B:128:0x04b8, B:222:0x072c, B:224:0x0730, B:225:0x0739, B:227:0x073d, B:228:0x0759, B:230:0x0760, B:232:0x0768, B:234:0x076e, B:236:0x0776, B:254:0x081d, B:256:0x086c, B:258:0x089c, B:260:0x08aa, B:265:0x08bc, B:267:0x08da, B:270:0x0912, B:274:0x095d, B:276:0x0968, B:278:0x09d8, B:280:0x09ef, B:283:0x09fe, B:285:0x0a05, B:286:0x0a09, B:288:0x0a1a, B:290:0x0a26, B:292:0x0a2d, B:294:0x0a33, B:296:0x0a3f, B:298:0x0a56, B:299:0x0a7a, B:301:0x0a80, B:303:0x0a93, B:307:0x0aa9, B:304:0x0aa1, B:306:0x0aa5, B:308:0x0aad, B:315:0x0ad8, B:317:0x0adf, B:319:0x0aea, B:323:0x0af2, B:773:0x16a7, B:775:0x16ab, B:776:0x16cc, B:778:0x16d0, B:779:0x16ec, B:781:0x16fa, B:784:0x171c, B:785:0x1742, B:318:0x0ae5, B:310:0x0ab9, B:312:0x0ac7, B:314:0x0ad3, B:281:0x09f5, B:240:0x078b, B:242:0x0797, B:244:0x07ad, B:247:0x07b3, B:248:0x07be, B:250:0x07c2, B:251:0x07db, B:243:0x079c, B:786:0x1779, B:788:0x1798, B:790:0x17a4, B:791:0x17a7, B:792:0x17aa, B:794:0x17b1, B:796:0x17b8, B:798:0x17c7, B:800:0x17ce, B:801:0x17d1, B:802:0x17d4, B:804:0x17db, B:806:0x17eb, B:807:0x17f3, B:809:0x17f9, B:811:0x1809, B:813:0x1858, B:814:0x1861, B:816:0x186d, B:84:0x02c5, B:86:0x02c9, B:87:0x02e6, B:79:0x02a1, B:71:0x024f, B:38:0x0150, B:40:0x015e, B:46:0x018e, B:48:0x01c5, B:1395:0x339d, B:1398:0x33b7, B:41:0x0161, B:43:0x0173, B:45:0x0187, B:44:0x0176), top: B:1491:0x001e }] */
    /* JADX WARN: Type inference failed for: r13v122 */
    /* JADX WARN: Type inference failed for: r13v123 */
    /* JADX WARN: Type inference failed for: r13v124 */
    /* JADX WARN: Type inference failed for: r13v125 */
    /* JADX WARN: Type inference failed for: r13v126 */
    /* JADX WARN: Type inference failed for: r13v132 */
    /* JADX WARN: Type inference failed for: r13v133 */
    /* JADX WARN: Type inference failed for: r13v134 */
    /* JADX WARN: Type inference failed for: r13v135 */
    /* JADX WARN: Type inference failed for: r13v142 */
    /* JADX WARN: Type inference failed for: r13v143 */
    /* JADX WARN: Type inference failed for: r13v31 */
    /* JADX WARN: Type inference failed for: r13v34 */
    /* JADX WARN: Type inference failed for: r13v36 */
    /* JADX WARN: Type inference failed for: r13v38 */
    /* JADX WARN: Type inference failed for: r13v39 */
    /* JADX WARN: Type inference failed for: r13v41 */
    /* JADX WARN: Type inference failed for: r13v42 */
    /* JADX WARN: Type inference failed for: r13v43, types: [int] */
    /* JADX WARN: Type inference failed for: r13v50 */
    /* JADX WARN: Type inference failed for: r13v51 */
    /* JADX WARN: Type inference failed for: r13v52 */
    /* JADX WARN: Type inference failed for: r13v53 */
    /* JADX WARN: Type inference failed for: r13v58 */
    /* JADX WARN: Type inference failed for: r13v60 */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    public String detailContentInternal(List<String> list) throws JSONException {
        boolean z;
        String string;
        String str;
        String str2;
        boolean z2;
        String str3;
        String str4;
        String str5;
        boolean z3;
        ArrayList arrayList;
        String[] strArr;
        String str6;
        String str7;
        String str8;
        Exception exc;
        int i;
        String str9;
        String str10;
        String str11;
        String str12;
        ArrayList<String> arrayList2;
        String str13;
        String str14;
        int size;
        String str15;
        String str16;
        ArrayList arrayList3;
        String str17;
        String str18;
        String str19;
        String str20;
        String str21;
        String str22;
        String str23;
        ArrayList<String> arrayList4;
        String str24;
        String str25;
        int size2;
        boolean z4;
        Throwable th;
        int i2;
        int i3;
        JSONArray jSONArray;
        ArrayList<String> arrayList5;
        String str26;
        ArrayList arrayList6;
        String str27;
        String str28;
        String str29;
        String str30;
        String strD;
        ArrayList<String> arrayListY;
        JSONArray jSONArrayT;
        int length;
        boolean z5;
        String str31;
        ArrayList arrayList7;
        SpiderApi spiderApi;
        String str32;
        ?? size3;
        String str33;
        String str34;
        String str35;
        String strF;
        String strF2;
        String strF3;
        String str36;
        String str37;
        String str38;
        JSONArray jSONArray2;
        int i4;
        ArrayList arrayList8;
        int i5;
        ArrayList arrayList9;
        JSONArray jSONArray3;
        boolean z6;
        String str39;
        String strReplaceAll;
        String str40;
        String strU;
        String str41;
        int i6;
        ArrayList<String> arrayList10;
        String str42;
        int i7;
        String str43;
        String str44;
        String str45;
        String str46;
        String str47;
        String str48;
        ArrayList arrayList11;
        String str49;
        String str50;
        String str51;
        String strTrim;
        String str52;
        String strTrim2;
        String str53;
        ArrayList arrayList12;
        String str54;
        String strD2;
        String str55;
        String str56;
        String str57;
        String strReplaceAll2;
        int i8;
        boolean z7;
        Throwable th2;
        String str58;
        String strReplaceAll3;
        String str59;
        String str60;
        String str61;
        JSONArray jSONArray4;
        SpiderApi spiderApi2;
        String str62;
        boolean z8;
        ArrayList<String> arrayList13;
        String strTrim3;
        String strTrim4;
        String strB;
        String str63;
        String strD3;
        ArrayList<String> arrayList14;
        String str64;
        ArrayList arrayList15;
        String str65;
        String str66;
        String str67;
        String str68;
        String str69;
        String str70;
        String str71;
        String str72;
        String str73;
        String str74;
        String strD4;
        String strFixCover;
        String strSubstring;
        String strU2;
        String strU3;
        String strU4;
        String strU5;
        String strU6;
        String strU7;
        String str75;
        String str76;
        String str77;
        List<String> list2;
        String str78;
        JSONObject jSONObject;
        ArrayList arrayList16;
        ArrayList<String> arrayList17;
        String str79;
        ArrayList<String> arrayList18;
        String str80;
        String str81;
        ArrayList arrayList19;
        Exception exc2;
        String[] strArr2;
        int i9;
        String str82;
        int i10;
        String str83;
        ArrayList<String> arrayList20;
        String[] strArr3;
        String str84;
        boolean z9;
        SpiderApi spiderApi3;
        ArrayList arrayList21;
        String str85;
        String str86;
        String str87;
        ArrayList<String> arrayListY2;
        String str88;
        String str89;
        String strReplaceAll4;
        String str90;
        ArrayList<String> arrayList22;
        String str91;
        String str92;
        int i11;
        String str93;
        String strReplaceAll5;
        Exception e;
        ArrayList<String> arrayList23;
        String[] strArr4;
        String[] strArr5;
        StringBuilder sb;
        ArrayList<String> arrayList24;
        String str94;
        String str95;
        JSONObject jSONObject2;
        String strD5;
        SpiderApi spiderApi4;
        StringBuilder sb2;
        String string2;
        String str96;
        String str97;
        String strTrim5;
        String strTrim6;
        boolean z10;
        String str98;
        String str99;
        String strTrim7;
        int i12;
        boolean z11;
        String str100;
        String str101;
        String strTrim8;
        int i13;
        boolean z12;
        String str102;
        String str103;
        String strTrim9;
        int i14;
        boolean z13;
        String str104;
        String str105;
        String strTrim10;
        int i15;
        boolean z14;
        String str106;
        int i16;
        StringBuilder sb3;
        StringBuilder sb4;
        String string3;
        int i17;
        String strD6 = "/+";
        String strD7 = "未知";
        String strD8 = "$1";
        String strD9 = "空空空";
        try {
            SpiderApi spiderApi5 = this.I;
            if (spiderApi5 != null) {
                spiderApi5.log("detailContent(ids=" + list.toString() + ")");
            }
            ArrayList arrayList25 = new ArrayList(list);
            if (list.get(0).indexOf("json搜索") >= 0) {
                list.set(0, list.get(0).replace("json搜索", ""));
                z = true;
            } else {
                z = false;
            }
            String[] strArrSplit = list.get(0).split("\\$\\$\\$");
            if (this.E && (list.get(0).indexOf("https://www.aliyundrive.com/s/") >= 0 || this.f.indexOf("alipansou.com") >= 0 || this.f.indexOf("zhaoziyuan.la") >= 0)) {
                this.E = false;
                this.D = new PushAgent();
                this.D.init(this.C, this.m ? D("阿里token", "token", "") + "调试模式" : D("阿里token", "token", ""));
            }
            if (strArrSplit.length == 1) {
                return this.D.detailContent(list);
            }
            if (strArrSplit[2].indexOf("https://www.aliyundrive.com/s/") >= 0) {
                list.set(0, strArrSplit[2]);
                return this.D.detailContent(list);
            }
            int iIndexOf = this.s.indexOf("重定向阿里");
            String strD10 = "/";
            if (iIndexOf >= 0 || this.f.indexOf("alipansou.com") >= 0) {
                if (strArrSplit[2].startsWith("http")) {
                    string = strArrSplit[2];
                } else {
                    StringBuilder sb5 = new StringBuilder();
                    sb5.append(this.f);
                    sb5.append(strArrSplit[2].startsWith(strD10) ? strArrSplit[2] : strD10 + strArrSplit[2]);
                    string = sb5.toString();
                }
                HashMap map = new HashMap();
                map.put("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/94.0.4606.54 Safari/537.36");
                map.put("Referer", string);
                String proxyDownloadUrl = getProxyDownloadUrl(string);
                HashMap map2 = new HashMap();
                C0164g.j(proxyDownloadUrl, map, map2);
                if (!map2.containsKey("Location")) {
                    if (map2.containsKey("location")) {
                    }
                }
                Matcher matcher = Pattern.compile("(https:\\/\\/www.aliyundrive.com\\/s\\/[^\\\"]+)").matcher(C0164g.d(map2));
                if (!matcher.find()) {
                    return "";
                }
                list.set(0, matcher.group(1).replaceAll("\\\\", ""));
                return this.D.detailContent(list);
            }
            this.i = strArrSplit.length > 3 && ("playDirect".equals(strArrSplit[3]) || strArrSplit[3].startsWith("shortVideo"));
            if (D("播放二次截取", "dtNode", "").startsWith("//") && !this.i) {
                return xpDetailContent(list);
            }
            ArrayList<String> arrayList26 = new ArrayList<>();
            char c = 2;
            if (!strArrSplit[2].startsWith(strD10)) {
                str = strArrSplit[c];
            } else if (strArrSplit[2].startsWith("//")) {
                c = 2;
                str = strArrSplit[c];
            } else {
                str = this.f + strArrSplit[2];
            }
            String str107 = str;
            String strReplaceAll6 = (str107 + strD10).replaceAll(".*(https?\\://[^/]+)/.*", strD8);
            SpiderApi spiderApi6 = this.I;
            if (spiderApi6 != null) {
                str2 = strD10;
                StringBuilder sb6 = new StringBuilder();
                z2 = z;
                sb6.append("请求详情源码，webUrl--> ");
                sb6.append(str107);
                spiderApi6.log(sb6.toString());
            } else {
                str2 = strD10;
                z2 = z;
            }
            String strK = str107.indexOf(";post") >= 0 ? k(str107) : j(str107.split(";")[0]);
            SpiderApi spiderApi7 = this.I;
            if (spiderApi7 == null) {
                str3 = strK;
                str4 = strD7;
            } else {
                if (strK == null) {
                    spiderApi7.log("未获取到详情源码！");
                    str4 = strD7;
                    str5 = "";
                    String str108 = strArrSplit[1];
                    String str109 = strArrSplit[0];
                    ArrayList arrayList27 = new ArrayList();
                    z3 = this.i;
                    String strD11 = "$";
                    String strD12 = "#";
                    String strD13 = "&&";
                    ArrayList arrayList28 = arrayList25;
                    String strD14 = "<[^>]*>";
                    String str110 = strD8;
                    String strD15 = "\\&#?[a-zA-Z0-9]{1,10};";
                    String str111 = strD14;
                    String strD16 = "[><]";
                    String strD17 = "\\s+";
                    if (z3) {
                        arrayList = arrayList27;
                        if (str5 != null && str5.length() > 50) {
                            ArrayList arrayList29 = new ArrayList();
                            ArrayList<String> arrayList30 = arrayList26;
                            if (B("跳转链接").length() < 2) {
                                arrayList29.add(str107);
                            }
                            String strD18 = D("多线链接", "跳转链接", "");
                            try {
                            } catch (Exception e2) {
                                e = e2;
                                strArr = strArrSplit;
                            }
                            if (!strD18.isEmpty()) {
                                strArr = strArrSplit;
                                try {
                                } catch (Exception e3) {
                                    e = e3;
                                    str6 = strD12;
                                    str7 = str5;
                                    str8 = strD11;
                                    exc = e;
                                    if (this.m) {
                                    }
                                    spiderApi2 = this.I;
                                    if (spiderApi2 != null) {
                                    }
                                    if (arrayList29.size() < 1) {
                                    }
                                    String str112 = "";
                                    String str113 = str7;
                                    i = 0;
                                    while (i < arrayList29.size()) {
                                    }
                                    str9 = strD17;
                                    String str114 = str112;
                                    str10 = strD15;
                                    String str115 = str2;
                                    str11 = str110;
                                    str12 = str111;
                                    String str116 = strD16;
                                    ArrayList arrayList31 = arrayList;
                                    arrayList2 = arrayList30;
                                    String str117 = str8;
                                    str13 = str6;
                                    str14 = str107;
                                    while (size >= 0) {
                                    }
                                    if (arrayList2.size() > 1) {
                                    }
                                    if (arrayList2.size() >= 1) {
                                    }
                                    strB = B("跳转详情");
                                    if (strB.length() > 1) {
                                    }
                                    strD3 = " ";
                                    if (str63 == null) {
                                    }
                                    String strN = n(str66);
                                    String str118 = strU7;
                                    String str119 = str69;
                                    if (this.o.equals("1")) {
                                    }
                                    str78 = str118;
                                    String str120 = str74;
                                    JSONObject jSONObject3 = new JSONObject();
                                    String str121 = str70;
                                    String str122 = str71;
                                    jSONObject3.put("vod_id", list2.get(0));
                                    jSONObject3.put("vod_name", str109);
                                    jSONObject3.put("vod_pic", str76);
                                    jSONObject3.put("type_name", strU2);
                                    jSONObject3.put("vod_year", strU4);
                                    jSONObject3.put("vod_area", strU3);
                                    jSONObject3.put("vod_remarks", strU5);
                                    jSONObject3.put("vod_director", strU6);
                                    jSONObject3.put("vod_actor", str78);
                                    jSONObject3.put("vod_content", strN);
                                    if (D("线路合并", "不分线路", "0").equals("1")) {
                                    }
                                    String strJoin = TextUtils.join("$$$", arrayList16);
                                    String strJoin2 = TextUtils.join("$$$", arrayList17);
                                    if (this.I != null) {
                                    }
                                    if (this.i) {
                                    }
                                    jSONObject2.put(strD5, strJoin2);
                                    JSONObject jSONObject4 = new JSONObject();
                                    JSONArray jSONArray5 = new JSONArray();
                                    jSONArray5.put(jSONObject2);
                                    jSONObject4.put("list", jSONArray5);
                                    return jSONObject4.toString();
                                }
                                if (!D("多线二次截取", "跳转二次截取", "").isEmpty()) {
                                    try {
                                        str62 = Y(str5, D("多线二次截取", "跳转二次截取", ""), "").get(0);
                                        if (str62.isEmpty()) {
                                            z8 = false;
                                        }
                                        if (!z8) {
                                            str8 = strD11;
                                            try {
                                                ArrayList<String> arrayListY3 = Y(str62, D("多线数组", "跳转数组", ""), "");
                                                str6 = strD12;
                                                if (arrayListY3.size() < 1) {
                                                    try {
                                                        arrayListY3.add(str62);
                                                    } catch (Exception e4) {
                                                        exc = e4;
                                                        str7 = str5;
                                                        if (this.m) {
                                                        }
                                                        spiderApi2 = this.I;
                                                        if (spiderApi2 != null) {
                                                        }
                                                        if (arrayList29.size() < 1) {
                                                        }
                                                        String str1122 = "";
                                                        String str1132 = str7;
                                                        i = 0;
                                                        while (i < arrayList29.size()) {
                                                        }
                                                        str9 = strD17;
                                                        String str1142 = str1122;
                                                        str10 = strD15;
                                                        String str1152 = str2;
                                                        str11 = str110;
                                                        str12 = str111;
                                                        String str1162 = strD16;
                                                        ArrayList arrayList312 = arrayList;
                                                        arrayList2 = arrayList30;
                                                        String str1172 = str8;
                                                        str13 = str6;
                                                        str14 = str107;
                                                        while (size >= 0) {
                                                        }
                                                        if (arrayList2.size() > 1) {
                                                        }
                                                        if (arrayList2.size() >= 1) {
                                                        }
                                                        strB = B("跳转详情");
                                                        if (strB.length() > 1) {
                                                        }
                                                        strD3 = " ";
                                                        if (str63 == null) {
                                                        }
                                                        String strN2 = n(str66);
                                                        String str1182 = strU7;
                                                        String str1192 = str69;
                                                        if (this.o.equals("1")) {
                                                        }
                                                        str78 = str1182;
                                                        String str1202 = str74;
                                                        JSONObject jSONObject32 = new JSONObject();
                                                        String str1212 = str70;
                                                        String str1222 = str71;
                                                        jSONObject32.put("vod_id", list2.get(0));
                                                        jSONObject32.put("vod_name", str109);
                                                        jSONObject32.put("vod_pic", str76);
                                                        jSONObject32.put("type_name", strU2);
                                                        jSONObject32.put("vod_year", strU4);
                                                        jSONObject32.put("vod_area", strU3);
                                                        jSONObject32.put("vod_remarks", strU5);
                                                        jSONObject32.put("vod_director", strU6);
                                                        jSONObject32.put("vod_actor", str78);
                                                        jSONObject32.put("vod_content", strN2);
                                                        if (D("线路合并", "不分线路", "0").equals("1")) {
                                                        }
                                                        String strJoin3 = TextUtils.join("$$$", arrayList16);
                                                        String strJoin22 = TextUtils.join("$$$", arrayList17);
                                                        if (this.I != null) {
                                                        }
                                                        if (this.i) {
                                                        }
                                                        jSONObject2.put(strD5, strJoin22);
                                                        JSONObject jSONObject42 = new JSONObject();
                                                        JSONArray jSONArray52 = new JSONArray();
                                                        jSONArray52.put(jSONObject2);
                                                        jSONObject42.put("list", jSONArray52);
                                                        return jSONObject42.toString();
                                                    }
                                                }
                                                int i18 = 0;
                                                while (i18 < arrayListY3.size()) {
                                                    try {
                                                        String strTrim11 = (arrayListY3.get(i18).startsWith("{") && arrayListY3.get(i18).endsWith("}") && strD18.indexOf(strD13) < 0) ? u(arrayListY3.get(i18), strD18).trim() : Y(arrayListY3.get(i18), strD18, "").get(0).trim();
                                                        if (strTrim11.indexOf("https://www.aliyundrive.com/s/") >= 0 && !strTrim11.endsWith("/s/")) {
                                                            list.set(0, strTrim11);
                                                            X(str5);
                                                            if (this.E) {
                                                                this.E = false;
                                                                this.D = new PushAgent();
                                                                this.D.init(this.C, this.m ? D("阿里token", "token", "") + "调试模式" : D("阿里token", "token", ""));
                                                            }
                                                            return this.D.detailContent(list);
                                                        }
                                                        String str123 = strD18;
                                                        if (strTrim11.length() < 6 || strTrim11.equals("不要")) {
                                                            arrayList13 = arrayListY3;
                                                            str7 = str5;
                                                        } else {
                                                            if (D("多线链接前缀", "跳转链接前缀", "").length() > 0) {
                                                                str7 = str5;
                                                                try {
                                                                    strTrim3 = Y(arrayListY3.get(i18), D("多线链接前缀", "跳转链接前缀", ""), "").get(0).trim();
                                                                } catch (Exception e5) {
                                                                    e = e5;
                                                                    exc = e;
                                                                    if (this.m) {
                                                                    }
                                                                    spiderApi2 = this.I;
                                                                    if (spiderApi2 != null) {
                                                                    }
                                                                    if (arrayList29.size() < 1) {
                                                                    }
                                                                    String str11222 = "";
                                                                    String str11322 = str7;
                                                                    i = 0;
                                                                    while (i < arrayList29.size()) {
                                                                    }
                                                                    str9 = strD17;
                                                                    String str11422 = str11222;
                                                                    str10 = strD15;
                                                                    String str11522 = str2;
                                                                    str11 = str110;
                                                                    str12 = str111;
                                                                    String str11622 = strD16;
                                                                    ArrayList arrayList3122 = arrayList;
                                                                    arrayList2 = arrayList30;
                                                                    String str11722 = str8;
                                                                    str13 = str6;
                                                                    str14 = str107;
                                                                    while (size >= 0) {
                                                                    }
                                                                    if (arrayList2.size() > 1) {
                                                                    }
                                                                    if (arrayList2.size() >= 1) {
                                                                    }
                                                                    strB = B("跳转详情");
                                                                    if (strB.length() > 1) {
                                                                    }
                                                                    strD3 = " ";
                                                                    if (str63 == null) {
                                                                    }
                                                                    String strN22 = n(str66);
                                                                    String str11822 = strU7;
                                                                    String str11922 = str69;
                                                                    if (this.o.equals("1")) {
                                                                    }
                                                                    str78 = str11822;
                                                                    String str12022 = str74;
                                                                    JSONObject jSONObject322 = new JSONObject();
                                                                    String str12122 = str70;
                                                                    String str12222 = str71;
                                                                    jSONObject322.put("vod_id", list2.get(0));
                                                                    jSONObject322.put("vod_name", str109);
                                                                    jSONObject322.put("vod_pic", str76);
                                                                    jSONObject322.put("type_name", strU2);
                                                                    jSONObject322.put("vod_year", strU4);
                                                                    jSONObject322.put("vod_area", strU3);
                                                                    jSONObject322.put("vod_remarks", strU5);
                                                                    jSONObject322.put("vod_director", strU6);
                                                                    jSONObject322.put("vod_actor", str78);
                                                                    jSONObject322.put("vod_content", strN22);
                                                                    if (D("线路合并", "不分线路", "0").equals("1")) {
                                                                    }
                                                                    String strJoin32 = TextUtils.join("$$$", arrayList16);
                                                                    String strJoin222 = TextUtils.join("$$$", arrayList17);
                                                                    if (this.I != null) {
                                                                    }
                                                                    if (this.i) {
                                                                    }
                                                                    jSONObject2.put(strD5, strJoin222);
                                                                    JSONObject jSONObject422 = new JSONObject();
                                                                    JSONArray jSONArray522 = new JSONArray();
                                                                    jSONArray522.put(jSONObject2);
                                                                    jSONObject422.put("list", jSONArray522);
                                                                    return jSONObject422.toString();
                                                                }
                                                            } else {
                                                                str7 = str5;
                                                                strTrim3 = "";
                                                            }
                                                            if (D("多线链接后缀", "跳转链接后缀", "").length() > 0) {
                                                                arrayList13 = arrayListY3;
                                                                strTrim4 = Y(arrayListY3.get(i18), D("多线链接后缀", "跳转链接后缀", ""), "").get(0).trim();
                                                            } else {
                                                                arrayList13 = arrayListY3;
                                                                strTrim4 = "";
                                                            }
                                                            String str124 = (strTrim3.length() < 1 || strTrim11.startsWith("http")) ? strTrim11 + strTrim4 : strTrim3 + strTrim11 + strTrim4;
                                                            if (!str124.startsWith("http")) {
                                                                str124 = strReplaceAll6 + str124;
                                                            }
                                                            arrayList29.add(str124);
                                                        }
                                                        i18++;
                                                        strD18 = str123;
                                                        str5 = str7;
                                                        arrayListY3 = arrayList13;
                                                    } catch (Exception e6) {
                                                        e = e6;
                                                        str7 = str5;
                                                        exc = e;
                                                        if (this.m) {
                                                            Init.show("多线链接跳转错误");
                                                        }
                                                        spiderApi2 = this.I;
                                                        if (spiderApi2 != null) {
                                                            spiderApi2.log("多线链接跳转错误！-->" + exc.toString());
                                                        }
                                                        if (arrayList29.size() < 1) {
                                                        }
                                                        String str112222 = "";
                                                        String str113222 = str7;
                                                        i = 0;
                                                        while (i < arrayList29.size()) {
                                                        }
                                                        str9 = strD17;
                                                        String str114222 = str112222;
                                                        str10 = strD15;
                                                        String str115222 = str2;
                                                        str11 = str110;
                                                        str12 = str111;
                                                        String str116222 = strD16;
                                                        ArrayList arrayList31222 = arrayList;
                                                        arrayList2 = arrayList30;
                                                        String str117222 = str8;
                                                        str13 = str6;
                                                        str14 = str107;
                                                        while (size >= 0) {
                                                        }
                                                        if (arrayList2.size() > 1) {
                                                        }
                                                        if (arrayList2.size() >= 1) {
                                                        }
                                                        strB = B("跳转详情");
                                                        if (strB.length() > 1) {
                                                        }
                                                        strD3 = " ";
                                                        if (str63 == null) {
                                                        }
                                                        String strN222 = n(str66);
                                                        String str118222 = strU7;
                                                        String str119222 = str69;
                                                        if (this.o.equals("1")) {
                                                        }
                                                        str78 = str118222;
                                                        String str120222 = str74;
                                                        JSONObject jSONObject3222 = new JSONObject();
                                                        String str121222 = str70;
                                                        String str122222 = str71;
                                                        jSONObject3222.put("vod_id", list2.get(0));
                                                        jSONObject3222.put("vod_name", str109);
                                                        jSONObject3222.put("vod_pic", str76);
                                                        jSONObject3222.put("type_name", strU2);
                                                        jSONObject3222.put("vod_year", strU4);
                                                        jSONObject3222.put("vod_area", strU3);
                                                        jSONObject3222.put("vod_remarks", strU5);
                                                        jSONObject3222.put("vod_director", strU6);
                                                        jSONObject3222.put("vod_actor", str78);
                                                        jSONObject3222.put("vod_content", strN222);
                                                        if (D("线路合并", "不分线路", "0").equals("1")) {
                                                        }
                                                        String strJoin322 = TextUtils.join("$$$", arrayList16);
                                                        String strJoin2222 = TextUtils.join("$$$", arrayList17);
                                                        if (this.I != null) {
                                                        }
                                                        if (this.i) {
                                                        }
                                                        jSONObject2.put(strD5, strJoin2222);
                                                        JSONObject jSONObject4222 = new JSONObject();
                                                        JSONArray jSONArray5222 = new JSONArray();
                                                        jSONArray5222.put(jSONObject2);
                                                        jSONObject4222.put("list", jSONArray5222);
                                                        return jSONObject4222.toString();
                                                    }
                                                }
                                                str7 = str5;
                                            } catch (Exception e7) {
                                                e = e7;
                                                str6 = strD12;
                                            }
                                        }
                                    } catch (Exception e8) {
                                        exc = e8;
                                        str6 = strD12;
                                        str7 = str5;
                                        str8 = strD11;
                                        if (this.m) {
                                        }
                                        spiderApi2 = this.I;
                                        if (spiderApi2 != null) {
                                        }
                                        if (arrayList29.size() < 1) {
                                        }
                                        String str1122222 = "";
                                        String str1132222 = str7;
                                        i = 0;
                                        while (i < arrayList29.size()) {
                                        }
                                        str9 = strD17;
                                        String str1142222 = str1122222;
                                        str10 = strD15;
                                        String str1152222 = str2;
                                        str11 = str110;
                                        str12 = str111;
                                        String str1162222 = strD16;
                                        ArrayList arrayList312222 = arrayList;
                                        arrayList2 = arrayList30;
                                        String str1172222 = str8;
                                        str13 = str6;
                                        str14 = str107;
                                        while (size >= 0) {
                                        }
                                        if (arrayList2.size() > 1) {
                                        }
                                        if (arrayList2.size() >= 1) {
                                        }
                                        strB = B("跳转详情");
                                        if (strB.length() > 1) {
                                        }
                                        strD3 = " ";
                                        if (str63 == null) {
                                        }
                                        String strN2222 = n(str66);
                                        String str1182222 = strU7;
                                        String str1192222 = str69;
                                        if (this.o.equals("1")) {
                                        }
                                        str78 = str1182222;
                                        String str1202222 = str74;
                                        JSONObject jSONObject32222 = new JSONObject();
                                        String str1212222 = str70;
                                        String str1222222 = str71;
                                        jSONObject32222.put("vod_id", list2.get(0));
                                        jSONObject32222.put("vod_name", str109);
                                        jSONObject32222.put("vod_pic", str76);
                                        jSONObject32222.put("type_name", strU2);
                                        jSONObject32222.put("vod_year", strU4);
                                        jSONObject32222.put("vod_area", strU3);
                                        jSONObject32222.put("vod_remarks", strU5);
                                        jSONObject32222.put("vod_director", strU6);
                                        jSONObject32222.put("vod_actor", str78);
                                        jSONObject32222.put("vod_content", strN2222);
                                        if (D("线路合并", "不分线路", "0").equals("1")) {
                                        }
                                        String strJoin3222 = TextUtils.join("$$$", arrayList16);
                                        String strJoin22222 = TextUtils.join("$$$", arrayList17);
                                        if (this.I != null) {
                                        }
                                        if (this.i) {
                                        }
                                        jSONObject2.put(strD5, strJoin22222);
                                        JSONObject jSONObject42222 = new JSONObject();
                                        JSONArray jSONArray52222 = new JSONArray();
                                        jSONArray52222.put(jSONObject2);
                                        jSONObject42222.put("list", jSONArray52222);
                                        return jSONObject42222.toString();
                                    }
                                    if (arrayList29.size() < 1) {
                                        arrayList29.add(str107);
                                    }
                                    String str11222222 = "";
                                    String str11322222 = str7;
                                    i = 0;
                                    while (i < arrayList29.size()) {
                                        String str125 = (String) arrayList29.get(i);
                                        if (i > 0 || B("跳转链接").length() > 1) {
                                            String strK2 = str125.indexOf(";post") >= 0 ? k(str125) : j(str125.split(";")[0]);
                                            SpiderApi spiderApi8 = this.I;
                                            if (spiderApi8 == null) {
                                                str21 = strK2;
                                                str22 = str21;
                                            } else if (strK2 == null) {
                                                spiderApi8.log("未获取到跳转详情源码！");
                                                str22 = "";
                                            } else if (this.m) {
                                                spiderApi8.log("获取到跳转详情源码--> " + strK2);
                                                str21 = strK2;
                                                str22 = str21;
                                            } else {
                                                StringBuilder sb7 = new StringBuilder();
                                                sb7.append("获取到跳转详情源码--> ");
                                                str21 = strK2;
                                                sb7.append(strK2.split("<meta http")[0].split(",\\{")[0]);
                                                sb7.append("......");
                                                spiderApi8.log(sb7.toString());
                                                str22 = str21;
                                            }
                                        } else {
                                            str22 = str11322222;
                                        }
                                        String string4 = str11222222;
                                        String str126 = strReplaceAll6;
                                        ArrayList<String> arrayList32 = arrayList30;
                                        int i19 = i;
                                        ArrayList arrayList33 = arrayList;
                                        ArrayList arrayList34 = arrayList29;
                                        String str127 = str2;
                                        String str128 = str107;
                                        ArrayList<String> arrayList35 = arrayList32;
                                        boolean z15 = F("倒序", "倒序播放", "是否反转选集序列", "epi_reverse", "0").equals("1") || F("倒序", "倒序播放", "是否反转选集序列", "epi_reverse", "0").equals("是") || (this.s.indexOf("d0") < 0 && this.s.indexOf("d") >= 0);
                                        if (!E("播放二次截取", "bfjiequqian", "list_twice_pre", "").isEmpty()) {
                                            str23 = Y(str22, E("播放二次截取", "bfjiequqian", "list_twice_pre", ""), D("bfjiequhou", "list_twice_suf", "")).get(0);
                                            if (str23.isEmpty()) {
                                                str23 = str22;
                                            }
                                        }
                                        String strE = E("播放数组", "bfjiequshuzuqian", "list_arr_pre", "");
                                        String strD19 = D("bfjiequshuzuhou", "list_arr_suf", "");
                                        boolean z16 = z15;
                                        boolean z17 = !E("列表二次截取", "bfyshifouercijiequ", "epi_twice_pre", "").isEmpty();
                                        ArrayList<String> arrayListY4 = Y(str23, strE, strD19);
                                        if (strE.length() < 1) {
                                            int i20 = 11;
                                            String[] strArr6 = {"hl-sort-list&&</ul>", "sort-list clearfix&&</ul>", "id=\"hl-plays-list&&</ul>", "id=\"con_playlist&&</ul>", "<ul class=\"stui-play*list&&</ul>", "<ul class=\"myui-play*list&&</ul>", "<ul class=\"stui-content*playlist&&</ul>", "<ul class=\"content*playlist clearfix\"&&</ul>", "<div class=\"stui-content*playlist&&</div>", "<ul class=\"myui-content*list&&</ul>", "<ul id=\"playsx\"&&</ul>"};
                                            int i21 = 0;
                                            while (i21 < i20) {
                                                ArrayList<String> arrayListY5 = Y(str23, strArr6[i21], "");
                                                if (arrayListY5.get(0).length() > 50) {
                                                    str24 = strArr6[i21];
                                                    arrayList4 = arrayListY5;
                                                    break;
                                                }
                                                i21++;
                                                i20 = 11;
                                                arrayListY4 = arrayListY5;
                                            }
                                            arrayList4 = arrayListY4;
                                            str24 = strE;
                                        } else {
                                            arrayList4 = arrayListY4;
                                            str24 = strE;
                                        }
                                        if (str24.length() < 1) {
                                            arrayList4.set(0, str23);
                                        }
                                        JSONArray jSONArray6 = new JSONArray();
                                        if (!str23.startsWith("{") || !str23.endsWith("}") || str24.length() <= 1 || str24.indexOf(strD13) >= 0 || str24.indexOf("$$") >= 0 || D("bfyjiequshuzuhou", "epi_arr_suf", "").length() >= 1) {
                                            str25 = str24;
                                            if (str23.startsWith("[") && str23.endsWith("]")) {
                                                jSONArray6 = new JSONArray(str23);
                                            }
                                        } else {
                                            StringBuilder sb8 = new StringBuilder();
                                            sb8.append(str24);
                                            str25 = str24;
                                            sb8.append(";json;");
                                            JSONObject jSONObject5 = new JSONObject(u(str23, sb8.toString()));
                                            Iterator<String> itKeys = jSONObject5.keys();
                                            while (itKeys.hasNext()) {
                                                String next = itKeys.next();
                                                arrayList33.add(next);
                                                Object obj = jSONObject5.get(next);
                                                Iterator<String> it = itKeys;
                                                if (obj instanceof JSONObject) {
                                                    jSONArray4 = new JSONArray().put(jSONObject5.getJSONObject(next));
                                                } else if (obj instanceof JSONArray) {
                                                    jSONArray4 = jSONObject5.getJSONArray(next);
                                                } else {
                                                    arrayList33.remove(arrayList33.size() - 1);
                                                    itKeys = it;
                                                }
                                                jSONArray6.put(jSONArray4);
                                                itKeys = it;
                                            }
                                        }
                                        JSONArray jSONArray7 = jSONArray6;
                                        if (jSONArray7.length() > 0) {
                                            size2 = jSONArray7.length();
                                            z4 = true;
                                        } else {
                                            size2 = arrayList4.size();
                                            z4 = false;
                                        }
                                        int i22 = size2;
                                        SpiderApi spiderApi9 = this.I;
                                        if (spiderApi9 != null && i22 < 1) {
                                            spiderApi9.log("未截取到播放数组");
                                        }
                                        int i23 = 0;
                                        while (i23 < i22) {
                                            if (z4) {
                                                try {
                                                    JSONArray jSONArray8 = jSONArray7.getJSONArray(i23);
                                                    if (jSONArray8 == null || jSONArray8.length() <= 0) {
                                                        jSONArrayT = jSONArray8;
                                                        length = 0;
                                                        z5 = false;
                                                    } else {
                                                        z5 = z4;
                                                        length = jSONArray8.length();
                                                        jSONArrayT = jSONArray8;
                                                    }
                                                } catch (Throwable th3) {
                                                    th = th3;
                                                    i2 = i23;
                                                    i3 = i22;
                                                    jSONArray = jSONArray7;
                                                    arrayList5 = arrayList4;
                                                    str26 = strD17;
                                                    arrayList6 = arrayList33;
                                                    str27 = strD15;
                                                    str28 = str22;
                                                    strD15 = str128;
                                                    str29 = str111;
                                                    str30 = strD16;
                                                    strD17 = str8;
                                                    strD = str6;
                                                    arrayListY = arrayList35;
                                                    String str129 = str110;
                                                    str110 = str126;
                                                    str126 = str129;
                                                    str31 = str30;
                                                    if (this.m) {
                                                        Init.show(this.G + "调试->获取播放列表错：" + th.toString());
                                                    }
                                                    spiderApi = this.I;
                                                    if (spiderApi != null) {
                                                        spiderApi.log("获取播放列表错误！-->" + th.toString());
                                                    }
                                                    if (this.s.indexOf("d") < 0) {
                                                        this.s += "d";
                                                        return detailContent(arrayList28);
                                                    }
                                                    arrayList7 = arrayList28;
                                                    i23 = i2 + 1;
                                                    arrayList28 = arrayList7;
                                                    arrayList35 = arrayListY;
                                                    str6 = strD;
                                                    str8 = strD17;
                                                    str128 = strD15;
                                                    strD16 = str31;
                                                    i22 = i3;
                                                    jSONArray7 = jSONArray;
                                                    arrayList4 = arrayList5;
                                                    arrayList33 = arrayList6;
                                                    str111 = str29;
                                                    strD17 = str26;
                                                    strD15 = str27;
                                                    str22 = str28;
                                                    String str130 = str110;
                                                    str110 = str126;
                                                    str126 = str130;
                                                }
                                            } else {
                                                jSONArrayT = null;
                                                z5 = z4;
                                                length = 0;
                                            }
                                            try {
                                                String str131 = arrayList4.get(i23);
                                                if (z17) {
                                                    try {
                                                        arrayList6 = arrayList33;
                                                        str35 = str131;
                                                        str29 = str22;
                                                        size3 = length;
                                                        i2 = i23;
                                                        i3 = i22;
                                                        jSONArray = jSONArray7;
                                                        arrayList5 = arrayList4;
                                                        try {
                                                            str131 = Y(str35, F("列表二次截取", "播放剧集二次截取", "bfyjiequqian", "epi_twice_pre", ""), D("bfyjiequhou", "epi_twice_suf", "")).get(0);
                                                        } catch (Throwable th4) {
                                                            th = th4;
                                                            th = th;
                                                            str26 = strD17;
                                                            str27 = strD15;
                                                            strD15 = str128;
                                                            str34 = strD16;
                                                            strD = str6;
                                                            arrayListY = arrayList35;
                                                            str28 = str29;
                                                            str29 = str111;
                                                            String str132 = str110;
                                                            str110 = str126;
                                                            str126 = str132;
                                                            strD17 = str8;
                                                            str33 = str34;
                                                            z4 = z5;
                                                            str31 = str33;
                                                            if (this.m) {
                                                            }
                                                            spiderApi = this.I;
                                                            if (spiderApi != null) {
                                                            }
                                                            if (this.s.indexOf("d") < 0) {
                                                            }
                                                        }
                                                    } catch (Throwable th5) {
                                                        th = th5;
                                                        i2 = i23;
                                                        i3 = i22;
                                                        jSONArray = jSONArray7;
                                                        arrayList5 = arrayList4;
                                                        arrayList6 = arrayList33;
                                                        str29 = str22;
                                                    }
                                                } else {
                                                    i2 = i23;
                                                    i3 = i22;
                                                    jSONArray = jSONArray7;
                                                    arrayList5 = arrayList4;
                                                    arrayList6 = arrayList33;
                                                    str29 = str22;
                                                    str35 = str131;
                                                    size3 = length;
                                                }
                                                try {
                                                    if (!str131.isEmpty()) {
                                                        str35 = str131;
                                                    }
                                                    String strF4 = F("播放列表", "播放剧集截取数组", "bfyjiequshuzuqian", "epi_arr_pre", "");
                                                    if (str25.length() >= 1 || strF4.length() >= 1) {
                                                        strF = F("播放列表", "播放剧集截取数组", "bfyjiequshuzuqian", "epi_arr_pre", "<a&&</a>");
                                                        strF2 = F("播放标题", "播放剧集标题", "bfbiaotiqian", "epi_title", ">&&</a>");
                                                        strF3 = F("播放链接", "播放剧集链接", "bflianjieqian", "epi_url", "href=\"&&\"");
                                                        strD = "";
                                                    } else {
                                                        strF = F("播放列表", "播放剧集截取数组", "bfyjiequshuzuqian", "epi_arr_pre", "<a&&</a>[不包含:src=#original=#background#tab-item#节点#线路#福利#推荐#追剧#游客#留言#求片#影视#下载]");
                                                        String strD20 = "播放标题";
                                                        String strD21 = "播放剧集标题";
                                                        String strD22 = "bfbiaotiqian";
                                                        String strD23 = "epi_title";
                                                        StringBuilder sb9 = new StringBuilder();
                                                        sb9.append(">&&</a>[包含:集#清#版#HD#BD#0P#原画#蓝光#字#正片#0p#TC#TS#DVD#CD#期#季#语#话#1#2#3#4#5#6#7#8#9#");
                                                        try {
                                                            sb9.append(strArr[0]);
                                                            sb9.append("]");
                                                            strF2 = F(strD20, strD21, strD22, strD23, sb9.toString());
                                                            strF3 = F("播放链接", "播放剧集链接", "bflianjieqian", "epi_url", "href=\"&&\"[不包含:href=\"/\"#search#show#view#detail#juqing#type#script#Script#read#list#/hot/#index.html#/news/#email#/appxz/#/tags/#.xml#.js#url=http#.app]");
                                                            strD = "href='&&'[不包含:search#show#view#detail#juqing#type#script#Script#read#list#/hot/#index.html#/news/#email#/appxz/#/tags/#.xml#.js#url=http#.app]";
                                                        } catch (Throwable th6) {
                                                            th = th6;
                                                            str27 = strD15;
                                                            str37 = str111;
                                                            str36 = strD16;
                                                            z4 = z5;
                                                            str26 = strD17;
                                                            strD15 = str128;
                                                            strD17 = str8;
                                                            strD = str6;
                                                            arrayListY = arrayList35;
                                                            str28 = str29;
                                                            str29 = str37;
                                                            str30 = str36;
                                                            String str1292 = str110;
                                                            str110 = str126;
                                                            str126 = str1292;
                                                            str31 = str30;
                                                            if (this.m) {
                                                            }
                                                            spiderApi = this.I;
                                                            if (spiderApi != null) {
                                                            }
                                                            if (this.s.indexOf("d") < 0) {
                                                            }
                                                        }
                                                    }
                                                    str38 = strF;
                                                    arrayListY = Y(str35, str38, D("bfyjiequshuzuhou", "epi_arr_suf", ""));
                                                    if (this.m) {
                                                        string4 = arrayListY != null ? arrayListY.toString() : "";
                                                    }
                                                } catch (Throwable th7) {
                                                    th = th7;
                                                    str26 = strD17;
                                                    str27 = strD15;
                                                    strD15 = str128;
                                                    size3 = strD16;
                                                    strD17 = str8;
                                                    strD = str6;
                                                    arrayListY = arrayList35;
                                                    str28 = str29;
                                                    str29 = str111;
                                                }
                                            } catch (Throwable th8) {
                                                th = th8;
                                                i2 = i23;
                                                i3 = i22;
                                                jSONArray = jSONArray7;
                                                arrayList5 = arrayList4;
                                                str26 = strD17;
                                                arrayList6 = arrayList33;
                                                str27 = strD15;
                                                str28 = str22;
                                                strD15 = str128;
                                                str29 = str111;
                                                str32 = strD16;
                                            }
                                            if (size3 >= 1 || !str35.startsWith("{") || !str35.endsWith("}") || str38.length() <= 1 || str38.indexOf(strD13) >= 0 || str38.indexOf("$$") >= 0 || D("bfyjiequshuzuhou", "epi_arr_suf", "").length() >= 1) {
                                                if (str35.startsWith("[") && str35.endsWith("]") && str38.indexOf(strD13) < 0) {
                                                    jSONArray2 = new JSONArray(str35);
                                                }
                                                char c2 = 1;
                                                if (size3 >= 1) {
                                                    if (size3 < c2) {
                                                        size3 = arrayListY.size();
                                                        z5 = false;
                                                    }
                                                    ArrayList arrayList36 = new ArrayList();
                                                    String strD24 = "暂存剧集数";
                                                    String str133 = "";
                                                    String strD25 = strF2;
                                                    i4 = 0;
                                                    while (i4 < size3) {
                                                        if (z16) {
                                                            i5 = i4;
                                                            i4 = (size3 - 1) - i4;
                                                        } else {
                                                            i5 = i4;
                                                        }
                                                        try {
                                                            try {
                                                                try {
                                                                    try {
                                                                        try {
                                                                            if (z5) {
                                                                                try {
                                                                                    String string5 = jSONArray2.getJSONObject(i4) != null ? jSONArray2.getJSONObject(i4).toString() : "";
                                                                                    if (strD25.indexOf(strD13) >= 0) {
                                                                                        strD25 = "name";
                                                                                    }
                                                                                    if (strF3.indexOf(strD13) >= 0) {
                                                                                        strF3 = "url";
                                                                                    }
                                                                                    arrayList9 = arrayList36;
                                                                                    jSONArray3 = jSONArray2;
                                                                                    str37 = str111;
                                                                                    try {
                                                                                        z6 = size3;
                                                                                        String str134 = strD16;
                                                                                        try {
                                                                                            strReplaceAll = u(string5, strD25).replaceAll(strD15, "").replaceAll(str37, "").replaceAll(str134, "").replaceAll(strD17, "");
                                                                                            str40 = strD25;
                                                                                            strU = u(string5, strF3);
                                                                                            str41 = strF3;
                                                                                            str27 = strD15;
                                                                                            if (strReplaceAll.length() >= 1) {
                                                                                                try {
                                                                                                    if (strReplaceAll.equals("null")) {
                                                                                                        strReplaceAll = u(string5, "episode");
                                                                                                    }
                                                                                                    if (strU.length() < 1 || strU.equals("null")) {
                                                                                                        strU = u(string5, "id");
                                                                                                    }
                                                                                                    size3 = str134;
                                                                                                    if (strU.length() < 1) {
                                                                                                        i6 = 1;
                                                                                                        arrayList10 = arrayListY;
                                                                                                        str42 = strD;
                                                                                                        strD15 = str128;
                                                                                                        strD25 = str40;
                                                                                                        strD = str6;
                                                                                                        arrayListY = arrayList35;
                                                                                                        i7 = i5;
                                                                                                        str28 = str29;
                                                                                                        arrayList36 = arrayList9;
                                                                                                        str26 = strD17;
                                                                                                        str29 = str37;
                                                                                                        strD17 = str8;
                                                                                                        String str135 = str110;
                                                                                                        str110 = str126;
                                                                                                        str126 = str135;
                                                                                                        size3 = str134;
                                                                                                    }
                                                                                                    try {
                                                                                                        i4 = i7 + i6;
                                                                                                        arrayList35 = arrayListY;
                                                                                                        str6 = strD;
                                                                                                        str8 = strD17;
                                                                                                        str128 = strD15;
                                                                                                        strD16 = size3;
                                                                                                        size3 = z6;
                                                                                                        str111 = str29;
                                                                                                        strD17 = str26;
                                                                                                        jSONArray2 = jSONArray3;
                                                                                                        strF3 = str41;
                                                                                                        strD15 = str27;
                                                                                                        arrayListY = arrayList10;
                                                                                                        strD = str42;
                                                                                                        str29 = str28;
                                                                                                        String str136 = str110;
                                                                                                        str110 = str126;
                                                                                                        str126 = str136;
                                                                                                    } catch (Throwable th9) {
                                                                                                        th = th9;
                                                                                                        th = th;
                                                                                                        str33 = size3;
                                                                                                        z4 = z5;
                                                                                                        str31 = str33;
                                                                                                        if (this.m) {
                                                                                                        }
                                                                                                        spiderApi = this.I;
                                                                                                        if (spiderApi != null) {
                                                                                                        }
                                                                                                        if (this.s.indexOf("d") < 0) {
                                                                                                        }
                                                                                                    }
                                                                                                } catch (Throwable th10) {
                                                                                                    th = th10;
                                                                                                    th = th;
                                                                                                    str26 = strD17;
                                                                                                    str39 = str29;
                                                                                                    str43 = str134;
                                                                                                    str28 = str39;
                                                                                                    str29 = str37;
                                                                                                    str44 = str43;
                                                                                                    strD15 = str128;
                                                                                                    str45 = str110;
                                                                                                    str46 = str44;
                                                                                                    str110 = str126;
                                                                                                    strD17 = str8;
                                                                                                    arrayListY = arrayList35;
                                                                                                    z4 = z5;
                                                                                                    str126 = str45;
                                                                                                    strD = str6;
                                                                                                    str31 = str46;
                                                                                                    if (this.m) {
                                                                                                    }
                                                                                                    spiderApi = this.I;
                                                                                                    if (spiderApi != null) {
                                                                                                    }
                                                                                                    if (this.s.indexOf("d") < 0) {
                                                                                                    }
                                                                                                }
                                                                                            }
                                                                                        } catch (Throwable th11) {
                                                                                            th = th11;
                                                                                            str27 = strD15;
                                                                                        }
                                                                                    } catch (Throwable th12) {
                                                                                        th = th12;
                                                                                        str27 = strD15;
                                                                                        str36 = strD16;
                                                                                        th = th;
                                                                                        z4 = z5;
                                                                                        str26 = strD17;
                                                                                        strD15 = str128;
                                                                                        strD17 = str8;
                                                                                        strD = str6;
                                                                                        arrayListY = arrayList35;
                                                                                        str28 = str29;
                                                                                        str29 = str37;
                                                                                        str30 = str36;
                                                                                        String str12922 = str110;
                                                                                        str110 = str126;
                                                                                        str126 = str12922;
                                                                                        str31 = str30;
                                                                                        if (this.m) {
                                                                                        }
                                                                                        spiderApi = this.I;
                                                                                        if (spiderApi != null) {
                                                                                        }
                                                                                        if (this.s.indexOf("d") < 0) {
                                                                                        }
                                                                                    }
                                                                                } catch (Throwable th13) {
                                                                                    th = th13;
                                                                                    str27 = strD15;
                                                                                    str37 = str111;
                                                                                }
                                                                            } else {
                                                                                arrayList9 = arrayList36;
                                                                                jSONArray3 = jSONArray2;
                                                                                str27 = strD15;
                                                                                str37 = str111;
                                                                                z6 = size3;
                                                                                String str137 = strD16;
                                                                                if (arrayListY.get(i4).equals("不要")) {
                                                                                    str41 = strF3;
                                                                                    str40 = strD25;
                                                                                } else {
                                                                                    String strReplaceAll7 = Y(arrayListY.get(i4) + "</a>", strD25, B("bfbiaotihou")).get(0).replaceAll(strD17, "");
                                                                                    if (strReplaceAll7.equals("新")) {
                                                                                        strReplaceAll7 = "";
                                                                                    }
                                                                                    strReplaceAll = strReplaceAll7.replaceAll("\\&[a-zA-Z0-9#]{1,10};", "").replaceAll(str37, "").replaceAll(str137, "").trim();
                                                                                    str40 = strD25;
                                                                                    strU = Y(arrayListY.get(i4), strF3, B("bflianjiehou")).get(0).trim();
                                                                                    if (strU != null) {
                                                                                        str41 = strF3;
                                                                                        if (strU.length() < 4 || strU.indexOf("'") >= 0) {
                                                                                        }
                                                                                        if (strU.startsWith("http") && !strU.startsWith("http://127.0.0.1")) {
                                                                                            strU = strU.replace(str126, "");
                                                                                        }
                                                                                        if (!strReplaceAll.equals("不要") && strReplaceAll.length() >= 1 && strU != null && strU.length() >= 4) {
                                                                                            if (B("播放数组").length() < 1) {
                                                                                                size3 = str137;
                                                                                                if (B("播放列表").length() < 1) {
                                                                                                    if (strReplaceAll.indexOf(".php") < 0 && strReplaceAll.indexOf(strU) < 0 && !strReplaceAll.matches("上一?集") && !strReplaceAll.matches("下一?集") && ((strU.startsWith("http://127.0.0.1") || !strU.startsWith("http") || strU.indexOf("url=http") >= 0) && (strU.indexOf("/video/") < 0 || strU.indexOf("play") >= 0 || strU.indexOf("sid") >= 0))) {
                                                                                                        size3 = str137;
                                                                                                        if (!strU.startsWith("magnet:")) {
                                                                                                            size3 = str137;
                                                                                                            if (strU.indexOf(str127) < 0) {
                                                                                                            }
                                                                                                            String str138 = str110;
                                                                                                            str110 = str126;
                                                                                                            str126 = str138;
                                                                                                            str41 = str41;
                                                                                                            str60 = str61;
                                                                                                            str133 = str54;
                                                                                                            arrayList36 = arrayList12;
                                                                                                            str59 = str60;
                                                                                                            i6 = 1;
                                                                                                            strD24 = strD2;
                                                                                                            strD25 = str40;
                                                                                                            i7 = i5;
                                                                                                            size3 = str59;
                                                                                                            i4 = i7 + i6;
                                                                                                            arrayList35 = arrayListY;
                                                                                                            str6 = strD;
                                                                                                            str8 = strD17;
                                                                                                            str128 = strD15;
                                                                                                            strD16 = size3;
                                                                                                            size3 = z6;
                                                                                                            str111 = str29;
                                                                                                            strD17 = str26;
                                                                                                            jSONArray2 = jSONArray3;
                                                                                                            strF3 = str41;
                                                                                                            strD15 = str27;
                                                                                                            arrayListY = arrayList10;
                                                                                                            strD = str42;
                                                                                                            str29 = str28;
                                                                                                            String str1362 = str110;
                                                                                                            str110 = str126;
                                                                                                            str126 = str1362;
                                                                                                        }
                                                                                                    }
                                                                                                }
                                                                                            }
                                                                                        }
                                                                                    } else {
                                                                                        str41 = strF3;
                                                                                    }
                                                                                    strU = Y(arrayListY.get(i4), strD, "").get(0).trim();
                                                                                    if (strU.startsWith("http")) {
                                                                                        strU = strU.replace(str126, "");
                                                                                    }
                                                                                    if (!strReplaceAll.equals("不要")) {
                                                                                        if (B("播放数组").length() < 1) {
                                                                                        }
                                                                                    }
                                                                                }
                                                                                arrayList10 = arrayListY;
                                                                                str42 = strD;
                                                                                strD15 = str128;
                                                                                strD = str6;
                                                                                arrayListY = arrayList35;
                                                                                strD2 = strD24;
                                                                                str28 = str29;
                                                                                arrayList12 = arrayList9;
                                                                                str54 = str133;
                                                                                str26 = strD17;
                                                                                str29 = str37;
                                                                                strD17 = str8;
                                                                                str61 = str137;
                                                                                String str1382 = str110;
                                                                                str110 = str126;
                                                                                str126 = str1382;
                                                                                str41 = str41;
                                                                                str60 = str61;
                                                                                str133 = str54;
                                                                                arrayList36 = arrayList12;
                                                                                str59 = str60;
                                                                                i6 = 1;
                                                                                strD24 = strD2;
                                                                                strD25 = str40;
                                                                                i7 = i5;
                                                                                size3 = str59;
                                                                                i4 = i7 + i6;
                                                                                arrayList35 = arrayListY;
                                                                                str6 = strD;
                                                                                str8 = strD17;
                                                                                str128 = strD15;
                                                                                strD16 = size3;
                                                                                size3 = z6;
                                                                                str111 = str29;
                                                                                strD17 = str26;
                                                                                jSONArray2 = jSONArray3;
                                                                                strF3 = str41;
                                                                                strD15 = str27;
                                                                                arrayListY = arrayList10;
                                                                                strD = str42;
                                                                                str29 = str28;
                                                                                String str13622 = str110;
                                                                                str110 = str126;
                                                                                str126 = str13622;
                                                                            }
                                                                            String strB2 = m.b(strD15, str53);
                                                                            if (arrayList11.toString().replaceAll("\\\\", "").indexOf(strB2) >= 0 || arrayList35.toString().replaceAll("\\\\", "").indexOf(strB2) >= 0) {
                                                                                str28 = str51;
                                                                                strD17 = str8;
                                                                                strD = str6;
                                                                                arrayListY = arrayList35;
                                                                                arrayList12 = arrayList11;
                                                                                str54 = str133;
                                                                                strD2 = str48;
                                                                                str61 = size3;
                                                                                String str13822 = str110;
                                                                                str110 = str126;
                                                                                str126 = str13822;
                                                                                str41 = str41;
                                                                                str60 = str61;
                                                                                str133 = str54;
                                                                                arrayList36 = arrayList12;
                                                                                str59 = str60;
                                                                                i6 = 1;
                                                                                strD24 = strD2;
                                                                                strD25 = str40;
                                                                                i7 = i5;
                                                                                size3 = str59;
                                                                                i4 = i7 + i6;
                                                                                arrayList35 = arrayListY;
                                                                                str6 = strD;
                                                                                str8 = strD17;
                                                                                str128 = strD15;
                                                                                strD16 = size3;
                                                                                size3 = z6;
                                                                                str111 = str29;
                                                                                strD17 = str26;
                                                                                jSONArray2 = jSONArray3;
                                                                                strF3 = str41;
                                                                                strD15 = str27;
                                                                                arrayListY = arrayList10;
                                                                                strD = str42;
                                                                                str29 = str28;
                                                                                String str136222 = str110;
                                                                                str110 = str126;
                                                                                str126 = str136222;
                                                                            } else if (!z5) {
                                                                                try {
                                                                                    if (strTrim2.isEmpty() && strB2.matches(".*[/-]\\d+-.*") && strB2.indexOf("sid/") < 0) {
                                                                                        str28 = str51;
                                                                                        str55 = strB2;
                                                                                        str56 = strTrim2;
                                                                                        try {
                                                                                            if (!F("倒序", "倒序播放", "epi_reverse", "是否反转选集序列", "").isEmpty() || this.s.indexOf("d") >= 0 || str48.isEmpty() || !arrayList11.isEmpty()) {
                                                                                                str45 = str110;
                                                                                            } else {
                                                                                                str45 = str110;
                                                                                                try {
                                                                                                    String strReplaceAll8 = str55.replaceAll(".*[/-]\\d{1,2}-(?:nid-)?(?:num-)?(\\d{1,4})(?:\\.html)?.*", str45);
                                                                                                    if (strReplaceAll8 != null && strReplaceAll8.length() > 0 && Integer.parseInt(strReplaceAll8) > 1) {
                                                                                                        str57 = str48;
                                                                                                        if (str57.equals("暂存剧集数")) {
                                                                                                            z7 = true;
                                                                                                            i8 = 1;
                                                                                                        } else if (Integer.parseInt(strReplaceAll8) > Integer.parseInt(str57)) {
                                                                                                            i8 = 1;
                                                                                                            z7 = false;
                                                                                                            strReplaceAll8 = "";
                                                                                                        }
                                                                                                        z16 = z7;
                                                                                                        str110 = str126;
                                                                                                        strD17 = str8;
                                                                                                        arrayListY = arrayList35;
                                                                                                        arrayList36 = arrayList11;
                                                                                                        strD24 = strReplaceAll8;
                                                                                                        i6 = i8;
                                                                                                        i7 = -1;
                                                                                                        str126 = str45;
                                                                                                        strD25 = str40;
                                                                                                        strD = str6;
                                                                                                        size3 = size3;
                                                                                                        i4 = i7 + i6;
                                                                                                        arrayList35 = arrayListY;
                                                                                                        str6 = strD;
                                                                                                        str8 = strD17;
                                                                                                        str128 = strD15;
                                                                                                        strD16 = size3;
                                                                                                        size3 = z6;
                                                                                                        str111 = str29;
                                                                                                        strD17 = str26;
                                                                                                        jSONArray2 = jSONArray3;
                                                                                                        strF3 = str41;
                                                                                                        strD15 = str27;
                                                                                                        arrayListY = arrayList10;
                                                                                                        strD = str42;
                                                                                                        str29 = str28;
                                                                                                        String str1362222 = str110;
                                                                                                        str110 = str126;
                                                                                                        str126 = str1362222;
                                                                                                    }
                                                                                                    strReplaceAll2 = str55.replaceAll(".*[/-](\\d{1,2})-(?:nid-)?(?:num-)?\\d{1,4}(?:\\.html)?.*", str45);
                                                                                                    strD2 = str57;
                                                                                                    str110 = str126;
                                                                                                    arrayList12 = arrayList11;
                                                                                                    str126 = str45;
                                                                                                    if (str25.length() >= 1) {
                                                                                                        strD = str6;
                                                                                                        arrayListY = arrayList35;
                                                                                                        str58 = str133;
                                                                                                        str133 = str58;
                                                                                                        arrayList36 = arrayList12;
                                                                                                        StringBuilder sb10 = new StringBuilder(str49);
                                                                                                        strD17 = str8;
                                                                                                        sb10.append(strD17);
                                                                                                        sb10.append(str55);
                                                                                                        arrayList36.add(sb10.toString());
                                                                                                        str59 = size3;
                                                                                                        i6 = 1;
                                                                                                        strD24 = strD2;
                                                                                                        strD25 = str40;
                                                                                                        i7 = i5;
                                                                                                        size3 = str59;
                                                                                                        i4 = i7 + i6;
                                                                                                        arrayList35 = arrayListY;
                                                                                                        str6 = strD;
                                                                                                        str8 = strD17;
                                                                                                        str128 = strD15;
                                                                                                        strD16 = size3;
                                                                                                        size3 = z6;
                                                                                                        str111 = str29;
                                                                                                        strD17 = str26;
                                                                                                        jSONArray2 = jSONArray3;
                                                                                                        strF3 = str41;
                                                                                                        strD15 = str27;
                                                                                                        arrayListY = arrayList10;
                                                                                                        strD = str42;
                                                                                                        str29 = str28;
                                                                                                        String str13622222 = str110;
                                                                                                        str110 = str126;
                                                                                                        str126 = str13622222;
                                                                                                    }
                                                                                                } catch (Throwable th14) {
                                                                                                    th = th14;
                                                                                                    th = th;
                                                                                                    str46 = size3;
                                                                                                    str110 = str126;
                                                                                                    strD17 = str8;
                                                                                                    arrayListY = arrayList35;
                                                                                                    z4 = z5;
                                                                                                    str126 = str45;
                                                                                                    strD = str6;
                                                                                                    str31 = str46;
                                                                                                    if (this.m) {
                                                                                                    }
                                                                                                    spiderApi = this.I;
                                                                                                    if (spiderApi != null) {
                                                                                                    }
                                                                                                    if (this.s.indexOf("d") < 0) {
                                                                                                    }
                                                                                                }
                                                                                            }
                                                                                            str57 = str48;
                                                                                            strReplaceAll2 = str55.replaceAll(".*[/-](\\d{1,2})-(?:nid-)?(?:num-)?\\d{1,4}(?:\\.html)?.*", str45);
                                                                                            strD2 = str57;
                                                                                            str110 = str126;
                                                                                            arrayList12 = arrayList11;
                                                                                            str126 = str45;
                                                                                            if (str25.length() >= 1) {
                                                                                            }
                                                                                        } catch (Throwable th15) {
                                                                                            th = th15;
                                                                                            str45 = str110;
                                                                                            th = th;
                                                                                            str46 = size3;
                                                                                            str110 = str126;
                                                                                            strD17 = str8;
                                                                                            arrayListY = arrayList35;
                                                                                            z4 = z5;
                                                                                            str126 = str45;
                                                                                            strD = str6;
                                                                                            str31 = str46;
                                                                                            if (this.m) {
                                                                                            }
                                                                                            spiderApi = this.I;
                                                                                            if (spiderApi != null) {
                                                                                            }
                                                                                            if (this.s.indexOf("d") < 0) {
                                                                                            }
                                                                                        }
                                                                                    } else {
                                                                                        str56 = strTrim2;
                                                                                        str28 = str51;
                                                                                        String str139 = str110;
                                                                                        str55 = strB2;
                                                                                        if (!z5) {
                                                                                            try {
                                                                                                try {
                                                                                                    if (!str56.isEmpty() || str55.indexOf("sid/") < 0) {
                                                                                                        strD2 = str48;
                                                                                                        str110 = str126;
                                                                                                        str126 = str139;
                                                                                                        if (B("播放数组").length() >= 1 || B("播放列表").length() >= 1 || arrayList11.size() <= 0) {
                                                                                                            arrayList12 = arrayList11;
                                                                                                        } else {
                                                                                                            arrayList12 = arrayList11;
                                                                                                            if (((String) arrayList12.get(0)).indexOf("sid/") >= 0 || ((String) arrayList12.get(0)).matches(".*[/-]\\d{1,2}-.*")) {
                                                                                                                strD17 = str8;
                                                                                                                strD = str6;
                                                                                                                arrayListY = arrayList35;
                                                                                                                str54 = str133;
                                                                                                                str60 = size3;
                                                                                                                str133 = str54;
                                                                                                                arrayList36 = arrayList12;
                                                                                                                str59 = str60;
                                                                                                                i6 = 1;
                                                                                                                strD24 = strD2;
                                                                                                                strD25 = str40;
                                                                                                                i7 = i5;
                                                                                                                size3 = str59;
                                                                                                                i4 = i7 + i6;
                                                                                                                arrayList35 = arrayListY;
                                                                                                                str6 = strD;
                                                                                                                str8 = strD17;
                                                                                                                str128 = strD15;
                                                                                                                strD16 = size3;
                                                                                                                size3 = z6;
                                                                                                                str111 = str29;
                                                                                                                strD17 = str26;
                                                                                                                jSONArray2 = jSONArray3;
                                                                                                                strF3 = str41;
                                                                                                                strD15 = str27;
                                                                                                                arrayListY = arrayList10;
                                                                                                                strD = str42;
                                                                                                                str29 = str28;
                                                                                                                String str136222222 = str110;
                                                                                                                str110 = str126;
                                                                                                                str126 = str136222222;
                                                                                                            }
                                                                                                        }
                                                                                                        strReplaceAll2 = "";
                                                                                                    } else {
                                                                                                        str110 = str126;
                                                                                                        str126 = str139;
                                                                                                        if (!F("倒序", "倒序播放", "epi_reverse", "是否反转选集序列", "").isEmpty() || this.s.indexOf("d") >= 0 || str48.isEmpty() || !arrayList11.isEmpty() || (strReplaceAll3 = str55.replaceAll(".*sid/\\d{1,2}/\\w{3}/(\\d{1,4}).*", str126)) == null || strReplaceAll3.length() <= 0 || Integer.parseInt(strReplaceAll3) <= 1) {
                                                                                                            strD2 = str48;
                                                                                                        } else {
                                                                                                            strD2 = str48;
                                                                                                            if (strD2.equals("暂存剧集数")) {
                                                                                                                i7 = -1;
                                                                                                                strD25 = str40;
                                                                                                                strD17 = str8;
                                                                                                                strD = str6;
                                                                                                                arrayListY = arrayList35;
                                                                                                                arrayList36 = arrayList11;
                                                                                                                z16 = true;
                                                                                                                strD24 = strReplaceAll3;
                                                                                                                i6 = 1;
                                                                                                                size3 = size3;
                                                                                                            } else if (Integer.parseInt(strReplaceAll3) > Integer.parseInt(strD2)) {
                                                                                                                i7 = -1;
                                                                                                                i6 = 1;
                                                                                                                strD25 = str40;
                                                                                                                strD17 = str8;
                                                                                                                strD = str6;
                                                                                                                arrayListY = arrayList35;
                                                                                                                arrayList36 = arrayList11;
                                                                                                                z16 = false;
                                                                                                                strD24 = "";
                                                                                                                size3 = size3;
                                                                                                            }
                                                                                                            i4 = i7 + i6;
                                                                                                            arrayList35 = arrayListY;
                                                                                                            str6 = strD;
                                                                                                            str8 = strD17;
                                                                                                            str128 = strD15;
                                                                                                            strD16 = size3;
                                                                                                            size3 = z6;
                                                                                                            str111 = str29;
                                                                                                            strD17 = str26;
                                                                                                            jSONArray2 = jSONArray3;
                                                                                                            strF3 = str41;
                                                                                                            strD15 = str27;
                                                                                                            arrayListY = arrayList10;
                                                                                                            strD = str42;
                                                                                                            str29 = str28;
                                                                                                            String str1362222222 = str110;
                                                                                                            str110 = str126;
                                                                                                            str126 = str1362222222;
                                                                                                        }
                                                                                                        strReplaceAll2 = str55.replaceAll(".*sid/(\\d{1,2})/.*", str126);
                                                                                                        arrayList12 = arrayList11;
                                                                                                    }
                                                                                                    if (str25.length() >= 1 || z5) {
                                                                                                        strD = str6;
                                                                                                        arrayListY = arrayList35;
                                                                                                        str58 = str133;
                                                                                                        str133 = str58;
                                                                                                        arrayList36 = arrayList12;
                                                                                                        try {
                                                                                                            StringBuilder sb102 = new StringBuilder(str49);
                                                                                                            strD17 = str8;
                                                                                                            sb102.append(strD17);
                                                                                                            sb102.append(str55);
                                                                                                            arrayList36.add(sb102.toString());
                                                                                                            str59 = size3;
                                                                                                            i6 = 1;
                                                                                                            strD24 = strD2;
                                                                                                            strD25 = str40;
                                                                                                            i7 = i5;
                                                                                                            size3 = str59;
                                                                                                            i4 = i7 + i6;
                                                                                                            arrayList35 = arrayListY;
                                                                                                            str6 = strD;
                                                                                                            str8 = strD17;
                                                                                                            str128 = strD15;
                                                                                                            strD16 = size3;
                                                                                                            size3 = z6;
                                                                                                            str111 = str29;
                                                                                                            strD17 = str26;
                                                                                                            jSONArray2 = jSONArray3;
                                                                                                            strF3 = str41;
                                                                                                            strD15 = str27;
                                                                                                            arrayListY = arrayList10;
                                                                                                            strD = str42;
                                                                                                            str29 = str28;
                                                                                                            String str13622222222 = str110;
                                                                                                            str110 = str126;
                                                                                                            str126 = str13622222222;
                                                                                                        } catch (Throwable th16) {
                                                                                                            th = th16;
                                                                                                            strD17 = str8;
                                                                                                            th = th;
                                                                                                            str33 = size3;
                                                                                                            z4 = z5;
                                                                                                            str31 = str33;
                                                                                                            if (this.m) {
                                                                                                            }
                                                                                                            spiderApi = this.I;
                                                                                                            if (spiderApi != null) {
                                                                                                            }
                                                                                                            if (this.s.indexOf("d") < 0) {
                                                                                                            }
                                                                                                        }
                                                                                                    } else {
                                                                                                        try {
                                                                                                            if (str56.isEmpty() && strReplaceAll2.length() > 0) {
                                                                                                                str58 = str133;
                                                                                                                if (str58.equals(strReplaceAll2) || str55.equals(strReplaceAll2)) {
                                                                                                                    strD = str6;
                                                                                                                    arrayListY = arrayList35;
                                                                                                                } else {
                                                                                                                    if (arrayList12.isEmpty()) {
                                                                                                                        strD = str6;
                                                                                                                        arrayListY = arrayList35;
                                                                                                                        arrayList36 = arrayList12;
                                                                                                                    } else if (((String) arrayList12.get(0)).indexOf("sid/") < 0) {
                                                                                                                        try {
                                                                                                                            if (((String) arrayList12.get(0)).indexOf("play") >= 0 || ((String) arrayList12.get(0)).matches(".*[/-]\\d{1,2}-.*")) {
                                                                                                                                if (arrayList12.size() > 1) {
                                                                                                                                    for (int size4 = arrayList12.size() - 1; size4 >= 0; size4--) {
                                                                                                                                        if (((String) arrayList12.get(size4)).split("\\$")[0].equals(strArr[0]) && arrayList12.size() > 1) {
                                                                                                                                            arrayList12.remove(size4);
                                                                                                                                        }
                                                                                                                                    }
                                                                                                                                }
                                                                                                                                strD = str6;
                                                                                                                                try {
                                                                                                                                    arrayListY = arrayList35;
                                                                                                                                    try {
                                                                                                                                        arrayListY.add(TextUtils.join(strD, arrayList12));
                                                                                                                                    } catch (Throwable th17) {
                                                                                                                                        th = th17;
                                                                                                                                        th = th;
                                                                                                                                        str34 = size3;
                                                                                                                                        strD17 = str8;
                                                                                                                                        str33 = str34;
                                                                                                                                        z4 = z5;
                                                                                                                                        str31 = str33;
                                                                                                                                        if (this.m) {
                                                                                                                                        }
                                                                                                                                        spiderApi = this.I;
                                                                                                                                        if (spiderApi != null) {
                                                                                                                                        }
                                                                                                                                        if (this.s.indexOf("d") < 0) {
                                                                                                                                        }
                                                                                                                                    }
                                                                                                                                } catch (Throwable th18) {
                                                                                                                                    th = th18;
                                                                                                                                    arrayListY = arrayList35;
                                                                                                                                    th = th;
                                                                                                                                    str34 = size3;
                                                                                                                                    strD17 = str8;
                                                                                                                                    str33 = str34;
                                                                                                                                    z4 = z5;
                                                                                                                                    str31 = str33;
                                                                                                                                    if (this.m) {
                                                                                                                                    }
                                                                                                                                    spiderApi = this.I;
                                                                                                                                    if (spiderApi != null) {
                                                                                                                                    }
                                                                                                                                    if (this.s.indexOf("d") < 0) {
                                                                                                                                    }
                                                                                                                                }
                                                                                                                            } else {
                                                                                                                                strD = str6;
                                                                                                                                arrayListY = arrayList35;
                                                                                                                            }
                                                                                                                            strD2 = "暂存剧集数";
                                                                                                                            arrayList36 = new ArrayList();
                                                                                                                        } catch (Throwable th19) {
                                                                                                                            th2 = th19;
                                                                                                                            th = th2;
                                                                                                                            strD = str6;
                                                                                                                            arrayListY = arrayList35;
                                                                                                                            str34 = size3;
                                                                                                                            strD17 = str8;
                                                                                                                            str33 = str34;
                                                                                                                            z4 = z5;
                                                                                                                            str31 = str33;
                                                                                                                            if (this.m) {
                                                                                                                            }
                                                                                                                            spiderApi = this.I;
                                                                                                                            if (spiderApi != null) {
                                                                                                                            }
                                                                                                                            if (this.s.indexOf("d") < 0) {
                                                                                                                            }
                                                                                                                        }
                                                                                                                    }
                                                                                                                    str133 = strReplaceAll2;
                                                                                                                    StringBuilder sb1022 = new StringBuilder(str49);
                                                                                                                    strD17 = str8;
                                                                                                                    sb1022.append(strD17);
                                                                                                                    sb1022.append(str55);
                                                                                                                    arrayList36.add(sb1022.toString());
                                                                                                                    str59 = size3;
                                                                                                                    i6 = 1;
                                                                                                                    strD24 = strD2;
                                                                                                                    strD25 = str40;
                                                                                                                    i7 = i5;
                                                                                                                    size3 = str59;
                                                                                                                    i4 = i7 + i6;
                                                                                                                    arrayList35 = arrayListY;
                                                                                                                    str6 = strD;
                                                                                                                    str8 = strD17;
                                                                                                                    str128 = strD15;
                                                                                                                    strD16 = size3;
                                                                                                                    size3 = z6;
                                                                                                                    str111 = str29;
                                                                                                                    strD17 = str26;
                                                                                                                    jSONArray2 = jSONArray3;
                                                                                                                    strF3 = str41;
                                                                                                                    strD15 = str27;
                                                                                                                    arrayListY = arrayList10;
                                                                                                                    strD = str42;
                                                                                                                    str29 = str28;
                                                                                                                    String str136222222222 = str110;
                                                                                                                    str110 = str126;
                                                                                                                    str126 = str136222222222;
                                                                                                                }
                                                                                                            }
                                                                                                            str133 = str58;
                                                                                                            arrayList36 = arrayList12;
                                                                                                            StringBuilder sb10222 = new StringBuilder(str49);
                                                                                                            strD17 = str8;
                                                                                                            sb10222.append(strD17);
                                                                                                            sb10222.append(str55);
                                                                                                            arrayList36.add(sb10222.toString());
                                                                                                            str59 = size3;
                                                                                                            i6 = 1;
                                                                                                            strD24 = strD2;
                                                                                                            strD25 = str40;
                                                                                                            i7 = i5;
                                                                                                            size3 = str59;
                                                                                                            i4 = i7 + i6;
                                                                                                            arrayList35 = arrayListY;
                                                                                                            str6 = strD;
                                                                                                            str8 = strD17;
                                                                                                            str128 = strD15;
                                                                                                            strD16 = size3;
                                                                                                            size3 = z6;
                                                                                                            str111 = str29;
                                                                                                            strD17 = str26;
                                                                                                            jSONArray2 = jSONArray3;
                                                                                                            strF3 = str41;
                                                                                                            strD15 = str27;
                                                                                                            arrayListY = arrayList10;
                                                                                                            strD = str42;
                                                                                                            str29 = str28;
                                                                                                            String str1362222222222 = str110;
                                                                                                            str110 = str126;
                                                                                                            str126 = str1362222222222;
                                                                                                        } catch (Throwable th20) {
                                                                                                            th = th20;
                                                                                                            strD = str6;
                                                                                                        }
                                                                                                    }
                                                                                                } catch (Throwable th21) {
                                                                                                    th = th21;
                                                                                                    strD17 = str8;
                                                                                                    strD = str6;
                                                                                                    arrayListY = arrayList35;
                                                                                                }
                                                                                            } catch (Throwable th22) {
                                                                                                th2 = th22;
                                                                                                str110 = str126;
                                                                                                str126 = str139;
                                                                                                th = th2;
                                                                                                strD = str6;
                                                                                                arrayListY = arrayList35;
                                                                                                str34 = size3;
                                                                                                strD17 = str8;
                                                                                                str33 = str34;
                                                                                                z4 = z5;
                                                                                                str31 = str33;
                                                                                                if (this.m) {
                                                                                                }
                                                                                                spiderApi = this.I;
                                                                                                if (spiderApi != null) {
                                                                                                }
                                                                                                if (this.s.indexOf("d") < 0) {
                                                                                                }
                                                                                            }
                                                                                        }
                                                                                    }
                                                                                } catch (Throwable th23) {
                                                                                    th = th23;
                                                                                    str28 = str51;
                                                                                }
                                                                            }
                                                                        } catch (Throwable th24) {
                                                                            th = th24;
                                                                            str28 = str51;
                                                                            str32 = size3;
                                                                            strD17 = str8;
                                                                            strD = str6;
                                                                            arrayListY = arrayList35;
                                                                            size3 = str32;
                                                                            String str140 = str110;
                                                                            str110 = str126;
                                                                            str126 = str140;
                                                                            th = th;
                                                                            str33 = size3;
                                                                            z4 = z5;
                                                                            str31 = str33;
                                                                            if (this.m) {
                                                                            }
                                                                            spiderApi = this.I;
                                                                            if (spiderApi != null) {
                                                                            }
                                                                            if (this.s.indexOf("d") < 0) {
                                                                            }
                                                                        }
                                                                        if (F("播放链接后缀", "播放剧集链接后缀", "bfhouzhui", "epiurl_suffix", "").length() > 0) {
                                                                            try {
                                                                                strTrim2 = Y(str51, F("播放链接后缀", "播放剧集链接后缀", "bfhouzhui", "epiurl_suffix", ""), "").get(0).trim();
                                                                            } catch (Throwable th25) {
                                                                                th = th25;
                                                                                str28 = str51;
                                                                                str44 = size3;
                                                                                strD15 = str128;
                                                                                str45 = str110;
                                                                                str46 = str44;
                                                                                str110 = str126;
                                                                                strD17 = str8;
                                                                                arrayListY = arrayList35;
                                                                                z4 = z5;
                                                                                str126 = str45;
                                                                                strD = str6;
                                                                                str31 = str46;
                                                                                if (this.m) {
                                                                                }
                                                                                spiderApi = this.I;
                                                                                if (spiderApi != null) {
                                                                                }
                                                                                if (this.s.indexOf("d") < 0) {
                                                                                }
                                                                            }
                                                                        } else {
                                                                            strTrim2 = "";
                                                                        }
                                                                        str53 = (str52.length() < 1 || str47.startsWith("http")) ? str47 + strTrim2 : str52 + str47 + strTrim2;
                                                                        strD15 = str128;
                                                                    } catch (Throwable th26) {
                                                                        th = th26;
                                                                        str28 = str51;
                                                                        strD15 = str128;
                                                                        str32 = size3;
                                                                        strD17 = str8;
                                                                        strD = str6;
                                                                        arrayListY = arrayList35;
                                                                        size3 = str32;
                                                                        String str1402 = str110;
                                                                        str110 = str126;
                                                                        str126 = str1402;
                                                                        th = th;
                                                                        str33 = size3;
                                                                        z4 = z5;
                                                                        str31 = str33;
                                                                        if (this.m) {
                                                                        }
                                                                        spiderApi = this.I;
                                                                        if (spiderApi != null) {
                                                                        }
                                                                        if (this.s.indexOf("d") < 0) {
                                                                        }
                                                                    }
                                                                    str52 = strTrim;
                                                                    str29 = str37;
                                                                    str51 = str50;
                                                                } catch (Throwable th27) {
                                                                    th = th27;
                                                                    str28 = str50;
                                                                    str29 = str37;
                                                                }
                                                                if (F("播放链接前缀", "播放剧集链接前缀", "bfqianzhui", "epiurl_prefix", "").length() > 0) {
                                                                    try {
                                                                        str50 = str29;
                                                                        try {
                                                                            strTrim = Y(str50, F("播放链接前缀", "播放剧集链接前缀", "bfqianzhui", "epiurl_prefix", ""), "").get(0).trim();
                                                                        } catch (Throwable th28) {
                                                                            th = th28;
                                                                            str29 = str37;
                                                                            str51 = str50;
                                                                            str28 = str51;
                                                                            str44 = size3;
                                                                            strD15 = str128;
                                                                            str45 = str110;
                                                                            str46 = str44;
                                                                            str110 = str126;
                                                                            strD17 = str8;
                                                                            arrayListY = arrayList35;
                                                                            z4 = z5;
                                                                            str126 = str45;
                                                                            strD = str6;
                                                                            str31 = str46;
                                                                            if (this.m) {
                                                                            }
                                                                            spiderApi = this.I;
                                                                            if (spiderApi != null) {
                                                                            }
                                                                            if (this.s.indexOf("d") < 0) {
                                                                            }
                                                                        }
                                                                    } catch (Throwable th29) {
                                                                        str39 = str29;
                                                                        th = th29;
                                                                        str43 = size3;
                                                                        str28 = str39;
                                                                        str29 = str37;
                                                                        str44 = str43;
                                                                        strD15 = str128;
                                                                        str45 = str110;
                                                                        str46 = str44;
                                                                        str110 = str126;
                                                                        strD17 = str8;
                                                                        arrayListY = arrayList35;
                                                                        z4 = z5;
                                                                        str126 = str45;
                                                                        strD = str6;
                                                                        str31 = str46;
                                                                        if (this.m) {
                                                                        }
                                                                        spiderApi = this.I;
                                                                        if (spiderApi != null) {
                                                                        }
                                                                        if (this.s.indexOf("d") < 0) {
                                                                        }
                                                                    }
                                                                } else {
                                                                    str50 = str29;
                                                                    strTrim = "";
                                                                }
                                                            } catch (Throwable th30) {
                                                                th = th30;
                                                                strD15 = str128;
                                                                strD17 = str8;
                                                                strD = str6;
                                                                arrayListY = arrayList35;
                                                                str28 = str29;
                                                                str29 = str37;
                                                                size3 = size3;
                                                                String str14022 = str110;
                                                                str110 = str126;
                                                                str126 = str14022;
                                                                th = th;
                                                                str33 = size3;
                                                                z4 = z5;
                                                                str31 = str33;
                                                                if (this.m) {
                                                                }
                                                                spiderApi = this.I;
                                                                if (spiderApi != null) {
                                                                }
                                                                if (this.s.indexOf("d") < 0) {
                                                                }
                                                            }
                                                            str48 = strD24;
                                                            arrayList11 = arrayList9;
                                                            str26 = strD17;
                                                            str49 = strReplaceAll;
                                                            arrayList10 = arrayListY;
                                                            str42 = strD;
                                                        } catch (Throwable th31) {
                                                            th = th31;
                                                            str26 = strD17;
                                                        }
                                                        str47 = strU;
                                                    }
                                                    arrayList8 = arrayList36;
                                                    str26 = strD17;
                                                    str27 = strD15;
                                                    strD15 = str128;
                                                    str31 = strD16;
                                                    strD17 = str8;
                                                    strD = str6;
                                                    arrayListY = arrayList35;
                                                    str28 = str29;
                                                    str29 = str111;
                                                    String str141 = str110;
                                                    str110 = str126;
                                                    str126 = str141;
                                                    if (B("播放数组").length() < 1 && ((((String) arrayList8.get(0)).indexOf("sid/") >= 0 || ((String) arrayList8.get(0)).indexOf("play") >= 0 || ((String) arrayList8.get(0)).matches(".*[/-]\\d{1,2}-.*")) && arrayListY.size() > 0 && arrayListY.get(0).indexOf("sid/") < 0 && arrayListY.get(0).indexOf("play") < 0 && !arrayListY.get(0).matches(".*[/-]\\d{1,2}-.*"))) {
                                                        arrayListY.remove(0);
                                                    }
                                                    int i24 = 1;
                                                    if (arrayList8.size() > 1) {
                                                        int size5 = arrayList8.size() - 1;
                                                        while (size5 >= 0) {
                                                            if (arrayList8.size() > i24 && ((String) arrayList8.get(size5)).split("\\$")[0].equals(strArr[0])) {
                                                                arrayList8.remove(size5);
                                                            }
                                                            size5--;
                                                            i24 = 1;
                                                        }
                                                    }
                                                    arrayListY.add(TextUtils.join(strD, arrayList8));
                                                    arrayList7 = arrayList28;
                                                    z4 = z5;
                                                } else if (jSONArray2 == null || jSONArray2.length() <= 0) {
                                                    c2 = 1;
                                                    if (size3 < c2) {
                                                    }
                                                    ArrayList arrayList362 = new ArrayList();
                                                    String strD242 = "暂存剧集数";
                                                    String str1332 = "";
                                                    String strD252 = strF2;
                                                    i4 = 0;
                                                    while (i4 < size3) {
                                                    }
                                                    arrayList8 = arrayList362;
                                                    str26 = strD17;
                                                    str27 = strD15;
                                                    strD15 = str128;
                                                    str31 = strD16;
                                                    strD17 = str8;
                                                    strD = str6;
                                                    arrayListY = arrayList35;
                                                    str28 = str29;
                                                    str29 = str111;
                                                    String str1412 = str110;
                                                    str110 = str126;
                                                    str126 = str1412;
                                                    if (B("播放数组").length() < 1) {
                                                        arrayListY.remove(0);
                                                    }
                                                    int i242 = 1;
                                                    if (arrayList8.size() > 1) {
                                                    }
                                                    arrayListY.add(TextUtils.join(strD, arrayList8));
                                                    arrayList7 = arrayList28;
                                                    z4 = z5;
                                                } else {
                                                    size3 = jSONArray2.length();
                                                    z5 = true;
                                                    ArrayList arrayList3622 = new ArrayList();
                                                    String strD2422 = "暂存剧集数";
                                                    String str13322 = "";
                                                    String strD2522 = strF2;
                                                    i4 = 0;
                                                    while (i4 < size3) {
                                                    }
                                                    arrayList8 = arrayList3622;
                                                    str26 = strD17;
                                                    str27 = strD15;
                                                    strD15 = str128;
                                                    str31 = strD16;
                                                    strD17 = str8;
                                                    strD = str6;
                                                    arrayListY = arrayList35;
                                                    str28 = str29;
                                                    str29 = str111;
                                                    String str14122 = str110;
                                                    str110 = str126;
                                                    str126 = str14122;
                                                    if (B("播放数组").length() < 1) {
                                                    }
                                                    int i2422 = 1;
                                                    if (arrayList8.size() > 1) {
                                                    }
                                                    arrayListY.add(TextUtils.join(strD, arrayList8));
                                                    arrayList7 = arrayList28;
                                                    z4 = z5;
                                                }
                                                i23 = i2 + 1;
                                                arrayList28 = arrayList7;
                                                arrayList35 = arrayListY;
                                                str6 = strD;
                                                str8 = strD17;
                                                str128 = strD15;
                                                strD16 = str31;
                                                i22 = i3;
                                                jSONArray7 = jSONArray;
                                                arrayList4 = arrayList5;
                                                arrayList33 = arrayList6;
                                                str111 = str29;
                                                strD17 = str26;
                                                strD15 = str27;
                                                str22 = str28;
                                                String str1302 = str110;
                                                str110 = str126;
                                                str126 = str1302;
                                            } else {
                                                jSONArrayT = t(str35, str38);
                                            }
                                            jSONArray2 = jSONArrayT;
                                            char c22 = 1;
                                            if (size3 >= 1) {
                                            }
                                            i23 = i2 + 1;
                                            arrayList28 = arrayList7;
                                            arrayList35 = arrayListY;
                                            str6 = strD;
                                            str8 = strD17;
                                            str128 = strD15;
                                            strD16 = str31;
                                            i22 = i3;
                                            jSONArray7 = jSONArray;
                                            arrayList4 = arrayList5;
                                            arrayList33 = arrayList6;
                                            str111 = str29;
                                            strD17 = str26;
                                            strD15 = str27;
                                            str22 = str28;
                                            String str13022 = str110;
                                            str110 = str126;
                                            str126 = str13022;
                                        }
                                        ArrayList arrayList37 = arrayList33;
                                        String str142 = strD15;
                                        String str143 = str128;
                                        i = i19 + 1;
                                        arrayList30 = arrayList35;
                                        str2 = str127;
                                        str107 = str143;
                                        strReplaceAll6 = str126;
                                        arrayList29 = arrayList34;
                                        arrayList = arrayList37;
                                        strD17 = strD17;
                                        strD15 = str142;
                                        str11322222 = str22;
                                        str110 = str110;
                                        str11222222 = string4;
                                    }
                                    str9 = strD17;
                                    String str11422222 = str11222222;
                                    str10 = strD15;
                                    String str11522222 = str2;
                                    str11 = str110;
                                    str12 = str111;
                                    String str11622222 = strD16;
                                    ArrayList arrayList3122222 = arrayList;
                                    arrayList2 = arrayList30;
                                    String str11722222 = str8;
                                    str13 = str6;
                                    str14 = str107;
                                    for (size = arrayList2.size() - 1; size >= 0; size--) {
                                        if (arrayList2.get(size).isEmpty()) {
                                            arrayList2.remove(size);
                                        }
                                    }
                                    if (arrayList2.size() > 1) {
                                        for (int size6 = arrayList2.size() - 1; size6 >= 0; size6--) {
                                            if (arrayList2.get(size6).indexOf(strArr[0]) >= 0 && arrayList2.size() > 1) {
                                                arrayList2.remove(size6);
                                            }
                                        }
                                    }
                                    if (arrayList2.size() >= 1) {
                                        ArrayList<String> arrayListY6 = Y(str11322222, "magnet:&&\"", "");
                                        if (arrayListY6.size() > 0) {
                                            ArrayList arrayList38 = new ArrayList();
                                            int i25 = 0;
                                            int i26 = 0;
                                            while (i25 < arrayListY6.size()) {
                                                String str144 = str11322222;
                                                if (arrayListY6.get(i25).length() > 15) {
                                                    int i27 = i26 + 1;
                                                    str20 = str11622222;
                                                    StringBuilder sb11 = new StringBuilder();
                                                    str19 = str11522222;
                                                    sb11.append("磁力");
                                                    sb11.append(i27);
                                                    StringBuilder sb12 = new StringBuilder(sb11.toString());
                                                    sb12.append(str11722222);
                                                    sb12.append("magnet:" + arrayListY6.get(i25));
                                                    arrayList38.add(sb12.toString());
                                                    i26 = i27;
                                                } else {
                                                    str19 = str11522222;
                                                    str20 = str11622222;
                                                }
                                                i25++;
                                                str11322222 = str144;
                                                str11522222 = str19;
                                                str11622222 = str20;
                                            }
                                            str15 = str11322222;
                                            str16 = str11522222;
                                            strD16 = str11622222;
                                            if (arrayList38.size() > 0) {
                                                arrayList2.add(TextUtils.join(str13, arrayList38));
                                                arrayList3 = arrayList3122222;
                                                arrayList3.add(strArr[0]);
                                            }
                                            str17 = str15;
                                            str18 = str11422222;
                                        } else {
                                            str15 = str11322222;
                                            str16 = str11522222;
                                            strD16 = str11622222;
                                        }
                                        arrayList3 = arrayList3122222;
                                        str17 = str15;
                                        str18 = str11422222;
                                    }
                                    strB = B("跳转详情");
                                    if (strB.length() > 1) {
                                    }
                                    strD3 = " ";
                                    if (str63 == null) {
                                        arrayList14 = arrayList2;
                                        str64 = str13;
                                        arrayList15 = arrayList3;
                                        str65 = str11;
                                        str66 = str14;
                                        str67 = strD13;
                                        str68 = str108;
                                        str69 = str12;
                                        str70 = str9;
                                        str71 = str10;
                                        str72 = strD3;
                                        str73 = str18;
                                        str74 = strD16;
                                        strD4 = "获取不到数据，请检查网络或补充正确的链接截取配置！";
                                        strFixCover = str68;
                                        strSubstring = strD4;
                                        strU2 = "";
                                        strU3 = strU2;
                                        strU4 = strU3;
                                        strU5 = strU4;
                                        strU6 = strU5;
                                        strU7 = strU6;
                                        str75 = strSubstring;
                                        str76 = strFixCover;
                                    }
                                    String strN22222 = n(str66);
                                    String str11822222 = strU7;
                                    String str11922222 = str69;
                                    if (this.o.equals("1")) {
                                    }
                                    str78 = str11822222;
                                    String str12022222 = str74;
                                    JSONObject jSONObject322222 = new JSONObject();
                                    String str12122222 = str70;
                                    String str12222222 = str71;
                                    jSONObject322222.put("vod_id", list2.get(0));
                                    jSONObject322222.put("vod_name", str109);
                                    jSONObject322222.put("vod_pic", str76);
                                    jSONObject322222.put("type_name", strU2);
                                    jSONObject322222.put("vod_year", strU4);
                                    jSONObject322222.put("vod_area", strU3);
                                    jSONObject322222.put("vod_remarks", strU5);
                                    jSONObject322222.put("vod_director", strU6);
                                    jSONObject322222.put("vod_actor", str78);
                                    jSONObject322222.put("vod_content", strN22222);
                                    if (D("线路合并", "不分线路", "0").equals("1")) {
                                    }
                                    String strJoin32222 = TextUtils.join("$$$", arrayList16);
                                    String strJoin222222 = TextUtils.join("$$$", arrayList17);
                                    if (this.I != null) {
                                    }
                                    if (this.i) {
                                    }
                                    jSONObject2.put(strD5, strJoin222222);
                                    JSONObject jSONObject422222 = new JSONObject();
                                    JSONArray jSONArray522222 = new JSONArray();
                                    jSONArray522222.put(jSONObject2);
                                    jSONObject422222.put("list", jSONArray522222);
                                    return jSONObject422222.toString();
                                }
                                str62 = str5;
                                z8 = true;
                                if (!z8) {
                                }
                                if (arrayList29.size() < 1) {
                                }
                                String str112222222 = "";
                                String str113222222 = str7;
                                i = 0;
                                while (i < arrayList29.size()) {
                                }
                                str9 = strD17;
                                String str114222222 = str112222222;
                                str10 = strD15;
                                String str115222222 = str2;
                                str11 = str110;
                                str12 = str111;
                                String str116222222 = strD16;
                                ArrayList arrayList31222222 = arrayList;
                                arrayList2 = arrayList30;
                                String str117222222 = str8;
                                str13 = str6;
                                str14 = str107;
                                while (size >= 0) {
                                }
                                if (arrayList2.size() > 1) {
                                }
                                if (arrayList2.size() >= 1) {
                                }
                                strB = B("跳转详情");
                                if (strB.length() > 1) {
                                }
                                strD3 = " ";
                                if (str63 == null) {
                                }
                                String strN222222 = n(str66);
                                String str118222222 = strU7;
                                String str119222222 = str69;
                                if (this.o.equals("1")) {
                                }
                                str78 = str118222222;
                                String str120222222 = str74;
                                JSONObject jSONObject3222222 = new JSONObject();
                                String str121222222 = str70;
                                String str122222222 = str71;
                                jSONObject3222222.put("vod_id", list2.get(0));
                                jSONObject3222222.put("vod_name", str109);
                                jSONObject3222222.put("vod_pic", str76);
                                jSONObject3222222.put("type_name", strU2);
                                jSONObject3222222.put("vod_year", strU4);
                                jSONObject3222222.put("vod_area", strU3);
                                jSONObject3222222.put("vod_remarks", strU5);
                                jSONObject3222222.put("vod_director", strU6);
                                jSONObject3222222.put("vod_actor", str78);
                                jSONObject3222222.put("vod_content", strN222222);
                                if (D("线路合并", "不分线路", "0").equals("1")) {
                                }
                                String strJoin322222 = TextUtils.join("$$$", arrayList16);
                                String strJoin2222222 = TextUtils.join("$$$", arrayList17);
                                if (this.I != null) {
                                }
                                if (this.i) {
                                }
                                jSONObject2.put(strD5, strJoin2222222);
                                JSONObject jSONObject4222222 = new JSONObject();
                                JSONArray jSONArray5222222 = new JSONArray();
                                jSONArray5222222.put(jSONObject2);
                                jSONObject4222222.put("list", jSONArray5222222);
                                return jSONObject4222222.toString();
                            }
                            strArr = strArrSplit;
                            str6 = strD12;
                            str7 = str5;
                            str8 = strD11;
                            if (arrayList29.size() < 1) {
                            }
                            String str1122222222 = "";
                            String str1132222222 = str7;
                            i = 0;
                            while (i < arrayList29.size()) {
                            }
                            str9 = strD17;
                            String str1142222222 = str1122222222;
                            str10 = strD15;
                            String str1152222222 = str2;
                            str11 = str110;
                            str12 = str111;
                            String str1162222222 = strD16;
                            ArrayList arrayList312222222 = arrayList;
                            arrayList2 = arrayList30;
                            String str1172222222 = str8;
                            str13 = str6;
                            str14 = str107;
                            while (size >= 0) {
                            }
                            if (arrayList2.size() > 1) {
                            }
                            if (arrayList2.size() >= 1) {
                            }
                            strB = B("跳转详情");
                            if (strB.length() > 1) {
                            }
                            strD3 = " ";
                            if (str63 == null) {
                            }
                            String strN2222222 = n(str66);
                            String str1182222222 = strU7;
                            String str1192222222 = str69;
                            if (this.o.equals("1")) {
                            }
                            str78 = str1182222222;
                            String str1202222222 = str74;
                            JSONObject jSONObject32222222 = new JSONObject();
                            String str1212222222 = str70;
                            String str1222222222 = str71;
                            jSONObject32222222.put("vod_id", list2.get(0));
                            jSONObject32222222.put("vod_name", str109);
                            jSONObject32222222.put("vod_pic", str76);
                            jSONObject32222222.put("type_name", strU2);
                            jSONObject32222222.put("vod_year", strU4);
                            jSONObject32222222.put("vod_area", strU3);
                            jSONObject32222222.put("vod_remarks", strU5);
                            jSONObject32222222.put("vod_director", strU6);
                            jSONObject32222222.put("vod_actor", str78);
                            jSONObject32222222.put("vod_content", strN2222222);
                            if (D("线路合并", "不分线路", "0").equals("1")) {
                            }
                            String strJoin3222222 = TextUtils.join("$$$", arrayList16);
                            String strJoin22222222 = TextUtils.join("$$$", arrayList17);
                            if (this.I != null) {
                            }
                            if (this.i) {
                            }
                            jSONObject2.put(strD5, strJoin22222222);
                            JSONObject jSONObject42222222 = new JSONObject();
                            JSONArray jSONArray52222222 = new JSONArray();
                            jSONArray52222222.put(jSONObject2);
                            jSONObject42222222.put("list", jSONArray52222222);
                            return jSONObject42222222.toString();
                        }
                    } else {
                        if (strArrSplit.length > 4 && strArrSplit[4] != null && strArrSplit[4].length() > 0) {
                            arrayList26.add(strArrSplit[0] + strD11 + strArrSplit[2] + strD12 + strArrSplit[4]);
                            arrayList3 = arrayList27;
                            strArr = strArrSplit;
                            str9 = strD17;
                            str13 = strD12;
                            str7 = str5;
                            str10 = strD15;
                            str11 = str110;
                            str12 = str111;
                            str14 = str107;
                            arrayList2 = arrayList26;
                            str16 = str2;
                            str18 = "";
                            str17 = str7;
                            strB = B("跳转详情");
                            if (strB.length() > 1) {
                                String str145 = Y(str17, strB, "").get(0);
                                SpiderApi spiderApi10 = this.I;
                                if (spiderApi10 != null) {
                                    spiderApi10.log("请求跳转详情源码，webUrl--> " + str14);
                                }
                                String strK3 = str145.indexOf(";post") >= 0 ? k(str145) : j(str145.split(";")[0]);
                                SpiderApi spiderApi11 = this.I;
                                if (spiderApi11 == null) {
                                    str63 = strK3;
                                } else if (strK3 == null) {
                                    spiderApi11.log("未获取到跳转源码");
                                    str63 = "";
                                } else {
                                    if (this.m) {
                                        sb3 = new StringBuilder();
                                        sb3.append("获取到跳转源码--> ");
                                        sb3.append(strK3);
                                    } else {
                                        sb3 = new StringBuilder();
                                        sb3.append("获取到跳转源码--> ");
                                        sb3.append(strK3.split("<meta http")[0].split(",\\{")[0]);
                                        sb3.append("......");
                                    }
                                    spiderApi11.log(sb3.toString());
                                    str63 = strK3;
                                }
                            } else {
                                str63 = str7;
                            }
                            strD3 = " ";
                            if (str63 == null || str63.length() < 50) {
                                arrayList14 = arrayList2;
                                str64 = str13;
                                arrayList15 = arrayList3;
                                str65 = str11;
                                str66 = str14;
                                str67 = strD13;
                                str68 = str108;
                                str69 = str12;
                                str70 = str9;
                                str71 = str10;
                                str72 = strD3;
                                str73 = str18;
                                str74 = strD16;
                                strD4 = "获取不到数据，请检查网络或补充正确的链接截取配置！";
                            } else {
                                if (arrayList2.size() >= 1 && !arrayList2.get(0).isEmpty()) {
                                    String strD26 = D("简介", "详情", "");
                                    String strB3 = B("影片类型");
                                    String strB4 = B("影片地区");
                                    String strB5 = B("影片年代");
                                    ArrayList<String> arrayList39 = arrayList2;
                                    String str146 = str13;
                                    String strD27 = D("影片状态", "状态", "");
                                    String strB6 = B("导演");
                                    arrayList15 = arrayList3;
                                    String strD28 = D("主演", "演员", "");
                                    strFixCover = this.h ? fixCover(str108, str14) : str108;
                                    str73 = str18;
                                    str66 = str14;
                                    String strReplaceAll9 = E("播放二次截取", "bfjiequqian", "list_twice_pre", "").isEmpty() ^ true ? Y(str63, E("播放二次截取", "bfjiequqian", "list_twice_pre", ""), "").get(0) : str63;
                                    if ((strD26.indexOf(".") <= 0 && strD28.indexOf(".") <= 0 && strB6.indexOf(".") <= 0 && strD27.indexOf(".") <= 0 && strB4.indexOf(".") <= 0 && strB5.indexOf(".") <= 0) || strD26.indexOf(strD13) >= 0 || strD28.indexOf(strD13) >= 0 || strB6.indexOf(strD13) >= 0 || strD27.indexOf(strD13) >= 0 || strB4.indexOf(strD13) >= 0 || strB5.indexOf(strD13) >= 0) {
                                        String strF5 = F("简介", "播放页剧情", "juqingqian", "proj_plot", "述了&&</div>");
                                        String strD29 = D("影片类型", "leixinqian", "类型：&&</div>");
                                        String strC = C("影片地区", "地区：&&</div>");
                                        String strD30 = D("影片年代", "niandaiqian", "年份：&&</div>");
                                        str65 = str11;
                                        str67 = strD13;
                                        String strF6 = F("影片状态", "状态", "播放页状态", "zhuangtaiqian", "状态：&&</div>");
                                        String strE2 = E("导演", "播放页导演", "daoyanqian", "导演：&&</div>");
                                        arrayList14 = arrayList39;
                                        str64 = str146;
                                        str69 = str12;
                                        str74 = strD16;
                                        String str147 = str9;
                                        String strG = G("主演", "演员", "播放页演员", "zhuyanqian", "proj_actor", "主演：&&</div>");
                                        str71 = str10;
                                        String str148 = str16;
                                        String strReplaceAll10 = Y(str63, strD29, B("leixinhou")).get(0).trim().replaceAll(str71, "").replaceAll(str69, str148).replaceAll(str74, "").replaceAll("，", ",").replaceAll(strD6, str148).replaceAll("地区.*", "").replaceAll(str147, "").replaceAll("上映.*", "").replaceAll("更新.*", "").replaceAll("主演.*", "").replaceAll("状态.*", "").replaceAll("总集数.*", "").replaceAll("编剧.*", "").replaceAll("年代.*", "").replaceAll("年份.*", "").replaceAll("国家.*", "").replaceAll("导演.*", "").replaceAll("剧情.*", "").replaceAll("简介.*", "");
                                        while (strReplaceAll10.startsWith(str148)) {
                                            strReplaceAll10 = strReplaceAll10.substring(1, strReplaceAll10.length());
                                        }
                                        while (strReplaceAll10.endsWith(str148)) {
                                            strReplaceAll10 = strReplaceAll10.substring(0, strReplaceAll10.length() - 1);
                                        }
                                        str72 = strD3;
                                        String str149 = Y(str63, strC, "").get(0).replaceAll(str71, "").replaceAll(str69, str72).replaceAll(str74, "").replaceAll(str147, str72).trim().split(str72)[0];
                                        String str150 = Y(str63, strD30, B("niandaihou")).get(0).replaceAll(str71, "").replaceAll(str69, str72).replaceAll(str74, "").replaceAll(str147, str72).trim().split(str72)[0];
                                        if (str150.trim().isEmpty()) {
                                            str150 = Y(str63, "年代：&&</div>", "").get(0).replaceAll(str71, "").replaceAll(str69, str72).replaceAll(str74, "").replaceAll(str147, str72).trim().split(str72)[0];
                                        }
                                        String str151 = strReplaceAll10;
                                        String str152 = Y(str63, strF6, B("zhuangtaihou")).get(0).replaceAll(str71, "").replaceAll(str69, str72).replaceAll(str74, "").replaceAll(str147, str72).trim().split(str72)[0];
                                        if (str152.trim().isEmpty()) {
                                            str152 = Y(str63, "更新：&&</div>", "").get(0).replaceAll(str71, "").replaceAll(str69, str72).replaceAll(str74, "").replaceAll(str147, str72).trim().split(str72)[0];
                                        }
                                        String strTrim12 = Y(str63, strG, B("zhuyanhou")).get(0).replaceAll(str71, "").replaceAll(str69, str148).replaceAll(str74, "").replaceAll(str72, strD9).replaceAll(str147, "").replaceAll(strD9, str72).replaceAll(strD6, str148).trim();
                                        if (strTrim12.isEmpty()) {
                                            str96 = str152;
                                            strTrim12 = Y(str63, "演员：&&</div>", "").get(0).replaceAll(str71, "").replaceAll(str69, str148).replaceAll(str74, "").replaceAll(str72, strD9).replaceAll(str147, "").replaceAll(strD9, str72).replaceAll(strD6, str148).trim();
                                        } else {
                                            str96 = str152;
                                        }
                                        if (strTrim12.isEmpty()) {
                                            strTrim12 = Y(str63, "主演：&&</p>", "").get(0).replaceAll(str71, "").replaceAll(str69, str148).replaceAll(str74, "").replaceAll(str72, strD9).replaceAll(str147, "").replaceAll(strD9, str72).replaceAll(strD6, str148).trim();
                                        }
                                        if (strTrim12.isEmpty()) {
                                            strTrim12 = Y(str63, "演员：&&</p>", "").get(0).replaceAll(str71, "").replaceAll(str69, str148).replaceAll(str74, "").replaceAll(str72, strD9).replaceAll(str147, "").replaceAll(strD9, str72).replaceAll(strD6, str148).trim();
                                        }
                                        if (strTrim12.startsWith("：") || strTrim12.startsWith(":")) {
                                            str97 = str149;
                                            strTrim12 = strTrim12.substring(1, strTrim12.length());
                                        } else {
                                            str97 = str149;
                                        }
                                        String strReplaceAll11 = strTrim12.replaceAll("类型.*", "").replaceAll("导演.*", "").replaceAll("主演.*", "").replaceAll("上映.*", "").replaceAll("更新.*", "").replaceAll("总集数.*", "").replaceAll("编剧.*", "").replaceAll("状态.*", "").replaceAll("年代.*", "").replaceAll("年份.*", "").replaceAll("国家.*", "").replaceAll("地区.*", "").replaceAll("简介.*", "").replaceAll("剧情.*", "").replaceAll("立即播放.*", "").replaceAll("《.*", "").replaceAll("“.*", "").replaceAll("该片.*", "");
                                        while (true) {
                                            strTrim5 = strReplaceAll11.trim();
                                            if (!strTrim5.startsWith(str148)) {
                                                break;
                                            }
                                            strReplaceAll11 = strTrim5.substring(1, strTrim5.length());
                                        }
                                        while (strTrim5.endsWith(str148)) {
                                            strTrim5 = strTrim5.substring(0, strTrim5.length() - 1).trim();
                                        }
                                        String str153 = str4;
                                        boolean zEquals = str153.equals(strTrim5);
                                        String str154 = str150;
                                        String strD31 = "内详";
                                        if (zEquals || strD31.equals(strTrim5)) {
                                            strTrim5 = "";
                                        }
                                        String str155 = strTrim5;
                                        String strTrim13 = Y(str63, strE2, B("daoyanhou")).get(0).replaceAll(str71, "").replaceAll(str69, str148).replaceAll(str74, "").replaceAll(str72, strD9).replaceAll(str147, "").replaceAll(strD9, str72).replaceAll(strD6, str148).trim();
                                        if (strTrim13.isEmpty()) {
                                            strTrim13 = Y(str63, "导演：&&</p>", "").get(0).replaceAll(str71, "").replaceAll(str69, str148).replaceAll(str74, "").replaceAll(str72, strD9).replaceAll(str147, "").replaceAll(strD9, str72).replaceAll(strD6, str148).trim();
                                        }
                                        if (strTrim13.startsWith("：") || strTrim13.startsWith(":")) {
                                            strTrim13 = strTrim13.substring(1, strTrim13.length());
                                        }
                                        String strReplaceAll12 = strTrim13.replaceAll("主演.*", "").replaceAll("演员.*", "").replaceAll("类型.*", "").replaceAll("上映.*", "").replaceAll("更新.*", "").replaceAll("状态.*", "").replaceAll("总集数.*", "").replaceAll("编剧.*", "").replaceAll("年代.*", "").replaceAll("年份.*", "").replaceAll("国家.*", "").replaceAll("地区.*", "").replaceAll("剧情.*", "").replaceAll("简介.*", "").replaceAll("立即播放.*", "").replaceAll("《.*", "").replaceAll("语言.*", "");
                                        while (true) {
                                            strTrim6 = strReplaceAll12.trim();
                                            if (!strTrim6.startsWith(str148)) {
                                                break;
                                            }
                                            strReplaceAll12 = strTrim6.substring(1, strTrim6.length());
                                        }
                                        while (strTrim6.endsWith(str148)) {
                                            strTrim6 = strTrim6.substring(0, strTrim6.length() - 1).trim();
                                        }
                                        if (str153.equals(strTrim6) || strD31.equals(strTrim6)) {
                                            strTrim6 = "";
                                        }
                                        String[] strArr7 = {"$.", "$(", "=", "vod_", "font", "\":\"", "\": \"", "height", "width", "size"};
                                        String str156 = strTrim6;
                                        String strTrim14 = Y(str63, strF5, B("juqinghou")).get(0).trim().replaceAll("<script[. ]*?>[. ]*?</script>", "").replaceAll("<style[. ]*?>[. ]*?</style>", "").replace("详情", "").replaceAll(str71, "").replaceAll(str69, "").replaceAll(str74, "").replaceAll(str72, strD9).replaceAll(str147, "").replaceAll(strD9, str72).replaceAll("\"?var.*", "").replaceAll("立即播放.*", "").replaceAll("播放.*", "").replaceAll("\"?热搜.*", "").replaceAll("热门.*", "").replaceAll("name=.*", "").split("选集")[0].split("选线")[0].split("线路")[0].trim();
                                        int i28 = 0;
                                        while (true) {
                                            if (i28 >= 10) {
                                                z10 = false;
                                                break;
                                            }
                                            if (strTrim14.indexOf(strArr7[i28]) >= 0) {
                                                z10 = true;
                                                break;
                                            }
                                            i28++;
                                        }
                                        if ("述了&&</div>".equals(strF5)) {
                                            if (!z10) {
                                                if (strF5.indexOf(strD31) < 0 && strF5.indexOf(str153) < 0) {
                                                    str98 = strTrim14;
                                                    if (strTrim14.length() < 10) {
                                                    }
                                                }
                                                str99 = str147;
                                                strTrim7 = str98;
                                                boolean z18 = z10;
                                                String str157 = str99;
                                                i12 = 0;
                                                while (true) {
                                                    if (i12 >= 10) {
                                                    }
                                                    i12++;
                                                }
                                                if ("述了&&</div>".equals(strF5)) {
                                                }
                                            }
                                            str99 = str147;
                                            strTrim7 = Y(str63, "概要&&</p>", "").get(0).trim().replaceAll("<script[. ]*?>[. ]*?</script>", "").replaceAll("<style[. ]*?>[. ]*?</style>", "").replace("详情", "").replaceAll(str71, "").replaceAll(str69, "").replaceAll(str74, "").replaceAll(str72, strD9).replaceAll(str99, "").replaceAll(strD9, str72).replaceAll("\"?var.*", "").replaceAll("立即播放.*", "").replaceAll("播放.*", "").replaceAll("\"?热搜.*", "").replaceAll("热门.*", "").split("选集")[0].split("选线")[0].split("线路")[0].trim();
                                            z10 = false;
                                            boolean z182 = z10;
                                            String str1572 = str99;
                                            i12 = 0;
                                            while (true) {
                                                if (i12 >= 10) {
                                                }
                                                i12++;
                                            }
                                            if ("述了&&</div>".equals(strF5)) {
                                            }
                                        } else {
                                            str98 = strTrim14;
                                            str99 = str147;
                                            strTrim7 = str98;
                                            boolean z1822 = z10;
                                            String str15722 = str99;
                                            i12 = 0;
                                            while (true) {
                                                if (i12 >= 10) {
                                                    z11 = z1822;
                                                    break;
                                                }
                                                if (strTrim7.indexOf(strArr7[i12]) >= 0) {
                                                    z11 = true;
                                                    break;
                                                }
                                                i12++;
                                            }
                                            if ("述了&&</div>".equals(strF5)) {
                                                if (!z11) {
                                                    if (strF5.indexOf(strD31) < 0 && strF5.indexOf(str153) < 0) {
                                                        str100 = strTrim7;
                                                        if (strTrim7.length() < 10) {
                                                        }
                                                        boolean z19 = z11;
                                                        String str158 = str101;
                                                        i13 = 0;
                                                        while (true) {
                                                            if (i13 < 10) {
                                                            }
                                                            i13++;
                                                        }
                                                        if ("述了&&</div>".equals(strF5)) {
                                                        }
                                                    }
                                                    str101 = str15722;
                                                    strTrim8 = str100;
                                                    boolean z192 = z11;
                                                    String str1582 = str101;
                                                    i13 = 0;
                                                    while (true) {
                                                        if (i13 < 10) {
                                                        }
                                                        i13++;
                                                    }
                                                    if ("述了&&</div>".equals(strF5)) {
                                                    }
                                                }
                                                str101 = str15722;
                                                strTrim8 = Y(str63, "简介&&</p>", "").get(0).trim().replaceAll("<script[. ]*?>[. ]*?</script>", "").replaceAll("<style[. ]*?>[. ]*?</style>", "").replace("详情", "").replaceAll(str71, "").replaceAll(str69, "").replaceAll(str74, "").replaceAll(str72, strD9).replaceAll(str101, "").replaceAll(strD9, str72).replaceAll("\"?var.*", "").replaceAll("立即播放.*", "").replaceAll("播放.*", "").replaceAll("\"?热搜.*", "").replaceAll("热门.*", "").split("选集")[0].split("选线")[0].split("线路")[0].trim();
                                                z11 = false;
                                                boolean z1922 = z11;
                                                String str15822 = str101;
                                                i13 = 0;
                                                while (true) {
                                                    if (i13 < 10) {
                                                    }
                                                    i13++;
                                                }
                                                if ("述了&&</div>".equals(strF5)) {
                                                }
                                            } else {
                                                str100 = strTrim7;
                                                str101 = str15722;
                                                strTrim8 = str100;
                                                boolean z19222 = z11;
                                                String str158222 = str101;
                                                i13 = 0;
                                                while (true) {
                                                    if (i13 < 10) {
                                                        z12 = z19222;
                                                        break;
                                                    }
                                                    if (strTrim8.indexOf(strArr7[i13]) >= 0) {
                                                        z12 = true;
                                                        break;
                                                    }
                                                    i13++;
                                                }
                                                if ("述了&&</div>".equals(strF5)) {
                                                    if (!z12) {
                                                        if (strF5.indexOf(strD31) < 0 && strF5.indexOf(str153) < 0) {
                                                            str102 = strTrim8;
                                                            if (strTrim8.length() < 10) {
                                                            }
                                                            boolean z20 = z12;
                                                            String str159 = str103;
                                                            i14 = 0;
                                                            while (true) {
                                                                if (i14 < 10) {
                                                                }
                                                                i14++;
                                                            }
                                                            if ("述了&&</div>".equals(strF5)) {
                                                            }
                                                        }
                                                        str103 = str158222;
                                                        strTrim9 = str102;
                                                        boolean z202 = z12;
                                                        String str1592 = str103;
                                                        i14 = 0;
                                                        while (true) {
                                                            if (i14 < 10) {
                                                            }
                                                            i14++;
                                                        }
                                                        if ("述了&&</div>".equals(strF5)) {
                                                        }
                                                    }
                                                    str103 = str158222;
                                                    strTrim9 = Y(str63, "剧情&&</p>[不包含:首页]", "").get(0).trim().replaceAll("<script[. ]*?>[. ]*?</script>", "").replaceAll("<style[. ]*?>[. ]*?</style>", "").replaceAll(str71, "").replaceAll(str69, "").replaceAll(str74, "").replaceAll(str72, strD9).replaceAll(str103, "").replaceAll(strD9, str72).replaceAll("\"?var.*", "").replaceAll("立即播放.*", "").replaceAll("播放.*", "").replaceAll("\"?热搜.*", "").replaceAll("热门.*", "").replaceAll("大家都在.*", "").replace("介绍", "").split("选集")[0].split("选线")[0].split("线路")[0].trim();
                                                    z12 = false;
                                                    boolean z2022 = z12;
                                                    String str15922 = str103;
                                                    i14 = 0;
                                                    while (true) {
                                                        if (i14 < 10) {
                                                        }
                                                        i14++;
                                                    }
                                                    if ("述了&&</div>".equals(strF5)) {
                                                    }
                                                } else {
                                                    str102 = strTrim8;
                                                    str103 = str158222;
                                                    strTrim9 = str102;
                                                    boolean z20222 = z12;
                                                    String str159222 = str103;
                                                    i14 = 0;
                                                    while (true) {
                                                        if (i14 < 10) {
                                                            z13 = z20222;
                                                            break;
                                                        }
                                                        if (strTrim9.indexOf(strArr7[i14]) >= 0) {
                                                            z13 = true;
                                                            break;
                                                        }
                                                        i14++;
                                                    }
                                                    if ("述了&&</div>".equals(strF5)) {
                                                        if (!z13) {
                                                            if (strF5.indexOf(strD31) < 0 && strF5.indexOf(str153) < 0) {
                                                                str104 = strTrim9;
                                                                if (strTrim9.length() < 10) {
                                                                }
                                                                boolean z21 = z13;
                                                                String str160 = str105;
                                                                i15 = 0;
                                                                while (true) {
                                                                    if (i15 < 10) {
                                                                    }
                                                                    i15++;
                                                                }
                                                                if ("述了&&</div>".equals(strF5)) {
                                                                }
                                                            }
                                                            str105 = str159222;
                                                            strTrim10 = str104;
                                                            boolean z212 = z13;
                                                            String str1602 = str105;
                                                            i15 = 0;
                                                            while (true) {
                                                                if (i15 < 10) {
                                                                }
                                                                i15++;
                                                            }
                                                            if ("述了&&</div>".equals(strF5)) {
                                                            }
                                                        }
                                                        str105 = str159222;
                                                        strTrim10 = Y(str63, "<p*>&&</p>[不包含:热搜#热门#播放#本站#导演：#更新：#状态：#主演：#演员：#地区：#年份：#年代：#类型：]", "").get(0).trim().replaceAll("<script[. ]*?>[. ]*?</script>", "").replaceAll("<style[. ]*?>[. ]*?</style>", "").replaceAll(str71, "").replaceAll(str69, "").replaceAll(str74, "").replaceAll(str72, strD9).replaceAll(str105, "").replaceAll(strD9, str72).replaceAll("\"?var.*", "").split("选集")[0].split("选线")[0].split("线路")[0].trim();
                                                        z13 = false;
                                                        boolean z2122 = z13;
                                                        String str16022 = str105;
                                                        i15 = 0;
                                                        while (true) {
                                                            if (i15 < 10) {
                                                            }
                                                            i15++;
                                                        }
                                                        if ("述了&&</div>".equals(strF5)) {
                                                        }
                                                    } else {
                                                        str104 = strTrim9;
                                                        str105 = str159222;
                                                        strTrim10 = str104;
                                                        boolean z21222 = z13;
                                                        String str160222 = str105;
                                                        i15 = 0;
                                                        while (true) {
                                                            if (i15 < 10) {
                                                                z14 = z21222;
                                                                break;
                                                            }
                                                            if (strTrim10.indexOf(strArr7[i15]) >= 0) {
                                                                z14 = true;
                                                                break;
                                                            }
                                                            i15++;
                                                        }
                                                        if ("述了&&</div>".equals(strF5)) {
                                                            if (!z14) {
                                                                if (strF5.indexOf(strD31) < 0 && strF5.indexOf(str153) < 0) {
                                                                    str106 = strTrim10;
                                                                    if (strTrim10.length() < 10) {
                                                                    }
                                                                    i16 = 0;
                                                                    while (true) {
                                                                        if (i16 >= 10) {
                                                                        }
                                                                        i16++;
                                                                    }
                                                                    if (!strSubstring.startsWith("：")) {
                                                                        strSubstring = strSubstring.substring(1, strSubstring.length());
                                                                        if (!str153.equals(strSubstring)) {
                                                                            strSubstring = "";
                                                                            strU6 = str156;
                                                                            strU4 = str154;
                                                                            strU5 = str96;
                                                                            strU2 = str151;
                                                                            strU3 = str97;
                                                                            strU7 = str155;
                                                                            str75 = strSubstring;
                                                                            str76 = strFixCover;
                                                                        }
                                                                    }
                                                                }
                                                                str70 = str160222;
                                                                strSubstring = str106;
                                                                i16 = 0;
                                                                while (true) {
                                                                    if (i16 >= 10) {
                                                                    }
                                                                    i16++;
                                                                }
                                                                if (!strSubstring.startsWith("：")) {
                                                                }
                                                            }
                                                            str70 = str160222;
                                                            strSubstring = Y(str63, "介绍&&</p>[不包含:首页]", "").get(0).trim().replaceAll("<script[. ]*?>[. ]*?</script>", "").replaceAll("<style[. ]*?>[. ]*?</style>", "").replaceAll(str71, "").replaceAll(str69, "").replaceAll(str74, "").replaceAll(str72, strD9).replaceAll(str70, "").replaceAll(strD9, str72).replaceAll("\"?var.*", "").replaceAll("立即播放.*", "").replaceAll("播放.*", "").replaceAll("\"?热搜.*", "").replaceAll("热门.*", "").replace("不要", "").split("选集")[0].split("选线")[0].split("线路")[0].trim();
                                                            z14 = false;
                                                            i16 = 0;
                                                            while (true) {
                                                                if (i16 >= 10) {
                                                                }
                                                                i16++;
                                                            }
                                                            if (!strSubstring.startsWith("：")) {
                                                            }
                                                        } else {
                                                            str106 = strTrim10;
                                                            str70 = str160222;
                                                            strSubstring = str106;
                                                            i16 = 0;
                                                            while (true) {
                                                                if (i16 >= 10) {
                                                                    break;
                                                                }
                                                                if (strSubstring.indexOf(strArr7[i16]) >= 0) {
                                                                    z14 = true;
                                                                    break;
                                                                }
                                                                i16++;
                                                            }
                                                            if (!strSubstring.startsWith("：") || strSubstring.startsWith(":")) {
                                                                strSubstring = strSubstring.substring(1, strSubstring.length());
                                                            }
                                                            if (!str153.equals(strSubstring) || strD31.equals(strSubstring) || ("述了&&</div>".equals(strF5) && (z14 || (strF5.indexOf(strD31) < 0 && strF5.indexOf(str153) < 0 && strSubstring.length() < 10)))) {
                                                                strSubstring = "";
                                                            }
                                                            strU6 = str156;
                                                            strU4 = str154;
                                                            strU5 = str96;
                                                            strU2 = str151;
                                                            strU3 = str97;
                                                            strU7 = str155;
                                                            str75 = strSubstring;
                                                            str76 = strFixCover;
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                        String strN22222222 = n(str66);
                                        String str11822222222 = strU7;
                                        String str11922222222 = str69;
                                        if (this.o.equals("1")) {
                                        }
                                        str78 = str11822222222;
                                        String str12022222222 = str74;
                                        JSONObject jSONObject322222222 = new JSONObject();
                                        String str12122222222 = str70;
                                        String str12222222222 = str71;
                                        jSONObject322222222.put("vod_id", list2.get(0));
                                        jSONObject322222222.put("vod_name", str109);
                                        jSONObject322222222.put("vod_pic", str76);
                                        jSONObject322222222.put("type_name", strU2);
                                        jSONObject322222222.put("vod_year", strU4);
                                        jSONObject322222222.put("vod_area", strU3);
                                        jSONObject322222222.put("vod_remarks", strU5);
                                        jSONObject322222222.put("vod_director", strU6);
                                        jSONObject322222222.put("vod_actor", str78);
                                        jSONObject322222222.put("vod_content", strN22222222);
                                        if (D("线路合并", "不分线路", "0").equals("1")) {
                                        }
                                        String strJoin32222222 = TextUtils.join("$$$", arrayList16);
                                        String strJoin222222222 = TextUtils.join("$$$", arrayList17);
                                        if (this.I != null) {
                                        }
                                        if (this.i) {
                                        }
                                        jSONObject2.put(strD5, strJoin222222222);
                                        JSONObject jSONObject422222222 = new JSONObject();
                                        JSONArray jSONArray522222222 = new JSONArray();
                                        jSONArray522222222.put(jSONObject2);
                                        jSONObject422222222.put("list", jSONArray522222222);
                                        return jSONObject422222222.toString();
                                    }
                                    if (!strReplaceAll9.startsWith("{") || !strReplaceAll9.endsWith("}")) {
                                        strReplaceAll9 = strReplaceAll9.replaceAll("[\\S\\s]\\{([\\S\\s])\\}[\\S\\s]", str11);
                                    }
                                    D("bfjiequhou", "list_twice_suf", "");
                                    strU2 = u(strReplaceAll9, strB3);
                                    strU5 = u(strReplaceAll9, strD27);
                                    String strU8 = u(strReplaceAll9, strD26);
                                    strU4 = u(strReplaceAll9, strB5);
                                    strU3 = u(strReplaceAll9, strB4);
                                    strU6 = u(strReplaceAll9, strB6);
                                    strU7 = u(strReplaceAll9, strD28);
                                    str76 = strFixCover;
                                    str74 = strD16;
                                    arrayList14 = arrayList39;
                                    str64 = str146;
                                    str69 = str12;
                                    str70 = str9;
                                    str65 = str11;
                                    str67 = strD13;
                                    str72 = strD3;
                                    str71 = str10;
                                    str75 = strU8;
                                    String strN222222222 = n(str66);
                                    String str118222222222 = strU7;
                                    String str119222222222 = str69;
                                    if (this.o.equals("1")) {
                                        StringBuilder sb13 = new StringBuilder("ids");
                                        str77 = str72;
                                        list2 = list;
                                        sb13.append(list2.get(0).toString());
                                        String string6 = sb13.toString();
                                        if (this.n.length() > 0) {
                                            strN222222222 = this.n;
                                        } else if (strN222222222.length() <= 0) {
                                            HashMap<String, String> map3 = this.F;
                                            if (map3 != null) {
                                                strN222222222 = map3.toString();
                                            } else {
                                                str109 = string6;
                                                strN222222222 = "";
                                            }
                                        }
                                        str109 = string6;
                                    } else {
                                        str77 = str72;
                                        list2 = list;
                                        if (this.m) {
                                            String str161 = "ids" + list2.get(0).toString();
                                            if (this.o.equals("cookie")) {
                                                this.n = strN222222222;
                                            }
                                            if (this.n == null) {
                                                this.n = "空";
                                            }
                                            int length2 = this.n.length();
                                            int i29 = this.p;
                                            if (length2 > i29 + 50) {
                                                strN222222222 = this.n.substring(i29);
                                            } else if (this.n.length() > 100) {
                                                strN222222222 = this.n.substring(r1.length() - 100);
                                            } else {
                                                strN222222222 = this.n.length() > 0 ? this.n : str75;
                                            }
                                            str78 = "xbjq:" + str73;
                                            str109 = str161;
                                            String str120222222222 = str74;
                                            JSONObject jSONObject3222222222 = new JSONObject();
                                            String str121222222222 = str70;
                                            String str122222222222 = str71;
                                            jSONObject3222222222.put("vod_id", list2.get(0));
                                            jSONObject3222222222.put("vod_name", str109);
                                            jSONObject3222222222.put("vod_pic", str76);
                                            jSONObject3222222222.put("type_name", strU2);
                                            jSONObject3222222222.put("vod_year", strU4);
                                            jSONObject3222222222.put("vod_area", strU3);
                                            jSONObject3222222222.put("vod_remarks", strU5);
                                            jSONObject3222222222.put("vod_director", strU6);
                                            jSONObject3222222222.put("vod_actor", str78);
                                            jSONObject3222222222.put("vod_content", strN222222222);
                                            if (D("线路合并", "不分线路", "0").equals("1")) {
                                                ArrayList arrayList40 = arrayList15;
                                                String str162 = str64;
                                                ArrayList<String> arrayList41 = arrayList14;
                                                if (arrayList40.size() >= 1 || str7 == null || str7.length() <= 50 || arrayList41.size() <= 0 || arrayList41.get(0).isEmpty()) {
                                                    jSONObject = jSONObject3222222222;
                                                    arrayList16 = arrayList40;
                                                    arrayList17 = arrayList41;
                                                } else {
                                                    String strG2 = G("线路数组", "线路名截取数组", "xljiequshuzuqian", "线路名截取数组前", "tab_arr_pre", "");
                                                    String strG3 = G("线路二次截取", "线路名二次截取", "xljiequqian", "线路名截取前", "tab_twice_pre", "");
                                                    if (strG2.length() < 1) {
                                                        str79 = str67;
                                                        if (B("线路标题").indexOf(str79) >= 0) {
                                                            strG2 = B("线路标题");
                                                        }
                                                    } else {
                                                        str79 = str67;
                                                    }
                                                    String str163 = !G("线路二次截取", "线路名二次截取", "xljiequqian", "线路名截取前", "tab_twice_pre", "").isEmpty() ? Y(str7, strG3, E("xljiequhou", "线路名截取后", "tab_twice_suf", "")).get(0) : str7;
                                                    String strReplaceAll13 = E("xljiequshuzuhou", "线路名截取数组后", "tab_arr_suf", "").replaceAll("\\[[\\S\\s]+", "");
                                                    String str164 = str65;
                                                    String strReplaceAll14 = strG2.replaceAll(".*(\\[[\\S\\s]+)", str164);
                                                    StringBuilder sb14 = new StringBuilder();
                                                    sb14.append(strReplaceAll14);
                                                    jSONObject = jSONObject3222222222;
                                                    String str165 = str162;
                                                    String str166 = str164;
                                                    String str167 = str79;
                                                    sb14.append(G("线路标题", "xlbiaotiqian", "线路名标题", "线路名标题前", "tab_title", "").replaceAll(".*(\\[[\\S\\s]+)", str166));
                                                    String string7 = sb14.toString();
                                                    String strReplaceAll15 = strG2.replaceAll("\\[不?包含.*?\\]", "");
                                                    ArrayList arrayList42 = new ArrayList();
                                                    try {
                                                        if (strReplaceAll15.length() < 1) {
                                                            int i30 = 9;
                                                            try {
                                                                String[] strArr8 = {"换线路&&</ul>", "选择播放源&&</ul>", "节点列表&&</ul>", "<ul*tab-title\"&&</ul>", "<ul class=\"nav nav-btn&&</ul>[不包含:首页#电影]", "\"playname\"&&</ul>", "from*list\"&&</ul>", "<dt&&</dt>", "play_source_tab&&</div>"};
                                                                ArrayList<String> arrayList43 = new ArrayList<>();
                                                                int i31 = 0;
                                                                while (true) {
                                                                    if (i31 >= i30) {
                                                                        arrayList21 = arrayList42;
                                                                        str81 = str166;
                                                                        str85 = str120222222222;
                                                                        str86 = str121222222222;
                                                                        str87 = str122222222222;
                                                                        break;
                                                                    }
                                                                    ArrayList<String> arrayListY7 = Y(str163, strArr8[i31], "");
                                                                    int i32 = 0;
                                                                    while (true) {
                                                                        if (i32 >= arrayListY7.size()) {
                                                                            strArr5 = strArr8;
                                                                            arrayList21 = arrayList42;
                                                                            str81 = str166;
                                                                            str85 = str120222222222;
                                                                            str86 = str121222222222;
                                                                            str87 = str122222222222;
                                                                            break;
                                                                        }
                                                                        ArrayList<String> arrayListY8 = Y(arrayListY7.get(i32) + "</a>", "<a&&</a>", "");
                                                                        int i33 = 0;
                                                                        strArr5 = strArr8;
                                                                        while (i33 < arrayListY8.size()) {
                                                                            try {
                                                                                sb = new StringBuilder();
                                                                                arrayList24 = arrayListY8;
                                                                                sb.append(arrayListY8.get(i33));
                                                                                sb.append("</a>");
                                                                                str94 = str122222222222;
                                                                                str81 = str166;
                                                                                str95 = str121222222222;
                                                                            } catch (Exception e9) {
                                                                                e = e9;
                                                                                arrayList21 = arrayList42;
                                                                                str81 = str166;
                                                                            }
                                                                            try {
                                                                                arrayList21 = arrayList42;
                                                                                try {
                                                                                    String str168 = str120222222222;
                                                                                    String strReplaceAll16 = Y(sb.toString(), ">&&</a>", "").get(0).replaceAll(str94, "").replaceAll(str95, "").replaceAll("<[^>]*?>", "").replaceAll(str168, "");
                                                                                    if (strReplaceAll16.length() > 0) {
                                                                                        arrayList43.add(strReplaceAll16);
                                                                                    }
                                                                                    i33++;
                                                                                    str122222222222 = str94;
                                                                                    str120222222222 = str168;
                                                                                    str121222222222 = str95;
                                                                                    arrayList42 = arrayList21;
                                                                                    str166 = str81;
                                                                                    arrayListY8 = arrayList24;
                                                                                } catch (Exception e10) {
                                                                                    e = e10;
                                                                                    exc2 = e;
                                                                                    str88 = str167;
                                                                                    str167 = str88;
                                                                                    arrayList18 = arrayList41;
                                                                                    str80 = string7;
                                                                                    arrayList19 = arrayList21;
                                                                                    if (this.m) {
                                                                                    }
                                                                                    spiderApi3 = this.I;
                                                                                    if (spiderApi3 != null) {
                                                                                    }
                                                                                    if (arrayList19.size() < arrayList18.size()) {
                                                                                    }
                                                                                    strArr2 = (String[]) arrayList19.toArray(new String[arrayList19.size()]);
                                                                                    i9 = 0;
                                                                                    while (i9 < strArr2.length) {
                                                                                    }
                                                                                    str82 = str80;
                                                                                    if (str82.indexOf("包含") < 0) {
                                                                                    }
                                                                                    arrayList16 = new ArrayList();
                                                                                    String str169 = str81;
                                                                                    String strReplaceAll17 = str82.replaceAll(".*\\[不?包含[:：]([\\S\\s]*?)\\].*", str169);
                                                                                    i10 = 0;
                                                                                    while (i10 < strArr2.length) {
                                                                                    }
                                                                                    if (str82.length() > 0) {
                                                                                    }
                                                                                    String strJoin322222222 = TextUtils.join("$$$", arrayList16);
                                                                                    String strJoin2222222222 = TextUtils.join("$$$", arrayList17);
                                                                                    if (this.I != null) {
                                                                                    }
                                                                                    if (this.i) {
                                                                                    }
                                                                                    jSONObject2.put(strD5, strJoin2222222222);
                                                                                    JSONObject jSONObject4222222222 = new JSONObject();
                                                                                    JSONArray jSONArray5222222222 = new JSONArray();
                                                                                    jSONArray5222222222.put(jSONObject2);
                                                                                    jSONObject4222222222.put("list", jSONArray5222222222);
                                                                                    return jSONObject4222222222.toString();
                                                                                }
                                                                            } catch (Exception e11) {
                                                                                e = e11;
                                                                                arrayList21 = arrayList42;
                                                                                exc2 = e;
                                                                                str88 = str167;
                                                                                str167 = str88;
                                                                                arrayList18 = arrayList41;
                                                                                str80 = string7;
                                                                                arrayList19 = arrayList21;
                                                                                if (this.m) {
                                                                                }
                                                                                spiderApi3 = this.I;
                                                                                if (spiderApi3 != null) {
                                                                                }
                                                                                if (arrayList19.size() < arrayList18.size()) {
                                                                                }
                                                                                strArr2 = (String[]) arrayList19.toArray(new String[arrayList19.size()]);
                                                                                i9 = 0;
                                                                                while (i9 < strArr2.length) {
                                                                                }
                                                                                str82 = str80;
                                                                                if (str82.indexOf("包含") < 0) {
                                                                                }
                                                                                arrayList16 = new ArrayList();
                                                                                String str1692 = str81;
                                                                                String strReplaceAll172 = str82.replaceAll(".*\\[不?包含[:：]([\\S\\s]*?)\\].*", str1692);
                                                                                i10 = 0;
                                                                                while (i10 < strArr2.length) {
                                                                                }
                                                                                if (str82.length() > 0) {
                                                                                }
                                                                                String strJoin3222222222 = TextUtils.join("$$$", arrayList16);
                                                                                String strJoin22222222222 = TextUtils.join("$$$", arrayList17);
                                                                                if (this.I != null) {
                                                                                }
                                                                                if (this.i) {
                                                                                }
                                                                                jSONObject2.put(strD5, strJoin22222222222);
                                                                                JSONObject jSONObject42222222222 = new JSONObject();
                                                                                JSONArray jSONArray52222222222 = new JSONArray();
                                                                                jSONArray52222222222.put(jSONObject2);
                                                                                jSONObject42222222222.put("list", jSONArray52222222222);
                                                                                return jSONObject42222222222.toString();
                                                                            }
                                                                        }
                                                                        arrayList21 = arrayList42;
                                                                        str81 = str166;
                                                                        str85 = str120222222222;
                                                                        str86 = str121222222222;
                                                                        str87 = str122222222222;
                                                                        if (arrayList43.size() == arrayList41.size()) {
                                                                            break;
                                                                        }
                                                                        arrayList43 = new ArrayList<>();
                                                                        String str170 = arrayListY7.get(i32).startsWith("<") ? arrayListY7.get(i32) : "<" + arrayListY7.get(i32);
                                                                        if (!str170.endsWith(">")) {
                                                                            str170 = str170 + "<";
                                                                        }
                                                                        ArrayList<String> arrayList44 = arrayListY7;
                                                                        String str171 = str77;
                                                                        String[] strArrSplit2 = str170.replaceAll(str86, "").replaceAll(str87, "").replaceAll("<[^>]*?>", str171).replaceAll(str85, "").replaceAll(" +", str171).split(str171);
                                                                        int length3 = strArrSplit2.length;
                                                                        str77 = str171;
                                                                        int i34 = 0;
                                                                        while (i34 < length3) {
                                                                            int i35 = length3;
                                                                            String strReplaceAll18 = strArrSplit2[i34].replaceAll(str86, "");
                                                                            if (strReplaceAll18.length() > 0) {
                                                                                arrayList43.add(strReplaceAll18);
                                                                            }
                                                                            i34++;
                                                                            length3 = i35;
                                                                        }
                                                                        if (arrayList43.size() == arrayList41.size()) {
                                                                            break;
                                                                        }
                                                                        arrayList43 = new ArrayList<>();
                                                                        i32++;
                                                                        arrayListY7 = arrayList44;
                                                                        str122222222222 = str87;
                                                                        str120222222222 = str85;
                                                                        str121222222222 = str86;
                                                                        strArr8 = strArr5;
                                                                        arrayList42 = arrayList21;
                                                                        str166 = str81;
                                                                    }
                                                                    if (arrayList43.size() == arrayList41.size()) {
                                                                        break;
                                                                    }
                                                                    arrayList43 = new ArrayList<>();
                                                                    i31++;
                                                                    i30 = 9;
                                                                    str122222222222 = str87;
                                                                    str120222222222 = str85;
                                                                    str121222222222 = str86;
                                                                    strArr8 = strArr5;
                                                                    arrayList42 = arrayList21;
                                                                    str166 = str81;
                                                                }
                                                                if (arrayList43.size() != arrayList41.size()) {
                                                                    int i36 = 16;
                                                                    String[] strArr9 = {"module-tab-item&&</small>", "module-tab-item&&</div>", "module-tab-item &&</a>", "tabindex=*\"tab\">&&<", "\"tab\"*>&&<[不包含:同]", "\"hl-text-site\">&&<[不包含:评分#微信#扫一扫]", "playfrom*>&&</div>", "channelname*>&&</a>", "tabs-play*>&&</span>", "swiper-slide*>&&</a>[不包含:首页#电影]", "=\"pull-left\"*>&&<", "pull-right\">&&</div>[不包含:报错]", "pay-url*>&&</a>", "<h3*>&&</h3>[不包含:正片#猜#热#熱#更#介#榜#情#链#表#荐#排#评#留言#讨论#记#同#最新#演#正在#href=#收藏#明星#分享#相关#" + strArr[0] + "]", "<h4*>&&</h4>[不包含:正片#猜#热#熱#更#介#榜#情#链#表#荐#排#评#留言#讨论#记#同#最新#演#正在#href=#收藏#明星#分享#相关#" + strArr[0] + "]", "<h2*>&&</h2>[不包含:正片#猜#热#熱#更#介#榜#情#链#表#排#评#留言#讨论#记#同#最新#演#正在#href=#收藏#明星#分享#相关" + strArr[0] + "]"};
                                                                    int i37 = 0;
                                                                    while (i37 < i36) {
                                                                        ArrayList<String> arrayListY9 = Y(str163, strArr9[i37], "");
                                                                        if (arrayListY9.size() >= arrayList41.size()) {
                                                                            ArrayList<String> arrayList45 = new ArrayList<>();
                                                                            int i38 = 0;
                                                                            arrayList23 = arrayList43;
                                                                            while (true) {
                                                                                if (i38 >= arrayListY9.size()) {
                                                                                    strArr4 = strArr9;
                                                                                    break;
                                                                                }
                                                                                strArr4 = strArr9;
                                                                                if ((arrayList45.size() + arrayListY9.size()) - i38 < arrayList41.size()) {
                                                                                    break;
                                                                                }
                                                                                if (!arrayListY9.get(i38).equals("不要") && arrayListY9.get(i38).trim().length() >= 1) {
                                                                                    arrayList45.add(arrayListY9.get(i38));
                                                                                }
                                                                                i38++;
                                                                                strArr9 = strArr4;
                                                                            }
                                                                            if (arrayList45.size() == arrayList41.size()) {
                                                                                arrayListY2 = arrayList45;
                                                                                break;
                                                                            }
                                                                        } else {
                                                                            arrayList23 = arrayList43;
                                                                            strArr4 = strArr9;
                                                                        }
                                                                        i37++;
                                                                        i36 = 16;
                                                                        arrayList43 = arrayList23;
                                                                        strArr9 = strArr4;
                                                                    }
                                                                    arrayListY2 = arrayList43;
                                                                } else {
                                                                    arrayListY2 = arrayList43;
                                                                }
                                                            } catch (Exception e12) {
                                                                arrayList21 = arrayList42;
                                                                str81 = str166;
                                                                exc2 = e12;
                                                                arrayList18 = arrayList41;
                                                                str80 = string7;
                                                                arrayList19 = arrayList21;
                                                                if (this.m) {
                                                                }
                                                                spiderApi3 = this.I;
                                                                if (spiderApi3 != null) {
                                                                }
                                                                if (arrayList19.size() < arrayList18.size()) {
                                                                }
                                                                strArr2 = (String[]) arrayList19.toArray(new String[arrayList19.size()]);
                                                                i9 = 0;
                                                                while (i9 < strArr2.length) {
                                                                }
                                                                str82 = str80;
                                                                if (str82.indexOf("包含") < 0) {
                                                                }
                                                                arrayList16 = new ArrayList();
                                                                String str16922 = str81;
                                                                String strReplaceAll1722 = str82.replaceAll(".*\\[不?包含[:：]([\\S\\s]*?)\\].*", str16922);
                                                                i10 = 0;
                                                                while (i10 < strArr2.length) {
                                                                }
                                                                if (str82.length() > 0) {
                                                                }
                                                                String strJoin32222222222 = TextUtils.join("$$$", arrayList16);
                                                                String strJoin222222222222 = TextUtils.join("$$$", arrayList17);
                                                                if (this.I != null) {
                                                                }
                                                                if (this.i) {
                                                                }
                                                                jSONObject2.put(strD5, strJoin222222222222);
                                                                JSONObject jSONObject422222222222 = new JSONObject();
                                                                JSONArray jSONArray522222222222 = new JSONArray();
                                                                jSONArray522222222222.put(jSONObject2);
                                                                jSONObject422222222222.put("list", jSONArray522222222222);
                                                                return jSONObject422222222222.toString();
                                                            }
                                                        } else {
                                                            arrayList21 = arrayList42;
                                                            str81 = str166;
                                                            str85 = str120222222222;
                                                            str86 = str121222222222;
                                                            str87 = str122222222222;
                                                            try {
                                                                arrayListY2 = Y(str163, strReplaceAll15, strReplaceAll13);
                                                            } catch (Exception e13) {
                                                                e = e13;
                                                                arrayList18 = arrayList41;
                                                                str80 = string7;
                                                                arrayList19 = arrayList21;
                                                                exc2 = e;
                                                                if (this.m) {
                                                                }
                                                                spiderApi3 = this.I;
                                                                if (spiderApi3 != null) {
                                                                }
                                                                if (arrayList19.size() < arrayList18.size()) {
                                                                }
                                                                strArr2 = (String[]) arrayList19.toArray(new String[arrayList19.size()]);
                                                                i9 = 0;
                                                                while (i9 < strArr2.length) {
                                                                }
                                                                str82 = str80;
                                                                if (str82.indexOf("包含") < 0) {
                                                                }
                                                                arrayList16 = new ArrayList();
                                                                String str169222 = str81;
                                                                String strReplaceAll17222 = str82.replaceAll(".*\\[不?包含[:：]([\\S\\s]*?)\\].*", str169222);
                                                                i10 = 0;
                                                                while (i10 < strArr2.length) {
                                                                }
                                                                if (str82.length() > 0) {
                                                                }
                                                                String strJoin322222222222 = TextUtils.join("$$$", arrayList16);
                                                                String strJoin2222222222222 = TextUtils.join("$$$", arrayList17);
                                                                if (this.I != null) {
                                                                }
                                                                if (this.i) {
                                                                }
                                                                jSONObject2.put(strD5, strJoin2222222222222);
                                                                JSONObject jSONObject4222222222222 = new JSONObject();
                                                                JSONArray jSONArray5222222222222 = new JSONArray();
                                                                jSONArray5222222222222.put(jSONObject2);
                                                                jSONObject4222222222222.put("list", jSONArray5222222222222);
                                                                return jSONObject4222222222222.toString();
                                                            }
                                                        }
                                                        int i39 = 0;
                                                        int i40 = 0;
                                                        while (true) {
                                                            if (i39 >= arrayListY2.size()) {
                                                                arrayList18 = arrayList41;
                                                                str80 = string7;
                                                                arrayList19 = arrayList21;
                                                                break;
                                                            }
                                                            if (strReplaceAll15.length() < 1) {
                                                                strReplaceAll4 = ("<" + arrayListY2.get(i39)).replaceAll(str87, "").replaceAll("<[^>]*?>", "").replaceAll(str85, "").replaceAll(str86, "");
                                                                str89 = str119222222222;
                                                                str88 = str167;
                                                            } else {
                                                                str88 = str167;
                                                                try {
                                                                    if (strReplaceAll15.indexOf(str88) >= 0) {
                                                                        try {
                                                                            if (strReplaceAll15.equals(B("线路标题").replaceAll("\\[不?包含.*?\\]", ""))) {
                                                                                str89 = str119222222222;
                                                                                strReplaceAll4 = arrayListY2.get(i39).replaceAll(str87, "").replaceAll(str89, "").replaceAll(str85, "").replaceAll(str86, "");
                                                                            }
                                                                        } catch (Exception e14) {
                                                                            exc2 = e14;
                                                                            str167 = str88;
                                                                            arrayList18 = arrayList41;
                                                                            str80 = string7;
                                                                            arrayList19 = arrayList21;
                                                                            if (this.m) {
                                                                                Init.show(this.G + "调试->获取线路名出错：" + exc2.toString());
                                                                            }
                                                                            spiderApi3 = this.I;
                                                                            if (spiderApi3 != null) {
                                                                                spiderApi3.log("获取线路名错误！-->" + exc2.toString());
                                                                            }
                                                                            if (arrayList19.size() < arrayList18.size()) {
                                                                            }
                                                                            strArr2 = (String[]) arrayList19.toArray(new String[arrayList19.size()]);
                                                                            i9 = 0;
                                                                            while (i9 < strArr2.length) {
                                                                            }
                                                                            str82 = str80;
                                                                            if (str82.indexOf("包含") < 0) {
                                                                            }
                                                                            arrayList16 = new ArrayList();
                                                                            String str1692222 = str81;
                                                                            String strReplaceAll172222 = str82.replaceAll(".*\\[不?包含[:：]([\\S\\s]*?)\\].*", str1692222);
                                                                            i10 = 0;
                                                                            while (i10 < strArr2.length) {
                                                                            }
                                                                            if (str82.length() > 0) {
                                                                            }
                                                                            String strJoin3222222222222 = TextUtils.join("$$$", arrayList16);
                                                                            String strJoin22222222222222 = TextUtils.join("$$$", arrayList17);
                                                                            if (this.I != null) {
                                                                            }
                                                                            if (this.i) {
                                                                            }
                                                                            jSONObject2.put(strD5, strJoin22222222222222);
                                                                            JSONObject jSONObject42222222222222 = new JSONObject();
                                                                            JSONArray jSONArray52222222222222 = new JSONArray();
                                                                            jSONArray52222222222222.put(jSONObject2);
                                                                            jSONObject42222222222222.put("list", jSONArray52222222222222);
                                                                            return jSONObject42222222222222.toString();
                                                                        }
                                                                    }
                                                                    str90 = strReplaceAll15;
                                                                    arrayList22 = arrayListY2;
                                                                    str91 = str119222222222;
                                                                    str80 = string7;
                                                                    str167 = str88;
                                                                    str92 = str87;
                                                                    arrayList18 = arrayList41;
                                                                    i11 = i39;
                                                                    arrayList19 = arrayList21;
                                                                    str93 = str85;
                                                                    strReplaceAll4 = Y(arrayListY2.get(i39) + "</a>", G("线路标题", "xlbiaotiqian", "线路名标题", "线路名标题前", "tab_title", ">&&</a>").replaceAll("\\[不?包含.*?\\]", ""), E("xlbiaotihou", "线路名标题后", "tab_title", "")).get(0).replaceAll(str92, "").replaceAll(str91, "").replaceAll(str93, "").replaceAll(str86, "");
                                                                    strReplaceAll5 = strReplaceAll4.replaceAll(".*选择播放源", "").replaceAll(".*节点列表", "");
                                                                    if (strReplaceAll5.length() < 1) {
                                                                        try {
                                                                            arrayList19.add(strReplaceAll5);
                                                                            int i41 = i40 + 1;
                                                                            if (i41 == arrayList18.size()) {
                                                                                break;
                                                                            }
                                                                            i40 = i41;
                                                                        } catch (Exception e15) {
                                                                            e = e15;
                                                                            exc2 = e;
                                                                            if (this.m) {
                                                                            }
                                                                            spiderApi3 = this.I;
                                                                            if (spiderApi3 != null) {
                                                                            }
                                                                            if (arrayList19.size() < arrayList18.size()) {
                                                                            }
                                                                            strArr2 = (String[]) arrayList19.toArray(new String[arrayList19.size()]);
                                                                            i9 = 0;
                                                                            while (i9 < strArr2.length) {
                                                                            }
                                                                            str82 = str80;
                                                                            if (str82.indexOf("包含") < 0) {
                                                                            }
                                                                            arrayList16 = new ArrayList();
                                                                            String str16922222 = str81;
                                                                            String strReplaceAll1722222 = str82.replaceAll(".*\\[不?包含[:：]([\\S\\s]*?)\\].*", str16922222);
                                                                            i10 = 0;
                                                                            while (i10 < strArr2.length) {
                                                                            }
                                                                            if (str82.length() > 0) {
                                                                            }
                                                                            String strJoin32222222222222 = TextUtils.join("$$$", arrayList16);
                                                                            String strJoin222222222222222 = TextUtils.join("$$$", arrayList17);
                                                                            if (this.I != null) {
                                                                            }
                                                                            if (this.i) {
                                                                            }
                                                                            jSONObject2.put(strD5, strJoin222222222222222);
                                                                            JSONObject jSONObject422222222222222 = new JSONObject();
                                                                            JSONArray jSONArray522222222222222 = new JSONArray();
                                                                            jSONArray522222222222222.put(jSONObject2);
                                                                            jSONObject422222222222222.put("list", jSONArray522222222222222);
                                                                            return jSONObject422222222222222.toString();
                                                                        }
                                                                    }
                                                                    strReplaceAll15 = str90;
                                                                    arrayList21 = arrayList19;
                                                                    str87 = str92;
                                                                    str119222222222 = str91;
                                                                    str85 = str93;
                                                                    arrayListY2 = arrayList22;
                                                                    string7 = str80;
                                                                    arrayList41 = arrayList18;
                                                                    i39 = i11 + 1;
                                                                } catch (Exception e16) {
                                                                    e = e16;
                                                                    str167 = str88;
                                                                    arrayList18 = arrayList41;
                                                                    str80 = string7;
                                                                    arrayList19 = arrayList21;
                                                                    exc2 = e;
                                                                    if (this.m) {
                                                                    }
                                                                    spiderApi3 = this.I;
                                                                    if (spiderApi3 != null) {
                                                                    }
                                                                    if (arrayList19.size() < arrayList18.size()) {
                                                                    }
                                                                    strArr2 = (String[]) arrayList19.toArray(new String[arrayList19.size()]);
                                                                    i9 = 0;
                                                                    while (i9 < strArr2.length) {
                                                                    }
                                                                    str82 = str80;
                                                                    if (str82.indexOf("包含") < 0) {
                                                                    }
                                                                    arrayList16 = new ArrayList();
                                                                    String str169222222 = str81;
                                                                    String strReplaceAll17222222 = str82.replaceAll(".*\\[不?包含[:：]([\\S\\s]*?)\\].*", str169222222);
                                                                    i10 = 0;
                                                                    while (i10 < strArr2.length) {
                                                                    }
                                                                    if (str82.length() > 0) {
                                                                    }
                                                                    String strJoin322222222222222 = TextUtils.join("$$$", arrayList16);
                                                                    String strJoin2222222222222222 = TextUtils.join("$$$", arrayList17);
                                                                    if (this.I != null) {
                                                                    }
                                                                    if (this.i) {
                                                                    }
                                                                    jSONObject2.put(strD5, strJoin2222222222222222);
                                                                    JSONObject jSONObject4222222222222222 = new JSONObject();
                                                                    JSONArray jSONArray5222222222222222 = new JSONArray();
                                                                    jSONArray5222222222222222.put(jSONObject2);
                                                                    jSONObject4222222222222222.put("list", jSONArray5222222222222222);
                                                                    return jSONObject4222222222222222.toString();
                                                                }
                                                            }
                                                            str167 = str88;
                                                            arrayList18 = arrayList41;
                                                            str80 = string7;
                                                            str90 = strReplaceAll15;
                                                            arrayList22 = arrayListY2;
                                                            i11 = i39;
                                                            arrayList19 = arrayList21;
                                                            str91 = str89;
                                                            str92 = str87;
                                                            str93 = str85;
                                                            strReplaceAll5 = strReplaceAll4.replaceAll(".*选择播放源", "").replaceAll(".*节点列表", "");
                                                            if (strReplaceAll5.length() < 1) {
                                                            }
                                                            strReplaceAll15 = str90;
                                                            arrayList21 = arrayList19;
                                                            str87 = str92;
                                                            str119222222222 = str91;
                                                            str85 = str93;
                                                            arrayListY2 = arrayList22;
                                                            string7 = str80;
                                                            arrayList41 = arrayList18;
                                                            i39 = i11 + 1;
                                                        }
                                                    } catch (Exception e17) {
                                                        e = e17;
                                                        arrayList18 = arrayList41;
                                                        str80 = string7;
                                                        str81 = str166;
                                                        arrayList19 = arrayList42;
                                                    }
                                                    if (arrayList19.size() < arrayList18.size()) {
                                                        String strD32 = "线路";
                                                        if (B("线路标题").length() > 0 && B("线路标题").indexOf(str167) < 0) {
                                                            strD32 = B("线路标题");
                                                        }
                                                        int i42 = 0;
                                                        while (i42 < arrayList18.size() - arrayList19.size()) {
                                                            StringBuilder sb15 = new StringBuilder(strD32);
                                                            StringBuilder sb16 = new StringBuilder();
                                                            sb16.append("");
                                                            i42++;
                                                            sb16.append(i42);
                                                            sb15.append(sb16.toString());
                                                            arrayList19.add(sb15.toString());
                                                        }
                                                    }
                                                    strArr2 = (String[]) arrayList19.toArray(new String[arrayList19.size()]);
                                                    i9 = 0;
                                                    while (i9 < strArr2.length) {
                                                        int i43 = i9 + 1;
                                                        boolean z22 = true;
                                                        int i44 = 1;
                                                        for (int i45 = i43; i45 < strArr2.length; i45++) {
                                                            if ((strArr2[i45] + (i44 == 1 ? "" : "1")).equals(strArr2[i9])) {
                                                                if (z22) {
                                                                    strArr2[i9] = strArr2[i9] + i44;
                                                                    z22 = false;
                                                                }
                                                                i44++;
                                                                strArr2[i45] = strArr2[i45] + i44;
                                                            }
                                                        }
                                                        i9 = i43;
                                                    }
                                                    str82 = str80;
                                                    arrayList17 = str82.indexOf("包含") < 0 ? new ArrayList<>() : arrayList18;
                                                    arrayList16 = new ArrayList();
                                                    String str1692222222 = str81;
                                                    String strReplaceAll172222222 = str82.replaceAll(".*\\[不?包含[:：]([\\S\\s]*?)\\].*", str1692222222);
                                                    i10 = 0;
                                                    while (i10 < strArr2.length) {
                                                        String strA0 = a0(str82, strArr2[i10]);
                                                        if (str82.indexOf("[不包含") >= 0) {
                                                            str83 = str165;
                                                            String[] strArrSplit3 = strReplaceAll172222222.split(str83);
                                                            int length4 = strArrSplit3.length;
                                                            int i46 = 0;
                                                            while (true) {
                                                                if (i46 >= length4) {
                                                                    z9 = true;
                                                                    break;
                                                                }
                                                                if (strA0.indexOf(strArrSplit3[i46]) >= 0) {
                                                                    z9 = false;
                                                                    break;
                                                                }
                                                                i46++;
                                                            }
                                                            if (z9 || (i10 == strArr2.length - 1 && arrayList17.size() < 1)) {
                                                                arrayList16.add(strA0);
                                                                arrayList20 = arrayList18;
                                                                arrayList17.add(arrayList20.get(i10));
                                                                strArr3 = strArr2;
                                                                str84 = strReplaceAll172222222;
                                                            } else {
                                                                strArr3 = strArr2;
                                                                str84 = strReplaceAll172222222;
                                                                arrayList20 = arrayList18;
                                                            }
                                                        } else {
                                                            str83 = str165;
                                                            arrayList20 = arrayList18;
                                                            if (str82.indexOf("[包含") >= 0) {
                                                                String[] strArrSplit4 = strReplaceAll172222222.split(str83);
                                                                int length5 = strArrSplit4.length;
                                                                int i47 = 0;
                                                                while (i47 < length5) {
                                                                    str84 = strReplaceAll172222222;
                                                                    if (strA0.indexOf(strArrSplit4[i47]) < 0) {
                                                                        strArr3 = strArr2;
                                                                        if (i10 != strArr2.length - 1 || arrayList17.size() >= 1) {
                                                                            i47++;
                                                                            strReplaceAll172222222 = str84;
                                                                            strArr2 = strArr3;
                                                                        }
                                                                    } else {
                                                                        strArr3 = strArr2;
                                                                    }
                                                                    arrayList16.add(strA0);
                                                                    arrayList17.add(arrayList20.get(i10));
                                                                    break;
                                                                }
                                                                strArr3 = strArr2;
                                                                str84 = strReplaceAll172222222;
                                                            } else {
                                                                strArr3 = strArr2;
                                                                str84 = strReplaceAll172222222;
                                                                arrayList16.add(strA0);
                                                            }
                                                        }
                                                        i10++;
                                                        strReplaceAll172222222 = str84;
                                                        str165 = str83;
                                                        arrayList18 = arrayList20;
                                                        strArr2 = strArr3;
                                                    }
                                                    if (str82.length() > 0) {
                                                        String strReplaceAll19 = str82.replaceAll(".*\\[排序:([\\S\\s]*?)\\].*", str1692222222);
                                                        if (!strReplaceAll19.isEmpty() && arrayList16.size() > 1) {
                                                            ArrayList arrayList46 = new ArrayList();
                                                            ArrayList arrayList47 = new ArrayList();
                                                            for (String str172 : strReplaceAll19.split(">")) {
                                                                int i48 = 0;
                                                                while (i48 < arrayList16.size()) {
                                                                    if (((String) arrayList16.get(i48)).indexOf(str172) >= 0) {
                                                                        arrayList46.add((String) arrayList16.get(i48));
                                                                        arrayList47.add(arrayList17.get(i48));
                                                                        arrayList16.remove(i48);
                                                                        arrayList17.remove(i48);
                                                                        i48--;
                                                                    }
                                                                    i48++;
                                                                }
                                                                if (arrayList16.size() == 0) {
                                                                    break;
                                                                }
                                                            }
                                                            if (arrayList16.size() > 0) {
                                                                for (int i49 = 0; i49 < arrayList16.size(); i49++) {
                                                                    arrayList46.add((String) arrayList16.get(i49));
                                                                    arrayList47.add(arrayList17.get(i49));
                                                                }
                                                            }
                                                            arrayList16 = new ArrayList();
                                                            arrayList17 = new ArrayList<>();
                                                            for (int i50 = 0; i50 < arrayList46.size(); i50++) {
                                                                arrayList16.add((String) arrayList46.get(i50));
                                                                arrayList17.add((String) arrayList47.get(i50));
                                                            }
                                                        }
                                                    }
                                                }
                                            } else {
                                                String strJoin4 = TextUtils.join(str64, arrayList14);
                                                arrayList17 = new ArrayList<>();
                                                arrayList17.add(strJoin4);
                                                ArrayList arrayList48 = arrayList15;
                                                arrayList48.add(strArr[0]);
                                                arrayList16 = arrayList48;
                                                jSONObject = jSONObject3222222222;
                                            }
                                            String strJoin3222222222222222 = TextUtils.join("$$$", arrayList16);
                                            String strJoin22222222222222222 = TextUtils.join("$$$", arrayList17);
                                            if (this.I != null) {
                                                if (arrayList17.size() < 1) {
                                                    spiderApi4 = this.I;
                                                    string2 = "未获取到播放列表！";
                                                } else {
                                                    if (this.m) {
                                                        spiderApi4 = this.I;
                                                        sb2 = new StringBuilder();
                                                        sb2.append("获取到播放到列表--> ");
                                                        sb2.append(strJoin22222222222222222);
                                                    } else {
                                                        spiderApi4 = this.I;
                                                        sb2 = new StringBuilder();
                                                        sb2.append("获取到播放到列表--> ");
                                                        sb2.append(strJoin22222222222222222.split("\\$\\$\\$")[0]);
                                                        sb2.append("......");
                                                    }
                                                    string2 = sb2.toString();
                                                }
                                                spiderApi4.log(string2);
                                            }
                                            if (this.i) {
                                                jSONObject2 = jSONObject;
                                                jSONObject2.put("vod_play_from", "直播列表");
                                                strD5 = "vod_play_url";
                                                strJoin22222222222222222 = arrayList17.get(0);
                                            } else {
                                                jSONObject2 = jSONObject;
                                                jSONObject2.put("vod_play_from", strJoin3222222222222222);
                                                strD5 = "vod_play_url";
                                            }
                                            jSONObject2.put(strD5, strJoin22222222222222222);
                                            JSONObject jSONObject42222222222222222 = new JSONObject();
                                            JSONArray jSONArray52222222222222222 = new JSONArray();
                                            jSONArray52222222222222222.put(jSONObject2);
                                            jSONObject42222222222222222.put("list", jSONArray52222222222222222);
                                            return jSONObject42222222222222222.toString();
                                        }
                                        strN222222222 = str75;
                                    }
                                    str78 = str118222222222;
                                    String str1202222222222 = str74;
                                    JSONObject jSONObject32222222222 = new JSONObject();
                                    String str1212222222222 = str70;
                                    String str1222222222222 = str71;
                                    jSONObject32222222222.put("vod_id", list2.get(0));
                                    jSONObject32222222222.put("vod_name", str109);
                                    jSONObject32222222222.put("vod_pic", str76);
                                    jSONObject32222222222.put("type_name", strU2);
                                    jSONObject32222222222.put("vod_year", strU4);
                                    jSONObject32222222222.put("vod_area", strU3);
                                    jSONObject32222222222.put("vod_remarks", strU5);
                                    jSONObject32222222222.put("vod_director", strU6);
                                    jSONObject32222222222.put("vod_actor", str78);
                                    jSONObject32222222222.put("vod_content", strN222222222);
                                    if (D("线路合并", "不分线路", "0").equals("1")) {
                                    }
                                    String strJoin32222222222222222 = TextUtils.join("$$$", arrayList16);
                                    String strJoin222222222222222222 = TextUtils.join("$$$", arrayList17);
                                    if (this.I != null) {
                                    }
                                    if (this.i) {
                                    }
                                    jSONObject2.put(strD5, strJoin222222222222222222);
                                    JSONObject jSONObject422222222222222222 = new JSONObject();
                                    JSONArray jSONArray522222222222222222 = new JSONArray();
                                    jSONArray522222222222222222.put(jSONObject2);
                                    jSONObject422222222222222222.put("list", jSONArray522222222222222222);
                                    return jSONObject422222222222222222.toString();
                                }
                                arrayList14 = arrayList2;
                                str64 = str13;
                                arrayList15 = arrayList3;
                                str65 = str11;
                                str66 = str14;
                                str67 = strD13;
                                str68 = str108;
                                str69 = str12;
                                str70 = str9;
                                str71 = str10;
                                str72 = strD3;
                                str73 = str18;
                                str74 = strD16;
                                strD4 = z2 ? "json搜索模式，请补充正确的搜索后缀！" : "播放数据获取错误，请补充正确的播放数组等字段！";
                            }
                            strFixCover = str68;
                            strSubstring = strD4;
                            strU2 = "";
                            strU3 = strU2;
                            strU4 = strU3;
                            strU5 = strU4;
                            strU6 = strU5;
                            strU7 = strU6;
                            str75 = strSubstring;
                            str76 = strFixCover;
                            String strN2222222222 = n(str66);
                            String str1182222222222 = strU7;
                            String str1192222222222 = str69;
                            if (this.o.equals("1")) {
                            }
                            str78 = str1182222222222;
                            String str12022222222222 = str74;
                            JSONObject jSONObject322222222222 = new JSONObject();
                            String str12122222222222 = str70;
                            String str12222222222222 = str71;
                            jSONObject322222222222.put("vod_id", list2.get(0));
                            jSONObject322222222222.put("vod_name", str109);
                            jSONObject322222222222.put("vod_pic", str76);
                            jSONObject322222222222.put("type_name", strU2);
                            jSONObject322222222222.put("vod_year", strU4);
                            jSONObject322222222222.put("vod_area", strU3);
                            jSONObject322222222222.put("vod_remarks", strU5);
                            jSONObject322222222222.put("vod_director", strU6);
                            jSONObject322222222222.put("vod_actor", str78);
                            jSONObject322222222222.put("vod_content", strN2222222222);
                            if (D("线路合并", "不分线路", "0").equals("1")) {
                            }
                            String strJoin322222222222222222 = TextUtils.join("$$$", arrayList16);
                            String strJoin2222222222222222222 = TextUtils.join("$$$", arrayList17);
                            if (this.I != null) {
                            }
                            if (this.i) {
                            }
                            jSONObject2.put(strD5, strJoin2222222222222222222);
                            JSONObject jSONObject4222222222222222222 = new JSONObject();
                            JSONArray jSONArray5222222222222222222 = new JSONArray();
                            jSONArray5222222222222222222.put(jSONObject2);
                            jSONObject4222222222222222222.put("list", jSONArray5222222222222222222);
                            return jSONObject4222222222222222222.toString();
                        }
                        if (this.l == null || strArrSplit[3].indexOf(strD11) <= 0) {
                            arrayList = arrayList27;
                            sb4 = new StringBuilder(strArrSplit[0]);
                            sb4.append(strD11);
                            sb4.append(strArrSplit[2]);
                        } else {
                            arrayList = arrayList27;
                            String string8 = this.l.getString(strArrSplit[3].split("\\$")[1]);
                            if (string8 == null || string8.indexOf(strD12) <= 0) {
                                sb4 = new StringBuilder(strArrSplit[0]);
                                sb4.append(strD11);
                                sb4.append(strArrSplit[2]);
                            } else {
                                String strReplace = string8.replace(strArrSplit[0] + strD11 + strArrSplit[2], "").replace("##", strD12);
                                if (strReplace.startsWith(strD12)) {
                                    strReplace = strReplace.substring(1);
                                }
                                if (strReplace.endsWith(strD12)) {
                                    i17 = 0;
                                    strReplace = strReplace.substring(0, strReplace.length() - 1);
                                } else {
                                    i17 = 0;
                                }
                                list.set(0, list.get(i17) + "$$$" + strReplace);
                                string3 = strArrSplit[0] + strD11 + strArrSplit[2] + strD12 + strReplace;
                                arrayList26.add(string3);
                            }
                        }
                        string3 = sb4.toString();
                        arrayList26.add(string3);
                    }
                    arrayList2 = arrayList26;
                    strArr = strArrSplit;
                    str9 = strD17;
                    str13 = strD12;
                    str7 = str5;
                    str10 = strD15;
                    str11 = str110;
                    str12 = str111;
                    arrayList3 = arrayList;
                    str14 = str107;
                    str16 = str2;
                    str18 = "";
                    str17 = str7;
                    strB = B("跳转详情");
                    if (strB.length() > 1) {
                    }
                    strD3 = " ";
                    if (str63 == null) {
                    }
                    String strN22222222222 = n(str66);
                    String str11822222222222 = strU7;
                    String str11922222222222 = str69;
                    if (this.o.equals("1")) {
                    }
                    str78 = str11822222222222;
                    String str120222222222222 = str74;
                    JSONObject jSONObject3222222222222 = new JSONObject();
                    String str121222222222222 = str70;
                    String str122222222222222 = str71;
                    jSONObject3222222222222.put("vod_id", list2.get(0));
                    jSONObject3222222222222.put("vod_name", str109);
                    jSONObject3222222222222.put("vod_pic", str76);
                    jSONObject3222222222222.put("type_name", strU2);
                    jSONObject3222222222222.put("vod_year", strU4);
                    jSONObject3222222222222.put("vod_area", strU3);
                    jSONObject3222222222222.put("vod_remarks", strU5);
                    jSONObject3222222222222.put("vod_director", strU6);
                    jSONObject3222222222222.put("vod_actor", str78);
                    jSONObject3222222222222.put("vod_content", strN22222222222);
                    if (D("线路合并", "不分线路", "0").equals("1")) {
                    }
                    String strJoin3222222222222222222 = TextUtils.join("$$$", arrayList16);
                    String strJoin22222222222222222222 = TextUtils.join("$$$", arrayList17);
                    if (this.I != null) {
                    }
                    if (this.i) {
                    }
                    jSONObject2.put(strD5, strJoin22222222222222222222);
                    JSONObject jSONObject42222222222222222222 = new JSONObject();
                    JSONArray jSONArray52222222222222222222 = new JSONArray();
                    jSONArray52222222222222222222.put(jSONObject2);
                    jSONObject42222222222222222222.put("list", jSONArray52222222222222222222);
                    return jSONObject42222222222222222222.toString();
                }
                if (this.m) {
                    StringBuilder sb17 = new StringBuilder();
                    str4 = strD7;
                    sb17.append("获取到详情源码--> ");
                    sb17.append(strK);
                    spiderApi7.log(sb17.toString());
                    str3 = strK;
                } else {
                    str4 = strD7;
                    StringBuilder sb18 = new StringBuilder();
                    sb18.append("获取到详情源码--> ");
                    str3 = strK;
                    sb18.append(strK.split("<meta http")[0].split(",\\{")[0]);
                    sb18.append("......");
                    spiderApi7.log(sb18.toString());
                }
            }
            str5 = str3;
            String str1082 = strArrSplit[1];
            String str1092 = strArrSplit[0];
            ArrayList arrayList272 = new ArrayList();
            z3 = this.i;
            String strD112 = "$";
            String strD122 = "#";
            String strD132 = "&&";
            ArrayList arrayList282 = arrayList25;
            String strD142 = "<[^>]*>";
            String str1102 = strD8;
            String strD152 = "\\&#?[a-zA-Z0-9]{1,10};";
            String str1112 = strD142;
            String strD162 = "[><]";
            String strD172 = "\\s+";
            if (z3) {
            }
            arrayList2 = arrayList26;
            strArr = strArrSplit;
            str9 = strD172;
            str13 = strD122;
            str7 = str5;
            str10 = strD152;
            str11 = str1102;
            str12 = str1112;
            arrayList3 = arrayList;
            str14 = str107;
            str16 = str2;
            str18 = "";
            str17 = str7;
            strB = B("跳转详情");
            if (strB.length() > 1) {
            }
            strD3 = " ";
            if (str63 == null) {
            }
            String strN222222222222 = n(str66);
            String str118222222222222 = strU7;
            String str119222222222222 = str69;
            if (this.o.equals("1")) {
            }
            str78 = str118222222222222;
            String str1202222222222222 = str74;
            JSONObject jSONObject32222222222222 = new JSONObject();
            String str1212222222222222 = str70;
            String str1222222222222222 = str71;
            jSONObject32222222222222.put("vod_id", list2.get(0));
            jSONObject32222222222222.put("vod_name", str1092);
            jSONObject32222222222222.put("vod_pic", str76);
            jSONObject32222222222222.put("type_name", strU2);
            jSONObject32222222222222.put("vod_year", strU4);
            jSONObject32222222222222.put("vod_area", strU3);
            jSONObject32222222222222.put("vod_remarks", strU5);
            jSONObject32222222222222.put("vod_director", strU6);
            jSONObject32222222222222.put("vod_actor", str78);
            jSONObject32222222222222.put("vod_content", strN222222222222);
            if (D("线路合并", "不分线路", "0").equals("1")) {
            }
            String strJoin32222222222222222222 = TextUtils.join("$$$", arrayList16);
            String strJoin222222222222222222222 = TextUtils.join("$$$", arrayList17);
            if (this.I != null) {
            }
            if (this.i) {
            }
            jSONObject2.put(strD5, strJoin222222222222222222222);
            JSONObject jSONObject422222222222222222222 = new JSONObject();
            JSONArray jSONArray522222222222222222222 = new JSONArray();
            jSONArray522222222222222222222.put(jSONObject2);
            jSONObject422222222222222222222.put("list", jSONArray522222222222222222222);
            return jSONObject422222222222222222222.toString();
        } catch (Exception e18) {
            if (this.m) {
                Init.show(this.G + "调试->detailContent出错：" + e18.toString());
            }
            SpiderApi spiderApi12 = this.I;
            if (spiderApi12 != null) {
                com.github.catvod.spider.merge.i.b.a(e18, C0059d.b("detailContent()错误！-->"), spiderApi12);
            }
            return "";
        }
    }

    public String encrypt(String str, String str2, String str3, String str4) throws NoSuchPaddingException, NoSuchAlgorithmException, InvalidKeyException, InvalidAlgorithmParameterException {
        try {
            Cipher cipher = Cipher.getInstance("AES/CTR/PKCS5Padding");
            cipher.init(1, new SecretKeySpec(str3.getBytes(), "AES"), new IvParameterSpec(str4.getBytes()));
            return Base64.encodeToString(cipher.doFinal(str.getBytes(str2)), 0);
        } catch (Exception e) {
            SpiderApi spiderApi = this.I;
            if (spiderApi == null) {
                return null;
            }
            com.github.catvod.spider.merge.i.b.a(e, C0059d.b("encrypt()错误-->"), spiderApi);
            return null;
        }
    }

    protected final String f(String str, String str2, boolean z, HashMap<String, String> map) {
        if (str.startsWith("http")) {
            return str;
        }
        String strReplace = this.b;
        String strE = E("特殊分类", "特殊分类url", "特殊分类链接", "");
        String strF = F("起始页", "分类起始页码", "qishiye", "firstpage", "1");
        int length = this.r.length();
        String strD = "$1";
        if (length > 0 && strE.indexOf("$") >= 0 && strE.indexOf(this.r) >= 0) {
            String strA = n.a(strE, "#");
            StringBuilder sbB = C0059d.b(".*");
            sbB.append(this.r);
            sbB.append(".*?\\$(.*?)#.*");
            strReplace = strA.replaceAll(sbB.toString(), strD);
        }
        if (strReplace.indexOf("[") >= 0 || strReplace.indexOf("|") >= 0) {
            strReplace = str2.equals(strF) ? strReplace.replaceAll(".*[\\[|\\|].*(http[^\\]]*)\\]?.*", strD).replace("firstPage=", "") : strReplace.replaceAll("\\|\\|", "\\|").replaceAll("(.*)[\\[|\\|].*", strD);
        }
        String strD2 = "}";
        String strD3 = "{";
        if (z && this.a && map != null && map.size() > 0) {
            for (String str3 : map.keySet()) {
                String str4 = map.get(str3);
                if (str4.length() > 0) {
                    strReplace = strReplace.replace(strD3 + str3 + strD2, URLEncoder.encode(str4));
                }
            }
        }
        String strReplace2 = strReplace.replace("{cateId}", str).replace("{catePg}", str2);
        Matcher matcher = Pattern.compile("\\{(.*?)\\}").matcher(strReplace2);
        while (matcher.find()) {
            String strReplace3 = matcher.group(0).replace(strD3, "").replace(strD2, "");
            String strReplace4 = strReplace2.replace(matcher.group(0), "");
            StringBuilder sb = new StringBuilder();
            String strD4 = "/";
            sb.append(strD4);
            sb.append(strReplace3);
            sb.append(strD4);
            strReplace2 = strReplace4.replace(sb.toString(), "");
        }
        return strReplace2;
    }

    protected final com.github.catvod.spider.merge.f0.a g0(String str) throws JSONException, InterruptedException {
        String strJ;
        int iIndexOf = str.indexOf(";post");
        String strD = "xp";
        if (iIndexOf >= 0) {
            strJ = k(n.a(strD, str));
        } else {
            StringBuilder sbB = C0059d.b(strD);
            sbB.append(str.split(";")[0]);
            strJ = j(sbB.toString());
        }
        return new com.github.catvod.spider.merge.f0.a(com.github.catvod.spider.merge.N.a.l(strJ).R());
    }

    public String getToken(String str, String str2, String str3, String str4) {
        return encrypt(str, str2, str3, str4);
    }

    public String homeContent(boolean z) throws JSONException, UnknownHostException {
        String strP;
        String str;
        String strD;
        JSONObject jSONObjectOptJSONObject;
        String str2;
        String strD2 = "clan://localhost/";
        String strD3 = "clan://";
        String strD4 = "h";
        String strD5 = "类型";
        String strD6 = "筛选";
        String str3 = "";
        try {
            JSONObject jSONObject = new JSONObject();
            JSONArray jSONArray = new JSONArray();
            String strD7 = D("横图", "横图模式", "");
            String strB = B("分类详情");
            boolean z2 = strB.indexOf(strD5) >= 0 || strB.indexOf("年份") >= 0 || strB.indexOf("地区") >= 0 || strB.indexOf("导演") >= 0 || strB.indexOf("主演") >= 0 || strB.indexOf("简介") >= 0;
            int iIndexOf = this.s.indexOf(strD4);
            String strD8 = "3-";
            String strD9 = "-H";
            String strD10 = "2-";
            String strD11 = "21";
            String strD12 = "32";
            String strD13 = "\\d";
            String strD14 = "全部";
            String strD15 = "列数";
            String strD16 = "0";
            String strD17 = "1";
            JSONArray jSONArray2 = jSONArray;
            String strD18 = "type_flag";
            if (iIndexOf >= 0 || strD17.equals(strD7) || strD14.equals(strD7) || strD7.indexOf("首页") >= 0) {
                strP = p(strD7, strD15);
                if (strP.length() <= 0 || !strP.matches(strD13)) {
                    strP = strD16;
                }
                if (this.s.indexOf("h2") >= 0) {
                    strP = strD12;
                } else if (this.s.indexOf("h1") >= 0) {
                    strP = strD11;
                }
                jSONObject.put(strD18, strD10 + strP + strD9);
                str = "";
            } else if (z2) {
                String strP2 = p(strB, strD15);
                if (strP2.length() <= 0 || !strP2.matches(strD13)) {
                    strP2 = strD16;
                }
                if ("2".equals(strP2)) {
                    strP2 = strD12;
                } else if (strD17.equals(strP2)) {
                    strP2 = strD11;
                }
                jSONObject.put(strD18, strD8 + strP2);
                str = strP2;
                strP = "";
            } else {
                str = "";
                strP = str;
            }
            this.c = l();
            String strD19 = D("列表分类", "fenlei", "");
            if (strD19.isEmpty()) {
                strD19 = this.c;
            }
            String[] strArrSplit = strD19.split("#");
            int length = strArrSplit.length;
            int i = 0;
            while (i < length) {
                int i2 = length;
                try {
                    String[] strArr = strArrSplit;
                    String[] strArrSplit2 = strArrSplit[i].split("\\$");
                    JSONObject jSONObject2 = new JSONObject();
                    JSONObject jSONObject3 = jSONObject;
                    int i3 = i;
                    jSONObject2.put("type_name", strArrSplit2[0]);
                    jSONObject2.put("type_id", strArrSplit2[1]);
                    if (this.s.indexOf(strD4) >= 0 || strD17.equals(strD7) || strD14.equals(strD7) || strD7.indexOf(strArrSplit2[0]) >= 0) {
                        str2 = strD10 + strP + strD9;
                    } else if (z2) {
                        str2 = strD8 + str;
                    } else {
                        JSONArray jSONArray3 = jSONArray2;
                        jSONArray3.put(jSONObject2);
                        jSONArray2 = jSONArray3;
                        i = i3 + 1;
                        length = i2;
                        strArrSplit = strArr;
                        jSONObject = jSONObject3;
                    }
                    jSONObject2.put(strD18, str2);
                    JSONArray jSONArray32 = jSONArray2;
                    jSONArray32.put(jSONObject2);
                    jSONArray2 = jSONArray32;
                    i = i3 + 1;
                    length = i2;
                    strArrSplit = strArr;
                    jSONObject = jSONObject3;
                } catch (Exception e) {
                    e = e;
                    str3 = "";
                    if (this.m) {
                        Init.show(this.G + "调试->homeContent出错：" + e.toString());
                    }
                    SpiderApi spiderApi = this.I;
                    if (spiderApi != null) {
                        com.github.catvod.spider.merge.i.b.a(e, C0059d.b("homeContent()错误！-->"), spiderApi);
                    }
                    return str3;
                }
            }
            JSONObject jSONObject4 = jSONObject;
            jSONObject4.put("class", jSONArray2);
            try {
                JSONObject jSONObjectOptJSONObject2 = this.B.optJSONObject(strD6);
                strD = "filterdata";
                String strD20 = "filter";
                if (jSONObjectOptJSONObject2 != null || !B(strD6).isEmpty()) {
                    strD = strD6;
                } else if (this.B.optJSONObject(strD20) != null) {
                    strD = strD20;
                } else if (this.B.optJSONObject(strD) == null) {
                    strD = "";
                }
                jSONObjectOptJSONObject = this.B.optJSONObject(strD);
                str3 = "";
            } catch (Exception e2) {
                e = e2;
                str3 = "";
            }
            try {
                String strD21 = D(strD, "筛选数据", str3);
                String str4 = this.b;
                boolean z3 = !strD16.equals(B(strD6)) && (str4.indexOf("{class}") >= 0 || str4.indexOf("{area}") >= 0 || str4.indexOf("{year}") >= 0 || str4.indexOf("{by}") >= 0 || D(strD5, "筛选子分类名称", str3).length() > 1 || ((jSONObjectOptJSONObject != null && jSONObjectOptJSONObject.length() > 0) || strD21.length() > 1));
                this.a = z3;
                if (z && z3) {
                    if (strD21.startsWith("http") || strD21.startsWith("clan")) {
                        InetAddress localHost = InetAddress.getLocalHost();
                        StringBuilder sb = new StringBuilder("http://");
                        sb.append(localHost.getHostAddress());
                        sb.append(":");
                        sb.append(this.J);
                        sb.append("/file/");
                        if (strD21.startsWith(strD3)) {
                            strD21 = strD21.startsWith(strD2) ? strD21.replace(strD2, sb.toString()) : strD21.replace(strD3, sb.toString());
                        }
                        String strH = C0149b.h(getProxyDownloadUrl(strD21), null, null);
                        if (strH != null) {
                            jSONObjectOptJSONObject = new JSONObject(strH);
                        }
                    } else if (jSONObjectOptJSONObject == null || strD21.equals("ext")) {
                        jSONObjectOptJSONObject = q();
                    }
                    if (jSONObjectOptJSONObject != null) {
                        jSONObject4.put("filters", jSONObjectOptJSONObject);
                    }
                }
            } catch (Exception e3) {
                e = e3;
                if (this.m) {
                    Init.show(this.G + "调试->获取筛选出错：" + e.toString());
                }
                SpiderApi spiderApi2 = this.I;
                if (spiderApi2 != null) {
                    spiderApi2.log("获取筛选错误！-->" + e.toString());
                }
                return jSONObject4.toString();
            }
            return jSONObject4.toString();
        } catch (Exception e4) {
            e = e4;
        }
    }

    public String homeVideoContent() {
        String str;
        String str2;
        String strReplaceAll;
        String strD = "\\$";
        String strD2 = "fenlei";
        String strD3 = "列表分类";
        String strD4 = "1";
        try {
            String strF = F("首页", "热门", "homeContent", "shouye", "40");
            boolean zEquals = strF.equals(strD4);
            String strD5 = "首页";
            if (zEquals || strF.equals(strD5)) {
                strF = "40";
            }
            int length = D(strD3, strD2, "").length();
            String strD6 = "#";
            if (length < 3) {
                str = this.c + strD6;
            } else {
                str = D(strD3, strD2, "") + strD6;
            }
            this.e = 40;
            int iIndexOf = strF.indexOf("$");
            String strD7 = "$1";
            String strD8 = "\\$(.*?)#.*";
            String strD9 = ".*";
            if (iIndexOf >= 0) {
                this.e = Integer.parseInt(strF.split(strD)[1]);
                String str3 = strF.split(strD)[0];
                if (str3.equals(strD5)) {
                    strReplaceAll = "";
                } else {
                    str2 = strD9 + str3 + strD8;
                    strReplaceAll = str.replaceAll(str2, strD7);
                }
            } else if (strF.matches("\\d+")) {
                this.e = Integer.parseInt(strF);
                strReplaceAll = "";
            } else {
                str2 = strD9 + strF + strD8;
                strReplaceAll = str.replaceAll(str2, strD7);
            }
            if (this.e > 0) {
                this.d = true;
                this.r = strD5;
                JSONObject jSONObjectE = e(strReplaceAll, strD4, false, new HashMap<>());
                this.r = "";
                this.d = false;
                return jSONObjectE != null ? jSONObjectE.toString() : "";
            }
        } catch (Exception e) {
            if (this.m) {
                Init.show(this.G + "调试->获取首页资源出错：" + e.toString());
            }
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                com.github.catvod.spider.merge.i.b.a(e, C0059d.b("获取首页资源错误！-->"), spiderApi);
            }
        }
        return "";
    }

    final String i(String str) {
        if (!str.isEmpty()) {
            String strD = "\\";
            String[] strArr = {strD, "$", "(", ")", "*", "+", ".", "[", "]", "?", "^", "{", "}", "|"};
            for (int i = 0; i < 14; i++) {
                String str2 = strArr[i];
                if (str.indexOf(str2) >= 0) {
                    str = str.replace(str2, strD + str2);
                }
            }
        }
        return str;
    }

    public void init(Context context) {
        super.init(context);
    }

    public void init(Context context, String str) throws JSONException {
        String strD = "逗号";
        String strD2 = ",";
        this.C = context;
        super.init(context, str);
        if (str != null) {
            try {
                if (str.startsWith("http")) {
                    if (str.indexOf("{cateId}") < 0) {
                        this.B = new JSONObject(C0149b.h(getProxyDownloadUrl(str), null, null));
                    } else {
                        JSONObject jSONObject = new JSONObject();
                        this.B = jSONObject;
                        jSONObject.put("分类url", str);
                    }
                } else if (str.startsWith("{")) {
                    this.B = new JSONObject(str);
                } else {
                    this.B = new JSONObject();
                    String strReplace = str.replace("\\,", strD);
                    int iIndexOf = strReplace.indexOf(strD2);
                    String strD3 = ":";
                    if (iIndexOf < 0) {
                        this.B.put(strReplace.substring(0, strReplace.indexOf(strD3)), strReplace.substring(strReplace.indexOf(strD3) + 1).replace(strD, strD2));
                    } else {
                        for (String str2 : strReplace.split(strD2)) {
                            this.B.put(str2.substring(0, str2.indexOf(strD3)), str2.substring(str2.indexOf(strD3) + 1).replace(strD, strD2));
                        }
                    }
                }
                M();
            } catch (JSONException e) {
                if (this.m) {
                    Init.show("请检配置ext");
                }
                SpiderApi spiderApi = this.I;
                if (spiderApi != null) {
                    StringBuilder sbB = C0059d.b("请检配置ext-->");
                    sbB.append(e.toString());
                    spiderApi.log(sbB.toString());
                }
            }
        }
    }

    public void initApi(SpiderApi spiderApi) {
        this.I = spiderApi;
        super.initApi(spiderApi);
        String port = spiderApi.getPort();
        this.J = port;
        Init.e = port;
        StringBuilder sbB = C0059d.b("Id版端口：");
        sbB.append(this.J);
        spiderApi.log(sbB.toString());
    }

    public boolean isVideoFormat(String str) {
        String lowerCase = str.toLowerCase();
        if (!lowerCase.startsWith("http") && !lowerCase.startsWith("magnet")) {
            return false;
        }
        String strD = D("嗅探词", "VideoFormat", "m3u8#.mp4#.flv#.mp3#.m4a#magnet:#ed2k:#ftp:#thunder:#push:#tvbox-xg:");
        String strD2 = "#";
        String[] strArrSplit = strD.split(strD2);
        String[] strArrSplit2 = D("过滤词", "VideoFilter", "url=http#;post;#.js").split(strD2);
        for (String str2 : strArrSplit) {
            if (lowerCase.indexOf(str2) >= 0) {
                for (String str3 : strArrSplit2) {
                    if (lowerCase.indexOf(str3) >= 0) {
                        return false;
                    }
                }
                return true;
            }
        }
        return false;
    }

    protected final String j(String str) throws JSONException, InterruptedException {
        String strH;
        String strH2;
        String strA = n.a("###", str);
        String strK = K(str);
        if (strK.indexOf(";post") >= 0) {
            return k(strK);
        }
        boolean zStartsWith = strK.startsWith("xp");
        String strD = "$1";
        if (zStartsWith) {
            strK = strK.replaceAll("xp(http.*)", strD);
        }
        String str2 = this.s;
        int iIndexOf = str2.indexOf("g");
        String strD2 = "UTF-8";
        String strD3 = iIndexOf >= 0 ? "GBK" : E("编码", "网页编码格式", "Coding_format", strD2);
        String strTrim = "";
        if (strD2.equals(strD3)) {
            strH = "";
        } else {
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                spiderApi.log("编码--> " + strD3);
            }
            strH = h(strK);
        }
        HashMap map = new HashMap();
        boolean z = true;
        if (strH.length() < 1) {
            if (this.s.indexOf("J") < 0 || strK.indexOf("outerHTML") >= 0 || strK.indexOf("innerHTML") >= 0 || this.I == null) {
                HashMap<String, String> mapR = !"搜索".equals(this.r) ? r(strK) : I(strK);
                strK = getProxyDownloadUrl(strK);
                strH2 = C0149b.h(strK, mapR, map);
            } else {
                String strD4 = this.s.indexOf("Jb") >= 0 ? ":document.body.innerHTML" : ":document.documentElement.outerHTML";
                String str3 = this.I.getAddress(true) + "webparse/" + strK + "<<eval" + (str2.matches(".*Jb?\\d+.*") ? str2.replaceAll(".*Jb?(\\d+).*", strD) : "") + strD4;
                SpiderApi spiderApi2 = this.I;
                if (spiderApi2 != null) {
                    spiderApi2.log("正在使用代理get--> " + str3);
                }
                strH2 = this.I.webParse(str3, "");
            }
            strH = strH2;
            if (strH == null) {
                strH = "";
            }
        }
        T(map);
        String strV = V(P(strK, strH));
        String str4 = this.A;
        String strD5 = "0";
        boolean zEquals = strD5.equals(str4);
        String strD6 = "人机验证";
        String strD7 = "滑动验证";
        String strD8 = "验证";
        String strD9 = "输入验证码";
        String strD10 = "安全验证";
        if (zEquals || ((this.s.indexOf("y") < 0 && this.s.indexOf("Y") < 0 && B(strD8).length() <= 0) || (strV.indexOf(strD10) < 0 && strV.indexOf(strD9) < 0 && strV.indexOf(strD7) < 0 && strV.indexOf(strD6) < 0))) {
            z = false;
        }
        if (z) {
            SpiderApi spiderApi3 = this.I;
            if (spiderApi3 != null) {
                spiderApi3.log("弹窗验证，源码为--> " + strV);
            }
            strV = d0("fetch", n.a(strK, strA), strV, B(strD8));
            if (strV.indexOf(strD10) < 0 || strV.indexOf(strD9) < 0 || strV.indexOf(strD7) < 0 || strV.indexOf(strD6) < 0) {
                Init.show("验证成功！");
                this.A = strD5;
            }
        }
        if (strV != null) {
            if (zStartsWith) {
                strTrim = strV;
            } else {
                String strD11 = " ";
                String strD12 = "空空空";
                strTrim = strV.replace(strD11, strD12).replaceAll("\\s+", "").replace(strD12, strD11).trim();
            }
        }
        this.x = strTrim;
        return strTrim;
    }

    protected final String k(String str) throws JSONException, InterruptedException {
        String result;
        String str2;
        LinkedHashMap linkedHashMap;
        String[] strArr;
        String strA = n.a("###", str);
        String strK = K(str);
        boolean zStartsWith = strK.startsWith("xp");
        String strD = "$1";
        if (zStartsWith) {
            strK = strK.replaceAll("xp(http.*)", strD);
        }
        int iIndexOf = this.s.indexOf("g");
        String strD2 = "UTF-8";
        String strD3 = iIndexOf >= 0 ? "GBK" : E("编码", "网页编码格式", "Coding_format", strD2);
        String strTrim = "";
        if (strD2.equals(strD3)) {
            result = "";
        } else {
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                spiderApi.log("编码--> " + strD3);
            }
            result = h(strK);
        }
        boolean z = false;
        if (result.length() < 1) {
            String strTrim2 = strK.split(";post;")[1].trim();
            String str3 = strK.split(";")[0];
            String str4 = this.s;
            if (str4.indexOf("J") < 0 || str3.indexOf("outerHTML") >= 0 || str3.indexOf("innerHTML") >= 0 || this.I == null) {
                str2 = str3;
            } else {
                String strD4 = this.s.indexOf("Jb") >= 0 ? ":document.body.innerHTML" : ":document.documentElement.outerHTML";
                str2 = this.I.getAddress(true) + "webparse/" + str3 + "<<eval" + (str4.matches(".*Jb?\\d+.*") ? str4.replaceAll(".*Jb?(\\d+).*", strD) : "") + strD4;
                SpiderApi spiderApi2 = this.I;
                if (spiderApi2 != null) {
                    spiderApi2.log("正在post代理--> " + str2);
                }
                SpiderApi spiderApi3 = this.I;
                if (spiderApi3 != null) {
                    spiderApi3.log("postBody--> " + strTrim2);
                }
            }
            HashMap<String, String> mapR = !"搜索".equals(this.r) ? r(str3) : I(str3);
            AbstractC0159b abstractC0159b = new AbstractC0159b() { // from class: com.github.catvod.spider.XBPQ.6
                @Override // com.github.catvod.spider.merge.k.AbstractC0160c
                protected final void onFailure(Call call, Exception exc) {
                }

                @Override // com.github.catvod.spider.merge.k.AbstractC0160c
                protected final /* bridge */ /* synthetic */ void onResponse(String str5) {
                }
            };
            SpiderApi spiderApi4 = this.I;
            if (spiderApi4 != null) {
                spiderApi4.log("发出post请求...");
            }
            if (strTrim2.isEmpty()) {
                C0164g.b();
                linkedHashMap = null;
            } else if (strTrim2.startsWith("{") && strTrim2.endsWith("}")) {
                try {
                    C0164g.f(C0164g.b(), getProxyDownloadUrl(str2), new JSONObject(strTrim2).toString(), mapR, abstractC0159b);
                } catch (JSONException e) {
                    if (this.m) {
                        Init.show(this.G + "调试->fetchPost出错：" + e.toString());
                    }
                    SpiderApi spiderApi5 = this.I;
                    if (spiderApi5 != null) {
                        StringBuilder sbB = C0059d.b("fetchPost()错误-->");
                        sbB.append(e.toString());
                        spiderApi5.log(sbB.toString());
                    }
                }
                result = abstractC0159b.getResult();
                strK = str3;
            } else {
                linkedHashMap = new LinkedHashMap();
                String[] strArrSplit = strTrim2.split("\\&");
                int length = strArrSplit.length;
                int i = 0;
                while (i < length) {
                    String str5 = strArrSplit[i];
                    String strD5 = "=";
                    if (str5.endsWith(strD5)) {
                        strArr = strArrSplit;
                    } else {
                        int iIndexOf2 = str5.indexOf(strD5);
                        strArr = strArrSplit;
                        linkedHashMap.put(str5.substring(0, iIndexOf2), str5.substring(iIndexOf2 + 1));
                    }
                    i++;
                    strArrSplit = strArr;
                }
                C0164g.b();
            }
            C0164g.e(C0164g.b(), getProxyDownloadUrl(str2), linkedHashMap, mapR, abstractC0159b);
            result = abstractC0159b.getResult();
            strK = str3;
        }
        if (result == null) {
            result = "";
        }
        String strV = V(P(strK, result));
        String str6 = this.A;
        String strD6 = "0";
        boolean zEquals = strD6.equals(str6);
        String strD7 = "人机验证";
        String strD8 = "滑动验证";
        String strD9 = "验证";
        String strD10 = "输入验证码";
        String strD11 = "安全验证";
        if (!zEquals && ((this.s.indexOf("y") >= 0 || this.s.indexOf("Y") >= 0 || B(strD9).length() > 0) && (strV.indexOf(strD11) >= 0 || strV.indexOf(strD10) >= 0 || strV.indexOf(strD8) >= 0 || strV.indexOf(strD7) >= 0))) {
            z = true;
        }
        if (z) {
            SpiderApi spiderApi6 = this.I;
            if (spiderApi6 != null) {
                spiderApi6.log("需要验证，源码为--> " + strV);
            }
            strV = d0("fetchPost", n.a(strK, strA), strV, B(strD9));
            if (strV.indexOf(strD11) < 0 || strV.indexOf(strD10) < 0 || strV.indexOf(strD8) < 0 || strV.indexOf(strD7) < 0) {
                Init.show("验证成功！");
                this.A = strD6;
            }
        }
        if (strV != null) {
            if (zStartsWith) {
                strTrim = strV;
            } else {
                String strD12 = " ";
                String strD13 = "空空空";
                strTrim = strV.replace(strD12, strD13).replaceAll("\\s+", "").replace(strD13, strD12).trim();
            }
        }
        this.x = strTrim;
        return strTrim;
    }

    public Object[] mProxy(Map<String, String> map) {
        return Proxy.proxy(map);
    }

    public boolean manualVideoCheck() {
        return !D("嗅探词", "过滤词", "").isEmpty() || C("手动嗅探", "ManualSniffer").equals("1") || this.s.indexOf("x") >= 0;
    }

    /* JADX WARN: Removed duplicated region for block: B:68:0x02ba  */
    /* JADX WARN: Removed duplicated region for block: B:70:0x02c6  */
    /* JADX WARN: Removed duplicated region for block: B:71:0x02da  */
    /* JADX WARN: Removed duplicated region for block: B:74:0x02e1  */
    /* JADX WARN: Removed duplicated region for block: B:77:0x0328  */
    /* JADX WARN: Removed duplicated region for block: B:83:0x034a  */
    /* JADX WARN: Removed duplicated region for block: B:85:0x034f  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    protected final String n(String str) {
        String str2;
        String str3;
        String str4;
        String str5;
        String strTrim;
        String strD;
        String strD2;
        String strD3;
        String strD4;
        String strD5;
        String str6;
        XBPQ xbpq;
        String strD6;
        String str7;
        StringBuilder sb;
        String str8;
        String strD7;
        String strD8;
        String str9;
        String str10;
        String str11 = this.z;
        String strD9 = "0";
        if (strD9.equals(str11)) {
            return "";
        }
        String strB = B("登录");
        boolean zEquals = "搜索".equals(this.r);
        String strD10 = "；；";
        String strD11 = "&&";
        String strD12 = "$";
        String strD13 = "@";
        String strD14 = "#";
        String strD15 = ";";
        if (zEquals) {
            str2 = strD9;
            str3 = "";
            str4 = strD15;
            str5 = strD14;
            strTrim = F("搜索请求头", "搜索请求头参数", "search_header", "SHeaders", "").replace(strD13, strD12).replace(strD11, str5).replace(strD10, str4).trim();
            if (strTrim.length() < 1) {
                strD = "请求头";
                strD2 = "请求头参数";
                strD3 = "ua";
                strD4 = "Headers";
                strD5 = "UserAgent";
                str6 = "";
                xbpq = this;
            }
            HashMap map = new HashMap();
            map.put("User-Agent", J(strTrim));
            HashMap map2 = new HashMap();
            HashMap map3 = new HashMap();
            int length = strB.length();
            String strD16 = "=";
            strD6 = "$1";
            String strD17 = ";post;";
            if ((length <= 0 && strB.indexOf(strD17) >= 0) || str.indexOf(strD17) >= 0) {
                if (strB.length() > 0) {
                    String str12 = strB.split(strD17)[0];
                    str7 = strD11;
                    strB = strB.split(strD17).length > 1 ? strB.split(strD17)[1] : str3;
                    str9 = str12;
                } else {
                    str7 = strD11;
                    if (str.indexOf(strD17) >= 0) {
                        str9 = str.split(strD17)[0];
                        strB = str.split(strD17).length > 1 ? str.split(strD17)[1] : str3;
                    } else {
                        str9 = str3;
                    }
                }
                if (strB.length() > 0) {
                    String[] strArrSplit = strB.split("\\&");
                    int length2 = strArrSplit.length;
                    str10 = strB;
                    int i = 0;
                    while (i < length2) {
                        int i2 = length2;
                        String str13 = strArrSplit[i];
                        map2.put(str13.split(strD16)[0], str13.split(strD16)[1]);
                        i++;
                        length2 = i2;
                        strArrSplit = strArrSplit;
                    }
                } else {
                    str10 = strB;
                }
                map.put("Referer", str9);
                StringBuilder sb2 = new StringBuilder();
                StringBuilder sb3 = new StringBuilder();
                sb3.append(str);
                String strD18 = "/";
                sb3.append(strD18);
                sb2.append(sb3.toString().replaceAll(".*(https?\\://[^/]+)/.*", strD6));
                sb2.append(strD18);
                map.put("Origin", sb2.toString());
                C0149b.d(getProxyDownloadUrl(str9), map2, map, map3);
                strB = str10;
            }
            T(map3);
            sb = new StringBuilder(this.z);
            str8 = str3;
            strD7 = D("播放请求头", "直接播放直链视频请求头", str8);
            strD8 = "ookie";
            if (strTrim.indexOf(strD8) < 0 || strD7.indexOf(strD8) >= 0) {
                int iIndexOf = strTrim.indexOf(strD8);
                String strD19 = ".*ookie\\$([^#]+?)#.*";
                String strReplaceAll = iIndexOf < 0 ? (strTrim + str5).replaceAll(strD19, strD6) : str8;
                if (strD7.indexOf(strD8) >= 0) {
                    StringBuilder sb4 = new StringBuilder();
                    sb4.append(strReplaceAll);
                    sb4.append(str4);
                    sb4.append((strD7.replace(strD13, strD12).replace(str7, str5) + str5).replace(strD10, str4).replaceAll(strD19, strD6));
                    strReplaceAll = sb4.toString();
                }
                for (String str14 : strReplaceAll.replaceAll(";+", str4).split(str4)) {
                    if (sb.indexOf(str14.split(strD16)[0]) < 0) {
                        sb.append(str14);
                        sb.append(str4);
                    }
                }
            }
            if (sb.toString().length() >= 2) {
                this.z = str2;
                return str8;
            }
            if (strB.length() > 1) {
                SharedPreferences.Editor editorEdit = Init.d.edit();
                String string = sb.toString();
                this.z = string;
                editorEdit.putString(this.G, string);
                editorEdit.apply();
            }
            if ("cookie".equals(this.o)) {
                Init.show(sb.toString());
            }
            return sb.toString();
        }
        if (this.z.length() > 1) {
            return this.z;
        }
        if (this.s.indexOf("c") < 0 && (strB.length() > 1 || this.s.indexOf("y") >= 0 || this.s.indexOf("Y") >= 0 || this.s.indexOf("L") >= 0 || this.s.indexOf("点击") >= 0 || B("验证").length() > 0 || B("浏览器").length() > 0)) {
            String string2 = Init.d.getString(this.G, "");
            if (string2.length() > 1) {
                this.z = string2;
                return string2;
            }
        }
        strD = "请求头";
        strD2 = "请求头参数";
        strD3 = "ua";
        xbpq = this;
        str2 = strD9;
        strD4 = "Headers";
        str4 = strD15;
        strD5 = "UserAgent";
        str3 = "";
        str5 = strD14;
        str6 = "";
        strTrim = xbpq.G(strD, strD2, strD3, strD4, strD5, str6).replace(strD13, strD12).replace(strD11, str5).replace(strD10, str4).trim();
        HashMap map4 = new HashMap();
        map4.put("User-Agent", J(strTrim));
        HashMap map22 = new HashMap();
        HashMap map32 = new HashMap();
        int length3 = strB.length();
        String strD162 = "=";
        strD6 = "$1";
        String strD172 = ";post;";
        str7 = length3 <= 0 ? strD11 : strD11;
        T(map32);
        sb = new StringBuilder(this.z);
        str8 = str3;
        strD7 = D("播放请求头", "直接播放直链视频请求头", str8);
        strD8 = "ookie";
        if (strTrim.indexOf(strD8) < 0) {
            int iIndexOf2 = strTrim.indexOf(strD8);
            String strD192 = ".*ookie\\$([^#]+?)#.*";
            if (iIndexOf2 < 0) {
            }
            if (strD7.indexOf(strD8) >= 0) {
            }
            while (i < r2) {
            }
        }
        if (sb.toString().length() >= 2) {
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:341:0x0887 A[Catch: Exception -> 0x09c0, TryCatch #9 {Exception -> 0x09c0, blocks: (B:345:0x08c8, B:347:0x08d9, B:348:0x08e2, B:350:0x08ff, B:352:0x090d, B:354:0x091b, B:356:0x0929, B:359:0x0944, B:361:0x0952, B:364:0x095c, B:366:0x0960, B:367:0x0986, B:363:0x0956, B:358:0x0937, B:339:0x0880, B:341:0x0887, B:342:0x08a8, B:344:0x08ac, B:371:0x098f, B:373:0x099d, B:374:0x09b9), top: B:404:0x0071 }] */
    /* JADX WARN: Removed duplicated region for block: B:344:0x08ac A[Catch: Exception -> 0x09c0, TryCatch #9 {Exception -> 0x09c0, blocks: (B:345:0x08c8, B:347:0x08d9, B:348:0x08e2, B:350:0x08ff, B:352:0x090d, B:354:0x091b, B:356:0x0929, B:359:0x0944, B:361:0x0952, B:364:0x095c, B:366:0x0960, B:367:0x0986, B:363:0x0956, B:358:0x0937, B:339:0x0880, B:341:0x0887, B:342:0x08a8, B:344:0x08ac, B:371:0x098f, B:373:0x099d, B:374:0x09b9), top: B:404:0x0071 }] */
    /* JADX WARN: Removed duplicated region for block: B:347:0x08d9 A[Catch: Exception -> 0x09c0, TryCatch #9 {Exception -> 0x09c0, blocks: (B:345:0x08c8, B:347:0x08d9, B:348:0x08e2, B:350:0x08ff, B:352:0x090d, B:354:0x091b, B:356:0x0929, B:359:0x0944, B:361:0x0952, B:364:0x095c, B:366:0x0960, B:367:0x0986, B:363:0x0956, B:358:0x0937, B:339:0x0880, B:341:0x0887, B:342:0x08a8, B:344:0x08ac, B:371:0x098f, B:373:0x099d, B:374:0x09b9), top: B:404:0x0071 }] */
    /* JADX WARN: Removed duplicated region for block: B:350:0x08ff A[Catch: Exception -> 0x09c0, TryCatch #9 {Exception -> 0x09c0, blocks: (B:345:0x08c8, B:347:0x08d9, B:348:0x08e2, B:350:0x08ff, B:352:0x090d, B:354:0x091b, B:356:0x0929, B:359:0x0944, B:361:0x0952, B:364:0x095c, B:366:0x0960, B:367:0x0986, B:363:0x0956, B:358:0x0937, B:339:0x0880, B:341:0x0887, B:342:0x08a8, B:344:0x08ac, B:371:0x098f, B:373:0x099d, B:374:0x09b9), top: B:404:0x0071 }] */
    /* JADX WARN: Removed duplicated region for block: B:358:0x0937 A[Catch: Exception -> 0x09c0, TryCatch #9 {Exception -> 0x09c0, blocks: (B:345:0x08c8, B:347:0x08d9, B:348:0x08e2, B:350:0x08ff, B:352:0x090d, B:354:0x091b, B:356:0x0929, B:359:0x0944, B:361:0x0952, B:364:0x095c, B:366:0x0960, B:367:0x0986, B:363:0x0956, B:358:0x0937, B:339:0x0880, B:341:0x0887, B:342:0x08a8, B:344:0x08ac, B:371:0x098f, B:373:0x099d, B:374:0x09b9), top: B:404:0x0071 }] */
    /* JADX WARN: Removed duplicated region for block: B:361:0x0952 A[Catch: Exception -> 0x09c0, TryCatch #9 {Exception -> 0x09c0, blocks: (B:345:0x08c8, B:347:0x08d9, B:348:0x08e2, B:350:0x08ff, B:352:0x090d, B:354:0x091b, B:356:0x0929, B:359:0x0944, B:361:0x0952, B:364:0x095c, B:366:0x0960, B:367:0x0986, B:363:0x0956, B:358:0x0937, B:339:0x0880, B:341:0x0887, B:342:0x08a8, B:344:0x08ac, B:371:0x098f, B:373:0x099d, B:374:0x09b9), top: B:404:0x0071 }] */
    /* JADX WARN: Removed duplicated region for block: B:363:0x0956 A[Catch: Exception -> 0x09c0, TryCatch #9 {Exception -> 0x09c0, blocks: (B:345:0x08c8, B:347:0x08d9, B:348:0x08e2, B:350:0x08ff, B:352:0x090d, B:354:0x091b, B:356:0x0929, B:359:0x0944, B:361:0x0952, B:364:0x095c, B:366:0x0960, B:367:0x0986, B:363:0x0956, B:358:0x0937, B:339:0x0880, B:341:0x0887, B:342:0x08a8, B:344:0x08ac, B:371:0x098f, B:373:0x099d, B:374:0x09b9), top: B:404:0x0071 }] */
    /* JADX WARN: Removed duplicated region for block: B:366:0x0960 A[Catch: Exception -> 0x09c0, TryCatch #9 {Exception -> 0x09c0, blocks: (B:345:0x08c8, B:347:0x08d9, B:348:0x08e2, B:350:0x08ff, B:352:0x090d, B:354:0x091b, B:356:0x0929, B:359:0x0944, B:361:0x0952, B:364:0x095c, B:366:0x0960, B:367:0x0986, B:363:0x0956, B:358:0x0937, B:339:0x0880, B:341:0x0887, B:342:0x08a8, B:344:0x08ac, B:371:0x098f, B:373:0x099d, B:374:0x09b9), top: B:404:0x0071 }] */
    /* JADX WARN: Removed duplicated region for block: B:382:0x09c8  */
    /* JADX WARN: Removed duplicated region for block: B:385:0x09ed  */
    /* JADX WARN: Type inference failed for: r12v3, types: [java.lang.StringBuilder] */
    /* JADX WARN: Type inference failed for: r12v5, types: [java.lang.StringBuilder] */
    /* JADX WARN: Type inference failed for: r13v4, types: [java.lang.String] */
    /* JADX WARN: Type inference failed for: r14v4, types: [java.lang.String] */
    /* JADX WARN: Type inference failed for: r27v0, types: [com.github.catvod.spider.XBPQ] */
    /* JADX WARN: Type inference failed for: r2v13, types: [java.lang.CharSequence, java.lang.String] */
    /* JADX WARN: Type inference failed for: r4v33, types: [java.lang.String[]] */
    /* JADX WARN: Type inference failed for: r7v26, types: [java.lang.String] */
    /* JADX WARN: Type inference failed for: r9v26 */
    /* JADX WARN: Type inference failed for: r9v27, types: [java.lang.String] */
    /* JADX WARN: Type inference failed for: r9v34, types: [java.lang.String] */
    /* JADX WARN: Type inference failed for: r9v35, types: [java.lang.String] */
    /* JADX WARN: Type inference failed for: r9v37, types: [java.lang.String] */
    /* JADX WARN: Type inference failed for: r9v38, types: [java.lang.String] */
    /* JADX WARN: Type inference failed for: r9v64 */
    /* JADX WARN: Type inference failed for: r9v65 */
    /* JADX WARN: Type inference failed for: r9v66 */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    public String playerContentInternel(String str, String str2, List<String> list) throws JSONException, InterruptedException, NumberFormatException {
        String str3;
        SpiderApi spiderApi;
        String str4;
        String str5;
        String str6;
        String str7;
        JSONObject jSONObject;
        String str8;
        String str9;
        String str10;
        String str11;
        SpiderApi spiderApi2;
        ?? S;
        String str12;
        String str13;
        String str14;
        String str15;
        int i;
        int i2;
        String str16;
        String str17;
        String str18;
        String strReplace;
        String str19;
        ?? r4;
        ?? Replace;
        String str20;
        int i3;
        JSONObject jSONObject2;
        JSONObject jSONObject3;
        int i4;
        SpiderApi spiderApi3;
        StringBuilder sb;
        String strB;
        JSONObject jSONObject4;
        String strS;
        SpiderApi spiderApi4;
        String proxyDownloadUrl = str2;
        String strD = "?";
        String strD2 = "跳转播放链接";
        String strD3 = "0";
        String strD4 = "指定代理";
        String strD5 = "1";
        SpiderApi spiderApi5 = this.I;
        if (spiderApi5 != null) {
            str3 = "playerContent(flag=" + str + ", id=" + proxyDownloadUrl + ", vipFlags=" + list.toString() + ")";
            spiderApi5.log(str3);
        }
        try {
            try {
                if (!str.equals(">超清<") && !str.equals(">2K<") && !str.equals(">原画<")) {
                    JSONObject jSONObject5 = new JSONObject();
                    if (proxyDownloadUrl.startsWith("/") && !proxyDownloadUrl.startsWith("//")) {
                        proxyDownloadUrl = this.f + proxyDownloadUrl;
                    }
                    if (this.t && !isVideoFormat(proxyDownloadUrl)) {
                        HashMap<String, String> mapR = r(proxyDownloadUrl);
                        proxyDownloadUrl = getProxyDownloadUrl(proxyDownloadUrl);
                        String strG = C0149b.g(proxyDownloadUrl, mapR);
                        if (strG.indexOf("检测中") >= 0 && strG.indexOf("跳转中") >= 0 && strG.indexOf("btwaf") >= 0) {
                            String str21 = Y(strG, "btwaf=&&\"", "").get(0);
                            StringBuilder sb2 = new StringBuilder();
                            sb2.append(proxyDownloadUrl);
                            if (proxyDownloadUrl.indexOf(strD) >= 0) {
                                strD = "&";
                            }
                            sb2.append(strD);
                            sb2.append("btwaf=");
                            sb2.append(str21);
                            proxyDownloadUrl = sb2.toString();
                        }
                    }
                    final String strReplace2 = proxyDownloadUrl;
                    final String strN = n(strReplace2);
                    if (this.s.indexOf("点击") >= 0 && !strD3.equals(this.A)) {
                        try {
                            Init.run(new Runnable() { // from class: com.github.catvod.spider.b
                                @Override // java.lang.Runnable
                                public final void run() {
                                    final XBPQ xbpq = this.c;
                                    String str22 = strReplace2;
                                    String str23 = strN;
                                    String str24 = XBPQ.K;
                                    xbpq.getClass();
                                    k.A("内置网页浏览器", str22, str23, new j() { // from class: com.github.catvod.spider.XBPQ.2
                                        @Override // com.github.catvod.spider.merge.j.j
                                        public void vertifyCode(String str25) {
                                            if (str25.indexOf("$$$") > 1) {
                                                String[] strArrSplit = str25.split("\\$\\$\\$");
                                                String str26 = strArrSplit[0];
                                                String strD6 = "#";
                                                XBPQ.K = str26.split(strD6)[0];
                                                XBPQ.this.z = strArrSplit[0].split(strD6)[1];
                                                SharedPreferences.Editor editorEdit = Init.d.edit();
                                                editorEdit.putString(n.b(new StringBuilder(), XBPQ.this.G, "_ua"), strArrSplit[0].split(strD6)[0]);
                                                editorEdit.putString(XBPQ.this.G, strArrSplit[0].split(strD6)[1]);
                                                editorEdit.apply();
                                            }
                                            XBPQ.this.A = "0";
                                        }
                                    });
                                }
                            }, 200);
                            while ("".equals(this.A)) {
                                try {
                                    Thread.sleep(500L);
                                } catch (Exception e) {
                                    if (this.m) {
                                        Init.show(this.G + "调试->playerContent线程睡眠错：" + e.toString());
                                    }
                                    SpiderApi spiderApi6 = this.I;
                                    if (spiderApi6 != null) {
                                        spiderApi6.log("playerContent线程睡眠错误！-->" + e.toString());
                                    }
                                }
                            }
                        } catch (Exception e2) {
                            if (this.m) {
                                Init.show(this.G + "调试->点击播放弹窗出错：" + e2.toString());
                            }
                            SpiderApi spiderApi7 = this.I;
                            if (spiderApi7 != null) {
                                spiderApi7.log("点击播放弹窗错误！-->" + e2.toString());
                            }
                        }
                        if (!strD3.equals(this.A)) {
                            this.A = "";
                        }
                    }
                    boolean zEquals = E("免嗅", "mac", "Anal_MacPlayer", strD5).equals(strD5);
                    String strD6 = "强制解析";
                    String strD7 = "j";
                    boolean z = zEquals && this.s.indexOf("m0") < 0 && this.s.indexOf(strD7) < 0 && !B(strD6).equals(strD5) && this.s.indexOf("x") < 0;
                    String strD8 = D(strD2, "播放链接二次截取", "");
                    String strB2 = B("二次跳转播放链接");
                    String strB3 = B("三次跳转播放链接");
                    String strB4 = B("四次跳转播放链接");
                    String strB5 = B("五次跳转播放链接");
                    String str22 = strD2;
                    String strC = C("CODE", "UTF-8");
                    String strB6 = B("KEY");
                    String str23 = "";
                    try {
                        String strB7 = B("IV");
                        boolean zIsVideoFormat = isVideoFormat(strReplace2);
                        String strD9 = "url";
                        String strD10 = "跳转post";
                        String strD11 = "解析";
                        String strD12 = "parse";
                        if (zIsVideoFormat) {
                            i4 = 0;
                            jSONObject5.put(strD12, i4);
                            str7 = strD9;
                            jSONObject4 = jSONObject5;
                            str9 = str23;
                            str10 = strD11;
                            str11 = strD10;
                        } else {
                            int length = strB6.length();
                            String strD13 = "http";
                            if (length <= 0 || strB7.length() <= 0) {
                                int length2 = strD8.length();
                                String strD14 = "e";
                                String strD15 = "jx";
                                String strD16 = "v";
                                String strD17 = "j0";
                                String strD18 = "url=http";
                                if (length2 > 0 || strB2.length() > 0 || strB3.length() > 0 || strB4.length() > 0 || strB5.length() > 0) {
                                    str4 = strD5;
                                    str5 = strD15;
                                    str6 = strD9;
                                } else if (this.s.indexOf(strD14) >= 0) {
                                    str6 = strD9;
                                    str4 = strD5;
                                    str5 = strD15;
                                } else {
                                    if (z && !strReplace2.startsWith("magnet")) {
                                        HashMap<String, String> mapR2 = !"搜索".equals(this.r) ? r(strReplace2) : I(strReplace2);
                                        strReplace2 = getProxyDownloadUrl(strReplace2);
                                        try {
                                            C0123g c0123gJ0 = com.github.catvod.spider.merge.N.a.l(C0149b.g(strReplace2, mapR2)).j0("script");
                                            strB = str23;
                                            for (int i5 = 0; i5 < c0123gJ0.size(); i5++) {
                                                String strTrim = c0123gJ0.get(i5).X().trim();
                                                if (strTrim.startsWith("var player_")) {
                                                    JSONObject jSONObject6 = new JSONObject(strTrim.substring(strTrim.indexOf(123), strTrim.lastIndexOf(125) + 1));
                                                    String string = jSONObject6.getString(strD9);
                                                    if (jSONObject6.has("encrypt")) {
                                                        int i6 = jSONObject6.getInt("encrypt");
                                                        if (i6 == 1) {
                                                            if (this.s.indexOf("u0") < 0) {
                                                                string = URLDecoder.decode(string);
                                                            }
                                                        } else if (i6 == 2) {
                                                            String str24 = new String(Base64.decode(string, 0));
                                                            string = this.s.indexOf("u0") < 0 ? URLDecoder.decode(str24) : str24;
                                                        }
                                                    }
                                                    if (string.length() > 6 && !m.d(string)) {
                                                        strB = m.b(strReplace2, string);
                                                        if (strB.startsWith(strD13)) {
                                                            break;
                                                        }
                                                    }
                                                }
                                            }
                                            if (strB.length() < 1 || !strB.startsWith(strD13)) {
                                                strB = strReplace2;
                                            }
                                        } catch (Exception e3) {
                                            e = e3;
                                        }
                                        try {
                                            if (isVideoFormat(strB) || this.s.indexOf(strD16) >= 0) {
                                                jSONObject5.put(strD12, strB.indexOf(strD18) >= 0 ? 1 : 0);
                                            } else if (!m.d(strB) || this.s.indexOf(strD17) >= 0 || strB.indexOf(strD18) >= 0) {
                                                if (strB.startsWith(strD13)) {
                                                    strReplace2 = strB;
                                                }
                                                jSONObject5.put(strD12, 1);
                                            } else {
                                                jSONObject5.put(strD12, 1);
                                                jSONObject5.put(strD15, strD5);
                                            }
                                            strReplace2 = strB;
                                        } catch (Exception e4) {
                                            e = e4;
                                            strReplace2 = strB;
                                            jSONObject5.put(strD12, 1);
                                            if (this.m) {
                                                Init.show(this.G + "调试->免嗅出错：" + e.toString());
                                            }
                                            spiderApi3 = this.I;
                                            if (spiderApi3 != null) {
                                                sb = new StringBuilder();
                                                sb.append("免嗅错误！-->");
                                                sb.append(e.toString());
                                                spiderApi3.log(sb.toString());
                                            }
                                            str7 = strD9;
                                            jSONObject4 = jSONObject5;
                                            str9 = str23;
                                            str10 = strD11;
                                            str11 = strD10;
                                            strS = S(B(str10), str);
                                            if (strS.length() > 1) {
                                            }
                                            jSONObject4.put(str7, strReplace2.replace(str10, str9).replace(str11, str9));
                                            if (B("播放请求头").length() <= 0) {
                                                jSONObject4.put("header", z(strReplace2));
                                            }
                                            if (!this.o.equals("playResult")) {
                                                this.n = jSONObject4.toString();
                                            }
                                            spiderApi4 = this.I;
                                            if (spiderApi4 != null) {
                                            }
                                            return jSONObject4.toString();
                                        }
                                    } else if (strReplace2.indexOf(strD18) < 0 && (B(strD6).equals(strD5) || ((m.d(strReplace2) && this.s.indexOf(strD17) < 0) || (this.s.indexOf(strD7) >= 0 && this.s.indexOf(strD17) < 0)))) {
                                        jSONObject5.put(strD12, 1);
                                        jSONObject5.put(strD15, strD5);
                                    } else if (this.s.indexOf(strD16) < 0 || strReplace2.indexOf(strD18) >= 0) {
                                        i4 = 1;
                                        jSONObject5.put(strD12, i4);
                                    } else {
                                        i4 = 0;
                                        jSONObject5.put(strD12, i4);
                                    }
                                    str7 = strD9;
                                    jSONObject4 = jSONObject5;
                                    str9 = str23;
                                    str10 = strD11;
                                    str11 = strD10;
                                }
                                try {
                                    str7 = str6;
                                    String str25 = str4;
                                    try {
                                        S = S(B("跳转解析"), str);
                                        str12 = str5;
                                        str11 = strD10;
                                        try {
                                            String strS2 = S(B(str11), str);
                                            if (this.s.indexOf(strD14) >= 0) {
                                                try {
                                                    if (this.s.matches(".*e\\d.*")) {
                                                        str15 = strD12;
                                                        try {
                                                            i = Integer.parseInt(this.s.replaceAll(".*e(\\d)).*", "$1"));
                                                        } catch (Exception e5) {
                                                            e = e5;
                                                            str13 = str15;
                                                            str9 = str23;
                                                            str10 = strD11;
                                                            str14 = str13;
                                                            jSONObject = jSONObject5;
                                                            str8 = str14;
                                                            jSONObject.put(str8, 1);
                                                            if (this.m) {
                                                                Init.show(this.G + "调试->跳转播放链接出错：" + e.toString());
                                                            }
                                                            spiderApi2 = this.I;
                                                            jSONObject4 = jSONObject;
                                                            if (spiderApi2 != null) {
                                                                spiderApi2.log("playerContent跳转播放链接错误！-->" + e.toString());
                                                                jSONObject4 = jSONObject;
                                                            }
                                                            strS = S(B(str10), str);
                                                            if (strS.length() > 1) {
                                                            }
                                                            jSONObject4.put(str7, strReplace2.replace(str10, str9).replace(str11, str9));
                                                            if (B("播放请求头").length() <= 0) {
                                                            }
                                                            if (!this.o.equals("playResult")) {
                                                            }
                                                            spiderApi4 = this.I;
                                                            if (spiderApi4 != null) {
                                                            }
                                                            return jSONObject4.toString();
                                                        }
                                                    } else {
                                                        str15 = strD12;
                                                        i = 1;
                                                    }
                                                    i2 = 0;
                                                    ?? r9 = strReplace2;
                                                    while (true) {
                                                        if (i <= 0) {
                                                            str16 = strD16;
                                                            str17 = strD18;
                                                            str9 = str23;
                                                            str10 = strD11;
                                                            str18 = strD17;
                                                            str19 = r9;
                                                            break;
                                                        }
                                                        str17 = strD18;
                                                        str10 = strD11;
                                                        try {
                                                            strReplace = r9.replace(str10, S).replace(str11, strS2);
                                                            str18 = strD17;
                                                            str16 = strD16;
                                                            str9 = str23;
                                                        } catch (Exception e6) {
                                                            e = e6;
                                                            str9 = str23;
                                                            str14 = str15;
                                                            jSONObject = jSONObject5;
                                                            str8 = str14;
                                                            jSONObject.put(str8, 1);
                                                            if (this.m) {
                                                            }
                                                            spiderApi2 = this.I;
                                                            jSONObject4 = jSONObject;
                                                            if (spiderApi2 != null) {
                                                            }
                                                            strS = S(B(str10), str);
                                                            if (strS.length() > 1) {
                                                            }
                                                            jSONObject4.put(str7, strReplace2.replace(str10, str9).replace(str11, str9));
                                                            if (B("播放请求头").length() <= 0) {
                                                            }
                                                            if (!this.o.equals("playResult")) {
                                                            }
                                                            spiderApi4 = this.I;
                                                            if (spiderApi4 != null) {
                                                            }
                                                            return jSONObject4.toString();
                                                        }
                                                        try {
                                                            String strO = O(strReplace, "\"url\"*\"&&\",", str9);
                                                            if (strReplace.equals(strO)) {
                                                                str19 = strReplace;
                                                                break;
                                                            }
                                                            String strB8 = m.b(strReplace2, strO);
                                                            i2++;
                                                            if (!strO.startsWith(strD13)) {
                                                                str19 = strB8;
                                                                break;
                                                            }
                                                            i--;
                                                            str23 = str9;
                                                            strD17 = str18;
                                                            strD16 = str16;
                                                            strD11 = str10;
                                                            strD18 = str17;
                                                            r9 = strB8;
                                                        } catch (Exception e7) {
                                                            e = e7;
                                                            str14 = str15;
                                                            jSONObject = jSONObject5;
                                                            str8 = str14;
                                                            jSONObject.put(str8, 1);
                                                            if (this.m) {
                                                            }
                                                            spiderApi2 = this.I;
                                                            jSONObject4 = jSONObject;
                                                            if (spiderApi2 != null) {
                                                            }
                                                            strS = S(B(str10), str);
                                                            if (strS.length() > 1) {
                                                            }
                                                            jSONObject4.put(str7, strReplace2.replace(str10, str9).replace(str11, str9));
                                                            if (B("播放请求头").length() <= 0) {
                                                            }
                                                            if (!this.o.equals("playResult")) {
                                                            }
                                                            spiderApi4 = this.I;
                                                            if (spiderApi4 != null) {
                                                            }
                                                            return jSONObject4.toString();
                                                        }
                                                    }
                                                } catch (Exception e8) {
                                                    e = e8;
                                                    str15 = strD12;
                                                    str9 = str23;
                                                    str10 = strD11;
                                                }
                                            } else {
                                                str15 = strD12;
                                                str16 = strD16;
                                                str17 = strD18;
                                                str9 = str23;
                                                str10 = strD11;
                                                str18 = strD17;
                                                i = 1;
                                                i2 = 0;
                                                str19 = strReplace2;
                                            }
                                            int i7 = 5;
                                            int i8 = i;
                                            r4 = new String[]{str9, "二次", "三次", "四次", "五次"};
                                            if (strB5.length() <= 0) {
                                                i7 = strB4.length() > 0 ? 4 : strB3.length() > 0 ? 3 : strB2.length() > 0 ? 2 : strD8.length() > 0 ? 1 : i8;
                                            }
                                            int i9 = i7;
                                            Replace = str19;
                                            while (i9 > 0) {
                                                Replace = Replace.replace(str10, S).replace(str11, strS2);
                                                ?? sb3 = new StringBuilder();
                                                int i10 = i7 - i9;
                                                sb3.append(r4[i10]);
                                                String str26 = str22;
                                                sb3.append(str26);
                                                int i11 = i7;
                                                String strReplace3 = C(sb3.toString(), "\"url\"*\"&&\",").replace(str10, S).replace(str11, strS2);
                                                String strO2 = O(Replace, strReplace3, C(r4[i10] + "跳转播放链接数组", str9));
                                                if (!Replace.equals(strO2) && !Replace.endsWith("url=") && (strReplace3.indexOf("url=+") <= 0 || strO2.indexOf("url=&") <= 0)) {
                                                    Replace = m.b(strReplace2, strO2);
                                                    if (!strO2.startsWith(strD13)) {
                                                        break;
                                                    }
                                                    i2++;
                                                    i9--;
                                                    i7 = i11;
                                                    str22 = str26;
                                                    Replace = Replace;
                                                }
                                            }
                                        } catch (Exception e9) {
                                            e = e9;
                                            str13 = strD12;
                                        }
                                    } catch (Exception e10) {
                                        e = e10;
                                        jSONObject = jSONObject5;
                                        str8 = strD12;
                                        str9 = str23;
                                        str10 = strD11;
                                        str11 = strD10;
                                        jSONObject.put(str8, 1);
                                        if (this.m) {
                                        }
                                        spiderApi2 = this.I;
                                        jSONObject4 = jSONObject;
                                        if (spiderApi2 != null) {
                                        }
                                        strS = S(B(str10), str);
                                        if (strS.length() > 1) {
                                        }
                                        jSONObject4.put(str7, strReplace2.replace(str10, str9).replace(str11, str9));
                                        if (B("播放请求头").length() <= 0) {
                                        }
                                        if (!this.o.equals("playResult")) {
                                        }
                                        spiderApi4 = this.I;
                                        if (spiderApi4 != null) {
                                        }
                                        return jSONObject4.toString();
                                    }
                                    try {
                                        if (i2 == 0 || Replace.length() < 10) {
                                            JSONObject jSONObject7 = jSONObject5;
                                            jSONObject7.put(str15, 1);
                                            jSONObject4 = jSONObject7;
                                            if (this.m) {
                                                Init.show(this.G + "调试->播放链接跳转未成功");
                                                jSONObject4 = jSONObject7;
                                            }
                                        } else {
                                            if (this.m) {
                                                Init.show(this.G + "调试->播放链接成功跳转" + i2 + "次");
                                            }
                                            strReplace2 = Replace.replace(str10, str9).replace(str11, str9);
                                            if (isVideoFormat(strReplace2) || this.s.indexOf(str16) >= 0) {
                                                str20 = str15;
                                                JSONObject jSONObject8 = jSONObject5;
                                                jSONObject3 = jSONObject8;
                                                if (strReplace2.indexOf(str17) < 0) {
                                                    i3 = 0;
                                                    jSONObject2 = jSONObject8;
                                                }
                                                jSONObject2.put(str20, i3);
                                                jSONObject4 = jSONObject2;
                                            } else {
                                                if (m.d(strReplace2) && this.s.indexOf(str18) < 0) {
                                                    if (strReplace2.indexOf(str17) < 0) {
                                                        JSONObject jSONObject9 = jSONObject5;
                                                        jSONObject9.put(str15, 1);
                                                        jSONObject9.put(str12, str25);
                                                        jSONObject4 = jSONObject9;
                                                    }
                                                }
                                                str20 = str15;
                                                jSONObject3 = jSONObject5;
                                            }
                                            i3 = 1;
                                            jSONObject2 = jSONObject3;
                                            jSONObject2.put(str20, i3);
                                            jSONObject4 = jSONObject2;
                                        }
                                    } catch (Exception e11) {
                                        e = e11;
                                        jSONObject = S;
                                        str8 = r4;
                                        jSONObject.put(str8, 1);
                                        if (this.m) {
                                        }
                                        spiderApi2 = this.I;
                                        jSONObject4 = jSONObject;
                                        if (spiderApi2 != null) {
                                        }
                                        strS = S(B(str10), str);
                                        if (strS.length() > 1) {
                                        }
                                        jSONObject4.put(str7, strReplace2.replace(str10, str9).replace(str11, str9));
                                        if (B("播放请求头").length() <= 0) {
                                        }
                                        if (!this.o.equals("playResult")) {
                                        }
                                        spiderApi4 = this.I;
                                        if (spiderApi4 != null) {
                                        }
                                        return jSONObject4.toString();
                                    }
                                } catch (Exception e12) {
                                    e = e12;
                                    str7 = str6;
                                }
                            } else {
                                try {
                                    if (!isVideoFormat(strReplace2)) {
                                        String token = getToken(Long.valueOf(new Date().getTime()).toString(), strC, strB6, strB7);
                                        if (token != null && token.length() > 0) {
                                            String strReplace4 = strReplace2.indexOf("{tk}") > 0 ? strReplace2.replace("{tk}", token) : strReplace2 + token;
                                            String string2 = new JSONObject(decrypt(C0149b.g(getProxyDownloadUrl(strReplace4), r(strReplace4)), strC, strB6, strB7)).getString(strD9);
                                            if (string2 == null || !string2.startsWith(strD13)) {
                                                boolean z2 = this.m;
                                                if (z2 && z2) {
                                                    Init.show("解密失败！");
                                                }
                                            } else {
                                                try {
                                                    jSONObject5.put(strD12, 0);
                                                    strReplace2 = string2;
                                                } catch (Exception e13) {
                                                    e = e13;
                                                    strReplace2 = string2;
                                                    if (this.m) {
                                                        Init.show(this.G + "调试->解密网址token出错：" + e.toString());
                                                    }
                                                    spiderApi3 = this.I;
                                                    if (spiderApi3 != null) {
                                                        sb = new StringBuilder();
                                                        sb.append("解密网址token错误！-->");
                                                        sb.append(e.toString());
                                                        spiderApi3.log(sb.toString());
                                                    }
                                                    str7 = strD9;
                                                    jSONObject4 = jSONObject5;
                                                    str9 = str23;
                                                    str10 = strD11;
                                                    str11 = strD10;
                                                    strS = S(B(str10), str);
                                                    if (strS.length() > 1) {
                                                    }
                                                    jSONObject4.put(str7, strReplace2.replace(str10, str9).replace(str11, str9));
                                                    if (B("播放请求头").length() <= 0) {
                                                    }
                                                    if (!this.o.equals("playResult")) {
                                                    }
                                                    spiderApi4 = this.I;
                                                    if (spiderApi4 != null) {
                                                    }
                                                    return jSONObject4.toString();
                                                }
                                            }
                                        } else if (this.m) {
                                            Init.show("解密失败！");
                                        }
                                    }
                                } catch (Exception e14) {
                                    e = e14;
                                }
                                str7 = strD9;
                                jSONObject4 = jSONObject5;
                                str9 = str23;
                                str10 = strD11;
                                str11 = strD10;
                            }
                        }
                        strS = S(B(str10), str);
                        if (strS.length() > 1) {
                            jSONObject4.put("playUrl", strS);
                        }
                        jSONObject4.put(str7, strReplace2.replace(str10, str9).replace(str11, str9));
                        if (B("播放请求头").length() <= 0 || this.s.indexOf("W") >= 0 || this.s.indexOf("A") >= 0 || this.s.indexOf("C") >= 0 || this.s.indexOf("R") >= 0) {
                            jSONObject4.put("header", z(strReplace2));
                        }
                        if (!this.o.equals("playResult") || this.m) {
                            this.n = jSONObject4.toString();
                        }
                        spiderApi4 = this.I;
                        if (spiderApi4 != null) {
                            spiderApi4.log("正在播放--> " + jSONObject4.toString().replaceAll("\\\\", str9));
                        }
                        return jSONObject4.toString();
                    } catch (Exception e15) {
                        e = e15;
                        str3 = str23;
                        if (this.m) {
                            Init.show(this.G + "调试->playerContent出错：" + e.toString());
                        }
                        spiderApi = this.I;
                        if (spiderApi != null) {
                            com.github.catvod.spider.merge.i.b.a(e, C0059d.b("playerContent()错误！-->"), spiderApi);
                        }
                        return str3;
                    }
                }
                PushAgent pushAgent = this.D;
                if (B(strD4).length() > 0) {
                    proxyDownloadUrl = proxyDownloadUrl + "sourcekey" + B(strD4);
                }
                return pushAgent.playerContent(str, proxyDownloadUrl, list);
            } catch (Exception e16) {
                e = e16;
            }
        } catch (Exception e17) {
            e = e17;
            str3 = "";
            if (this.m) {
            }
            spiderApi = this.I;
            if (spiderApi != null) {
            }
            return str3;
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:35:0x0159  */
    /* JADX WARN: Removed duplicated region for block: B:54:0x01c6  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    protected final HashMap<String, String> r(String str) {
        HashMap<String, String> map;
        String string;
        String strReplaceAll;
        SpiderApi spiderApi;
        HashMap<String, String> map2 = this.F;
        String strD = "r1";
        if (map2 != null && !map2.isEmpty() && this.s.indexOf(strD) < 0 && this.s.indexOf("c") < 0) {
            return this.F;
        }
        this.F = new HashMap<>();
        String strTrim = G("请求头", "请求头参数", "ua", "Headers", "UserAgent", "").trim();
        int length = strTrim.length();
        String strD2 = ";";
        String strD3 = "#";
        String strD4 = "$";
        if (length > 1) {
            String strD5 = "@";
            if (strTrim.indexOf(strD5) > 0) {
                strTrim = strTrim.replace(strD5, strD4).replace("&&", strD3).replace("；；", strD2);
            }
        }
        String strJ = J(strTrim);
        HashMap<String, String> map3 = this.F;
        String strD6 = "User-Agent";
        map3.put(strD6, strJ);
        String strN = n(str);
        int iIndexOf = this.s.indexOf("c0");
        String strD7 = "Cookie";
        if (iIndexOf < 0 && strN.length() > 1) {
            this.F.put(strD7, strN);
        }
        String strD8 = "Referer";
        if (strTrim.indexOf(strD8) >= 0 || this.s.indexOf(strD) < 0) {
            if (strTrim.indexOf(strD8) < 0 && this.s.indexOf("r") >= 0) {
                map = this.F;
                StringBuilder sb = new StringBuilder();
                StringBuilder sb2 = new StringBuilder();
                sb2.append(str);
                String strD9 = "/";
                sb2.append(strD9);
                sb.append(sb2.toString().replaceAll(".*(https?\\://[^/]+)/.*", "$1"));
                sb.append(strD9);
                string = sb.toString();
            }
            strReplaceAll = strTrim.replaceAll(".*电脑#", "").replaceAll(".*手机#", "").replaceAll(".*_UA#", "");
            if (strReplaceAll.indexOf(strD4) >= 0) {
                for (String str2 : strReplaceAll.split(strD3)) {
                    String strD10 = "\\$";
                    if ((!strD6.equals(str2.split(strD10)[0]) || strJ.length() <= 0) && !strD7.equals(str2.split(strD10)[0])) {
                        if (!"cookie".equals(str2.split(strD10)[0])) {
                            this.F.put(str2.split(strD10)[0], str2.split(strD10)[1].equals("空") ? "" : str2.split(strD10)[1]);
                        }
                    }
                }
            }
            spiderApi = this.I;
            if (spiderApi != null) {
                StringBuilder sbB = C0059d.b("请求头--> ");
                sbB.append(this.F.toString());
                spiderApi.log(sbB.toString());
            }
            return this.F;
        }
        map = this.F;
        string = str.split(strD2)[0];
        map.put(strD8, string);
        strReplaceAll = strTrim.replaceAll(".*电脑#", "").replaceAll(".*手机#", "").replaceAll(".*_UA#", "");
        if (strReplaceAll.indexOf(strD4) >= 0) {
        }
        spiderApi = this.I;
        if (spiderApi != null) {
        }
        return this.F;
    }

    public String searchContent(String str, boolean z) throws InterruptedException {
        String strD;
        String strD2 = "k0";
        try {
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                spiderApi.log("searchContent(key=" + str + ", quick=" + z + ")");
            }
            this.r = "搜索";
            JSONObject jSONObjectW = W("", str, z);
            String strReplace = E("特殊分类", "特殊分类url", "特殊分类链接", "").replace(this.f, "");
            String strD3 = "list";
            if (jSONObjectW != null && jSONObjectW.getJSONArray(strD3) != null && jSONObjectW.getJSONArray(strD3).length() > 0 && strReplace.indexOf("#http") < 0) {
                return jSONObjectW.toString();
            }
            JSONArray jSONArray = jSONObjectW != null ? jSONObjectW.getJSONArray(strD3) : new JSONArray();
            String[] strArrSplit = strReplace.split("#h");
            int length = strArrSplit.length;
            int i = 0;
            while (true) {
                strD = "#";
                if (i >= length) {
                    break;
                }
                String str2 = strArrSplit[i];
                if (str2.startsWith("ttp")) {
                    StringBuilder sb = new StringBuilder();
                    sb.append("h");
                    sb.append((str2 + strD).replaceAll(".*(ttp.*?)#.*", "$1"));
                    JSONObject jSONObjectW2 = W(sb.toString(), str, z);
                    JSONArray jSONArray2 = jSONObjectW2 != null ? jSONObjectW2.getJSONArray(strD3) : new JSONArray();
                    if (jSONArray2.length() > 0) {
                        for (int i2 = 0; i2 < jSONArray2.length(); i2++) {
                            jSONArray.put(jSONArray2.get(i2));
                        }
                    }
                }
                i++;
            }
            if (this.s.indexOf(strD2) >= 0) {
                this.s = this.s.replace(strD2, "");
            }
            if (jSONArray.length() > 0) {
                return new JSONObject().put(strD3, jSONArray).toString();
            }
            JSONObject jSONObjectW3 = W(this.f + "/;;搜首页", str, z);
            if (jSONObjectW3 != null && jSONObjectW3.getJSONArray(strD3) != null && jSONObjectW3.getJSONArray(strD3).length() > 0) {
                return jSONObjectW3.toString();
            }
            String[] strArrSplit2 = this.c.split(strD);
            int length2 = strArrSplit2.length;
            int i3 = 0;
            while (true) {
                if (i3 >= length2) {
                    break;
                }
                JSONObject jSONObjectW4 = W(f(strArrSplit2[i3].split("\\$")[1], "1", false, null) + ";;搜首页", str, z);
                JSONArray jSONArray3 = jSONObjectW4 != null ? jSONObjectW4.getJSONArray(strD3) : new JSONArray();
                if (jSONArray3.length() > 0) {
                    for (int i4 = 0; i4 < jSONArray3.length(); i4++) {
                        jSONArray.put(jSONArray3.get(i4));
                    }
                } else {
                    try {
                        Thread.sleep(1000L);
                    } catch (Exception unused) {
                    }
                    i3++;
                }
            }
            return jSONArray.length() > 0 ? new JSONObject().put(strD3, jSONArray).toString() : "";
        } catch (Exception e) {
            if (this.m) {
                Init.show(this.G + "调试->searchContent出错：" + e.toString());
            }
            SpiderApi spiderApi2 = this.I;
            if (spiderApi2 != null) {
                com.github.catvod.spider.merge.i.b.a(e, C0059d.b("searchContent()错误-->"), spiderApi2);
            }
            return "";
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:122:0x0268 A[EDGE_INSN: B:122:0x0268->B:54:0x0268 BREAK  A[LOOP:0: B:50:0x0231->B:53:0x0240], SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:123:0x0361 A[EDGE_INSN: B:123:0x0361->B:78:0x0361 BREAK  A[LOOP:1: B:55:0x02be->B:77:0x034e], SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:44:0x0171 A[Catch: Exception -> 0x0405, TryCatch #5 {Exception -> 0x0405, blocks: (B:3:0x0013, B:5:0x002c, B:7:0x003a, B:9:0x0050, B:11:0x006d, B:12:0x0071, B:49:0x01b3, B:50:0x0231, B:53:0x0240, B:54:0x0268, B:55:0x02be, B:57:0x02c7, B:58:0x02d7, B:60:0x02e0, B:62:0x02e4, B:64:0x02ed, B:66:0x0313, B:71:0x0338, B:69:0x031d, B:72:0x033d, B:74:0x0345, B:76:0x034b, B:77:0x034e, B:78:0x0361, B:80:0x0369, B:82:0x0375, B:83:0x0378, B:84:0x037b, B:86:0x0389, B:88:0x0390, B:95:0x03d5, B:89:0x0399, B:92:0x03a3, B:93:0x03b0, B:94:0x03b5, B:96:0x03d8, B:42:0x016d, B:44:0x0171, B:45:0x0192, B:47:0x0196, B:8:0x004e), top: B:116:0x0013 }] */
    /* JADX WARN: Removed duplicated region for block: B:47:0x0196 A[Catch: Exception -> 0x0405, TryCatch #5 {Exception -> 0x0405, blocks: (B:3:0x0013, B:5:0x002c, B:7:0x003a, B:9:0x0050, B:11:0x006d, B:12:0x0071, B:49:0x01b3, B:50:0x0231, B:53:0x0240, B:54:0x0268, B:55:0x02be, B:57:0x02c7, B:58:0x02d7, B:60:0x02e0, B:62:0x02e4, B:64:0x02ed, B:66:0x0313, B:71:0x0338, B:69:0x031d, B:72:0x033d, B:74:0x0345, B:76:0x034b, B:77:0x034e, B:78:0x0361, B:80:0x0369, B:82:0x0375, B:83:0x0378, B:84:0x037b, B:86:0x0389, B:88:0x0390, B:95:0x03d5, B:89:0x0399, B:92:0x03a3, B:93:0x03b0, B:94:0x03b5, B:96:0x03d8, B:42:0x016d, B:44:0x0171, B:45:0x0192, B:47:0x0196, B:8:0x004e), top: B:116:0x0013 }] */
    /* JADX WARN: Removed duplicated region for block: B:53:0x0240 A[Catch: Exception -> 0x0405, LOOP:0: B:50:0x0231->B:53:0x0240, LOOP_END, TRY_ENTER, TryCatch #5 {Exception -> 0x0405, blocks: (B:3:0x0013, B:5:0x002c, B:7:0x003a, B:9:0x0050, B:11:0x006d, B:12:0x0071, B:49:0x01b3, B:50:0x0231, B:53:0x0240, B:54:0x0268, B:55:0x02be, B:57:0x02c7, B:58:0x02d7, B:60:0x02e0, B:62:0x02e4, B:64:0x02ed, B:66:0x0313, B:71:0x0338, B:69:0x031d, B:72:0x033d, B:74:0x0345, B:76:0x034b, B:77:0x034e, B:78:0x0361, B:80:0x0369, B:82:0x0375, B:83:0x0378, B:84:0x037b, B:86:0x0389, B:88:0x0390, B:95:0x03d5, B:89:0x0399, B:92:0x03a3, B:93:0x03b0, B:94:0x03b5, B:96:0x03d8, B:42:0x016d, B:44:0x0171, B:45:0x0192, B:47:0x0196, B:8:0x004e), top: B:116:0x0013 }] */
    /* JADX WARN: Removed duplicated region for block: B:57:0x02c7 A[Catch: Exception -> 0x0405, TryCatch #5 {Exception -> 0x0405, blocks: (B:3:0x0013, B:5:0x002c, B:7:0x003a, B:9:0x0050, B:11:0x006d, B:12:0x0071, B:49:0x01b3, B:50:0x0231, B:53:0x0240, B:54:0x0268, B:55:0x02be, B:57:0x02c7, B:58:0x02d7, B:60:0x02e0, B:62:0x02e4, B:64:0x02ed, B:66:0x0313, B:71:0x0338, B:69:0x031d, B:72:0x033d, B:74:0x0345, B:76:0x034b, B:77:0x034e, B:78:0x0361, B:80:0x0369, B:82:0x0375, B:83:0x0378, B:84:0x037b, B:86:0x0389, B:88:0x0390, B:95:0x03d5, B:89:0x0399, B:92:0x03a3, B:93:0x03b0, B:94:0x03b5, B:96:0x03d8, B:42:0x016d, B:44:0x0171, B:45:0x0192, B:47:0x0196, B:8:0x004e), top: B:116:0x0013 }] */
    /* JADX WARN: Removed duplicated region for block: B:80:0x0369 A[Catch: Exception -> 0x0405, TryCatch #5 {Exception -> 0x0405, blocks: (B:3:0x0013, B:5:0x002c, B:7:0x003a, B:9:0x0050, B:11:0x006d, B:12:0x0071, B:49:0x01b3, B:50:0x0231, B:53:0x0240, B:54:0x0268, B:55:0x02be, B:57:0x02c7, B:58:0x02d7, B:60:0x02e0, B:62:0x02e4, B:64:0x02ed, B:66:0x0313, B:71:0x0338, B:69:0x031d, B:72:0x033d, B:74:0x0345, B:76:0x034b, B:77:0x034e, B:78:0x0361, B:80:0x0369, B:82:0x0375, B:83:0x0378, B:84:0x037b, B:86:0x0389, B:88:0x0390, B:95:0x03d5, B:89:0x0399, B:92:0x03a3, B:93:0x03b0, B:94:0x03b5, B:96:0x03d8, B:42:0x016d, B:44:0x0171, B:45:0x0192, B:47:0x0196, B:8:0x004e), top: B:116:0x0013 }] */
    /* JADX WARN: Removed duplicated region for block: B:86:0x0389 A[Catch: Exception -> 0x0405, TryCatch #5 {Exception -> 0x0405, blocks: (B:3:0x0013, B:5:0x002c, B:7:0x003a, B:9:0x0050, B:11:0x006d, B:12:0x0071, B:49:0x01b3, B:50:0x0231, B:53:0x0240, B:54:0x0268, B:55:0x02be, B:57:0x02c7, B:58:0x02d7, B:60:0x02e0, B:62:0x02e4, B:64:0x02ed, B:66:0x0313, B:71:0x0338, B:69:0x031d, B:72:0x033d, B:74:0x0345, B:76:0x034b, B:77:0x034e, B:78:0x0361, B:80:0x0369, B:82:0x0375, B:83:0x0378, B:84:0x037b, B:86:0x0389, B:88:0x0390, B:95:0x03d5, B:89:0x0399, B:92:0x03a3, B:93:0x03b0, B:94:0x03b5, B:96:0x03d8, B:42:0x016d, B:44:0x0171, B:45:0x0192, B:47:0x0196, B:8:0x004e), top: B:116:0x0013 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    public String xpDetailContent(List<String> list) throws JSONException {
        String strTrim;
        String strTrim2;
        String strTrim3;
        String strTrim4;
        String strTrim5;
        String strTrim6;
        SpiderApi spiderApi;
        String strTrim7;
        ArrayList arrayList;
        List<com.github.catvod.spider.merge.f0.b> listA;
        int i;
        int size;
        String strD;
        ArrayList arrayList2;
        List<com.github.catvod.spider.merge.f0.b> listA2;
        int i2;
        LinkedList linkedList;
        int size2;
        SpiderApi spiderApi2;
        StringBuilder sb;
        String string;
        List<com.github.catvod.spider.merge.f0.b> list2;
        com.github.catvod.spider.merge.f0.b bVar;
        String strD2 = "$$$";
        String strD3 = "\\$\\$\\$";
        try {
            String[] strArrSplit = list.get(0).split(strD3);
            String str = (!strArrSplit[2].startsWith("/") || strArrSplit[2].startsWith("//")) ? strArrSplit[2] : this.f + strArrSplit[2];
            com.github.catvod.spider.merge.f0.a aVarG0 = g0(str);
            String strD4 = D("播放二次截取", "dtNode", "");
            String strFixCover = strArrSplit[1];
            String str2 = strArrSplit[0];
            if (this.h) {
                strFixCover = fixCover(strFixCover, str);
            }
            String strD5 = D("简介", "dtDesc", "");
            String strD6 = D("影片类型", "dtCate", "");
            String strD7 = D("影片地区", "dtArea", "");
            String strD8 = D("影片年代", "dtYear", "");
            String strD9 = D("影片状态", "dtMark", "");
            String strD10 = D("导演", "dtDirector", "");
            String strE = E("主演", "演员", "dtActor", "");
            try {
                LinkedList linkedList2 = (LinkedList) aVarG0.a(strD4);
                bVar = linkedList2.size() > 0 ? (com.github.catvod.spider.merge.f0.b) linkedList2.get(0) : null;
                strTrim = bVar.c(strD6).a().trim();
            } catch (Exception e) {
                e = e;
                strTrim = "";
            }
            try {
                strTrim2 = bVar.c(strD8).a().trim();
            } catch (Exception e2) {
                e = e2;
                strTrim2 = "";
                strTrim3 = "";
                strTrim4 = strTrim3;
                strTrim5 = strTrim4;
                strTrim6 = strTrim5;
                if (this.m) {
                }
                spiderApi = this.I;
                if (spiderApi != null) {
                }
                strTrim7 = "";
                JSONObject jSONObject = new JSONObject();
                jSONObject.put("vod_id", list.get(0));
                jSONObject.put("vod_name", str2);
                jSONObject.put("vod_pic", strFixCover);
                jSONObject.put("type_name", strTrim);
                jSONObject.put("vod_year", strTrim2);
                jSONObject.put("vod_area", strTrim4);
                jSONObject.put("vod_remarks", strTrim5);
                jSONObject.put("vod_actor", strTrim3);
                jSONObject.put("vod_director", strTrim6);
                jSONObject.put("vod_content", strTrim7);
                arrayList = new ArrayList();
                listA = aVarG0.a(D("线路数组", "dtFromNode", ""));
                i = 0;
                while (true) {
                    LinkedList linkedList3 = (LinkedList) listA;
                    size = linkedList3.size();
                    strD = "/text()";
                    if (i >= size) {
                    }
                    arrayList.add(((com.github.catvod.spider.merge.f0.b) linkedList3.get(i)).c(D("线路标题", "dtFromName", strD)).a().trim());
                    i++;
                }
                arrayList2 = new ArrayList();
                String strD11 = D("播放数组", "dtUrlNode", "");
                String strD12 = D("播放列表", "dtUrlSubNode", "//a");
                String strD13 = D("播放标题", "dtUrlName", strD);
                String strD14 = D("播放链接", "dtUrlId", "/@href");
                listA2 = aVarG0.a(strD11);
                i2 = 0;
                while (true) {
                    linkedList = (LinkedList) listA2;
                    if (i2 >= linkedList.size()) {
                    }
                    arrayList2.add(TextUtils.join("#", arrayList));
                    i2++;
                    listA2 = list;
                }
                while (size2 >= 0) {
                }
                String strJoin = TextUtils.join(strD2, arrayList);
                String strJoin2 = TextUtils.join(strD2, arrayList2);
                if (this.I != null) {
                }
                jSONObject.put("vod_play_from", strJoin);
                jSONObject.put("vod_play_url", strJoin2);
                JSONObject jSONObject2 = new JSONObject();
                JSONArray jSONArray = new JSONArray();
                jSONArray.put(jSONObject);
                jSONObject2.put("list", jSONArray);
                return jSONObject2.toString();
            }
            try {
                strTrim4 = bVar.c(strD7).a().trim();
                try {
                    strTrim5 = bVar.c(strD9).a().trim();
                    try {
                        strTrim3 = bVar.c(strE).a().trim();
                        try {
                            strTrim6 = bVar.c(strD10).a().trim();
                        } catch (Exception e3) {
                            e = e3;
                            strTrim6 = "";
                        }
                    } catch (Exception e4) {
                        e = e4;
                        strTrim3 = "";
                        strTrim6 = strTrim3;
                    }
                } catch (Exception e5) {
                    e = e5;
                    strTrim3 = "";
                    strTrim5 = strTrim3;
                    strTrim6 = strTrim5;
                    if (this.m) {
                        Init.show(this.G + "调试->xpDetailContent获取列表错：" + e.toString());
                    }
                    spiderApi = this.I;
                    if (spiderApi != null) {
                        spiderApi.log("xpDetailContent获取列表错误！-->" + e.toString());
                    }
                    strTrim7 = "";
                    JSONObject jSONObject3 = new JSONObject();
                    jSONObject3.put("vod_id", list.get(0));
                    jSONObject3.put("vod_name", str2);
                    jSONObject3.put("vod_pic", strFixCover);
                    jSONObject3.put("type_name", strTrim);
                    jSONObject3.put("vod_year", strTrim2);
                    jSONObject3.put("vod_area", strTrim4);
                    jSONObject3.put("vod_remarks", strTrim5);
                    jSONObject3.put("vod_actor", strTrim3);
                    jSONObject3.put("vod_director", strTrim6);
                    jSONObject3.put("vod_content", strTrim7);
                    arrayList = new ArrayList();
                    listA = aVarG0.a(D("线路数组", "dtFromNode", ""));
                    i = 0;
                    while (true) {
                        LinkedList linkedList32 = (LinkedList) listA;
                        size = linkedList32.size();
                        strD = "/text()";
                        if (i >= size) {
                        }
                        arrayList.add(((com.github.catvod.spider.merge.f0.b) linkedList32.get(i)).c(D("线路标题", "dtFromName", strD)).a().trim());
                        i++;
                    }
                    arrayList2 = new ArrayList();
                    String strD112 = D("播放数组", "dtUrlNode", "");
                    String strD122 = D("播放列表", "dtUrlSubNode", "//a");
                    String strD132 = D("播放标题", "dtUrlName", strD);
                    String strD142 = D("播放链接", "dtUrlId", "/@href");
                    listA2 = aVarG0.a(strD112);
                    i2 = 0;
                    while (true) {
                        linkedList = (LinkedList) listA2;
                        if (i2 >= linkedList.size()) {
                        }
                        arrayList2.add(TextUtils.join("#", arrayList));
                        i2++;
                        listA2 = list;
                    }
                    while (size2 >= 0) {
                    }
                    String strJoin3 = TextUtils.join(strD2, arrayList);
                    String strJoin22 = TextUtils.join(strD2, arrayList2);
                    if (this.I != null) {
                    }
                    jSONObject3.put("vod_play_from", strJoin3);
                    jSONObject3.put("vod_play_url", strJoin22);
                    JSONObject jSONObject22 = new JSONObject();
                    JSONArray jSONArray2 = new JSONArray();
                    jSONArray2.put(jSONObject3);
                    jSONObject22.put("list", jSONArray2);
                    return jSONObject22.toString();
                }
                try {
                    strTrim7 = bVar.c(strD5).a().trim();
                } catch (Exception e6) {
                    e = e6;
                    if (this.m) {
                    }
                    spiderApi = this.I;
                    if (spiderApi != null) {
                    }
                    strTrim7 = "";
                    JSONObject jSONObject32 = new JSONObject();
                    jSONObject32.put("vod_id", list.get(0));
                    jSONObject32.put("vod_name", str2);
                    jSONObject32.put("vod_pic", strFixCover);
                    jSONObject32.put("type_name", strTrim);
                    jSONObject32.put("vod_year", strTrim2);
                    jSONObject32.put("vod_area", strTrim4);
                    jSONObject32.put("vod_remarks", strTrim5);
                    jSONObject32.put("vod_actor", strTrim3);
                    jSONObject32.put("vod_director", strTrim6);
                    jSONObject32.put("vod_content", strTrim7);
                    arrayList = new ArrayList();
                    listA = aVarG0.a(D("线路数组", "dtFromNode", ""));
                    i = 0;
                    while (true) {
                        LinkedList linkedList322 = (LinkedList) listA;
                        size = linkedList322.size();
                        strD = "/text()";
                        if (i >= size) {
                        }
                        arrayList.add(((com.github.catvod.spider.merge.f0.b) linkedList322.get(i)).c(D("线路标题", "dtFromName", strD)).a().trim());
                        i++;
                    }
                    arrayList2 = new ArrayList();
                    String strD1122 = D("播放数组", "dtUrlNode", "");
                    String strD1222 = D("播放列表", "dtUrlSubNode", "//a");
                    String strD1322 = D("播放标题", "dtUrlName", strD);
                    String strD1422 = D("播放链接", "dtUrlId", "/@href");
                    listA2 = aVarG0.a(strD1122);
                    i2 = 0;
                    while (true) {
                        linkedList = (LinkedList) listA2;
                        if (i2 >= linkedList.size()) {
                        }
                        arrayList2.add(TextUtils.join("#", arrayList));
                        i2++;
                        listA2 = list;
                    }
                    while (size2 >= 0) {
                    }
                    String strJoin32 = TextUtils.join(strD2, arrayList);
                    String strJoin222 = TextUtils.join(strD2, arrayList2);
                    if (this.I != null) {
                    }
                    jSONObject32.put("vod_play_from", strJoin32);
                    jSONObject32.put("vod_play_url", strJoin222);
                    JSONObject jSONObject222 = new JSONObject();
                    JSONArray jSONArray22 = new JSONArray();
                    jSONArray22.put(jSONObject32);
                    jSONObject222.put("list", jSONArray22);
                    return jSONObject222.toString();
                }
            } catch (Exception e7) {
                e = e7;
                strTrim3 = "";
                strTrim4 = strTrim3;
                strTrim5 = strTrim4;
                strTrim6 = strTrim5;
                if (this.m) {
                }
                spiderApi = this.I;
                if (spiderApi != null) {
                }
                strTrim7 = "";
                JSONObject jSONObject322 = new JSONObject();
                jSONObject322.put("vod_id", list.get(0));
                jSONObject322.put("vod_name", str2);
                jSONObject322.put("vod_pic", strFixCover);
                jSONObject322.put("type_name", strTrim);
                jSONObject322.put("vod_year", strTrim2);
                jSONObject322.put("vod_area", strTrim4);
                jSONObject322.put("vod_remarks", strTrim5);
                jSONObject322.put("vod_actor", strTrim3);
                jSONObject322.put("vod_director", strTrim6);
                jSONObject322.put("vod_content", strTrim7);
                arrayList = new ArrayList();
                listA = aVarG0.a(D("线路数组", "dtFromNode", ""));
                i = 0;
                while (true) {
                    LinkedList linkedList3222 = (LinkedList) listA;
                    size = linkedList3222.size();
                    strD = "/text()";
                    if (i >= size) {
                    }
                    arrayList.add(((com.github.catvod.spider.merge.f0.b) linkedList3222.get(i)).c(D("线路标题", "dtFromName", strD)).a().trim());
                    i++;
                }
                arrayList2 = new ArrayList();
                String strD11222 = D("播放数组", "dtUrlNode", "");
                String strD12222 = D("播放列表", "dtUrlSubNode", "//a");
                String strD13222 = D("播放标题", "dtUrlName", strD);
                String strD14222 = D("播放链接", "dtUrlId", "/@href");
                listA2 = aVarG0.a(strD11222);
                i2 = 0;
                while (true) {
                    linkedList = (LinkedList) listA2;
                    if (i2 >= linkedList.size()) {
                    }
                    arrayList2.add(TextUtils.join("#", arrayList));
                    i2++;
                    listA2 = list;
                }
                while (size2 >= 0) {
                }
                String strJoin322 = TextUtils.join(strD2, arrayList);
                String strJoin2222 = TextUtils.join(strD2, arrayList2);
                if (this.I != null) {
                }
                jSONObject322.put("vod_play_from", strJoin322);
                jSONObject322.put("vod_play_url", strJoin2222);
                JSONObject jSONObject2222 = new JSONObject();
                JSONArray jSONArray222 = new JSONArray();
                jSONArray222.put(jSONObject322);
                jSONObject2222.put("list", jSONArray222);
                return jSONObject2222.toString();
            }
            JSONObject jSONObject3222 = new JSONObject();
            jSONObject3222.put("vod_id", list.get(0));
            jSONObject3222.put("vod_name", str2);
            jSONObject3222.put("vod_pic", strFixCover);
            jSONObject3222.put("type_name", strTrim);
            jSONObject3222.put("vod_year", strTrim2);
            jSONObject3222.put("vod_area", strTrim4);
            jSONObject3222.put("vod_remarks", strTrim5);
            jSONObject3222.put("vod_actor", strTrim3);
            jSONObject3222.put("vod_director", strTrim6);
            jSONObject3222.put("vod_content", strTrim7);
            arrayList = new ArrayList();
            listA = aVarG0.a(D("线路数组", "dtFromNode", ""));
            i = 0;
            while (true) {
                LinkedList linkedList32222 = (LinkedList) listA;
                size = linkedList32222.size();
                strD = "/text()";
                if (i >= size) {
                    break;
                }
                arrayList.add(((com.github.catvod.spider.merge.f0.b) linkedList32222.get(i)).c(D("线路标题", "dtFromName", strD)).a().trim());
                i++;
            }
            arrayList2 = new ArrayList();
            String strD112222 = D("播放数组", "dtUrlNode", "");
            String strD122222 = D("播放列表", "dtUrlSubNode", "//a");
            String strD132222 = D("播放标题", "dtUrlName", strD);
            String strD142222 = D("播放链接", "dtUrlId", "/@href");
            listA2 = aVarG0.a(strD112222);
            i2 = 0;
            while (true) {
                linkedList = (LinkedList) listA2;
                if (i2 >= linkedList.size()) {
                    break;
                }
                List<com.github.catvod.spider.merge.f0.b> listB = ((com.github.catvod.spider.merge.f0.b) linkedList.get(i2)).b(strD122222);
                ArrayList arrayList3 = new ArrayList();
                int i3 = 0;
                while (true) {
                    LinkedList linkedList4 = (LinkedList) listB;
                    if (i3 >= linkedList4.size()) {
                        break;
                    }
                    int size3 = this.y ? (linkedList4.size() - 1) - i3 : i3;
                    String strTrim8 = ((com.github.catvod.spider.merge.f0.b) linkedList4.get(size3)).c(strD132222).a().trim();
                    String strTrim9 = ((com.github.catvod.spider.merge.f0.b) linkedList4.get(size3)).c(strD142222).a().trim();
                    if (strTrim9 != null) {
                        list2 = listA2;
                        if (strTrim9.length() >= 1) {
                            arrayList3.add(strTrim8 + "$" + strTrim9);
                        }
                    } else {
                        list2 = listA2;
                    }
                    i3++;
                    listA2 = list2;
                }
                List<com.github.catvod.spider.merge.f0.b> list3 = listA2;
                if (arrayList3.size() == 0 && arrayList.size() > i2) {
                    arrayList.set(i2, "");
                }
                arrayList2.add(TextUtils.join("#", arrayList3));
                i2++;
                listA2 = list3;
            }
            for (size2 = arrayList.size() - 1; size2 >= 0; size2--) {
                if (((String) arrayList.get(size2)).isEmpty()) {
                    arrayList.remove(size2);
                }
            }
            String strJoin3222 = TextUtils.join(strD2, arrayList);
            String strJoin22222 = TextUtils.join(strD2, arrayList2);
            if (this.I != null) {
                if (arrayList2.size() < 1) {
                    spiderApi2 = this.I;
                    string = "Xpath方式未获取到播放列表！";
                } else {
                    boolean z = this.m;
                    String strD15 = "Xpath方式获取播放到列表--> ";
                    if (z) {
                        spiderApi2 = this.I;
                        sb = new StringBuilder();
                        sb.append(strD15);
                        sb.append(strJoin22222);
                    } else {
                        spiderApi2 = this.I;
                        sb = new StringBuilder();
                        sb.append(strD15);
                        sb.append(strJoin22222.split(strD3)[0]);
                        sb.append("......");
                    }
                    string = sb.toString();
                }
                spiderApi2.log(string);
            }
            jSONObject3222.put("vod_play_from", strJoin3222);
            jSONObject3222.put("vod_play_url", strJoin22222);
            JSONObject jSONObject22222 = new JSONObject();
            JSONArray jSONArray2222 = new JSONArray();
            jSONArray2222.put(jSONObject3222);
            jSONObject22222.put("list", jSONArray2222);
            return jSONObject22222.toString();
        } catch (Exception e8) {
            if (this.m) {
                Init.show(this.G + "调试->xpDetailContent出错：" + e8.toString());
            }
            SpiderApi spiderApi3 = this.I;
            if (spiderApi3 != null) {
                com.github.catvod.spider.merge.i.b.a(e8, C0059d.b("xpDetailContent()错误！-->"), spiderApi3);
            }
            return "";
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:33:0x0139 A[Catch: JSONException -> 0x01a1, TryCatch #0 {JSONException -> 0x01a1, blocks: (B:3:0x0020, B:6:0x004d, B:8:0x0053, B:9:0x0071, B:11:0x007d, B:14:0x008a, B:17:0x00aa, B:19:0x00b4, B:20:0x00bb, B:22:0x00c1, B:30:0x0112, B:31:0x0115, B:33:0x0139, B:35:0x0142, B:37:0x0150, B:49:0x0199, B:39:0x0156, B:41:0x0162, B:44:0x0175, B:48:0x0196, B:47:0x0190, B:50:0x019c, B:25:0x00d0, B:27:0x00d6, B:29:0x00e4), top: B:60:0x0020 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
    */
    protected final String z(String str) throws JSONException {
        String strReplaceAll;
        String strD = "/";
        String strD2 = "User-Agent";
        String strD3 = "@";
        String strD4 = "Referer";
        String strD5 = "\\$";
        try {
            String strTrim = E("播放请求头", "直接播放直链视频请求头", "play_header", "").trim();
            int length = strTrim.length();
            String strD6 = "#";
            String strD7 = "$";
            if (length > 1 && strTrim.indexOf(strD3) > 0) {
                strTrim = strTrim.replace(strD3, strD7).replace("&&", strD6).replace("；；", ";");
            }
            if (strTrim.startsWith("{") && strTrim.endsWith("}")) {
                return strTrim;
            }
            JSONObject jSONObject = new JSONObject();
            String strJ = J(strTrim);
            jSONObject.put(strD2, strJ);
            int iIndexOf = this.s.indexOf("C");
            String strD8 = "Cookie";
            if (iIndexOf >= 0 && n(str).length() > 1) {
                jSONObject.put(strD8, n(str));
            }
            if (strTrim.indexOf(strD4) >= 0 || this.s.indexOf("R1") < 0) {
                if (strTrim.indexOf(strD4) < 0 && this.s.indexOf("R") >= 0) {
                    StringBuilder sb = new StringBuilder();
                    sb.append((str + strD).replaceAll(".*(https?\\://[^/]+)/.*", "$1"));
                    sb.append(strD);
                    str = sb.toString();
                }
                strReplaceAll = strTrim.replaceAll(".*电脑#", "").replaceAll(".*手机#", "").replaceAll(".*_UA#", "");
                if (strReplaceAll.indexOf(strD7) >= 0) {
                    for (String str2 : strReplaceAll.split(strD6)) {
                        if ((!strD2.equals(str2.split(strD5)[0]) || strJ.length() <= 0) && !strD8.equals(str2.split(strD5)[0]) && !"cookie".equals(str2.split(strD5)[0])) {
                            jSONObject.put(str2.split(strD5)[0], str2.split(strD5)[1].equals("空") ? "" : str2.split(strD5)[1]);
                        }
                    }
                }
                return jSONObject.toString();
            }
            jSONObject.put(strD4, str);
            strReplaceAll = strTrim.replaceAll(".*电脑#", "").replaceAll(".*手机#", "").replaceAll(".*_UA#", "");
            if (strReplaceAll.indexOf(strD7) >= 0) {
            }
            return jSONObject.toString();
        } catch (JSONException e) {
            if (this.m) {
                Init.show(this.G + "调试->getPlayHeaders出错：" + e.toString());
            }
            SpiderApi spiderApi = this.I;
            if (spiderApi != null) {
                StringBuilder sbB = C0059d.b("getPlayHeaders()错误！-->");
                sbB.append(e.toString());
                spiderApi.log(sbB.toString());
            }
            return "";
        }
    }

    public String getProxyDownloadUrl(String url) {
        if (url.startsWith("http") && !url.startsWith("http://127.0.0.1")) {
            String proxyUrl = XBPQParser.getProxyUrl(this.B);
            if (TextUtils.isEmpty(proxyUrl) || proxyUrl.length() <= 7) {
                return url;
            }
            return "http://127.0.0.1:10079/p/0/" + URLEncoder.encode(proxyUrl) + "/" + url;
        }
        return url;
    }

    public String playerContent(String flag, String id, List<String> vipFlags) throws Exception {
        String object = playerContentInternel(flag, id, vipFlags);
        return XBPQParser.playerContent(object, this.B);
    }
}
