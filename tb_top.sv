module tb_top;
    logic PCLK = 0;
    logic PRESETn = 0;

    always #5 PCLK = ~PCLK;

    apb_if intf(.PCLK(PCLK), .PRESETn(PRESETn));
    apb_reg_bank dut(intf);
    apb_assertion assertions(intf);

    // Capture class-driven interface signals for Verilator VCD tracing.
    logic [31:0] trace_PADDR, trace_PWDATA;
    logic [3:0]  trace_PSTRB;
    logic [2:0]  trace_PPROT;
    logic        trace_PSEL, trace_PENABLE, trace_PWRITE;

    always @(negedge PCLK) begin
        #1; // Sample after the driver updates the bus on this edge.
        trace_PADDR   = intf.PADDR;
        trace_PWDATA  = intf.PWDATA;
        trace_PSTRB   = intf.PSTRB;
        trace_PPROT   = intf.PPROT;
        trace_PSEL    = intf.PSEL;
        trace_PENABLE = intf.PENABLE;
        trace_PWRITE  = intf.PWRITE;
    end
    
    apb_env env;
    
    initial begin
        $dumpfile("apb_wave.vcd");
        $dumpvars(0, tb_top);

        env = new(intf, intf);
        env.start();
        
        @(negedge PCLK); //negedge used so dut and reset can avoid race, dut might capture reset as 1 or 0 at same posedge
        PRESETn = 1;

        @(negedge PCLK);
        PRESETn = 0;   //scoreboard sees this negedge of PRESETn
        
        @(negedge PCLK);
        PRESETn = 1;

        env.gen.run(10);
        wait (env != null && env.sb != null && env.sb.checked_count == 10);
        $finish;
    end

endmodule
