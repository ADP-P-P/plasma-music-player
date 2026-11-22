// 时间格式化：秒 → m:ss（超过一小时自动 h:mm:ss）

function time(seconds) {
    if (!isFinite(seconds) || seconds < 0) {
        return "--:--";
    }
    const total = Math.floor(seconds);
    const h = Math.floor(total / 3600);
    const m = Math.floor((total % 3600) / 60);
    const s = total % 60;
    const pad = (n) => (n < 10 ? "0" + n : "" + n);
    if (h > 0) {
        return h + ":" + pad(m) + ":" + pad(s);
    }
    return m + ":" + pad(s);
}
