# k-id-ulid

English | [简体中文](README.zh-CN.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![Version](https://img.shields.io/badge/version-v0.2.2-1d4ed8.svg)](CHANGELOG.md) [![E2E Coverage](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![TLC Verified](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md)

**K0184** · Pure-K **有序文本标识** library (`基础库 / 标识与随机`) for the [Kense K Language Ecosystem](https://github.com/kense-labs/kense/tree/main/ecosystem).

## Overview

按 [ULID 规范](https://github.com/ulid/spec) 编解码 48 位毫秒和十字节随机段，解析接受大小写，拒绝非法字母和溢出。generate 使用 K 标准库 random_bytes，固定熵接口供可重现输入。未实现同毫秒单调递增，未证明熵质量。

## Architecture

- **Single-Module Facade**: [`id_ulid.k`](id_ulid.k) (`namespace id_ulid;`) provides the complete self-contained pure-K implementation.
- **Zero Native/FFI Dependencies**: 100% pure K (`>=0.8.5`), offline-lockable via `k.kcl` + `k.lock`.

## Installation & Usage

Install via the K package manager (`k >= 0.8.5`) with SemVer range resolution:

```sh
k add kense-labs/k-id-ulid --version "^0.2.2"
k lock
k audit
```

Import the root module in your K source file:

```k
import id_ulid;
```

See [`tests/e2e.k`](tests/e2e.k) for complete runnable end-to-end examples covering normal flows, error diagnostics, and isolated replay.

## Verification & Quality Gates

| Gate | Status | Evidence |
| --- | --- | --- |
| Pure-K Purity | **PASS** (zero FFI / foreign code) | [`id_ulid.k`](id_ulid.k) |
| End-to-End Tests | **PASS** (**100.00%** `.k` line coverage via `clang --coverage` + `llvm-cov`) | [`tests/e2e.k`](tests/e2e.k) |
| Formal Verification | **PASS x2** (135 bounded observations, TLC 1.7.4 `Prefix` & `Full`, `able-to-fail`, `escape-hatches: 0`) | [`verification/README.md`](verification/README.md) |
| Mutation Testing | **KILLED** (single-site source mutant caught with recorded counterexample) | [`verification/contract.json`](verification/contract.json) |
| Package & SemVer | **PASS** (`k lock`, `k audit`, `k build -O3 --lto --cpu=native`, `k publish --dry-run`, consumer install verified) | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |
| Performance | **PASS** (`-O3 --lto --cpu=native`, BCE-optimized pure K) | [`k.kcl`](k.kcl) |


Run all checks locally:

```sh
k task ci
```

Verification domain: 九个时间戳、五种离线生成的熵序列及三种长度，以大整数整体拆分为独立编码表，核对文本、逆转换和失败保留。端到端另测固定样例、非法首位、长度及系统熵往返。

## Versioning & Documentation

This package follows [SemVer 2.0.0](https://semver.org/) and the [K Ecosystem Versioning Policy](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md).

- [CHANGELOG](CHANGELOG.md) · [Architecture & Design](DESIGN.md) · [API Specification](API.md) · [Acceptance Criteria](ACCEPTANCE.md)

## License

Licensed under the [MIT License](LICENSE).
