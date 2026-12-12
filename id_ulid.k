namespace id_ulid;
import std;
import os;
let alphabet = "0123456789ABCDEFGHJKMNPQRSTVWXYZ";
struct Id { millis: i64 = 0, random: u8[10] = [0; 10] }
fn ulid_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "timestamp outside 48 bits"; } if rc == 2 { return "need 80 random bits"; } return "invalid text"; }
fn encode_ulid(millis: i64, entropy: const u8[:], out: u8[>..]&) -> i64 {
    if millis < 0 || millis > 281474976710655 { return 1; }
    if entropy.len != 10 { return 2; }
    var stamp = millis; var head: u8[10] = [0; 10];
    for j in 10 { head[9 - j] = alphabet[stamp & 31]; stamp = stamp >> 5; } out.append(head[..]);
    var acc = 0; var bits = 0;
    for byte in entropy { acc = (acc << 8) | byte; bits += 8; while bits >= 5 { bits -= 5; out.push(alphabet[(acc >> bits) & 31]); } acc &= (1 << bits) - 1; }
    return 0;
}
fn generate(millis: i64, out: u8[>..]&) -> i64 {
    var fresh: u8[10] = [0; 10]; if !random_bytes(fresh[..]) { return 2; } return encode_ulid(millis, fresh[..], out);
}
fn decode_ulid(src: const u8[:], out: Id&) -> i64 {
    if src.len != 26 || src[0] > 55 { return 3; }
    var tmp = Id { .. }; var acc = 0; var bits = 0; var pos = 0;
    for i in 26 {
        var c = src[i]; if c >= 97 && c <= 122 { c -= 32; }
        var v = -1; for j in 32 { if c == alphabet[j] { v = j; break; } } if v < 0 { return 3; }
        if i < 10 { tmp.millis = (tmp.millis << 5) | v; continue; }
        acc = (acc << 5) | v; bits += 5; if bits >= 8 { bits -= 8; tmp.random[pos] = (acc >> bits) as u8; pos += 1; acc &= (1 << bits) - 1; }
    }
    out = tmp; return 0;
}
