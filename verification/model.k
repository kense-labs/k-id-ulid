import std;
import id_ulid from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let stamps = [-1, 0, 1, 31, 32, 4294967296, 140737488355328, 281474976710655, 281474976710656];
    let answers = ["", "", "", "", "", "0000000000008J4CT4ANK7F24S", "00000000003MQ3YM31EA1S99DP", "0000000000795NRVBYHYGB3GPK", "0000000000AXM7K2MVNJYWXQZG", "0000000000EJ2SD9XRS7DEQZ0D", "0000000001008J4CT4ANK7F24S", "00000000013MQ3YM31EA1S99DP", "0000000001795NRVBYHYGB3GPK", "0000000001AXM7K2MVNJYWXQZG", "0000000001EJ2SD9XRS7DEQZ0D", "000000000Z008J4CT4ANK7F24S", "000000000Z3MQ3YM31EA1S99DP", "000000000Z795NRVBYHYGB3GPK", "000000000ZAXM7K2MVNJYWXQZG", "000000000ZEJ2SD9XRS7DEQZ0D", "0000000010008J4CT4ANK7F24S", "00000000103MQ3YM31EA1S99DP", "0000000010795NRVBYHYGB3GPK", "0000000010AXM7K2MVNJYWXQZG", "0000000010EJ2SD9XRS7DEQZ0D", "0004000000008J4CT4ANK7F24S", "00040000003MQ3YM31EA1S99DP", "0004000000795NRVBYHYGB3GPK", "0004000000AXM7K2MVNJYWXQZG", "0004000000EJ2SD9XRS7DEQZ0D", "4000000000008J4CT4ANK7F24S", "40000000003MQ3YM31EA1S99DP", "4000000000795NRVBYHYGB3GPK", "4000000000AXM7K2MVNJYWXQZG", "4000000000EJ2SD9XRS7DEQZ0D", "7ZZZZZZZZZ008J4CT4ANK7F24S", "7ZZZZZZZZZ3MQ3YM31EA1S99DP", "7ZZZZZZZZZ795NRVBYHYGB3GPK", "7ZZZZZZZZZAXM7K2MVNJYWXQZG", "7ZZZZZZZZZEJ2SD9XRS7DEQZ0D", "", "", "", "", ""];
    var k = 0; var i = 0;
    for s_i in 9 {
        let stamp = stamps[s_i];
        for a in 5 {
            var entropy: u8[11] = [0; 11]; for j in 11 { entropy[j] = ((j * 17 + a * 29) % 256) as u8; }
            for size in 9..12 {
                var out = str("!"); let rc = id_ulid::encode_ulid(stamp, entropy[0..size], out);
                let want = answers[i].len > 0 && size == 10; var ok = out[..] == "!" && rc == (if answers[i].len == 0 { 1 } else { 2 });
                if want { var b = id_ulid::Id { .. }; ok = out[1..] == answers[i] && id_ulid::decode_ulid(answers[i], b) == 0 && b.millis == stamp && b.random[..] == entropy[0..10]; }
                law(k, want, rc == 0, ok); k += 1;
            } i += 1;
        }
    }
    var u1 = id_ulid::Id { .. };
    let ok_d = id_ulid::decode_ulid("01ARZ3NDEKTSV4RRFFQ69G5FAV", u1) == 0;
    var raw: u8[16] = [0; 16];
    let ok_tb = id_ulid::to_bytes(u1, raw);
    var u2 = id_ulid::Id { .. };
    let ok_fb = id_ulid::from_bytes(raw, u2);
    let eq0 = id_ulid::compare(u1, u2) == 0;
    let ok_inc = id_ulid::increment_random(u2);
    law(135, true, ok_d && ok_tb && ok_fb && ok_inc, eq0 && id_ulid::compare(u1, u2) == -1 && id_ulid::is_valid("01ARZ3NDEKTSV4RRFFQ69G5FAV"));
}
