`ifndef AXI_SVH
`define AXI_SVH

`define AXI_MASTER_WR_PORTS(prefix, AW, DW, IW)        \
    output logic [(IW)-1 : 0]       prefix``_awid,     \
    output logic [(AW)-1 : 0]       prefix``_awaddr,   \
    output logic [7 : 0]            prefix``_awlen,    \
    output logic [2 : 0]            prefix``_awsize,   \
    output logic [1 : 0]            prefix``_awburst,  \
    output logic                    prefix``_awvalid,  \
    input  logic                    prefix``_awready,  \
    output logic [(DW)-1 : 0]       prefix``_wdata,    \
    output logic [(DW) / 8 - 1 : 0] prefix``_wstrb,    \
    output logic                    prefix``_wlast,    \
    output logic                    prefix``_wvalid,   \
    input  logic                    prefix``_wready,   \
    input  logic [(IW)-1 : 0]       prefix``_bid,      \
    input  logic [1 : 0]            prefix``_bresp,    \
    input  logic                    prefix``_bvalid,   \
    output logic                    prefix``_bready

`define AXI_MASTER_RD_PORTS(prefix, AW, DW, IW)        \
    output logic [(IW)-1 : 0]       prefix``_arid,     \
    output logic [(AW)-1 : 0]       prefix``_araddr,   \
    output logic [7 : 0]            prefix``_arlen,    \
    output logic [2 : 0]            prefix``_arsize,   \
    output logic [1 : 0]            prefix``_arburst,  \
    output logic                    prefix``_arvalid,  \
    input  logic                    prefix``_arready,  \
    input  logic [(IW)-1 : 0]       prefix``_rid,      \
    input  logic [(DW)-1 : 0]       prefix``_rdata,    \
    input  logic [1 : 0]            prefix``_rresp,    \
    input  logic                    prefix``_rlast,    \
    input  logic                    prefix``_rvalid,   \
    output logic                    prefix``_rready

`define AXI_MASTER_PORTS(prefix, AW, DW, IW)           \
    `AXI_MASTER_WR_PORTS(prefix, AW, DW, IW),          \
    `AXI_MASTER_RD_PORTS(prefix, AW, DW, IW)

`define AXI_WR_CONNECT(port, bus)                       \
    .port``_awid(bus``_awid),                           \
    .port``_awaddr(bus``_awaddr),                       \
    .port``_awlen(bus``_awlen),                         \
    .port``_awsize(bus``_awsize),                       \
    .port``_awburst(bus``_awburst),                     \
    .port``_awvalid(bus``_awvalid),                     \
    .port``_awready(bus``_awready),                     \
    .port``_wdata(bus``_wdata),                         \
    .port``_wstrb(bus``_wstrb),                         \
    .port``_wlast(bus``_wlast),                         \
    .port``_wvalid(bus``_wvalid),                       \
    .port``_wready(bus``_wready),                       \
    .port``_bid(bus``_bid),                             \
    .port``_bresp(bus``_bresp),                         \
    .port``_bvalid(bus``_bvalid),                       \
    .port``_bready(bus``_bready)

`define AXI_RD_CONNECT(port, bus)                       \
    .port``_arid(bus``_arid),                           \
    .port``_araddr(bus``_araddr),                       \
    .port``_arlen(bus``_arlen),                         \
    .port``_arsize(bus``_arsize),                       \
    .port``_arburst(bus``_arburst),                     \
    .port``_arvalid(bus``_arvalid),                     \
    .port``_arready(bus``_arready),                     \
    .port``_rid(bus``_rid),                             \
    .port``_rdata(bus``_rdata),                         \
    .port``_rresp(bus``_rresp),                         \
    .port``_rlast(bus``_rlast),                         \
    .port``_rvalid(bus``_rvalid),                       \
    .port``_rready(bus``_rready)

`define AXI_CONNECT(port, bus)                          \
    `AXI_WR_CONNECT(port, bus),                         \
    `AXI_RD_CONNECT(port, bus)

`endif
