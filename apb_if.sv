interface apb_if (
    input logic PCLK,
    input logic PRESETn
);

    logic [31:0] PADDR;
    logic        PSEL;
    logic        PENABLE;
    logic        PWRITE;
    logic [31:0] PWDATA;
    logic [3:0]  PSTRB;
    logic [2:0]  PPROT;

    logic [31:0] PRDATA;
    logic        PREADY;
    logic        PSLVERR;

    modport dut (
        input  PCLK, PRESETn,
               PADDR, PSEL, PENABLE, PWRITE,
               PWDATA, PSTRB, PPROT,
        output PRDATA, PREADY, PSLVERR
    );

    modport driver (
        input PCLK, PRESETn,
              PRDATA, PREADY, PSLVERR,
        output PADDR, PSEL, PENABLE, PWRITE, PWDATA, PSTRB, PPROT
    );

    modport monitor (
        input PCLK, PRESETn,
              PADDR, PSEL, PENABLE, PWRITE,
              PWDATA, PSTRB, PPROT,
              PRDATA, PREADY, PSLVERR
    );



endinterface
