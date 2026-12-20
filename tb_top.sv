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
    
    apb_driver drv;
    apb_transaction tr;
    apb_generator gen;
    mailbox #(apb_transaction) mon_apb_tr_mailbox = new();   //Monitor → scoreboard: completed transfers to check
    mailbox #(apb_transaction) gen_apb_tr_mailbox = new();  //Generator → driver: requests to send
    mailbox #(apb_transaction) cov_apb_tr_mailbox = new();  //Monitor → coverage: completed transfers to count
    apb_monitor mon;
    apb_scoreboard sb;
    apb_coverage cov;
    
    initial begin
        $dumpfile("apb_wave.vcd");
        $dumpvars(0, tb_top);

        drv = new(intf,gen_apb_tr_mailbox);
        drv.init();
        gen = new(gen_apb_tr_mailbox);
        mon = new(intf,mon_apb_tr_mailbox, cov_apb_tr_mailbox);
        sb  = new(mon_apb_tr_mailbox, intf);
        cov = new(cov_apb_tr_mailbox);
        
        fork       
                mon.run();
                sb.run();
                drv.run();  
                cov.run();          
        join_none
        
        @(negedge PCLK); //negedge used so dut and reset can avoid race, dut might capture reset as 1 or 0 at same posedge
        PRESETn = 1;

        @(negedge PCLK);
        PRESETn = 0;   //scoreboard sees this negedge of PRESETn
        
        @(negedge PCLK);
        PRESETn = 1;

        gen.run(10); // Generate 10 random transactions

        /* tr = new();
        tr.addr = 32'h04;
        tr.write = 1'b1;
        tr.wdata = 32'hAABBCCDD;
        tr.strb = 4'b1111;
        tr.prot = 3'b000;
        drv.drive(tr);

        tr = new();
        tr.addr = 32'h04;
        tr.write = 1'b0;
        tr.wdata = 32'h00000000; // wdata is not used in read transactions, but we can set it to 0 for clarity
        tr.strb = 4'b0000; // strb is not used in read transactions, but we can set it to 0 for clarity
        tr.prot = 3'b000;
        drv.drive(tr);

        tr = new();
        tr.addr = 32'h04;
        tr.write = 1'b1;
        tr.wdata = 32'h11223344;
        tr.strb = 4'b0101;
        tr.prot = 3'b000;
        drv.drive(tr);

        tr = new();
        tr.addr = 32'h04;
        tr.write = 1'b0;
        tr.wdata = 32'h00000000;
        tr.strb = 4'b0000;
        tr.prot = 3'b000;
        drv.drive(tr); */

        
        wait(sb!= null && sb.checked_count == 10); // Wait until all transactions are checked
        $finish;
    end

endmodule