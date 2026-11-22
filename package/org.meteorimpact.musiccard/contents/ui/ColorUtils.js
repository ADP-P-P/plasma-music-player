// 颜色工具：HSL 归一化、明暗判断、混色，以及从封面像素里抽主色。
// 约定：Qt 颜色对象的 r/g/b 是 0..1；从像素数组取出来的是 0..255。

function clamp(v, lo, hi) {
    return Math.max(lo, Math.min(hi, v));
}

function rgbToHsl(r, g, b) {
    const max = Math.max(r, g, b);
    const min = Math.min(r, g, b);
    const d = max - min;
    let h = 0;
    let s = 0;
    const l = (max + min) / 2;
    if (d !== 0) {
        s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
        if (max === r) {
            h = (g - b) / d + (g < b ? 6 : 0);
        } else if (max === g) {
            h = (b - r) / d + 2;
        } else {
            h = (r - g) / d + 4;
        }
        h /= 6;
    }
    return { h: h, s: s, l: l };
}

function hslToRgb(h, s, l, a) {
    const alpha = (a === undefined) ? 1 : a;
    if (s <= 0) {
        return Qt.rgba(l, l, l, alpha);
    }
    const q = l < 0.5 ? l * (1 + s) : l + s - l * s;
    const p = 2 * l - q;
    function hue2rgb(pp, qq, t) {
        let tt = t;
        if (tt < 0) tt += 1;
        if (tt > 1) tt -= 1;
        if (tt < 1 / 6) return pp + (qq - pp) * 6 * tt;
        if (tt < 1 / 2) return qq;
        if (tt < 2 / 3) return pp + (qq - pp) * (2 / 3 - tt) * 6;
        return pp;
    }
    return Qt.rgba(hue2rgb(p, q, h + 1 / 3), hue2rgb(p, q, h), hue2rgb(p, q, h - 1 / 3), alpha);
}

function luminance(c) {
    return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b;
}

function isDark(c) {
    return luminance(c) < 0.5;
}

function alpha(c, a) {
    return Qt.rgba(c.r, c.g, c.b, a);
}

function mix(a, b, t) {
    const tt = clamp(t, 0, 1);
    return Qt.rgba(a.r + (b.r - a.r) * tt, a.g + (b.g - a.g) * tt, a.b + (b.b - a.b) * tt, a.a + (b.a - a.a) * tt);
}

// 主色 → 深/浅主题下的背景晕染色（HSL 归一化，不再硬混黑色）
function washTint(color, dark) {
    const hsl = rgbToHsl(color.r, color.g, color.b);
    const s = dark ? clamp(hsl.s, 0.30, 0.58) : clamp(hsl.s, 0.18, 0.42);
    const l = dark ? 0.135 : 0.935;
    return hslToRgb(hsl.h, s, l, 1);
}

// 主色 → 强调色：保证在深/浅背景上都够亮、够饱和
function accentFrom(color, dark) {
    const hsl = rgbToHsl(color.r, color.g, color.b);
    const s = clamp(Math.max(hsl.s, 0.50), 0.50, 0.88);
    const l = dark ? clamp(hsl.l < 0.5 ? 0.66 : 0.60, 0.56, 0.70)
                   : clamp(hsl.l < 0.5 ? 0.46 : 0.42, 0.36, 0.50);
    return hslToRgb(hsl.h, s, l, 1);
}

// 在某个背景色上应该用黑还是白（用于强调色上的图标）
function contrastOn(color) {
    return isDark(color) ? Qt.rgba(1, 1, 1, 1) : Qt.rgba(0.05, 0.06, 0.07, 1);
}

// 从 Canvas 像素数据里抽一个"有代表性"的主色：
// 按色相分 12 桶，跳过近黑/近白/灰，选出权重最高的桶再求平均。
// 这样取到的是封面上最显眼的一种颜色，而不是把所有颜色平均成灰。
function dominantFromPixels(data) {
    const buckets = [];
    for (let i = 0; i < 12; ++i) {
        buckets.push({ r: 0, g: 0, b: 0, w: 0 });
    }
    let anyPixel = false;
    for (let i = 0; i < data.length; i += 4) {
        if (data[i + 3] < 128) continue;
        anyPixel = true;
        const r = data[i] / 255;
        const g = data[i + 1] / 255;
        const b = data[i + 2] / 255;
        const hsl = rgbToHsl(r, g, b);
        if (hsl.l > 0.93 || hsl.l < 0.06 || hsl.s < 0.12) continue;
        const idx = Math.min(11, Math.floor(hsl.h * 12));
        const weight = hsl.s * (1 - Math.abs(hsl.l - 0.5) * 0.8);
        const bucket = buckets[idx];
        bucket.r += r * weight;
        bucket.g += g * weight;
        bucket.b += b * weight;
        bucket.w += weight;
    }
    let best = null;
    for (let i = 0; i < buckets.length; ++i) {
        if (buckets[i].w > 0 && (!best || buckets[i].w > best.w)) {
            best = buckets[i];
        }
    }
    if (best) {
        return { r: best.r / best.w, g: best.g / best.w, b: best.b / best.w };
    }
    if (anyPixel) {
        // 整张图都是灰阶：退回平均色
        let r = 0, g = 0, b = 0, n = 0;
        for (let i = 0; i < data.length; i += 4) {
            if (data[i + 3] < 128) continue;
            r += data[i]; g += data[i + 1]; b += data[i + 2]; n++;
        }
        if (n > 0) {
            return { r: r / n / 255, g: g / n / 255, b: b / n / 255 };
        }
    }
    return null;
}

function fromUnit(r, g, b) {
    return Qt.rgba(clamp(r, 0, 1), clamp(g, 0, 1), clamp(b, 0, 1), 1);
}
