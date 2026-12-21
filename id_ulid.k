namespace id_ulid;
import std;
import os;
const ALPH: u8[32] = [
    '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F',
    'G', 'H', 'J', 'K', 'M', 'N', 'P', 'Q', 'R', 'S', 'T', 'V', 'W', 'X', 'Y', 'Z',
];
const DEC_ULID: i64[128] = [
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, -1, -1, -1, -1, -1, -1,
    -1, 10, 11, 12, 13, 14, 15, 16, 17, -1, 18, 19, -1, 20, 21, -1,
    22, 23, 24, 25, 26, -1, 27, 28, 29, 30, 31, -1, -1, -1, -1, -1,
    -1, 10, 11, 12, 13, 14, 15, 16, 17, -1, 18, 19, -1, 20, 21, -1,
    22, 23, 24, 25, 26, -1, 27, 28, 29, 30, 31, -1, -1, -1, -1, -1,
];
struct Id { millis: i64 = 0, random: u8[10] = [0; 10] }
inline fn ulid_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "timestamp outside 48 bits"; } if rc == 2 { return "need 80 random bits"; } return "invalid text"; }
inline fn encode_ulid(millis: i64, entropy: const u8[:], out: u8[>..]&) -> i64 {
    if millis < 0 || millis > 281474976710655 { return 1; }
    if entropy.len != 10 { return 2; }
    var stamp = millis; var buf: u8[26] = [0; 26];
    for j in 10 { buf[9 - j] = ALPH[stamp & 31]; stamp = stamp >> 5; }
    var acc = 0; var bits = 0; var pos = 10;
    for byte in entropy {
        acc = (acc << 8) | byte; bits += 8;
        while bits >= 5 { bits -= 5; let p0 = pos; if p0 >= 0 && p0 < 26 { buf[p0] = ALPH[(acc >> bits) & 31]; } pos += 1; }
        acc &= (1 << bits) - 1;
    }
    out.append(buf[..]); return 0;
}
inline fn generate(millis: i64, out: u8[>..]&) -> i64 {
    var fresh: u8[10] = [0; 10]; if !random_bytes(fresh[..]) { return 2; } return encode_ulid(millis, fresh[..], out);
}
inline fn decode_ulid(src: const u8[:], out: Id&) -> i64 {
    if src.len != 26 || src[0] > 55 { return 3; }
    var tmp = Id { .. }; var acc = 0; var bits = 0; var pos = 0;
    for i in 26 {
        let c = src[i];
        let v = if c < 128 { DEC_ULID[(c as i64) & 127] } else { -1 };
        if v < 0 { return 3; }
        if i < 10 { tmp.millis = (tmp.millis << 5) | v; continue; }
        acc = (acc << 5) | v; bits += 5;
        if bits >= 8 { bits -= 8; if pos < 10 { tmp.random[pos] = (acc >> bits) as u8; } pos += 1; acc &= (1 << bits) - 1; }
    }
    out = tmp; return 0;
}
