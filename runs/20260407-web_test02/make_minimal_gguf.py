#!/usr/bin/env python3

import io
import struct


def w_u32(buf, v):
    buf.write(struct.pack("<I", v))


def w_u64(buf, v):
    buf.write(struct.pack("<Q", v))


def w_f32(buf, v):
    buf.write(struct.pack("<f", v))


def w_bool(buf, v):
    buf.write(struct.pack("<?", v))


def w_str_raw(buf, s):
    data = s.encode()
    w_u64(buf, len(data))
    buf.write(data)


def w_key(buf, key):
    w_u64(buf, len(key))
    buf.write(key.encode())


def w_string(buf, s):
    w_u32(buf, 8)
    w_str_raw(buf, s)


def w_uint32(buf, v):
    w_u32(buf, 4)
    w_u32(buf, v)


def w_float32(buf, v):
    w_u32(buf, 6)
    w_f32(buf, v)


def w_bool_t(buf, v):
    w_u32(buf, 7)
    w_bool(buf, v)


def w_arr_string(buf, arr):
    w_u32(buf, 9)
    w_u32(buf, 8)
    w_u64(buf, len(arr))
    for s in arr:
        w_str_raw(buf, s)


def w_arr_float32(buf, arr):
    w_u32(buf, 9)
    w_u32(buf, 6)
    w_u64(buf, len(arr))
    for x in arr:
        w_f32(buf, x)


def w_arr_int32(buf, arr):
    w_u32(buf, 9)
    w_u32(buf, 5)
    w_u64(buf, len(arr))
    for x in arr:
        buf.write(struct.pack("<i", x))


def main():
    kv = [
        ("general.architecture", "string", "llama"),
        ("general.name", "string", "poc"),
        ("llama.vocab_size", "u32", 1),
        ("llama.context_length", "u32", 8),
        ("llama.embedding_length", "u32", 8),
        ("llama.block_count", "u32", 0),
        ("llama.feed_forward_length", "u32", 8),
        ("llama.attention.head_count", "u32", 1),
        ("llama.attention.head_count_kv", "u32", 1),
        ("llama.attention.layer_norm_rms_epsilon", "f32", 1e-5),
        ("llama.rope.freq_base", "f32", 10000.0),
        ("llama.rope.dimension_count", "u32", 8),
        ("general.file_type", "u32", 1),
        ("tokenizer.ggml.pre", "string", "default"),
        ("tokenizer.ggml.model", "string", "gpt2"),
        ("tokenizer.ggml.tokens", "arr_str", ["a"]),
        ("tokenizer.ggml.scores", "arr_f32", [0.0]),
        ("tokenizer.ggml.token_type", "arr_i32", [1]),
        ("tokenizer.ggml.bos_token_id", "u32", 0),
        ("tokenizer.ggml.eos_token_id", "u32", 0),
        ("tokenizer.ggml.unknown_token_id", "u32", 0),
        ("tokenizer.ggml.padding_token_id", "u32", 0),
        ("tokenizer.ggml.add_bos_token", "bool", False),
        ("tokenizer.ggml.add_eos_token", "bool", False),
        ("tokenizer.chat_template", "string", "{{ .Prompt }}"),
    ]

    tensors = [
        {
            "name": "token_embd.weight",
            "shape": [8, 1],
            "kind": 0,
            "data": struct.pack("<8f", *([0.0] * 8)),
        }
    ]

    buf = io.BytesIO()
    buf.write(b"GGUF")
    w_u32(buf, 3)
    w_u64(buf, len(tensors))
    w_u64(buf, len(kv))

    for key, typ, value in kv:
        w_key(buf, key)
        if typ == "string":
            w_string(buf, value)
        elif typ == "u32":
            w_uint32(buf, value)
        elif typ == "f32":
            w_float32(buf, value)
        elif typ == "bool":
            w_bool_t(buf, value)
        elif typ == "arr_str":
            w_arr_string(buf, value)
        elif typ == "arr_f32":
            w_arr_float32(buf, value)
        elif typ == "arr_i32":
            w_arr_int32(buf, value)
        else:
            raise ValueError(typ)

    offset = 0
    for t in tensors:
        w_str_raw(buf, t["name"])
        w_u32(buf, len(t["shape"]))
        for dim in reversed(t["shape"]):
            w_u64(buf, dim)
        w_u32(buf, t["kind"])
        w_u64(buf, offset)
        offset += len(t["data"])

    pad = (32 - (buf.tell() % 32)) % 32
    buf.write(b"\x00" * pad)

    for t in tensors:
        buf.write(t["data"])
        pad = (32 - (len(t["data"]) % 32)) % 32
        buf.write(b"\x00" * pad)

    with open("mini.gguf", "wb") as fp:
        fp.write(buf.getvalue())


if __name__ == "__main__":
    main()
