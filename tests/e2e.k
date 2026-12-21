import std;
import id_ulid from "..";
fn main() {
    var a = id_ulid::Id { .. }; assert(id_ulid::decode_ulid("01arz3ndektsv4rrffq69g5fav", a) == 0 && a.millis == 1469922850259);
    var out = str(""); assert(id_ulid::encode_ulid(a.millis, a.random[..], out) == 0 && out[..] == "01ARZ3NDEKTSV4RRFFQ69G5FAV");
    assert(id_ulid::is_valid(out) && !id_ulid::is_valid("80000000000000000000000000") && !id_ulid::is_valid("bad"));
    assert(id_ulid::ulid_diagnostic(id_ulid::decode_ulid("80000000000000000000000000", a)) == "invalid text" && a.millis == 1469922850259);
    assert(id_ulid::decode_ulid("0000000000000000000000000I", a) == 3 && id_ulid::decode_ulid("bad", a) == 3);

    var raw: u8[16] = [0; 16];
    assert(id_ulid::to_bytes(a, raw));
    var a2 = id_ulid::Id { .. };
    assert(id_ulid::from_bytes(raw, a2) && id_ulid::compare(a, a2) == 0);
    assert(id_ulid::increment_random(a2) && id_ulid::compare(a, a2) == -1 && id_ulid::compare(a2, a) == 1);
    var max_id = id_ulid::Id { millis: 1, random: [255; 10] };
    assert(!id_ulid::increment_random(max_id));

    var s = str(""); assert(id_ulid::generate(1, s) == 0 && s.len == 26 && id_ulid::decode_ulid(s, a) == 0 && a.millis == 1);
    var b = str(""); assert(id_ulid::encode_ulid(1, a.random[..], b) == 0 && b[..] == s[..]); print("E2E OK");
}
