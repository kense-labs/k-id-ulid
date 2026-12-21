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

inline fn ulid_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "timestamp outside 48 bits"; }
    if rc == 2 { return "need 80 random bits"; }
    return "invalid text";
}

inline fn dec_char(c: u8) -> i64 {
    return if c < 128 { DEC_ULID[(c as i64) & 127] } else { -1 };
}

inline fn encode_ulid(millis: i64, entropy: const u8[:], out: u8[>..]&) -> i64 {
    if millis < 0 || millis > 281474976710655 { return 1; }
    if entropy.len != 10 { return 2; }
    var buf: u8[26] = [0; 26];
    buf[0] = ALPH[(millis >> 45) & 31];
    buf[1] = ALPH[(millis >> 40) & 31];
    buf[2] = ALPH[(millis >> 35) & 31];
    buf[3] = ALPH[(millis >> 30) & 31];
    buf[4] = ALPH[(millis >> 25) & 31];
    buf[5] = ALPH[(millis >> 20) & 31];
    buf[6] = ALPH[(millis >> 15) & 31];
    buf[7] = ALPH[(millis >> 10) & 31];
    buf[8] = ALPH[(millis >> 5) & 31];
    buf[9] = ALPH[millis & 31];
    let hi: u64 = ((entropy[0] as u64) << 32) | ((entropy[1] as u64) << 24) | ((entropy[2] as u64) << 16) | ((entropy[3] as u64) << 8) | entropy[4];
    buf[10] = ALPH[((hi >> 35) & 31) as i64];
    buf[11] = ALPH[((hi >> 30) & 31) as i64];
    buf[12] = ALPH[((hi >> 25) & 31) as i64];
    buf[13] = ALPH[((hi >> 20) & 31) as i64];
    buf[14] = ALPH[((hi >> 15) & 31) as i64];
    buf[15] = ALPH[((hi >> 10) & 31) as i64];
    buf[16] = ALPH[((hi >> 5) & 31) as i64];
    buf[17] = ALPH[(hi & 31) as i64];
    let lo: u64 = ((entropy[5] as u64) << 32) | ((entropy[6] as u64) << 24) | ((entropy[7] as u64) << 16) | ((entropy[8] as u64) << 8) | entropy[9];
    buf[18] = ALPH[((lo >> 35) & 31) as i64];
    buf[19] = ALPH[((lo >> 30) & 31) as i64];
    buf[20] = ALPH[((lo >> 25) & 31) as i64];
    buf[21] = ALPH[((lo >> 20) & 31) as i64];
    buf[22] = ALPH[((lo >> 15) & 31) as i64];
    buf[23] = ALPH[((lo >> 10) & 31) as i64];
    buf[24] = ALPH[((lo >> 5) & 31) as i64];
    buf[25] = ALPH[(lo & 31) as i64];
    out.append(buf[..]);
    return 0;
}

inline fn generate(millis: i64, out: u8[>..]&) -> i64 {
    var fresh: u8[10] = [0; 10];
    if !random_bytes(fresh[..]) { return 2; }
    return encode_ulid(millis, fresh[..], out);
}

inline fn decode_ulid(src: const u8[:], out: Id&) -> i64 {
    if src.len != 26 || src[0] > 55 { return 3; }
    var tmp = Id { .. };
    var ts: i64 = 0;
    for i in 10 {
        let v = dec_char(src[i]);
        if v < 0 { return 3; }
        ts = (ts << 5) | v;
    }
    tmp.millis = ts;
    var hi: u64 = 0;
    for i in 8 {
        let v = dec_char(src[10 + i]);
        if v < 0 { return 3; }
        hi = (hi << 5) | (v as u64);
    }
    tmp.random[0] = ((hi >> 32) & 255) as! u8;
    tmp.random[1] = ((hi >> 24) & 255) as! u8;
    tmp.random[2] = ((hi >> 16) & 255) as! u8;
    tmp.random[3] = ((hi >> 8) & 255) as! u8;
    tmp.random[4] = (hi & 255) as! u8;
    var lo: u64 = 0;
    for i in 8 {
        let v = dec_char(src[18 + i]);
        if v < 0 { return 3; }
        lo = (lo << 5) | (v as u64);
    }
    tmp.random[5] = ((lo >> 32) & 255) as! u8;
    tmp.random[6] = ((lo >> 24) & 255) as! u8;
    tmp.random[7] = ((lo >> 16) & 255) as! u8;
    tmp.random[8] = ((lo >> 8) & 255) as! u8;
    tmp.random[9] = (lo & 255) as! u8;
    out = tmp;
    return 0;
}

inline fn is_valid(src: const u8[:]) -> bool {
    if src.len != 26 || src[0] > 55 { return false; }
    for i in 26 {
        if dec_char(src[i]) < 0 { return false; }
    }
    return true;
}

inline fn to_bytes(id: Id, out: u8[:]) -> bool {
    if out.len != 16 || id.millis < 0 || id.millis > 281474976710655 { return false; }
    out[0] = ((id.millis >> 40) & 255) as! u8;
    out[1] = ((id.millis >> 32) & 255) as! u8;
    out[2] = ((id.millis >> 24) & 255) as! u8;
    out[3] = ((id.millis >> 16) & 255) as! u8;
    out[4] = ((id.millis >> 8) & 255) as! u8;
    out[5] = (id.millis & 255) as! u8;
    for i in 10 { out[6 + i] = id.random[i]; }
    return true;
}

inline fn from_bytes(src: const u8[:], out: Id&) -> bool {
    if src.len != 16 { return false; }
    var tmp = Id { .. };
    var ts: i64 = 0;
    for i in 6 { ts = (ts << 8) | src[i]; }
    tmp.millis = ts;
    for i in 10 { tmp.random[i] = src[6 + i]; }
    out = tmp;
    return true;
}

inline fn compare(a: Id, b: Id) -> i64 {
    if a.millis < b.millis { return -1; }
    if a.millis > b.millis { return 1; }
    for i in 10 {
        if a.random[i] < b.random[i] { return -1; }
        if a.random[i] > b.random[i] { return 1; }
    }
    return 0;
}

inline fn increment_random(id: Id&) -> bool {
    var i = 9;
    while i >= 0 {
        if id.random[i] < 255 {
            id.random[i] += 1;
            return true;
        }
        id.random[i] = 0;
        i -= 1;
    }
    return false;
}
