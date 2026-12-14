`ifndef AXIL_SVH
`define AXIL_SVH

`define AXIL_SLAVE_PORTS(prefix, AW, DW)               \
    input  logic [(AW)-1 : 0]       prefix``_awaddr,   \
    input  logic [2 : 0]            prefix``_awprot,   \
    input  logic                    prefix``_awvalid,  \
    output logic                    prefix``_awready,  \
    input  logic [(DW)-1 : 0]       prefix``_wdata,    \
    input  logic [(DW) / 8 - 1 : 0] prefix``_wstrb,    \
    input  logic                    prefix``_wvalid,   \
    output logic                    prefix``_wready,   \
    output logic [1 : 0]            prefix``_bresp,    \
    output logic                    prefix``_bvalid,   \
    input  logic                    prefix``_bready,   \
    input  logic [(AW)-1 : 0]       prefix``_araddr,   \
    input  logic [2 : 0]            prefix``_arprot,   \
    input  logic                    prefix``_arvalid,  \
    output logic                    prefix``_arready,  \
    output logic [(DW)-1 : 0]       prefix``_rdata,    \
    output logic [1 : 0]            prefix``_rresp,    \
    output logic                    prefix``_rvalid,   \
    input  logic                    prefix``_rready

`define AXIL_CONNECT(port, bus)                        \
    .port``_awaddr(bus``_awaddr),                      \
    .port``_awprot(bus``_awprot),                      \
    .port``_awvalid(bus``_awvalid),                    \
    .port``_awready(bus``_awready),                    \
    .port``_wdata(bus``_wdata),                        \
    .port``_wstrb(bus``_wstrb),                        \
    .port``_wvalid(bus``_wvalid),                      \
    .port``_wready(bus``_wready),                      \
    .port``_bresp(bus``_bresp),                        \
    .port``_bvalid(bus``_bvalid),                      \
    .port``_bready(bus``_bready),                      \
    .port``_araddr(bus``_araddr),                      \
    .port``_arprot(bus``_arprot),                      \
    .port``_arvalid(bus``_arvalid),                    \
    .port``_arready(bus``_arready),                    \
    .port``_rdata(bus``_rdata),                        \
    .port``_rresp(bus``_rresp),                        \
    .port``_rvalid(bus``_rvalid),                      \
    .port``_rready(bus``_rready)

`endif
