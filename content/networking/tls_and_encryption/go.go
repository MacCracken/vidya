// Vidya — TLS and Encryption in Go
//
// Simulation of TLS 1.3 handshake state machine + cipher negotiation
// + cert chain verification + a toy seal/open shape (NOT real AEAD — see
// the disclaimer above weakChecksum).

package main

import (
	"bytes"
	"fmt"
)

const (
	StInit = iota
	StHelloSent
	StServerHello
	StCertVerified
	StEstablished
	StFailed
)

const (
	TLS_AES_128_GCM_SHA256       uint16 = 0x1301
	TLS_AES_256_GCM_SHA384       uint16 = 0x1302
	TLS_CHACHA20_POLY1305_SHA256 uint16 = 0x1303
	TLS_RSA_AES_128_CBC_SHA      uint16 = 0x002F
)

type Cert struct{ Subject, Issuer uint64 }

func isTls13Cipher(c uint16) bool {
	return c == TLS_AES_128_GCM_SHA256 || c == TLS_AES_256_GCM_SHA384 || c == TLS_CHACHA20_POLY1305_SHA256
}

func pickCipher(srv, cli []uint16) uint16 {
	for _, s := range srv {
		if !isTls13Cipher(s) {
			continue
		}
		for _, c := range cli {
			if s == c {
				return s
			}
		}
	}
	return 0
}

func verifyChain(chain, trust []Cert) bool {
	if len(chain) == 0 {
		return false
	}
	for i := 0; i < len(chain)-1; i++ {
		if chain[i].Issuer != chain[i+1].Subject {
			return false
		}
	}
	last := chain[len(chain)-1].Subject
	for _, t := range trust {
		if t.Subject == last {
			return true
		}
	}
	return false
}

func certMatchesHostname(c Cert, h uint64) bool { return c.Subject == h }

func xorStream(src []byte, key byte) []byte {
	out := make([]byte, len(src))
	for i, b := range src {
		out[i] = b ^ key
	}
	return out
}

// ---------------------------------------------------------------------------
// NOT AUTHENTICATED ENCRYPTION. weakChecksum is not a MAC, and demoSeal /
// demoOpen must never be used to protect real data. They are a teaching prop.
//
// The tag is a byte SUM (then XORed with key and nonce). Addition is
// commutative, so the tag is permutation-invariant: reorder the bytes of a
// message and the value does not move. That is arithmetic, not a hardness
// assumption an attacker has to break.
//
// Concretely, "transfer 10 usd" and "transfer u0 1sd" differ only by a swap of
// bytes 9 and 12 ('1' <-> 'u'), so they carry the identical tag under every key
// and nonce — 1407 with the key=42, nonce=7 used in main below — and demoOpen
// ACCEPTS the forged second message as authentic. A real AEAD (AES-GCM,
// ChaCha20-Poly1305 — the ciphers negotiated above) rejects it, because its tag
// depends on byte order and on a key the forger does not hold.
//
// A single flipped byte usually does move the sum, which is why the tamper
// assertion in main still fails to open. "Usually catches one flip" is not
// authentication.
//
// What this IS for: the structural shape of the AEAD contract — seal returns
// ciphertext plus a tag, open recomputes the tag over what it received and
// refuses to return plaintext unless the tags match. Study the control flow;
// never the checksum.
// ---------------------------------------------------------------------------
func weakChecksum(buf []byte, key, nonce uint64) uint64 {
	var sum uint64
	for _, b := range buf {
		sum += uint64(b)
	}
	return (sum ^ key) ^ nonce
}

func demoSeal(pt []byte, key byte, nonce uint64) ([]byte, uint64) {
	return xorStream(pt, key), weakChecksum(pt, uint64(key), nonce)
}

func demoOpen(ct []byte, key byte, nonce, tag uint64) []byte {
	pt := xorStream(ct, key)
	if weakChecksum(pt, uint64(key), nonce) != tag {
		return nil
	}
	return pt
}

type Handshake struct {
	State      int
	Negotiated uint16
}

func (h *Handshake) Advance(srv, cli []uint16, chain, trust []Cert, hostname uint64) {
	switch h.State {
	case StInit:
		h.State = StHelloSent
	case StHelloSent:
		c := pickCipher(srv, cli)
		if c == 0 {
			h.State = StFailed
			return
		}
		h.Negotiated = c
		h.State = StServerHello
	case StServerHello:
		if !verifyChain(chain, trust) {
			h.State = StFailed
			return
		}
		if !certMatchesHostname(chain[0], hostname) {
			h.State = StFailed
			return
		}
		h.State = StCertVerified
	case StCertVerified:
		h.State = StEstablished
	}
}

// checks counts the assertions this file runs, for the final tally.
var checks int

func check(cond bool, label string) {
	checks++
	if !cond {
		panic(label)
	}
}

func main() {
	srv := []uint16{TLS_AES_128_GCM_SHA256, TLS_AES_256_GCM_SHA384}
	cli := []uint16{TLS_AES_128_GCM_SHA256, TLS_CHACHA20_POLY1305_SHA256}
	check(pickCipher(srv, cli) == TLS_AES_128_GCM_SHA256, "pick")
	// Both sides have it, and it is refused all the same.
	legacy := []uint16{TLS_RSA_AES_128_CBC_SHA}
	check(pickCipher(legacy, legacy) == 0, "legacy")

	leaf := Cert{100, 200}
	inter := Cert{200, 300}
	root := Cert{300, 300}
	chain := []Cert{leaf, inter, root}
	trust := []Cert{root}
	check(verifyChain(chain, trust), "chain")
	check(!verifyChain(chain, []Cert{{999, 999}}), "bad trust")
	check(!verifyChain([]Cert{{100, 100}}, trust), "ss leaf")

	pt := []byte("secret message")
	ct, tag := demoSeal(pt, 42, 7)
	dec := demoOpen(ct, 42, 7, tag)
	check(bytes.Equal(dec, pt), "roundtrip")
	tampered := append([]byte{}, ct...)
	tampered[5] ^= 1
	check(demoOpen(tampered, 42, 7, tag) == nil, "tampered")
	check(demoOpen(ct, 42, 7, tag^1) == nil, "wrong tag")

	hs := Handshake{State: StInit}
	check(hs.State == StInit, "init")
	hs.Advance(srv, cli, chain, trust, 100)
	check(hs.State == StHelloSent, "hello sent")
	hs.Advance(srv, cli, chain, trust, 100)
	check(hs.State == StServerHello, "server hello")
	check(hs.Negotiated == TLS_AES_128_GCM_SHA256, "negotiated")
	hs.Advance(srv, cli, chain, trust, 100)
	check(hs.State == StCertVerified, "cert verified")
	hs.Advance(srv, cli, chain, trust, 100)
	check(hs.State == StEstablished, "established")

	hs2 := Handshake{State: StInit}
	hs2.Advance(srv, cli, chain, trust, 100)
	hs2.Advance(srv, cli, chain, trust, 100)
	hs2.Advance(srv, cli, chain, trust, 999)
	check(hs2.State == StFailed, "hostname mismatch")

	// Every check panics on failure, so reaching this line means all
	// `checks` of them ran and passed; the count is not hard-coded.
	fmt.Printf("tls_and_encryption: %d/%d ok\n", checks, checks)
}
