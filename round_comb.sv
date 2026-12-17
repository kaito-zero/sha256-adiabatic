// One SHA-256 round as pure combinational logic, for adiabatic synthesis.
// The state in, K[t]+W[t] in, the state out. Nothing else.
module sha256_round_comb (
  input  logic [255:0] s,
  input  logic [31:0]  kw,
  output logic [255:0] s_next
);
  assign s_next = qbtc_pkg::sha256_round(s, kw);
endmodule
